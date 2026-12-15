require 'hetzner-api'
require 'spec_helper'

describe "Server ordering API" do
  let(:api) { Hetzner::API.new API_USERNAME, API_PASSWORD }
  let(:base) { "https://#{API_SERVER}" }
  let(:json_headers) { { 'Content-Type' => 'application/json' } }
  let(:transaction_id) { 'B20150121-344958-251479' }

  describe "standard server products and orders" do
    it "lists server products with optional filters" do
      stub_request(:get, "#{base}/order/server/product").with(
        query: { 'min_price' => '30', 'max_price' => '100', 'location' => 'FSN1' }
      ).to_return(
        status: 200,
        headers: json_headers,
        body: '[{"product":{"id":"EX40","name":"Dedicated Server EX40"}}]'
      )

      result = api.order_server_products?(min_price: '30', max_price: '100', location: 'FSN1')

      expect(result.parsed_response.first['product']['id']).to eq('EX40')
    end

    it "queries a specific server product" do
      stub_request(:get, "#{base}/order/server/product/EX40").to_return(
        status: 200,
        headers: json_headers,
        body: '{"product":{"id":"EX40","name":"Dedicated Server EX40"}}'
      )

      result = api.order_server_product?('EX40')

      expect(result.parsed_response['product']['id']).to eq('EX40')
    end

    it "lists server order transactions" do
      stub_request(:get, "#{base}/order/server/transaction").to_return(
        status: 200,
        headers: json_headers,
        body: '[{"transaction":{"id":"B20150121-344958-251479","status":"ready"}}]'
      )

      result = api.server_orders?

      expect(result.parsed_response.first['transaction']['status']).to eq('ready')
    end

    it "queries a specific server order transaction" do
      stub_request(:get, "#{base}/order/server/transaction/#{transaction_id}").to_return(
        status: 200,
        headers: json_headers,
        body: '{"transaction":{"id":"B20150121-344958-251479","status":"ready"}}'
      )

      result = api.server_order?(transaction_id)

      expect(result.parsed_response['transaction']['id']).to eq(transaction_id)
    end

    it "orders a server with encoded arrays and special characters" do
      stub_request(:post, "#{base}/order/server/transaction").with(
        query: {
          'product_id' => 'EX40',
          'dist' => 'Debian 12 minimal',
          'authorized_key' => ['aa:bb', 'cc:dd'],
          'location' => 'FSN1',
          'addon' => ['primary_ipv4'],
          'comment' => 'manual & urgent',
          'test' => 'true'
        }
      ).to_return(
        status: 201,
        headers: json_headers,
        body: '{"transaction":{"id":"B20150121-344958-251479","status":"in process"}}'
      )

      result = api.order_server!(
        product_id: 'EX40',
        dist: 'Debian 12 minimal',
        authorized_key: ['aa:bb', 'cc:dd'],
        location: 'FSN1',
        addon: ['primary_ipv4'],
        comment: 'manual & urgent',
        test: 'true'
      )

      expect(result.response).to be_an_instance_of(Net::HTTPCreated)
      expect(result.parsed_response['transaction']['status']).to eq('in process')
    end
  end

  describe "server market" do
    it "lists server market products" do
      stub_request(:get, "#{base}/order/server_market/product").to_return(
        status: 200,
        headers: json_headers,
        body: '[{"product":{"id":282323,"name":"SB109"}}]'
      )

      result = api.server_market_products?

      expect(result.parsed_response.first['product']['id']).to eq(282323)
    end

    it "queries a specific server market product" do
      stub_request(:get, "#{base}/order/server_market/product/282323").to_return(
        status: 200,
        headers: json_headers,
        body: '{"product":{"id":282323,"name":"SB109"}}'
      )

      result = api.server_market_product?(282323)

      expect(result.parsed_response['product']['id']).to eq(282323)
    end

    it "lists server market transactions" do
      stub_request(:get, "#{base}/order/server_market/transaction").to_return(
        status: 200,
        headers: json_headers,
        body: '[{"transaction":{"id":"B20150121-344958-251479","status":"ready"}}]'
      )

      result = api.server_market_orders?

      expect(result.parsed_response.first['transaction']['status']).to eq('ready')
    end

    it "queries a specific server market transaction" do
      stub_request(:get, "#{base}/order/server_market/transaction/#{transaction_id}").to_return(
        status: 200,
        headers: json_headers,
        body: '{"transaction":{"id":"B20150121-344958-251479","status":"ready"}}'
      )

      result = api.server_market_order?(transaction_id)

      expect(result.parsed_response['transaction']['id']).to eq(transaction_id)
    end

    it "orders a server from the server market" do
      stub_request(:post, "#{base}/order/server_market/transaction").with(
        query: {
          'product_id' => '282323',
          'authorized_key' => ['aa:bb'],
          'addon' => ['primary_ipv4']
        }
      ).to_return(
        status: 201,
        headers: json_headers,
        body: '{"transaction":{"status":"in process"}}'
      )

      result = api.order_server_market!(
        product_id: '282323',
        authorized_key: ['aa:bb'],
        addon: ['primary_ipv4']
      )

      expect(result.response).to be_an_instance_of(Net::HTTPCreated)
    end
  end

  describe "server addons and currency" do
    it "lists addon products for a server" do
      stub_request(:get, "#{base}/order/server_addon/123/product").to_return(
        status: 200,
        headers: json_headers,
        body: '[{"product":{"id":"additional_ipv4","type":"ip_ipv4"}}]'
      )

      result = api.server_addon_products?(123)

      expect(result.parsed_response.first['product']['type']).to eq('ip_ipv4')
    end

    it "lists addon order transactions" do
      stub_request(:get, "#{base}/order/server_addon/transaction").to_return(
        status: 200,
        headers: json_headers,
        body: '[{"transaction":{"id":"B20220210-1843193-S33055","status":"ready"}}]'
      )

      result = api.server_addon_orders?

      expect(result.parsed_response.first['transaction']['status']).to eq('ready')
    end

    it "queries a specific addon order transaction" do
      addon_id = 'B20220210-1843193-S33055'
      stub_request(:get, "#{base}/order/server_addon/transaction/#{addon_id}").to_return(
        status: 200,
        headers: json_headers,
        body: '{"transaction":{"id":"B20220210-1843193-S33055","status":"in process"}}'
      )

      result = api.server_addon_order?(addon_id)

      expect(result.parsed_response['transaction']['id']).to eq(addon_id)
    end

    it "orders a server addon" do
      stub_request(:post, "#{base}/order/server_addon/transaction").with(
        query: {
          'server_number' => '123',
          'product_id' => 'subnet_ipv4_29',
          'reason' => 'VPS',
          'gateway' => '10.0.0.1'
        }
      ).to_return(
        status: 201,
        headers: json_headers,
        body: '{"transaction":{"status":"in process"}}'
      )

      result = api.order_server_addon!(
        server_number: '123',
        product_id: 'subnet_ipv4_29',
        reason: 'VPS',
        gateway: '10.0.0.1'
      )

      expect(result.response).to be_an_instance_of(Net::HTTPCreated)
    end

    it "queries the account currency" do
      stub_request(:get, "#{base}/order/currency").to_return(
        status: 200,
        headers: json_headers,
        body: '{"currency":"EUR"}'
      )

      result = api.order_currency?

      expect(result.parsed_response['currency']).to eq('EUR')
    end
  end
end
