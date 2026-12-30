# frozen_string_literal: true

require 'spec_helper'

describe 'oradb::database_pluggable', type: :define do
  let(:pre_condition) do
    "class { 'oradb':
    #      version => '12.1',
        }"
  end

  on_supported_os.each_value do |os_facts|
    let(:facts) { os_facts }
    let(:title) { 'pdb1' }

    let(:default_params) do
      {
        ensure: 'present',
        oracle_home_dir: '/oracle/product/12.1/db',
        version: '12.1',
        user: 'oracle',
        group: 'dba',
        source_db: 'orcl',
        pdb_name: 'pdb1',
        pdb_datafile_destination: '/aa/aaa',
        pdb_admin_username: 'pdb_adm',
        pdb_admin_password: 'Welcome01',
      }
    end

    let(:params) { default_params }

    context 'with default parameters' do
      it { is_expected.to compile.with_all_deps }
    end

    describe 'wrong database version' do
      let(:params) do
        default_params.merge(
          oracle_home_dir: '/oracle/product/11.2/db',
          version: '11.2',
        )
      end

      it 'fails with an invalid database version' do
        expect { catalogue }.to raise_error(
          Puppet::Error,
          %r{expects a match for Enum},
        )
      end
    end

    describe 'unknown action' do
      let(:params) do
        default_params.merge(ensure: 'xxx')
      end

      it 'fails with an invalid ensure value' do
        expect { catalogue }.to raise_error(
          Puppet::Error,
          %r{expects a match for Enum},
        )
      end
    end

    describe 'create pdb 1' do
      let(:params) do
        default_params.reject do |key, _value|
          key == :pdb_datafile_destination
        end
      end

      it { is_expected.to compile }
    end

    describe 'create pdb 2' do
      let(:params) do
        default_params.reject do |key, _value|
          key == :pdb_admin_password
        end
      end

      it { is_expected.to compile }
    end

    describe 'create pdb 3' do
      let(:params) do
        default_params.reject do |key, _value|
          key == :pdb_name
        end
      end

      it { is_expected.to compile }
    end

    describe 'create pdb 4' do
      let(:params) do
        default_params.reject do |key, _value|
          key == :source_db
        end
      end

      it { is_expected.to compile }
    end

    describe 'drop pdb' do
      let(:params) do
        default_params.merge(ensure: 'absent').reject do |key, _value|
          key == :pdb_datafile_destination
        end
      end

      it { is_expected.to compile }
    end
  end
end
