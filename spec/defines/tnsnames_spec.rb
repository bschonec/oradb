# frozen_string_literal: true

require 'spec_helper'

describe 'oradb::tnsnames', type: :define do
  let(:pre_condition) do
    "class { 'oradb': }"
  end

  on_supported_os.each_value do |os_facts|
    let(:facts) { os_facts }
    let(:title) { 'tnsnames' }

    let(:params) do
      {
        connect_service_name: 'soarepos.example.nl',
        oracle_home: '/manh/3rdparty/swtools/oracle',
        server: {
          myserver1: {
            host: 'nfii-oda-01scan',
            port: '1521',
          },
        },
      }
    end

    context 'with default parameters' do
      it { is_expected.to compile.with_all_deps }
    end

    context 'wrong entry type value' do
      let(:params) do
        super().merge(
          entry_type: 'invalid',
        )
      end

      it 'rejects an invalid entry_type value' do
        expect { catalogue }.to raise_error(
          Puppet::PreformattedError,
          %r{expects a match for Enum},
        )
      end
    end
  end
end
