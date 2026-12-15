require 'hetzner-api'
require 'spec_helper'

describe "Boot extensions and SSH keys" do
  let(:api) { Hetzner::API.new API_USERNAME, API_PASSWORD }
  let(:base) { "https://#{API_SERVER}" }
  let(:json_headers) { { 'Content-Type' => 'application/json' } }
  let(:ip) { WORKING_IP }

  describe "rescue system" do
    it "supports authorized keys and keyboard options" do
      stub_request(:post, "#{base}/boot/#{ip}/rescue").with(
        query: {
          'os' => 'linux',
          'arch' => '64',
          'authorized_key' => ['aa:bb', 'cc:dd'],
          'keyboard' => 'de'
        }
      ).to_return(
        status: 200,
        headers: json_headers,
        body: '{"rescue":{"active":true,"os":"linux"}}'
      )

      result = api.enable_rescue!(ip, 'linux', '64',
        authorized_key: ['aa:bb', 'cc:dd'], keyboard: 'de')

      expect(result.parsed_response['rescue']['active']).to be true
    end

    it "queries the last rescue activation" do
      stub_request(:get, "#{base}/boot/#{ip}/rescue/last").to_return(
        status: 200,
        headers: json_headers,
        body: '{"rescue":{"active":false,"os":"linux"}}'
      )

      result = api.boot_rescue_last?(ip)

      expect(result.parsed_response['rescue']['os']).to eq('linux')
    end
  end

  describe "linux installation" do
    it "supports authorized keys" do
      stub_request(:post, "#{base}/boot/#{ip}/linux").with(
        query: {
          'dist' => 'Debian 12 minimal',
          'arch' => '64',
          'lang' => 'en',
          'authorized_key' => ['aa:bb']
        }
      ).to_return(
        status: 200,
        headers: json_headers,
        body: '{"linux":{"active":true,"dist":"Debian 12 minimal"}}'
      )

      result = api.boot_linux!(ip, 'Debian 12 minimal', '64', 'en',
        authorized_key: ['aa:bb'])

      expect(result.parsed_response['linux']['active']).to be true
    end

    it "queries the last linux installation" do
      stub_request(:get, "#{base}/boot/#{ip}/linux/last").to_return(
        status: 200,
        headers: json_headers,
        body: '{"linux":{"active":true,"dist":"Debian 12 minimal"}}'
      )

      result = api.boot_linux_last?(ip)

      expect(result.parsed_response['linux']['dist']).to eq('Debian 12 minimal')
    end
  end

  describe "SSH keys" do
    let(:fingerprint) { '15:28:b0:03:95:f0:77:b3:10:56:15:6b:77:22:a5:bb' }

    it "lists keys" do
      stub_request(:get, "#{base}/key").to_return(
        status: 200,
        headers: json_headers,
        body: '[{"key":{"name":"key1","fingerprint":"aa:bb"}}]'
      )

      result = api.keys?

      expect(result.parsed_response.first['key']['name']).to eq('key1')
    end

    it "queries a specific key" do
      stub_request(:get, "#{base}/key/#{fingerprint}").to_return(
        status: 200,
        headers: json_headers,
        body: '{"key":{"name":"key2","fingerprint":"15:28:b0:03:95:f0:77:b3:10:56:15:6b:77:22:a5:bb"}}'
      )

      result = api.key?(fingerprint)

      expect(result.parsed_response['key']['name']).to eq('key2')
    end

    it "adds a key with URL-encoded data" do
      stub_request(:post, "#{base}/key").with(
        query: {
          'name' => 'My Laptop Key',
          'data' => 'ssh-ed25519 AAAAC3NzaC1lZDI1NTE5 test@example.com'
        }
      ).to_return(
        status: 201,
        headers: json_headers,
        body: '{"key":{"name":"My Laptop Key","fingerprint":"aa:bb"}}'
      )

      result = api.add_key!('My Laptop Key', 'ssh-ed25519 AAAAC3NzaC1lZDI1NTE5 test@example.com')

      expect(result.response).to be_an_instance_of(Net::HTTPCreated)
      expect(result.parsed_response['key']['fingerprint']).to eq('aa:bb')
    end

    it "updates a key name" do
      stub_request(:post, "#{base}/key/#{fingerprint}").with(
        query: { 'name' => 'Renamed Key' }
      ).to_return(
        status: 200,
        headers: json_headers,
        body: '{"key":{"name":"Renamed Key"}}'
      )

      result = api.update_key!(fingerprint, 'Renamed Key')

      expect(result.parsed_response['key']['name']).to eq('Renamed Key')
    end

    it "deletes a key" do
      stub_request(:delete, "#{base}/key/#{fingerprint}").to_return(
        status: 200,
        headers: json_headers,
        body: ''
      )

      result = api.delete_key!(fingerprint)

      expect(result.response).to be_an_instance_of(Net::HTTPOK)
      expect(a_request(:delete, "#{base}/key/#{fingerprint}")).to have_been_made.once
    end

    it "returns error responses without raising" do
      stub_request(:get, "#{base}/key/missing").to_return(
        status: 404,
        headers: json_headers,
        body: '{"error":{"status":404,"code":"NOT_FOUND","message":"Key not found"}}'
      )

      result = api.key?('missing')

      expect(result.response).to be_an_instance_of(Net::HTTPNotFound)
      expect(result.parsed_response).to have_JSON_error_code(:NOT_FOUND)
    end
  end
end
