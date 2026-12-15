module Hetzner
  class API
    module Firewall
      # queries the firewall configuration of a server
      def firewall?(server_id)
        perform_get "/firewall/#{server_id}"
      end

      # applies a new firewall configuration to a server
      def update_firewall!(server_id, options = {})
        perform_post "/firewall/#{server_id}", :query => encode_nested_params(options)
      end

      # clears the firewall configuration of a server
      def delete_firewall!(server_id)
        perform_delete "/firewall/#{server_id}"
      end

      # lists available firewall templates
      def firewall_templates?
        perform_get "/firewall/template"
      end

      # queries a specific firewall template
      def firewall_template?(template_id)
        perform_get "/firewall/template/#{template_id}"
      end

      # creates a firewall template
      def create_firewall_template!(options = {})
        perform_post "/firewall/template", :query => encode_nested_params(options)
      end

      # updates a firewall template
      def update_firewall_template!(template_id, options = {})
        perform_post "/firewall/template/#{template_id}",
                     :query => encode_nested_params(options)
      end

      # deletes a firewall template
      def delete_firewall_template!(template_id)
        perform_delete "/firewall/template/#{template_id}"
      end
    end
  end
end
