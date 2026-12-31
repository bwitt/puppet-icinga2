# frozen_string_literal: true

# packages.icinga.com only serves RHEL-family packages to subscribers
def icinga2_repos
  <<~PUPPET
    class { 'icinga::repos':
      manage_stable => true,
    }
  PUPPET
end
