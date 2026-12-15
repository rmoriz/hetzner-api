require 'hetzner-api'
require 'spec_helper'

describe "nested parameter encoding" do
  let(:api) { Hetzner::API.new API_USERNAME, API_PASSWORD }

  it "encodes nested arrays of hashes with numeric indices" do
    params = {
      status: 'active',
      whitelist_hos: true,
      rules: {
        input: [
          { name: 'web', ip_version: 'ipv4', dst_port: '80', action: 'accept' },
          { name: 'db', ip_version: 'ipv4', dst_port: '3306', action: 'accept' }
        ],
        output: [
          { name: 'allow all', action: 'accept' }
        ]
      }
    }

    expect(api.send(:encode_nested_params, params)).to eq(
      'status' => 'active',
      'whitelist_hos' => true,
      'rules[input][0][name]' => 'web',
      'rules[input][0][ip_version]' => 'ipv4',
      'rules[input][0][dst_port]' => '80',
      'rules[input][0][action]' => 'accept',
      'rules[input][1][name]' => 'db',
      'rules[input][1][ip_version]' => 'ipv4',
      'rules[input][1][dst_port]' => '3306',
      'rules[input][1][action]' => 'accept',
      'rules[output][0][name]' => 'allow all',
      'rules[output][0][action]' => 'accept'
    )
  end

  it "leaves top-level scalar arrays as arrays for HTTParty bracket encoding" do
    params = { server: ['123.123.123.123', '124.124.124.124'] }

    expect(api.send(:encode_nested_params, params)).to eq(
      'server' => ['123.123.123.123', '124.124.124.124']
    )
  end

  it "preserves special characters in scalar values for HTTParty encoding" do
    params = { rules: { input: [{ name: 'rule & "quoted"', comment: '100% ready' }] } }

    expect(api.send(:encode_nested_params, params)).to eq(
      'rules[input][0][name]' => 'rule & "quoted"',
      'rules[input][0][comment]' => '100% ready'
    )
  end
end
