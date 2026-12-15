module Hetzner
  class API
    module IP
      # shows all addresses that belong to the main server IP
      def ips_for_server?(server_ip)
        path = "/ip"
        perform_get path, :query => { :server_ip => server_ip }
      end
      
      # shows information of all IP addresses of the customer 
      def ips?
        get_ip_or_ips
      end   
      
      # shows information of a given IP addresses of the customer
      def ip?(ip)
        get_ip_or_ips ip
      end
      
      # sets or unsets traffic warning limits on a specific IP address
      def ip!(ip, options = {})
        path = "/ip/#{ip}"
        perform_post path, :query => options
      end

      # query a separate MAC address for an IP
      def ip_mac?(ip)
        perform_get "/ip/#{ip}/mac"
      end

      # create a separate MAC address for an IP
      def set_ip_mac!(ip)
        perform_put "/ip/#{ip}/mac"
      end

      # delete a separate MAC address for an IP
      def delete_ip_mac!(ip)
        perform_delete "/ip/#{ip}/mac"
      end

      # query cancellation data for an IP
      def ip_cancellation?(ip)
        perform_get "/ip/#{ip}/cancellation"
      end

      # cancel an IP address
      def cancel_ip!(ip, cancellation_date)
        perform_post "/ip/#{ip}/cancellation",
                     :query => { :cancellation_date => cancellation_date }
      end

      # withdraw an IP cancellation
      def withdraw_ip_cancellation!(ip)
        perform_delete "/ip/#{ip}/cancellation"
      end
      
      private
      
      def get_ip_or_ips(ip = nil)
        path = "/ip"
        path << "/#{ip}" if ip
        perform_get path
      end
    end
  end
end