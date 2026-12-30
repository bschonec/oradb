# frozen_string_literal: true

# Manages Oracle OPatch operations.
Puppet::Type.type(:db_opatch).provide(:db_opatch) do
  desc 'Manages Oracle OPatch installation, rollback, and status operations.'

  def self.instances
    []
  end

  def opatch(action)
    user                    = resource[:os_user]
    patch_id                = resource[:patch_id]
    oracle_product_home_dir = resource[:oracle_product_home_dir]
    extracted_patch_dir     = resource[:extracted_patch_dir]
    ocmrf_file              = resource[:ocmrf_file]
    opatch_auto             = resource[:opatch_auto]
    use_opatchauto_utility  = resource[:use_opatchauto_utility]

    Puppet.debug "OPatch auto result: #{opatch_auto}"

    ocmrf = ocmrf_file.nil? ? '' : " -ocmrf #{ocmrf_file}"

    command = if opatch_auto == false
                if action == :present
                  "#{oracle_product_home_dir}/OPatch/opatch apply -silent #{ocmrf} -oh #{oracle_product_home_dir} #{extracted_patch_dir}"
                else
                  "#{oracle_product_home_dir}/OPatch/opatch rollback -id #{patch_id} -silent -oh #{oracle_product_home_dir}"
                end
              elsif use_opatchauto_utility == false
                if action == :present
                  "#{oracle_product_home_dir}/OPatch/opatch auto #{extracted_patch_dir} #{ocmrf} -oh #{oracle_product_home_dir}"
                else
                  "#{oracle_product_home_dir}/OPatch/opatch auto -rollback #{extracted_patch_dir} #{ocmrf} -oh #{oracle_product_home_dir}"
                end
              elsif action == :present
                "#{oracle_product_home_dir}/OPatch/opatchauto apply #{extracted_patch_dir} #{ocmrf} -oh #{oracle_product_home_dir}"
              else
                "#{oracle_product_home_dir}/OPatch/opatchauto rollback #{extracted_patch_dir} #{ocmrf} -oh #{oracle_product_home_dir}"
              end

    Puppet.info "OPatch action: #{action} with command #{command}"

    output = if opatch_auto == true
               `export ORACLE_HOME=#{oracle_product_home_dir}; chmod -R +r #{extracted_patch_dir}; cd #{oracle_product_home_dir}; #{command}`
             else
               `su - #{user} -c 'export ORACLE_HOME=#{oracle_product_home_dir}; cd #{oracle_product_home_dir}; #{command}'`
             end

    Puppet.info "OPatch result: #{output}"

    success_messages = [
      'OPatch completed',
      'OPatch succeeded',
      'opatch auto succeeded',
      'opatchauto succeeded',
      'OPatchAuto successful',
      'Patching is completed successfully',
    ]

    result = output.each_line.any? do |line|
      success_messages.any? { |message| line.include?(message) }
    end

    raise output unless result
  end

  def opatch_status
    user                    = resource[:os_user]
    patch_id                = resource[:patch_id]
    oracle_product_home_dir = resource[:oracle_product_home_dir]
    orainst_dir             = resource[:orainst_dir]
    bundle_sub_patch_id     = resource[:bundle_sub_patch_id]

    patch_id = bundle_sub_patch_id unless bundle_sub_patch_id.nil?

    Puppet.info "Search for patch ID #{patch_id}"

    command = "#{oracle_product_home_dir}/OPatch/opatch lsinventory -patch_id -oh #{oracle_product_home_dir} -invPtrLoc #{orainst_dir}/oraInst.loc"

    Puppet.info "OPatch status for patch #{patch_id} command: #{command}"

    output = `su - #{user} -c '#{command}'`
    Puppet.debug output

    output.each_line do |line|
      next unless line.include?('Patch') && line.include?(': applied on')

      patch = line[5, line.index(':') - 5].strip
      Puppet.debug "Line #{patch}"

      if patch.include?(patch_id.to_s)
        Puppet.debug 'Found patch'
        return patch_id
      end
    end

    'NotFound'
  end

  def present
    opatch :present
  end

  def absent
    opatch :absent
  end

  def status
    output = opatch_status
    patch_id = resource[:bundle_sub_patch_id] || resource[:patch_id]

    Puppet.info "OPatch status output #{output} for patch ID #{patch_id}"

    return :present if output == patch_id

    :absent
  end
end
