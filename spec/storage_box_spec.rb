require 'json'
require 'hetzner-api'
require 'spec_helper'

describe "Storage Box API" do
  let(:api) { Hetzner::API.new API_USERNAME, API_PASSWORD }
  let(:base) { "https://#{API_SERVER}" }
  let(:json_headers) { { 'Content-Type' => 'application/json' } }
  let(:box_id) { 123456 }
  let(:snapshot_name) { '2015-12-21T13-13-03' }
  let(:subaccount) { 'u2342-sub1' }

  describe "Storage Boxes" do
    it "lists Storage Boxes with optional filters" do
      stub_request(:get, "#{base}/storagebox").with(
        query: { 'linked_server' => '123456' }
      ).to_return(
        status: 200,
        headers: json_headers,
        body: '[{"storagebox":{"id":123456,"name":"Backup Server 1"}}]'
      )

      result = api.storage_boxes?(linked_server: '123456')

      expect(result.parsed_response.first['storagebox']['id']).to eq(123456)
    end

    it "queries a specific Storage Box" do
      stub_request(:get, "#{base}/storagebox/#{box_id}").to_return(
        status: 200,
        headers: json_headers,
        body: '{"storagebox":{"id":123456,"disk_quota":10240000}}'
      )

      result = api.storage_box?(box_id)

      expect(result.parsed_response['storagebox']['disk_quota']).to eq(10240000)
    end

    it "updates a Storage Box" do
      stub_request(:post, "#{base}/storagebox/#{box_id}").with(
        query: {
          'storagebox_name' => 'backup1',
          'samba' => 'true',
          'webdav' => 'false',
          'ssh' => 'true',
          'external_reachability' => 'false',
          'zfs' => 'false'
        }
      ).to_return(
        status: 200,
        headers: json_headers,
        body: '{"storagebox":{"id":123456,"name":"backup1"}}'
      )

      result = api.update_storage_box!(box_id,
        storagebox_name: 'backup1',
        samba: 'true',
        webdav: 'false',
        ssh: 'true',
        external_reachability: 'false',
        zfs: 'false')

      expect(result.parsed_response['storagebox']['name']).to eq('backup1')
    end

    it "resets the Storage Box password without a password parameter" do
      generated_value = 'generated-value'
      stub_request(:post, "#{base}/storagebox/#{box_id}/password").to_return(
        status: 200,
        headers: json_headers,
        body: JSON.generate('password' => generated_value)
      )

      result = api.reset_storage_box_password!(box_id)

      expect(result.parsed_response['password']).to eq(generated_value)
      expect(a_request(:post, "#{base}/storagebox/#{box_id}/password")).to have_been_made.once
    end

    it "resets the Storage Box password with a custom password" do
      custom_value = 'TVUlzspV3YhfSJch!&'
      stub_request(:post, "#{base}/storagebox/#{box_id}/password").with(
        query: { 'password' => custom_value }
      ).to_return(
        status: 200,
        headers: json_headers,
        body: JSON.generate('password' => custom_value)
      )

      result = api.reset_storage_box_password!(box_id, custom_value)

      expect(result.parsed_response['password']).to eq(custom_value)
    end
  end

  describe "snapshots" do
    it "lists snapshots" do
      stub_request(:get, "#{base}/storagebox/#{box_id}/snapshot").to_return(
        status: 200,
        headers: json_headers,
        body: '[{"snapshot":{"name":"2015-12-21T13-13-03"}}]'
      )

      result = api.storage_box_snapshots?(box_id)

      expect(result.parsed_response.first['snapshot']['name']).to eq(snapshot_name)
    end

    it "creates a snapshot" do
      stub_request(:post, "#{base}/storagebox/#{box_id}/snapshot").to_return(
        status: 200,
        headers: json_headers,
        body: '{"snapshot":{"name":"2015-12-21T13-13-03"}}'
      )

      result = api.create_storage_box_snapshot!(box_id)

      expect(result.parsed_response['snapshot']['name']).to eq(snapshot_name)
    end

    it "deletes a snapshot" do
      stub_request(:delete, "#{base}/storagebox/#{box_id}/snapshot/#{snapshot_name}").to_return(
        status: 200,
        headers: json_headers,
        body: ''
      )

      result = api.delete_storage_box_snapshot!(box_id, snapshot_name)

      expect(result.response).to be_an_instance_of(Net::HTTPOK)
    end

    it "reverts to a snapshot" do
      stub_request(:post, "#{base}/storagebox/#{box_id}/snapshot/#{snapshot_name}").with(
        query: { 'revert' => 'true' }
      ).to_return(
        status: 200,
        headers: json_headers,
        body: ''
      )

      result = api.revert_storage_box_snapshot!(box_id, snapshot_name)

      expect(result.response).to be_an_instance_of(Net::HTTPOK)
    end

    it "sets a snapshot comment with special characters" do
      stub_request(:post, "#{base}/storagebox/#{box_id}/snapshot/#{snapshot_name}/comment").with(
        query: { 'comment' => 'before upgrade & cleanup' }
      ).to_return(
        status: 200,
        headers: json_headers,
        body: ''
      )

      result = api.comment_storage_box_snapshot!(box_id, snapshot_name, 'before upgrade & cleanup')

      expect(result.response).to be_an_instance_of(Net::HTTPOK)
    end
  end

  describe "snapshot plan" do
    it "queries the snapshot plan" do
      stub_request(:get, "#{base}/storagebox/#{box_id}/snapshotplan").to_return(
        status: 200,
        headers: json_headers,
        body: '[{"snapshotplan":{"status":"enabled","hour":12}}]'
      )

      result = api.storage_box_snapshot_plan?(box_id)

      expect(result.parsed_response.first['snapshotplan']['status']).to eq('enabled')
    end

    it "updates the snapshot plan" do
      stub_request(:post, "#{base}/storagebox/#{box_id}/snapshotplan").with(
        query: {
          'status' => 'enabled',
          'hour' => '7',
          'minute' => '19',
          'max_snapshots' => '2'
        }
      ).to_return(
        status: 200,
        headers: json_headers,
        body: '[{"snapshotplan":{"status":"enabled","max_snapshots":2}}]'
      )

      result = api.update_storage_box_snapshot_plan!(box_id,
        status: 'enabled', hour: '7', minute: '19', max_snapshots: '2')

      expect(result.parsed_response.first['snapshotplan']['max_snapshots']).to eq(2)
    end
  end

  describe "subaccounts" do
    it "lists subaccounts" do
      stub_request(:get, "#{base}/storagebox/#{box_id}/subaccount").to_return(
        status: 200,
        headers: json_headers,
        body: '[{"subaccount":{"username":"u2342-sub1","homedirectory":"test"}}]'
      )

      result = api.storage_box_subaccounts?(box_id)

      expect(result.parsed_response.first['subaccount']['username']).to eq(subaccount)
    end

    it "creates a subaccount" do
      stub_request(:post, "#{base}/storagebox/#{box_id}/subaccount").with(
        query: {
          'homedirectory' => 'test',
          'samba' => 'true',
          'ssh' => 'true',
          'readonly' => 'false',
          'comment' => 'test comment'
        }
      ).to_return(
        status: 200,
        headers: json_headers,
        body: '{"subaccount":{"username":"u2342-sub1","homedirectory":"test"}}'
      )

      result = api.create_storage_box_subaccount!(box_id,
        homedirectory: 'test',
        samba: 'true',
        ssh: 'true',
        readonly: 'false',
        comment: 'test comment')

      expect(result.parsed_response['subaccount']['username']).to eq(subaccount)
    end

    it "updates a subaccount with PUT" do
      stub_request(:put, "#{base}/storagebox/#{box_id}/subaccount/#{subaccount}").with(
        query: { 'homedirectory' => 'updated', 'readonly' => 'true' }
      ).to_return(
        status: 200,
        headers: json_headers,
        body: ''
      )

      result = api.update_storage_box_subaccount!(box_id, subaccount,
        homedirectory: 'updated', readonly: 'true')

      expect(result.response).to be_an_instance_of(Net::HTTPOK)
      expect(a_request(:put, "#{base}/storagebox/#{box_id}/subaccount/#{subaccount}").with(
        query: { 'homedirectory' => 'updated', 'readonly' => 'true' }
      )).to have_been_made.once
    end

    it "deletes a subaccount" do
      stub_request(:delete, "#{base}/storagebox/#{box_id}/subaccount/#{subaccount}").to_return(
        status: 200,
        headers: json_headers,
        body: ''
      )

      result = api.delete_storage_box_subaccount!(box_id, subaccount)

      expect(result.response).to be_an_instance_of(Net::HTTPOK)
    end

    it "resets a subaccount password" do
      subaccount_value = 'NewSecret!2345'
      stub_request(:post, "#{base}/storagebox/#{box_id}/subaccount/#{subaccount}/password").with(
        query: { 'password' => subaccount_value }
      ).to_return(
        status: 200,
        headers: json_headers,
        body: JSON.generate('password' => subaccount_value)
      )

      result = api.reset_storage_box_subaccount_password!(box_id, subaccount, subaccount_value)

      expect(result.parsed_response['password']).to eq(subaccount_value)
    end
  end
end
