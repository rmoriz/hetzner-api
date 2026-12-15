module Hetzner
  class API
    module VSwitch
      # lists all vSwitches
      def vswitches?
        perform_get "/vswitch"
      end

      # queries a specific vSwitch
      def vswitch?(id)
        perform_get "/vswitch/#{id}"
      end

      # creates a new vSwitch
      def create_vswitch!(name, vlan)
        perform_post "/vswitch", :query => { :name => name, :vlan => vlan }
      end

      # updates a vSwitch
      def update_vswitch!(id, options = {})
        perform_post "/vswitch/#{id}", :query => options
      end

      # cancels a vSwitch
      def cancel_vswitch!(id, cancellation_date)
        perform_delete "/vswitch/#{id}",
                       :query => { :cancellation_date => cancellation_date }
      end

      # adds one or more servers to a vSwitch
      def add_vswitch_servers!(id, servers)
        perform_post "/vswitch/#{id}/server", :query => { :server => Array(servers) }
      end

      # removes one or more servers from a vSwitch
      def remove_vswitch_servers!(id, servers)
        perform_delete "/vswitch/#{id}/server", :query => { :server => Array(servers) }
      end
    end
  end
end
