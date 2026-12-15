module Hetzner
  class API
    module Boot
      module Rescue
        # enables the rescue systm for given IP address/server using <em>os</em> (operating system) and <em>arch</em> (architecture)
        #
        # see <em>boot?</em> method to query the API for available options
        #
        # defaults to 64bit Linux
        def enable_rescue!(ip, os = 'linux', arch = '64', options = {})
          query = options.merge(:os => os, :arch => arch)
          perform_post "/boot/#{ip}/rescue", :query => query
        end

        # queries data of the last rescue activation
        def boot_rescue_last?(ip)
          perform_get "/boot/#{ip}/rescue/last"
        end
        
        # disables the rescue system for a given IP address/server
        def disable_rescue!(ip)
          perform_delete "/boot/#{ip}/rescue"
        end
      end
    end
  end
end