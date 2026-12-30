# frozen_string_literal: true

require 'spec_helper'

describe 'oradb::installdb', type: :define do
  let(:pre_condition) do
    "class { 'oradb': }"
  end

  let(:params) do
    {
      zip_extract: false,
    }
  end

  on_supported_os.each_value do |os_facts|
    let(:facts) { os_facts }
    let(:title) { 'dbinstall' }

    it { is_expected.to compile.with_all_deps }

    context 'mismatched oracle directory paths' do
      let(:params) do
        {
          oracle_base: '/oracle_right',
          oracle_home: '/oracle_wrong/product/11.2/db',
        }
      end
      let(:title) { 'dbinstall' }

      it 'raises an error when oracle_home is outside oracle_base' do
        expect { catalogue }.to raise_error(Puppet::PreformattedError)
      end
    end

    context 'with invalid database_type' do
      let(:pre_condition) do
        "class { 'oradb':
          database_type => 'INVALID',
        }"
      end
      let(:title) { 'installdb_params' }

      it 'rejects an invalid database_type' do
        expect { catalogue }.to raise_error(
          Puppet::PreformattedError,
          %r{database_type.*expects a match for Enum},
        )
      end
    end

    context 'change this description!!' do
      let(:params) do
        {
          oracle_base: '/oracle',
          oracle_home: '/oracle/product/11.2/db',
        }
      end
      let(:title) { '11.2.0.4_Linux-x86-64' }

      it 'raises an error when the db directory does not exist' do
        is_expected.to contain_notify('oradb::installdb /oracle/product/11.2/db does not exist')
      end
    end
  end
end
