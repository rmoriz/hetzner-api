module Hetzner
  class API
    module Boot
      module Linux
        def boot_linux?(ip)
          path = "/boot/#{ip}/linux"
          perform_get path
        end

        def boot_linux!(ip, dist, arch, lang, options = {})
          path = "/boot/#{ip}/linux"
          query = options.merge(:dist => dist, :arch => arch, :lang => lang)
          perform_post path, :query => query
        end

        def boot_linux_last?(ip)
          perform_get "/boot/#{ip}/linux/last"
        end

        def disable_boot_linux!(ip)
          path = "/boot/#{ip}/linux"
          perform_delete path
        end
      end
    end
  end
end
