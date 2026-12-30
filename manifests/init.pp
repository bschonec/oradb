# @summary oradb base
# oradb does something
#
# @description
# A description of what this class does
#
# @example
#   include oradb

# @param oracle_base TODO
# @param oracle_home TODO
# @param version TODO
# @param database_type TODO
# @param group_backup TODO
# @param group_dg TODO
# @param group_km TODO
# @param group_rac TODO
# @param temp_dir TODO
# @param download_dir TODO
# @param user_base_dir TODO
# @param group TODO
# @param group_install TODO
# @param group_oper TODO
# @param user TODO
# @param module_mountpoint TODO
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
) {
}
