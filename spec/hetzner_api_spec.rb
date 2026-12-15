require 'hetzner-api'
require 'spec_helper'

describe "Reset" do
  describe "query" do
    before(:all) do
      @h = Hetzner::API.new API_USERNAME, API_PASSWORD
    end

    it "should list available reset options for all servers" do
      result = @h.reset?
      expect(result.response).to be_an_instance_of(Net::HTTPOK)
      expect(result.parsed_response.size).to be >= 1
    end

    it "should list available reset options for a specific IP" do
      result = @h.reset? WORKING_IP
      expect(result.response).to be_an_instance_of(Net::HTTPOK)
      expect(result.parsed_response).to have_key('reset')
    end

    it "should fail when IP is unknown" do
      result = @h.reset? UNKOWN_IP
      expect(result.response).to be_an_instance_of(Net::HTTPNotFound)
      expect(result.parsed_response).to have_JSON_error_code(:SERVER_NOT_FOUND)
    end

    it "should fail when IP has no reset option" do
      result = @h.reset? RESET_IP_NOT_AVAILABLE
      expect(result.response).to be_an_instance_of(Net::HTTPNotFound)
      expect(result.parsed_response).to have_JSON_error_code(:RESET_NOT_AVAILABLE)
    end
  end

  describe "execution" do
    before(:all) do
      @h = Hetzner::API.new API_USERNAME, API_PASSWORD
    end

    it "should reset the specific IP" do
      result = @h.reset! WORKING_IP, :sw
      expect(result.response).to be_an_instance_of(Net::HTTPOK)
    end

    it "should fail for the specific IP if input is invalid" do
      result = @h.reset! WORKING_IP, :foo
      expect(result.response).to be_an_instance_of(Net::HTTPBadRequest)
      expect(result.parsed_response).to have_JSON_error_code(:INVALID_INPUT)
    end

    it "should fail for the specific IP if a manual reset is active" do
      result = @h.reset! RESET_IP_MANUAL_ACTIVE, :sw
      expect(result.response).to be_an_instance_of(Net::HTTPConflict)
      expect(result.parsed_response).to have_JSON_error_code(:RESET_MANUAL_ACTIVE)
    end

    it "should fail for the specific IP if reset is unavailable" do
      result = @h.reset! RESET_IP_NOT_AVAILABLE, :sw
      expect(result.response).to be_an_instance_of(Net::HTTPNotFound)
      expect(result.parsed_response).to have_JSON_error_code(:RESET_NOT_AVAILABLE)
    end

    it "should fail for the specific IP if IP is unknown" do
      result = @h.reset! UNKOWN_IP, :sw
      expect(result.response).to be_an_instance_of(Net::HTTPNotFound)
      expect(result.parsed_response).to have_JSON_error_code(:SERVER_NOT_FOUND)
    end
  end
end

describe "Boot" do
  describe "query boot configuration" do 
    before(:all) do
      @h = Hetzner::API.new API_USERNAME, API_PASSWORD
    end

    it "should display the boot configuration" do
      result = @h.boot? WORKING_IP
      expect(result.response).to be_an_instance_of(Net::HTTPOK)
    end
  end

  describe "a linux system" do
    before(:all) do
      @hetzner_api = Hetzner::API.new API_USERNAME, API_PASSWORD
    end

    it "should be able to query the boot options" do
      result = @hetzner_api.boot_linux? WORKING_IP
      expect(result.response).to be_an_instance_of(Net::HTTPOK)
    end

    it "should be able to activate the installation" do
      result = @hetzner_api.boot_linux! WORKING_IP, "CentOS 6.3 minimal", "64", "en"
      expect(result.response).to be_an_instance_of(Net::HTTPOK)
    end

    it "should be able to deactivate the installation" do
      result = @hetzner_api.disable_boot_linux! WORKING_IP
      expect(result.response).to be_an_instance_of(Net::HTTPOK)
    end
  end

  describe "the rescue system" do
    before(:all) do
      @h = Hetzner::API.new API_USERNAME, API_PASSWORD
    end

    it "should be able to activate" do
      result = @h.enable_rescue! WORKING_IP
      expect(result.response).to be_an_instance_of(Net::HTTPOK)

      # {"rescue"=>{"arch"=>64, "os"=>"linux", "server_ip"=>WORKING_IP, "password"=>"h9JbXPz8", "active"=>true}} 
      #result['rescue']['arch'].should == 64
      #result['rescue']['os'].should == 'linux'
      #result['rescue']['active'].should be_true
    end

    it "should be able to deactivate" do
      result = @h.disable_rescue! WORKING_IP
      expect(result.response).to be_an_instance_of(Net::HTTPOK)
    end
  end
end

describe "Rdns" do
  before(:all) do
    @h = Hetzner::API.new API_USERNAME, API_PASSWORD
  end

  it "should query the current rdns status" do
    result = @h.rdns? WORKING_IP
    expect(result.response).to be_an_instance_of(Net::HTTPOK)
    expect(result['rdns']['ip']).to eq(WORKING_IP)
    expect(result['rdns']['ptr']).to eq(TEST_PTR)
  end

  it "should be able to set a new ptr" do
    result = @h.rdns! WORKING_IP, TEST_PTR
    expect(result.response).to be_an_instance_of(Net::HTTPOK)
    expect(result['rdns']['ip']).to eq(WORKING_IP)
    expect(result['rdns']['ptr']).to eq(TEST_PTR)
  end
  
  it "should be able to remove a new ptr" do
    result = @h.delete_rdns! WORKING_IP
    expect(result.response).to be_an_instance_of(Net::HTTPOK)
  end
end

describe "VNC" do
  before(:all) do
    @h = Hetzner::API.new API_USERNAME, API_PASSWORD
  end

  it "should be able to query vnc boot status" do
    result = @h.boot_vnc? WORKING_IP
    expect(result.response).to be_an_instance_of(Net::HTTPOK)
    expect(result['vnc']['server_ip']).to eq(WORKING_IP)
    expect(result['vnc']['active']).to be false
    expect(result['vnc']['password']).to be_nil
  end

  it "should be able to set vnc boot status" do
    result = @h.boot_vnc! WORKING_IP, 'Fedora-13', '32', 'en_US'
    expect(result.response).to be_an_instance_of(Net::HTTPOK)
    expect(result['vnc']['server_ip']).to eq(WORKING_IP)
    expect(result['vnc']['active']).to be true
    expect(result['vnc']['password']).not_to be_nil
  end

  it "should be able to disable vnc boot status" do
    result = @h.disable_boot_vnc! WORKING_IP
    expect(result.response).to be_an_instance_of(Net::HTTPOK)
    expect(result['vnc']['server_ip']).to eq(WORKING_IP)
    expect(result['vnc']['active']).to be false
    expect(result['vnc']['password']).to be_nil
  end
end

describe "WOL" do
  before(:all) do
    @h = Hetzner::API.new API_USERNAME, API_PASSWORD
  end

  it "should be able to query WOL status" do
    result = @h.wol? WORKING_IP
    expect(result.response).to be_an_instance_of(Net::HTTPOK)
    expect(result['wol']['server_ip']).to eq(WORKING_IP)
  end

  it "should be able to send a WOL notification" do
    result = @h.wol! WORKING_IP
    expect(result.response).to be_an_instance_of(Net::HTTPOK)
    expect(result['wol']['server_ip']).to eq(WORKING_IP)
  end
end

describe 'IP' do
  describe "information" do
    before(:all) do
      @h = Hetzner::API.new API_USERNAME, API_PASSWORD
    end
    
    it "should be able to display all IP addresses of the customer account" do
      result = @h.ips?
      expect(result.response).to be_an_instance_of(Net::HTTPOK)
      expect(result.parsed_response.size).to be >= 2
    end

    it "should be able to display a IP address of the customer account" do
      result = @h.ip? WORKING_IP
      expect(result.response).to be_an_instance_of(Net::HTTPOK)
      expect(result.parsed_response.size).to eq(1)
    end
    
    it "should be able to display all IP addresses for a given server IP address" do
      result = @h.ips_for_server? WORKING_IP
      expect(result.response).to be_an_instance_of(Net::HTTPOK)
      expect(result.parsed_response.size).to eq(2)
    end
  end

  describe "manage traffic warnings" do
    before(:all) do
      @h = Hetzner::API.new API_USERNAME, API_PASSWORD
    end
    
    it "should be able to activate and set traffic warning limits on a specific IP address" do
      result = @h.ip! WORKING_IP, :traffic_warnings => 'true', :traffic_monthly => TRAFFIC_LIMIT_IN_GIGABYTE
      expect(result.response).to be_an_instance_of(Net::HTTPOK)
      expect(result.parsed_response.size).to eq(1)
    end
    
    it "should be able to deactivate traffic warnings for a specific IP address" do
      result = @h.ip! WORKING_IP, :traffic_warnings => 'false'
      expect(result.response).to be_an_instance_of(Net::HTTPOK)
      expect(result.parsed_response.size).to eq(1)
    end
  end
end

describe 'Subnet' do
  describe "information" do
    before(:all) do
      @h = Hetzner::API.new API_USERNAME, API_PASSWORD
    end
    
    it "should be able to display all IP subnets of the customer account" do
      result = @h.subnets?
      expect(result.response).to be_an_instance_of(Net::HTTPOK)
      expect(result.parsed_response.size).to be >= 2
    end

    it "should be able to display a IP subnet of the customer account" do
      result = @h.subnet? WORKING_SUBNET_IP
      expect(result.response).to be_an_instance_of(Net::HTTPOK)
      expect(result.parsed_response.size).to eq(1)
    end

    it "should be able to display all IP addresses for a given server IP address" do
      result = @h.subnets_for_server? WORKING_IP
      expect(result.response).to be_an_instance_of(Net::HTTPOK)
      expect(result.parsed_response.size).to eq(1)
    end
  end

  describe "manage traffic warnings" do
    before(:all) do
      @h = Hetzner::API.new API_USERNAME, API_PASSWORD
    end

    it "should be able to activate and set traffic warning limits on a specific IP address" do
      result = @h.ip! WORKING_IP, :traffic_warnings => 'true', :traffic_monthly => TRAFFIC_LIMIT_IN_GIGABYTE
      expect(result.response).to be_an_instance_of(Net::HTTPOK)
      expect(result.parsed_response.size).to eq(1)
    end

    it "should be able to deactivate traffic warnings for a specific IP address" do
      result = @h.ip! WORKING_IP, :traffic_warnings => 'false'
      expect(result.response).to be_an_instance_of(Net::HTTPOK)
      expect(result.parsed_response.size).to eq(1)
    end
  end
end

describe "Server" do
  before(:all) do
    @h = Hetzner::API.new API_USERNAME, API_PASSWORD
  end

  describe "information" do
    it "should be able to display all servers of the customer account" do
      result = @h.servers?
      expect(result.response).to be_an_instance_of(Net::HTTPOK)
      expect(result.parsed_response.size).to be >= 2
    end

    it "should be able to display a specific server by its IP address" do
      result = @h.server? WORKING_IP
      expect(result.response).to be_an_instance_of(Net::HTTPOK)
      expect(result.parsed_response.size).to be >= 1
    end
  end

  it "should be able to set a server_name" do
    result = @h.server! WORKING_IP, :server_name => 'krautchan100'
    expect(result.response).to be_an_instance_of(Net::HTTPOK)
    expect(result.parsed_response.size).to be >= 1
    result.parsed_response['server_name'] == 'krautchan100'
  end
end

describe "Plesk" do
  before(:all) do
    @h = Hetzner::API.new API_USERNAME, API_PASSWORD
  end

  it "should be able to query plesk boot option status" do
    result = @h.boot_plesk? WORKING_IP
    expect(result.response).to be_an_instance_of(Net::HTTPOK)
    expect(result['plesk']['server_ip']).to eq(WORKING_IP)
    expect(result['plesk']['active']).to be false
    expect(result['plesk']['password']).to be_nil
  end

  it "should be able to activate plesk boot option" do
    result = @h.boot_plesk! WORKING_IP, 'Fedora-13', '32', 'en_US', 'dr-gerner-aus-gzsz.confixx.de'
    expect(result.response).to be_an_instance_of(Net::HTTPOK)
    expect(result['plesk']['server_ip']).to eq(WORKING_IP)
    expect(result['plesk']['active']).to be true
    expect(result['plesk']['password']).not_to be_nil
  end

  it "should be able to disable plesk boot option" do
    result = @h.disable_boot_plesk! WORKING_IP
    expect(result.response).to be_an_instance_of(Net::HTTPOK)
    expect(result['plesk']['server_ip']).to eq(WORKING_IP)
    expect(result['plesk']['active']).to be false
    expect(result['plesk']['password']).to be_nil
  end
end

describe "Failover" do
  before(:all) do
    @h = Hetzner::API.new API_USERNAME, API_PASSWORD
  end
  
  it "should be able to query the status of all failover IPs" do
    result = @h.failover?
    expect(result.response).to be_an_instance_of(Net::HTTPOK)
    expect(result.parsed_response.size).to eq(2)
    
    # default in mode
    expect(result[0]['failover']['ip']).to eq(FAILOVER_IP)
    expect(result[0]['failover']['active_server_ip']).to eq(FAILOVER_IP)
    
    # currently re-routed
    expect(result[1]['failover']['ip']).to eq(FAILOVER_IP_2)
    expect(result[1]['failover']['active_server_ip']).to eq(FAILOVER_IP)
  end
  
  it "should be able to query the status of a single failover IP" do
    result = @h.failover? FAILOVER_IP
    expect(result.response).to be_an_instance_of(Net::HTTPOK)
    expect(result['failover']['ip']).to eq(FAILOVER_IP)
    expect(result['failover']['netmask']).to eq('255.255.255.255')
    expect(result['failover']['server_ip']).to eq(FAILOVER_IP)
    expect(result['failover']['active_server_ip']).to eq(WORKING_IP)
  end
  
  it "should be able to set the status of a single failover IP" do
    result = @h.failover! FAILOVER_IP, WORKING_IP_2
    expect(result.response).to be_an_instance_of(Net::HTTPOK)
    expect(result['failover']['ip']).to eq(FAILOVER_IP)
    expect(result['failover']['netmask']).to eq('255.255.255.255')
    expect(result['failover']['server_ip']).to eq(FAILOVER_IP)
    expect(result['failover']['active_server_ip']).to eq(WORKING_IP_2)
  end
end


describe "Traffic" do
   before(:all) do
    @h = Hetzner::API.new API_USERNAME, API_PASSWORD
  end

  it "should display the traffic for a specific ip address and a subnet" do
    options = {
      :ips     => [WORKING_IP],
      :subnets => [WORKING_SUBNET_IP],
      :from    => DateTime.parse('10.10.2010 01:00'),
      :to      => DateTime.parse('10.10.2010 10:21'),
      :type    => :day
    }

    result = @h.traffic? options

    expect(result.response).to be_an_instance_of(Net::HTTPOK)
  end

  it "should display the traffic for serveral IP addresse and no subnet" do
    options = {
      :ips     => [WORKING_IP, WORKING_IP_2],
      :subnets => [],
      :from    => "01.09.2010",
      :to      => "01.10.2010",
      :type    => :month
    }

    result = @h.traffic? options

    expect(result.response).to be_an_instance_of(Net::HTTPOK)
  end

  it "should display the traffic for subnets and no ip address" do
    options = {
      :ips     => [],
      :subnets => [WORKING_SUBNET_IP, WORKING_SUBNET_IP_2],
      :from    => "01.01.2010",
      :to      => "01.10.2010",
      :type    => :year
    }

    result = @h.traffic? options

    expect(result.response).to be_an_instance_of(Net::HTTPOK)
  end
end
