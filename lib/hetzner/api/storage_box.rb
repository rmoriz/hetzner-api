module Hetzner
  class API
    module StorageBox
      # lists Storage Boxes, optionally filtered
      def storage_boxes?(options = {})
        path = "/storagebox"
        options.empty? ? perform_get(path) : perform_get(path, :query => options)
      end

      # queries a specific Storage Box
      def storage_box?(id)
        perform_get "/storagebox/#{id}"
      end

      # updates a Storage Box
      def update_storage_box!(id, options = {})
        perform_post "/storagebox/#{id}", :query => options
      end

      # resets the Storage Box password, generating one when no password is given
      def reset_storage_box_password!(id, password = nil)
        path = "/storagebox/#{id}/password"
        password.nil? ? perform_post(path) : perform_post(path, :query => { :password => password })
      end

      # lists snapshots of a Storage Box
      def storage_box_snapshots?(id)
        perform_get "/storagebox/#{id}/snapshot"
      end

      # creates a snapshot of a Storage Box
      def create_storage_box_snapshot!(id)
        perform_post "/storagebox/#{id}/snapshot"
      end

      # deletes a snapshot
      def delete_storage_box_snapshot!(id, snapshot_name)
        perform_delete "/storagebox/#{id}/snapshot/#{snapshot_name}"
      end

      # reverts a Storage Box to a snapshot
      def revert_storage_box_snapshot!(id, snapshot_name)
        perform_post "/storagebox/#{id}/snapshot/#{snapshot_name}",
                     :query => { :revert => 'true' }
      end

      # sets the comment of a snapshot
      def comment_storage_box_snapshot!(id, snapshot_name, comment)
        perform_post "/storagebox/#{id}/snapshot/#{snapshot_name}/comment",
                     :query => { :comment => comment }
      end

      # queries the snapshot plan of a Storage Box
      def storage_box_snapshot_plan?(id)
        perform_get "/storagebox/#{id}/snapshotplan"
      end

      # updates the snapshot plan of a Storage Box
      def update_storage_box_snapshot_plan!(id, options = {})
        perform_post "/storagebox/#{id}/snapshotplan", :query => options
      end

      # lists subaccounts of a Storage Box
      def storage_box_subaccounts?(id)
        perform_get "/storagebox/#{id}/subaccount"
      end

      # creates a subaccount
      def create_storage_box_subaccount!(id, options = {})
        perform_post "/storagebox/#{id}/subaccount", :query => options
      end

      # updates a subaccount
      def update_storage_box_subaccount!(id, username, options = {})
        perform_put "/storagebox/#{id}/subaccount/#{username}", :query => options
      end

      # deletes a subaccount
      def delete_storage_box_subaccount!(id, username)
        perform_delete "/storagebox/#{id}/subaccount/#{username}"
      end

      # resets a subaccount password
      def reset_storage_box_subaccount_password!(id, username, password = nil)
        path = "/storagebox/#{id}/subaccount/#{username}/password"
        password.nil? ? perform_post(path) : perform_post(path, :query => { :password => password })
      end
    end
  end
end
