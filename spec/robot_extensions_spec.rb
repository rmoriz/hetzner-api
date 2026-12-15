require 'hetzner-api'
require 'spec_helper'

describe "Robot API extensions" do
  let(:api) { Hetzner::API.new API_USERNAME, API_PASSWORD }
  let(:base) { "https://#{API_SERVER}" }
  let(:json_headers) { { 'Content-Type' => 'application/json' } }

  describe "server cancellation" do
    it "queries the cancellation state of a server" do
      stub_request(:get, "#{base}/server/321/cancellation").to_return(
        status: 200,
        headers: json_headers,
        body: '{"cancellation":{"server_number":321,"cancelled":false}}'
      )

      result = api.server_cancellation?(321)

      expect(result.parsed_response['cancellation']['cancelled']).to be false
      expect(a_request(:get, "#{base}/server/321/cancellation")).to have_been_made.once
    end

    it "cancels a server with date and options" do
      stub_request(:post, "#{base}/server/321/cancellation").with(
        query: {
          'cancellation_date' => '2026-12-31',
          'cancellation_reason' => 'project ended',
          'reserve_location' => 'false'
        }
      ).to_return(
        status: 200,
        headers: json_headers,
        body: '{"cancellation":{"cancelled":true,"cancellation_date":"2026-12-31"}}'
      )

      result = api.cancel_server!(321, '2026-12-31',
        cancellation_reason: 'project ended', reserve_location: 'false')

      expect(result.parsed_response['cancellation']['cancelled']).to be true
    end

    it "withdraws a server cancellation" do
      stub_request(:delete, "#{base}/server/321/cancellation").to_return(
        status: 200,
        headers: json_headers,
        body: '{"cancellation":{"cancelled":false}}'
      )

      result = api.withdraw_server_cancellation!(321)

      expect(result.parsed_response['cancellation']['cancelled']).to be false
      expect(a_request(:delete, "#{base}/server/321/cancellation")).to have_been_made.once
    end
  end

  describe "IP MAC management and cancellation" do
    let(:ip) { WORKING_IP }

    it "queries a separate MAC address" do
      stub_request(:get, "#{base}/ip/#{ip}/mac").to_return(
        status: 200,
        headers: json_headers,
        body: '{"mac":{"ip":"11.11.11.111","mac":"00:21:85:62:3e:9c"}}'
      )

      result = api.ip_mac?(ip)

      expect(result.parsed_response['mac']['mac']).to eq('00:21:85:62:3e:9c')
    end

    it "creates a separate MAC address with PUT" do
      stub_request(:put, "#{base}/ip/#{ip}/mac").to_return(
        status: 200,
        headers: json_headers,
        body: '{"mac":{"ip":"11.11.11.111","mac":"00:21:85:62:3e:9c"}}'
      )

      result = api.set_ip_mac!(ip)

      expect(result.parsed_response['mac']['mac']).to eq('00:21:85:62:3e:9c')
      expect(a_request(:put, "#{base}/ip/#{ip}/mac")).to have_been_made.once
    end

    it "deletes a separate MAC address" do
      stub_request(:delete, "#{base}/ip/#{ip}/mac").to_return(
        status: 200,
        headers: json_headers,
        body: '{"mac":{"ip":"11.11.11.111","mac":null}}'
      )

      result = api.delete_ip_mac!(ip)

      expect(result.parsed_response['mac']['mac']).to be_nil
    end

    it "queries IP cancellation data" do
      stub_request(:get, "#{base}/ip/#{ip}/cancellation").to_return(
        status: 200,
        headers: json_headers,
        body: '{"cancellation":{"ip":"11.11.11.111","cancelled":false}}'
      )

      result = api.ip_cancellation?(ip)

      expect(result.parsed_response['cancellation']['ip']).to eq(ip)
    end

    it "cancels an IP address" do
      stub_request(:post, "#{base}/ip/#{ip}/cancellation").with(
        query: { 'cancellation_date' => 'now' }
      ).to_return(
        status: 200,
        headers: json_headers,
        body: '{"cancellation":{"ip":"11.11.11.111","cancelled":true}}'
      )

      result = api.cancel_ip!(ip, 'now')

      expect(result.parsed_response['cancellation']['cancelled']).to be true
    end

    it "withdraws an IP cancellation" do
      stub_request(:delete, "#{base}/ip/#{ip}/cancellation").to_return(
        status: 200,
        headers: json_headers,
        body: '{"cancellation":{"ip":"11.11.11.111","cancelled":false}}'
      )

      result = api.withdraw_ip_cancellation!(ip)

      expect(result.parsed_response['cancellation']['cancelled']).to be false
    end
  end

  describe "Subnet MAC management and cancellation" do
    let(:ip) { WORKING_SUBNET_IP }

    it "queries a separate MAC address" do
      stub_request(:get, "#{base}/subnet/#{ip}/mac").to_return(
        status: 200,
        headers: json_headers,
        body: '{"mac":{"ip":"11.11.12.111","mac":"00:21:85:62:3e:9c"}}'
      )

      result = api.subnet_mac?(ip)

      expect(result.parsed_response['mac']['mac']).to eq('00:21:85:62:3e:9c')
    end

    it "sets a separate MAC address with PUT" do
      stub_request(:put, "#{base}/subnet/#{ip}/mac").with(
        query: { 'mac' => '00:21:85:62:3e:9d' }
      ).to_return(
        status: 200,
        headers: json_headers,
        body: '{"mac":{"ip":"11.11.12.111","mac":"00:21:85:62:3e:9d"}}'
      )

      result = api.set_subnet_mac!(ip, '00:21:85:62:3e:9d')

      expect(result.parsed_response['mac']['mac']).to eq('00:21:85:62:3e:9d')
    end

    it "deletes a separate MAC address" do
      stub_request(:delete, "#{base}/subnet/#{ip}/mac").to_return(
        status: 200,
        headers: json_headers,
        body: '{"mac":{"ip":"11.11.12.111","mac":null}}'
      )

      result = api.delete_subnet_mac!(ip)

      expect(result.parsed_response['mac']['mac']).to be_nil
    end

    it "queries subnet cancellation data" do
      stub_request(:get, "#{base}/subnet/#{ip}/cancellation").to_return(
        status: 200,
        headers: json_headers,
        body: '{"cancellation":{"ip":"11.11.12.111","cancelled":false}}'
      )

      result = api.subnet_cancellation?(ip)

      expect(result.parsed_response['cancellation']['ip']).to eq(ip)
    end

    it "cancels a subnet" do
      stub_request(:post, "#{base}/subnet/#{ip}/cancellation").with(
        query: { 'cancellation_date' => '2026-12-31' }
      ).to_return(
        status: 200,
        headers: json_headers,
        body: '{"cancellation":{"ip":"11.11.12.111","cancelled":true}}'
      )

      result = api.cancel_subnet!(ip, '2026-12-31')

      expect(result.parsed_response['cancellation']['cancelled']).to be true
    end

    it "withdraws a subnet cancellation" do
      stub_request(:delete, "#{base}/subnet/#{ip}/cancellation").to_return(
        status: 200,
        headers: json_headers,
        body: '{"cancellation":{"ip":"11.11.12.111","cancelled":false}}'
      )

      result = api.withdraw_subnet_cancellation!(ip)

      expect(result.parsed_response['cancellation']['cancelled']).to be false
    end
  end

  describe "failover deletion and rDNS listing" do
    it "deletes the routing of a failover IP" do
      stub_request(:delete, "#{base}/failover/#{FAILOVER_IP}").to_return(
        status: 200,
        headers: json_headers,
        body: '{"failover":{"ip":"22.22.22.222","active_server_ip":null}}'
      )

      result = api.delete_failover!(FAILOVER_IP)

      expect(result.parsed_response['failover']['active_server_ip']).to be_nil
    end

    it "lists all rDNS entries" do
      stub_request(:get, "#{base}/rdns").to_return(
        status: 200,
        headers: json_headers,
        body: '[{"rdns":{"ip":"11.11.11.111","ptr":"test.example.com"}}]'
      )

      result = api.rdns_list?

      expect(result.parsed_response.first['rdns']['ptr']).to eq('test.example.com')
    end

    it "filters rDNS entries by server IP" do
      stub_request(:get, "#{base}/rdns").with(
        query: { 'server_ip' => WORKING_IP }
      ).to_return(
        status: 200,
        headers: json_headers,
        body: '[{"rdns":{"ip":"11.11.11.111","ptr":"test.example.com"}}]'
      )

      result = api.rdns_list?(WORKING_IP)

      expect(result.parsed_response.first['rdns']['ip']).to eq(WORKING_IP)
    end
  end
end
