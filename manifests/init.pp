#
# oradb does something
#
# A description of what this class does
#
# @example
#   include oradb

# @param oracle_base
# @param oracle_home
# @param version
# @param database_type
# @param group_backup
# @param group_dg
# @param group_km
# @param group_rac
# @param temp_dir
# @param download_dir
# @param user_base_dir
# @param group
# @param group_install
# @param group_oper
# @param user
# @param module_mountpoint
# @param foo
class oradb (
  Stdlib::Absolutepath $oracle_base                                     = '/app/oracle',
  Stdlib::Absolutepath $oracle_home                                     = '/app/oracle/product/11.2/db',
  Enum['11.2.0.1','11.2.0.3','11.2.0.4','12.1.0.1','12.1.0.2','12.2.0.1', '18.0.0.0', '19.0.0.0'] $version =  '19.0.0.0',
  Enum['SE', 'EE', 'SEONE', 'SE2', 'HP', 'XP', 'PE'] $database_type                = 'EE',
  String $group_backup                                                             = 'dba',
  String $group_dg                                                                 = 'dba',
  String $group_km                                                                 = 'dba',
  String $group_rac                                                                = 'dba',
  Stdlib::Absolutepath $temp_dir                                                   = '/tmp',
  Stdlib::Absolutepath $download_dir                                               = '/var/tmp/install',
  Stdlib::Absolutepath $user_base_dir                                              = '/home',
  String $group                                                                    = 'dba',
  String $group_install                                                            = 'oinstall',
  String $group_oper                                                               = 'oper',
  String $user                                                                     = 'oracle',
  String $module_mountpoint                                                        = '/fee/baz/oradb/',
  String $foo                                                                      = '/fee/baz/oradb/',
) {
}
