module Hetzner
  class API
    module Key
      # returns all SSH keys of the account
      def keys?
        perform_get "/key"
      end

      # returns a specific SSH key by fingerprint
      def key?(fingerprint)
        perform_get "/key/#{fingerprint}"
      end

      # adds a new SSH key
      def add_key!(name, data)
        perform_post "/key", :query => { :name => name, :data => data }
      end

      # updates the name of an SSH key
      def update_key!(fingerprint, name)
        perform_post "/key/#{fingerprint}", :query => { :name => name }
      end

      # deletes an SSH key
      def delete_key!(fingerprint)
        perform_delete "/key/#{fingerprint}"
      end
    end
  end
end
