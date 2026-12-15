module Hetzner
  class API
    module Subnet
      # shows all IP subnets that belong to the main server IP
      def subnets_for_server?(server_ip)
        path = "/subnet"
        perform_get path, :query => { :server_ip => server_ip }
      end
      
      # shows information of all IP subnets of the customer 
      def subnets?
        get_subnet_or_subnets
      end   
      
      # shows information of a given IP subnet of the customer
      def subnet?(ip)
        get_subnet_or_subnets ip
      end
      
      # sets or unsets traffic warning limits on a specific IP subnet address
      def subnet!(ip, options = {})
        path = "/subnet/#{ip}"
        perform_post path, :query => options
      end

      # query a separate MAC address for a subnet
      def subnet_mac?(ip)
        perform_get "/subnet/#{ip}/mac"
      end

      # set a separate MAC address for a subnet
      def set_subnet_mac!(ip, mac)
        perform_put "/subnet/#{ip}/mac", :query => { :mac => mac }
      end

      # delete a separate MAC address for a subnet
      def delete_subnet_mac!(ip)
        perform_delete "/subnet/#{ip}/mac"
      end

      # query cancellation data for a subnet
      def subnet_cancellation?(ip)
        perform_get "/subnet/#{ip}/cancellation"
      end

      # cancel a subnet
      def cancel_subnet!(ip, cancellation_date)
        perform_post "/subnet/#{ip}/cancellation",
                     :query => { :cancellation_date => cancellation_date }
      end

      # withdraw a subnet cancellation
      def withdraw_subnet_cancellation!(ip)
        perform_delete "/subnet/#{ip}/cancellation"
      end
      
      private
      
      def get_subnet_or_subnets(ip = nil)
        path = "/subnet"
        path << "/#{ip}" if ip
        perform_get path
      end
    end
  end
end