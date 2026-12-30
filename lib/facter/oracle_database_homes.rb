# frozen_string_literal: true

# oracle_database_homes.rb
require 'rexml/document'
require 'facter'

# Retrieves the Oracle database operating-system account.
#
# Uses the override_database_user fact when it is defined.
# Otherwise, defaults to the oracle account.
#
# @return [String] The Oracle database operating-system account.
# @example
#   retrieve_database_user # => 'oracle'
def retrieve_database_user
  database_user = Facter.value('override_database_user')
  return database_user unless database_user.nil?

  # puts "database user is oracle"

  # puts "database user is " + database_user

  'oracle'
end

# Determines the command prefix used to execute commands as another user.
#
# Linux uses `su -l`, while Solaris (SunOS) uses `su -`.
# Other operating systems default to the Linux command.
#
# @return [String] The operating-system-specific su command prefix.
# @example
#   retrieve_su_command # => 'su -l '
def retrieve_su_command
  os = Facter.value(:kernel)
  if os == 'Linux'
    return 'su -l '
  elsif os == 'SunOS'
    return 'su - '
  end

  'su -l '
end

# Determines the location of the Oracle inventory configuration file.
#
# Linux uses /etc, while Solaris (SunOS) uses /var/opt/oracle.
# Other operating systems default to /etc.
#
# @return [String] The directory containing oraInst.loc.
# @example
#   retrieve_ora_inv_path # => '/etc'
def retrieve_ora_inv_path
  os = Facter.value(:kernel)
  if os == 'Linux'
    return '/etc'
  elsif os == 'SunOS'
    return '/var/opt/oracle'
  end

  '/etc'
end

# Retrieves the OPatch version installed in an Oracle home.
#
# Executes the OPatch version command and extracts the version
# from its output.
#
# @param name [String] The Oracle home directory.
# @return [String, nil] The OPatch version, 'Error;' if the command
#   returns no output, or nil if the output does not contain a
#   third whitespace-separated field.
# @example
#   retrieve_opatch_version('/app/oracle/product/19.0.0/db')
def retrieve_opatch_version(name)
  opatch_out = Facter::Util::Resolution.execute("#{name}/OPatch/opatch version")

  opatchver = if opatch_out.nil?
                'Error;'
              else
                opatch_out.split[2]
              end
  Puppet.debug "oradb opatch #{opatchver}"
  opatchver
end

# Retrieves the installed Oracle patches for an Oracle home.
#
# Executes the OPatch lspatches command as the Oracle database
# operating-system account and parses the patch IDs and descriptions.
#
# @param name [String] The Oracle home directory.
# @return [Array<Hash{String => String}> , nil] The installed patches,
#   each containing patch_id and patch_desc, or nil if the command
#   returns no output.
# @example
#   retrieve_opatch_patches('/app/oracle/product/19.0.0/db')
#   # => [{ 'patch_id' => '12345678', 'patch_desc' => 'Example patch' }]
def retrieve_opatch_patches(name)
  opatch_out = Facter::Util::Resolution.execute("#{retrieve_su_command}#{retrieve_database_user} -c \"#{name}/OPatch/opatch lspatches\"")
  return nil if opatch_out.nil?

  opatch_out.each_line.map do |line|
    next unless line =~ %r{^\d+;}

    # Puppet.info "-patches- #{line}"
    split_line = line.split(';')
    { 'patch_id' => split_line[0], 'patch_desc' => split_line[1]&.chomp }
  end.compact
end

# Retrieves the Oracle inventory directory from oraInst.loc.
#
# Reads the inventory_loc setting from the operating-system-specific
# oraInst.loc file.
#
# @return [String, nil] The Oracle inventory directory, or nil if
#   oraInst.loc does not exist.
# @example
#   retrieve_orainst_loc # => '/app/oracle/oraInventory'
def retrieve_orainst_loc
  return nil unless FileTest.exist?("#{retrieve_ora_inv_path}/oraInst.loc")

  str = ''
  output = File.read("#{retrieve_ora_inv_path}/oraInst.loc")
  output.split(%r{\r?\n}).each do |item|
    str = item[14, 50] if item.match(%r{^inventory_loc})
  end
  str
end

# Retrieves Oracle software homes registered in the central inventory.
#
# Reads the Oracle inventory.xml file and collects the locations of
# registered Oracle homes. For eligible homes, it also registers
# individual OPatch version facts and collects installed patch data
# for the opatch_patches fact.
#
# Enterprise Manager agent, plugin, and placeholder homes are excluded
# from OPatch version and patch discovery.
#
# @param path [String, nil] The Oracle inventory directory.
# @return [String] A semicolon-separated list of Oracle home locations,
#   or 'NotFound' when the inventory directory or inventory.xml file
#   does not exist.
# @example
#   retrieve_orainst_products('/app/oracle/oraInventory')
#   # => '/app/oracle/product/19.0.0/db;'
def retrieve_orainst_products(path)
  return 'NotFound' if path.nil?
  return 'NotFound' unless FileTest.exist?("#{path}/ContentsXML/inventory.xml")

  file = File.read("#{path}/ContentsXML/inventory.xml")
  doc = REXML::Document.new file
  software = ''
  patches_fact = {}
  doc.elements.each('/INVENTORY/HOME_LIST/HOME') do |element|
    next unless element.attributes['REMOVED'] != 'T'

    str = element.attributes['LOC']
    next if str.nil?

    software += "#{str};"
    if str.include? 'plugins'
      # skip EM agent
    elsif str.include? 'agent'
      # skip EM agent
    elsif str.include? 'OraPlaceHolderDummyHome'
      # skip EM agent
    else
      home = str.gsub('/', '_').gsub('\\', '_').gsub('c:', '_c').gsub('d:', '_d').gsub('e:', '_e')
      opatchver = retrieve_opatch_version(str)
      Facter.add("oradb_inst_opatch#{home}") do
        setcode do
          opatchver
        end
      end

      patches = retrieve_opatch_patches(str)
      # Puppet.info "-patches hash- #{patches}"
      patches_fact[str] = patches unless patches.nil?
    end
  end
  Facter.add('opatch_patches') do
    # Puppet.info "-all patches hash- #{patches_fact}"
    setcode { patches_fact }
  end
  software
end

# get orainst loc data
inventory = retrieve_orainst_loc
Facter.add('oradb_inst_loc_data') do
  setcode do
    inventory
  end
end

# get orainst products
inventory2 = retrieve_orainst_products(inventory)
Facter.add('oradb_inst_products') do
  setcode do
    inventory2
  end
end
