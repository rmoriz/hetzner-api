require 'hetzner-api'
require 'spec_helper'

describe "Firewall API" do
  let(:api) { Hetzner::API.new API_USERNAME, API_PASSWORD }
  let(:base) { "https://#{API_SERVER}" }
  let(:json_headers) { { 'Content-Type' => 'application/json' } }
  let(:server_id) { 321 }
  let(:template_id) { 123 }

  describe "server firewall" do
    it "queries a server firewall configuration" do
      stub_request(:get, "#{base}/firewall/#{server_id}").to_return(
        status: 200,
        headers: json_headers,
        body: '{"firewall":{"server_number":321,"status":"active"}}'
      )

      result = api.firewall?(server_id)

      expect(result.parsed_response['firewall']['status']).to eq('active')
    end

    it "updates a firewall with indexed nested rules and omits nil optional fields" do
      stub_request(:post, "#{base}/firewall/#{server_id}").with(
        query: {
          'status' => 'active',
          'filter_ipv6' => 'false',
          'whitelist_hos' => 'true',
          'rules' => {
            'input' => [
              {
                'name' => 'rule 1',
                'ip_version' => 'ipv4',
                'src_ip' => '1.1.1.1',
                'dst_port' => '80',
                'action' => 'accept'
              },
              {
                'name' => 'Allow MySQL',
                'ip_version' => 'ipv4',
                'dst_port' => '3306',
                'action' => 'accept'
              }
            ],
            'output' => [
              { 'name' => 'Allow all', 'action' => 'accept' }
            ]
          }
        }
      ).to_return(
        status: 200,
        headers: json_headers,
        body: '{"firewall":{"status":"in process"}}'
      )

      result = api.update_firewall!(server_id,
        status: 'active',
        filter_ipv6: 'false',
        whitelist_hos: 'true',
        rules: {
          input: [
            {
              name: 'rule 1',
              ip_version: 'ipv4',
              dst_ip: nil,
              src_ip: '1.1.1.1',
              dst_port: '80',
              action: 'accept'
            },
            {
              name: 'Allow MySQL',
              ip_version: 'ipv4',
              dst_port: '3306',
              action: 'accept'
            }
          ],
          output: [
            { name: 'Allow all', action: 'accept' }
          ]
        })

      expect(result.parsed_response['firewall']['status']).to eq('in process')
    end

    it "clears a server firewall configuration" do
      stub_request(:delete, "#{base}/firewall/#{server_id}").to_return(
        status: 200,
        headers: json_headers,
        body: '{"firewall":{"status":"in process"}}'
      )

      result = api.delete_firewall!(server_id)

      expect(result.response).to be_an_instance_of(Net::HTTPOK)
      expect(a_request(:delete, "#{base}/firewall/#{server_id}")).to have_been_made.once
    end
  end

  describe "firewall templates" do
    it "lists firewall templates" do
      stub_request(:get, "#{base}/firewall/template").to_return(
        status: 200,
        headers: json_headers,
        body: '[{"firewall_template":{"id":1,"name":"My template"}}]'
      )

      result = api.firewall_templates?

      expect(result.parsed_response.first['firewall_template']['id']).to eq(1)
    end

    it "queries a specific firewall template" do
      stub_request(:get, "#{base}/firewall/template/#{template_id}").to_return(
        status: 200,
        headers: json_headers,
        body: '{"firewall_template":{"id":123,"name":"My template"}}'
      )

      result = api.firewall_template?(template_id)

      expect(result.parsed_response['firewall_template']['id']).to eq(template_id)
    end

    it "creates a firewall template with nested rules" do
      stub_request(:post, "#{base}/firewall/template").with(
        query: {
          'name' => 'My new template',
          'whitelist_hos' => 'true',
          'is_default' => 'false',
          'rules' => {
            'input' => [{ 'name' => 'SSH', 'dst_port' => '22', 'action' => 'accept' }]
          }
        }
      ).to_return(
        status: 200,
        headers: json_headers,
        body: '{"firewall_template":{"id":123,"name":"My new template"}}'
      )

      result = api.create_firewall_template!(
        name: 'My new template',
        whitelist_hos: 'true',
        is_default: 'false',
        rules: {
          input: [{ name: 'SSH', dst_port: '22', action: 'accept' }]
        }
      )

      expect(result.parsed_response['firewall_template']['id']).to eq(template_id)
    end

    it "updates a firewall template" do
      stub_request(:post, "#{base}/firewall/template/#{template_id}").with(
        query: {
          'name' => 'Renamed template',
          'rules' => {
            'input' => [{ 'name' => 'HTTPS', 'dst_port' => '443', 'action' => 'accept' }]
          }
        }
      ).to_return(
        status: 200,
        headers: json_headers,
        body: '{"firewall_template":{"id":123,"name":"Renamed template"}}'
      )

      result = api.update_firewall_template!(template_id,
        name: 'Renamed template',
        rules: {
          input: [{ name: 'HTTPS', dst_port: '443', action: 'accept' }]
        })

      expect(result.parsed_response['firewall_template']['name']).to eq('Renamed template')
    end

    it "deletes a firewall template" do
      stub_request(:delete, "#{base}/firewall/template/#{template_id}").to_return(
        status: 200,
        headers: json_headers,
        body: ''
      )

      result = api.delete_firewall_template!(template_id)

      expect(result.response).to be_an_instance_of(Net::HTTPOK)
    end
  end
end
