# == Class: graphite::params
#
# This class specifies default parameters for the graphite module and
# SHOULD NOT be called directly.
#
# === Parameters
#
# None.
#
class graphite::params {
  $build_dir = '/usr/local/src/'

  $django_tagging_pkg    = 'django-tagging'
  $django_tagging_ver    = '0.4.6'
  $django_tagging_source = undef
  $twisted_pkg           = 'Twisted'
  $twisted_ver           = '21.7.0'
  $twisted_source        = undef
  $txamqp_pkg            = 'txAMQP'
  $txamqp_ver            = '0.4'
  $txamqp_source         = undef
  $graphite_pkg          = 'graphite-web'
  $graphite_ver          = '1.1.8'
  $graphite_source       = undef
  $carbon_pkg            = 'carbon'
  $carbon_ver            = '1.1.8'
  $carbon_source         = undef
  $whisper_pkg           = 'whisper'
  $whisper_ver           = '1.1.8'
  $whisper_source        = undef
  $django_pkg            = 'Django'
  $django_ver            = '1.11'
  $django_source         = undef
  $django_provider       = 'pip3'
  $pip_install_options   = undef

  $install_prefix     = '/opt/'

  # variables for django db initialization
  $django_init_provider = 'posix'

  # variables to workaround unusual graphite install target:
  # https://github.com/graphite-project/carbon/issues/86
  $pyver              = $facts['os']['family'] ? {
    'RedHat' => $facts['os']['release']['full'] ? {
      /^6/    => '2.6',
      default => '3.8',
    },
    default  => '3.8',
  }
  $python_binary         = "python${pyver}"
  case $facts['os']['family'] {
    'Debian': {
      $python_pip_pkg            = 'python-pip'
      $apache_dir                = '/etc/apache2'
      $apache_pkg                = 'apache2'
      $apache_service_name       = 'apache2'
      $apache_wsgi_pkg           = 'libapache2-mod-wsgi'
      $apache_wsgi_socket_prefix = '/var/run/apache2/wsgi'
      $apacheconf_dir            = '/etc/apache2/sites-available'
      $apacheports_file          = 'ports.conf'
      $apache_logdir_graphite    = '/var/log/apache2/graphite-web'

      $nginxconf_dir    = '/etc/nginx/sites-available'

      $apache_web_group = 'www-data'
      $apache_web_user  = 'www-data'
      $nginx_web_group  = 'www-data'
      $nginx_web_user   = 'www-data'

      $python_dev_pkg = 'python-dev'

      $common_os_pkgs = [
        'python-tz',
        'python-ldap',
        'python-memcache',
        'python-mysqldb',
        'python-psycopg2',
        'python-simplejson',
        'python-sqlite',
        'python-setuptools',
      ]
      $graphitepkgs = union($common_os_pkgs, ['python-cairo',])

      if $facts['os']['name'] == 'Ubuntu' {
        $apache_24 = versioncmp($facts.dig('os', 'distro', 'release', 'full'), '12.04') ? {
          -1      => false,
          default =>  true
        }
        $service_provider = versioncmp($facts.dig('os', 'distro', 'release', 'full'), '15.10') ? {
          -1      => 'debian',
          default => 'systemd'
        }

        if versioncmp($facts.dig('os', 'distro', 'release', 'full'), '16.04') >= 0 {
          $libpath                   = "/usr/local/lib/python${pyver}/dist-packages"
          $extra_pip_install_options = [{'--no-binary' => ':all:'}]
        } else {
          $libpath                   = "/usr/lib/python${pyver}/dist-packages"
          $extra_pip_install_options = undef
        }
      }

      if $facts['os']['name'] == 'Debian' {
        if versioncmp($facts.dig('os', 'distro', 'release', 'full'), '8.0') == -1 {
          $service_provider = 'debian'
          $apache_24        = false
        } else {
          $service_provider = 'systemd'
          $apache_24        = true
        }
        if versioncmp($facts.dig('os', 'distro', 'release', 'full'), '10') == -1 {
          $libpath                   = "/usr/lib/python${pyver}/dist-packages"
          $extra_pip_install_options = undef
        } else {
          $libpath                   = "/usr/local/lib/python${pyver}/dist-packages"
          $extra_pip_install_options = [{'--no-binary' => ':all:'}]
        }
      }
    }

    'RedHat': {
      $apache_dir                = '/etc/httpd'
      $apache_pkg                = 'httpd'
      $apache_service_name       = 'httpd'
      $apache_wsgi_socket_prefix = 'run/wsgi'
      $apacheconf_dir            = '/etc/httpd/conf.d'
      $apacheports_file          = 'graphite_ports.conf'
      $apache_logdir_graphite    = '/var/log/httpd/graphite-web'

      $nginxconf_dir    = '/etc/nginx/conf.d'

      $apache_web_group = 'apache'
      $apache_web_user  = 'apache'
      $nginx_web_group  = 'nginx'
      $nginx_web_user   = 'nginx'

      if $facts['os']['name'] =~ /^[Aa]mazon$/ or $facts['os']['release']['major'] == '8' {
        $_pyver          = regsubst($pyver, '\.', '')
        $python          = "python${_pyver}"
        $apache_wsgi_pkg = "mod_wsgi-${python}"
        $pytz            = "${python}-pytz"
        $python_pip_pkg  = "${python}-pip"
      } else {
        $python          = 'python'
        $pyopenssl       = 'pyOpenSSL'
        $apache_wsgi_pkg = 'mod_wsgi'
        $pytz            = 'python-tzlocal'
        $python_pip_pkg  = $facts['os']['family'] ? {
          'RedHat'  => $facts['os']['release']['full'] ? {
            /^7/    => 'python2-pip',
            default => 'python-pip'
          },
          default   => 'python-pip',
        }
      }

      $python_dev_pkg = ["${python}-devel", 'gcc']
      $common_os_pkgs = [
        "${python}-PyMySQL",
        "${python}-psycopg2",
        $pytz,
      ]

      # see https://github.com/graphite-project/carbon/issues/86
      case $facts['os']['release']['full'] {
        /^6\.\d+$/: {
          $apache_24        = false
          $graphitepkgs     = union($common_os_pkgs,['python-sqlite2', 'bitmap-fonts-compat', 'bitmap', 'pycairo','python-crypto'])
          $service_provider = 'redhat'
        }

        /^7\.\d+/: {
          $apache_24        = true
          $graphitepkgs     = union($common_os_pkgs,['python-sqlite3dbm', 'dejavu-fonts-common', 'dejavu-sans-fonts', 'python-cairocffi','python2-crypto'])
          $service_provider = 'systemd'
        }

        /^8\.\d+/: {
          $apache_24        = true
          $graphitepkgs     = union($common_os_pkgs,["${python}-cryptography"]) 
          $service_provider = 'systemd'
        }

        # Amazon Linux 20xx.xx
        /^20\d{2}.\d{2}/: {
          $apache_24        = false
          $graphitepkgs     = union($common_os_pkgs,['bitmap', "${python}-pycairo","${python}-crypto"])
          $service_provider = 'redhat'
        }

        default: {
          fail("Unsupported RedHat release: '${facts['os']['release']['full']}'")
        }
      }

      $libpath = "/usr/lib/python${pyver}/site-packages"

      $extra_pip_install_options = undef
    }

    default: {
      fail("unsupported os, ${facts['os']['name']}.")
    }
  }

}
