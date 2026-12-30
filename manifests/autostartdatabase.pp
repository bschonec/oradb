#
# autostartdatabase
#
# autostart of the nodemanager for linux & Solaris
#
# @example configuration
#
#  oradb::autostartdatabase{'dbora':
#    oracle_home  => '/opt/oracle/product/11g',
#    db_name      => 'ORCL',
#    user         => 'oracle',
#    service_name => 'dbora'
#  }
#
# @param oracle_home
# @param db_name
# @param user
# @param service_name
#
define oradb::autostartdatabase (
  Optional[String] $oracle_home  = undef,
  Optional[String] $db_name      = undef,
  Optional[String] $user         = undef,
  Optional[String] $service_name = undef,
) {
  $effective_db_name = $db_name ? {
    undef   => lookup('oradb::database_name', String),
    default => $db_name,
  }

  $effective_user = $user ? {
    undef   => lookup('oradb::user', String),
    default => $user,
  }

  $effective_service_name = $service_name ? {
    undef   => lookup('oradb::host::service_name', String),
    default => $service_name,
  }

  class { 'oradb::prepareautostart':
    oracle_home  => $oracle_home,
    user         => $effective_user,
    service_name => $effective_service_name,
  }

  $exec_path      = lookup('oradb::exec_path')
  $oratab         = lookup('oradb::oratab')
  $dbora_location = lookup('oradb::dbora_dir')

  case $facts['kernel'] {
    'Linux': {
      $sed_command = "sed -i -e's/:N/:Y/g' ${oratab}"
    }
    'SunOS': {
      $sed_command = "sed -e's/:N/:Y/g' ${oratab} > /tmp/oratab.tmp && mv /tmp/oratab.tmp ${oratab}"
    }
    default: {
      fail('Unrecognized operating system, please use it on a Linux or SunOS host')
    }
  }

  exec { "set ${effective_service_name} ${effective_db_name}:${oracle_home}":
    command   => $sed_command,
    unless    => "/bin/grep '^${effective_db_name}:${oracle_home}:Y' ${oratab}",
    require   => File["${dbora_location}/${effective_service_name}"],
    path      => $exec_path,
    logoutput => true,
  }
}
