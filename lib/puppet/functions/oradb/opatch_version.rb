# frozen_string_literal: true

require 'puppet/util/log'

# Determines the OPatch version of an Oracle home.
Puppet::Functions.create_function(:'oradb::opatch_version') do
  # @param oracle_home_path Full path to the Oracle home directory.
  # @return [String] OPatch version or NotFound.
  # @example
  #   oradb::opatch_version('/opt/oracle/db') => '11.1'

  dispatch :opatch_version do
    param 'String', :oracle_home_path
    return_type 'String'
  end

  def opatch_version(oracle_home_path)
    normalized_path = oracle_home_path.strip.downcase
                                      .gsub('/', '_')
                                      .gsub('\\', '_')
                                      .gsub('c:', '_c')
                                      .gsub('d:', '_d')
                                      .gsub('e:', '_e')

    log "Stripped Oracle home path #{normalized_path}"

    fact_name = "oradb_inst_opatch#{normalized_path}"
    log "Lookup fact #{fact_name}"

    opatch = closure_scope['facts'][fact_name]

    if opatch.nil? || opatch == 'NotFound'
      log 'Fact not found, return NotFound'
      return 'NotFound'
    end

    log "Found value #{opatch}"
    opatch
  end

  def log(msg)
    Puppet::Util::Log.create(
      level: :info,
      message: msg,
      source: 'oradb::opatch_version',
    )
  end
end
