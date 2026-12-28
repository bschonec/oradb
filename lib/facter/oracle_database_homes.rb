# frozen_string_literal: true

# oracle_database_homes.rb
require 'rexml/document'
require 'facter'

def retrieve_database_user
  database_user = Facter.value('override_database_user')
  return database_user unless database_user.nil?

  # puts "database user is oracle"

  # puts "database user is " + database_user

  'oracle'
end

def retrieve_su_command
  os = Facter.value(:kernel)
  if os == 'Linux'
    return 'su -l '
  elsif os == 'SunOS'
    return 'su - '
  end

  'su -l '
end

def retrieve_ora_inv_path
  os = Facter.value(:kernel)
  if os == 'Linux'
    return '/etc'
  elsif os == 'SunOS'
    return '/var/opt/oracle'
  end

  '/etc'
end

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

def retrieve_orainst_loc
  return nil unless FileTest.exist?("#{retrieve_ora_inv_path}/oraInst.loc")

  str = ''
  output = File.read("#{retrieve_ora_inv_path}/oraInst.loc")
  output.split(%r{\r?\n}).each do |item|
    str = item[14, 50] if item.match(%r{^inventory_loc})
  end
  str
end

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
