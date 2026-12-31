# frozen_string_literal: true

require 'spec_helper_acceptance'

describe 'icinga2 features', if: fact('os.family') == 'Debian' do
  it_behaves_like 'an idempotent resource' do
    let(:manifest) do
      <<~PUPPET
        #{icinga2_repos}
        class { 'icinga2':
          manage_repos => true,
          features     => ['checker'],
        }
        class { 'icinga2::feature::mainlog':
          severity => 'warning',
        }
        class { 'icinga2::feature::api':
          pki => 'none',
        }
        include icinga2::pki::ca
      PUPPET
    end
  end

  describe command('icinga2 daemon -C') do
    its(:exit_status) { is_expected.to eq 0 }
  end

  describe command('icinga2 feature list') do
    its(:stdout) { is_expected.to match(%r{Enabled features:.*\bapi\b.*\bchecker\b.*\bmainlog\b}m) }
  end

  describe file('/etc/icinga2/features-available/mainlog.conf') do
    its(:content) { is_expected.to match(%r{object FileLogger "main-log"}) }
    its(:content) { is_expected.to match(%r{severity = "warning"}) }
  end

  describe file('/var/lib/icinga2/ca/ca.crt') do
    it { is_expected.to be_file }
  end

  describe command('openssl verify -CAfile /var/lib/icinga2/certs/ca.crt /var/lib/icinga2/certs/$(hostname -f).crt') do
    its(:stdout) { is_expected.to match(%r{: OK$}) }
  end

  describe port(5665) do
    it { is_expected.to be_listening }
  end
end
