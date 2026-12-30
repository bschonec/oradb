# frozen_string_literal: true

# Manages Oracle Repository Creation Utility operations.
require 'English'
Puppet::Type.type(:db_rcu).provide(:db_rcu) do
  desc 'Manages Oracle Repository Creation Utility (RCU) operations.'

  def self.instances
    []
  end

  def rcu(action)
    Puppet.info "RCU #{action}"

    user = resource[:os_user]
    statement = resource[:statement]

    Puppet.debug "rcu statement: #{statement}"

    output = if Puppet.features.root?
               `su - #{user} -c '#{statement}'`
             else
               `#{statement}`
             end

    Puppet.info "RCU result: #{output}"

    result = output.each_line.any? do |line|
      line.include?('Operation Completed')
    end

    raise output unless result
  end

  def rcu_status
    Puppet.debug 'rcu_status'

    oracle_home = resource[:oracle_home]
    sys_user = resource[:sys_user]
    sys_password = resource[:sys_password]
    user = resource[:os_user]
    prefix = resource[:name]
    db_service = resource[:db_service]
    db_server = resource[:db_server]

    sql = <<~EOS
      set term off echo off pages 0 colsep '|' trimspool on
      spool /tmp/check_rcu_#{prefix}2.txt
      select distinct 'found' from system.schema_version_registry where upper(mrc_name) = upper('#{prefix}');
      grant execute on sys.dbms_job to PUBLIC;
      grant execute on sys.dbms_reputil to PUBLIC;
      spool off
      exit
    EOS

    tmp_file = Tempfile.new(['rcuCheck', '.sql'])
    tmp_file.write(sql)
    tmp_file.close
    FileUtils.chmod(0o555, tmp_file.path)

    Puppet.debug "rcu for prefix #{prefix} execute SQL"

    output = `su - #{user} -c 'export ORACLE_HOME=#{oracle_home};LD_LIBRARY_PATH=#{oracle_home}/lib #{oracle_home}/bin/sqlplus "#{sys_user}/#{sys_password}@//#{db_server}/#{db_service} as sysdba" @#{tmp_file.path}'`

    raise ArgumentError, "Error executing puppet code, #{output}" if $CHILD_STATUS != 0

    return 'NoOutput' unless FileTest.exist?("/tmp/check_rcu_#{prefix}2.txt")

    File.open("/tmp/check_rcu_#{prefix}2.txt") do |outputfile|
      outputfile.each_line do |line|
        Puppet.debug "line #{line}"

        if line.include?('found') && !line.include?('select')
          Puppet.debug "found RCU #{prefix}"
          return prefix
        end
      end
    end

    'NotFound'
  end

  def present
    rcu :present
  end

  def absent
    rcu :absent
  end

  def status
    Puppet.debug 'status'

    if resource[:oracle_home].nil?
      return :absent if resource[:ensure] == :present

      return :present
    end

    output = rcu_status
    prefix = resource[:name]

    Puppet.info "rcu_status output #{output} for prefix #{prefix}"

    return :present if output == prefix

    :absent
  end
end
