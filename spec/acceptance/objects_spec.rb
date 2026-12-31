# frozen_string_literal: true

require 'spec_helper_acceptance'

describe 'icinga2::object', if: fact('os.family') == 'Debian' do
  it_behaves_like 'an idempotent resource' do
    let(:manifest) do
      <<~PUPPET
        #{icinga2_repos}
        class { 'icinga2':
          manage_repos => true,
        }

        $target = '/etc/icinga2/conf.d/acceptance.conf'

        icinga2::object::hostgroup { 'acceptance-hosts':
          display_name => 'Linux Servers',
          target       => $target,
        }

        icinga2::object::host { 'web01':
          address       => '192.0.2.10',
          check_command => 'hostalive',
          groups        => ['acceptance-hosts'],
          vars          => { 'os' => 'Linux' },
          target        => $target,
        }

        icinga2::object::checkcommand { 'check_acceptance':
          command => ['/bin/true'],
          target  => $target,
        }

        icinga2::object::service { 'acceptance-service':
          host_name     => 'web01',
          check_command => 'check_acceptance',
          target        => $target,
        }

        icinga2::object::user { 'ops':
          email  => 'ops@example.com',
          target => $target,
        }

        icinga2::object::usergroup { 'operators':
          target => $target,
        }
      PUPPET
    end
  end

  describe file('/etc/icinga2/conf.d/acceptance.conf') do
    it { is_expected.to be_file }
    its(:content) { is_expected.to match(%r{object Host "web01"}) }
    its(:content) { is_expected.to match(%r{address = "192.0.2.10"}) }
    its(:content) { is_expected.to match(%r{object HostGroup "acceptance-hosts"}) }
    its(:content) { is_expected.to match(%r{object CheckCommand "check_acceptance"}) }
    its(:content) { is_expected.to match(%r{object Service "acceptance-service"}) }
    its(:content) { is_expected.to match(%r{object User "ops"}) }
    its(:content) { is_expected.to match(%r{object UserGroup "operators"}) }
  end

  describe command('icinga2 daemon -C') do
    its(:exit_status) { is_expected.to eq 0 }
  end

  describe service('icinga2') do
    it { is_expected.to be_running }
  end
end
