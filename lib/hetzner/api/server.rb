module Hetzner
  class API
    module Server
      # returns a list of all servers of the customer
      def servers?
        get_server_or_servers
      end

      # returns a list of all servers or just for a specific server ip
      def server?(server_ip)
        get_server_or_servers server_ip
      end

      # update server settings (e.g. server_name)
      def server!(server_ip, args = {})
        path = "/server/#{server_ip}"
        perform_post path, :query => args
      end

      # query cancellation data for a server
      def server_cancellation?(server_number)
        perform_get "/server/#{server_number}/cancellation"
      end

      # cancel a server
      def cancel_server!(server_number, cancellation_date, options = {})
        perform_post "/server/#{server_number}/cancellation",
                     :query => options.merge(:cancellation_date => cancellation_date)
      end

      # withdraw a server cancellation
      def withdraw_server_cancellation!(server_number)
        perform_delete "/server/#{server_number}/cancellation"
      end

      private

      def get_server_or_servers(server_ip = nil)
        path = "/server"
        path << "/#{server_ip}" if server_ip
        perform_get path  
      end
    end
  end
end