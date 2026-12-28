#
# oradb
#
# oradb init class
# @param oracle_base
# @param oracle_home
# @param version

class oradb (
  Stdlib::Absolutepath $oracle_base                                     = '/app/oracle',
  Stdlib::Absolutepath $oracle_home                                     = '/app/oracle/product/11.2/db',
  Enum['1.2.3.4', '5.6.7.8', '11.2.0.1','11.2.0.3','11.2.0.4','12.1.0.1','12.1.0.2','12.2.0.1', '18.0.0.0', '19.0.0.0'] $version =  '19.0.0.0',
Enum['SE', 'EE', 'SEONE', 'SE2', 'HP', 'XP', 'PE'] $database_type                = 'EE',
) {
}
