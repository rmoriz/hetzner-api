require 'hetzner-api'
require 'spec_helper'

describe "vSwitch API" do
  let(:api) { Hetzner::API.new API_USERNAME, API_PASSWORD }
  let(:base) { "https://#{API_SERVER}" }
  let(:json_headers) { { 'Content-Type' => 'application/json' } }
  let(:vswitch_id) { 4321 }

  it "lists vSwitches" do
    stub_request(:get, "#{base}/vswitch").to_return(
      status: 200,
      headers: json_headers,
      body: '[{"id":1234,"name":"vswitch 1234","vlan":4000,"cancelled":false}]'
    )

    result = api.vswitches?

    expect(result.parsed_response.first['vlan']).to eq(4000)
  end

  it "queries a specific vSwitch" do
    stub_request(:get, "#{base}/vswitch/#{vswitch_id}").to_return(
      status: 200,
      headers: json_headers,
      body: '{"id":4321,"name":"my vSwitch","vlan":4000,"cancelled":false}'
    )

    result = api.vswitch?(vswitch_id)

    expect(result.parsed_response['name']).to eq('my vSwitch')
  end

  it "creates a vSwitch" do
    stub_request(:post, "#{base}/vswitch").with(
      query: { 'name' => 'my vSwitch', 'vlan' => '4000' }
    ).to_return(
      status: 200,
      headers: json_headers,
      body: '{"id":4321,"name":"my vSwitch","vlan":4000}'
    )

    result = api.create_vswitch!('my vSwitch', '4000')

    expect(result.parsed_response['id']).to eq(vswitch_id)
  end

  it "updates a vSwitch" do
    stub_request(:post, "#{base}/vswitch/#{vswitch_id}").with(
      query: { 'name' => 'my new name', 'vlan' => '4001' }
    ).to_return(
      status: 200,
      headers: json_headers,
      body: ''
    )

    result = api.update_vswitch!(vswitch_id, name: 'my new name', vlan: '4001')

    expect(result.response).to be_an_instance_of(Net::HTTPOK)
  end

  it "cancels a vSwitch with a date query" do
    stub_request(:delete, "#{base}/vswitch/#{vswitch_id}").with(
      query: { 'cancellation_date' => '2026-12-31' }
    ).to_return(
      status: 200,
      headers: json_headers,
      body: ''
    )

    result = api.cancel_vswitch!(vswitch_id, '2026-12-31')

    expect(result.response).to be_an_instance_of(Net::HTTPOK)
  end

  it "adds multiple servers to a vSwitch" do
    stub_request(:post, "#{base}/vswitch/#{vswitch_id}/server").with(
      query: { 'server' => ['123.123.123.123', '123.123.123.124'] }
    ).to_return(
      status: 200,
      headers: json_headers,
      body: ''
    )

    result = api.add_vswitch_servers!(vswitch_id, ['123.123.123.123', '123.123.123.124'])

    expect(result.response).to be_an_instance_of(Net::HTTPOK)
  end

  it "removes a single server from a vSwitch" do
    stub_request(:delete, "#{base}/vswitch/#{vswitch_id}/server").with(
      query: { 'server' => ['123.123.123.123'] }
    ).to_return(
      status: 200,
      headers: json_headers,
      body: ''
    )

    result = api.remove_vswitch_servers!(vswitch_id, '123.123.123.123')

    expect(result.response).to be_an_instance_of(Net::HTTPOK)
  end
end
