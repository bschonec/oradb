# frozen_string_literal: true

require 'puppet/util/log'

# Checks whether an Oracle patch is already installed.
Puppet::Functions.create_function(:'oradb::is_oracle_patch_installed') do
  # @param oracle_home_path Full path to the Oracle home directory.
  # @param patch_id Oracle patch ID number.
  # @return [Boolean] Whether the patch is installed.
  # @example
  #   oradb::is_oracle_patch_installed('/opt/oracle/db/', '1111') => true

  dispatch :oracle_patch_installed do
    param 'String', :oracle_home_path
    param 'String', :patch_id
    return_type 'Boolean'
  end

  def oracle_patch_installed(oracle_home_path, patch_id)
    log 'Start of function'

    patches = closure_scope['facts']['opatch_patches']

    if patches == 'NotFound' || patches.nil?
      log 'Return false: opatch_patches is empty'
      return false
    end

    unless patches.key?(oracle_home_path)
      log "#{oracle_home_path} not found in patches facts, return false"
      return false
    end

    found = patches[oracle_home_path].find do |patch|
      patch['patch_id'] == patch_id
    end

    log "#{oracle_home_path} check for #{patch_id} found #{found}"

    !found.nil?
  end

  def log(msg)
    Puppet::Util::Log.create(
      level: :info,
      message: msg,
      source: 'oradb::is_oracle_patch_installed',
    )
  end
end
