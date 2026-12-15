require 'httparty'
#require 'forwardable'

require 'hetzner/api/cli'

require 'hetzner/api/failover'
require 'hetzner/api/rdns'
require 'hetzner/api/key'
require 'hetzner/api/order'
require 'hetzner/api/storage_box'
require 'hetzner/api/firewall'
require 'hetzner/api/vswitch'
require 'hetzner/api/reset'
require 'hetzner/api/wol'
require 'hetzner/api/server'
require 'hetzner/api/ip'
require 'hetzner/api/subnet'
require 'hetzner/api/traffic'
require 'hetzner/api/boot/linux'
require 'hetzner/api/boot/rescue'
require 'hetzner/api/boot/vnc'
require 'hetzner/api/boot/windows'
require 'hetzner/api/boot/plesk'
require 'hetzner/api/boot'

module Hetzner
  class API
    include ::HTTParty
    format :json
    base_uri 'https://robot-ws.your-server.de'
        
    include Boot
    include Failover
    include Rdns
    include Key
    include Order
    include StorageBox
    include Firewall
    include VSwitch
    include Reset
    include WOL
    include Server
    include IP
    include Subnet
    include Traffic
    
    def initialize(username, password)
      @auth = {:username => username, :password => password}
    end
    
  private
    
    def perform_get(path, options = {})
      options.merge!({:basic_auth => @auth})
      Hetzner::API.get path, options
    end
    
    def perform_post(path, options = {})
      options.merge!({:basic_auth => @auth})
      options[:headers] = { 'Content-Type' => 'application/x-www-form-urlencoded' }
      Hetzner::API.post path, options
    end
    
    def perform_delete(path, options = {})
      options.merge!({:basic_auth => @auth})
      Hetzner::API.delete path, options
    end
    
    def perform_put(path, options = {})
      options.merge!({:basic_auth => @auth})
      Hetzner::API.put path, options
    end

    def encode_nested_params(params, prefix = nil)
      params.each_with_object({}) do |(key, value), encoded|
        next if value.nil?

        full_key = prefix ? "#{prefix}[#{key}]" : key.to_s
        if value.is_a?(Hash)
          encoded.merge!(encode_nested_params(value, full_key))
        elsif value.is_a?(Array) && value.any? { |item| item.is_a?(Hash) }
          value.each_with_index do |item, index|
            encoded.merge!(encode_nested_params(item, "#{full_key}[#{index}]"))
          end
        else
          encoded[full_key] = value
        end
      end
    end
  end
end