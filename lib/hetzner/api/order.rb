module Hetzner
  class API
    module Order
      # lists standard server products, optionally filtered
      def order_server_products?(options = {})
        path = "/order/server/product"
        options.empty? ? perform_get(path) : perform_get(path, :query => options)
      end

      # queries a specific standard server product
      def order_server_product?(product_id)
        perform_get "/order/server/product/#{product_id}"
      end

      # lists standard server order transactions
      def server_orders?
        perform_get "/order/server/transaction"
      end

      # queries a specific standard server order transaction
      def server_order?(transaction_id)
        perform_get "/order/server/transaction/#{transaction_id}"
      end

      # orders a new standard server
      def order_server!(options = {})
        perform_post "/order/server/transaction", :query => options
      end

      # lists server market products
      def server_market_products?
        perform_get "/order/server_market/product"
      end

      # queries a specific server market product
      def server_market_product?(product_id)
        perform_get "/order/server_market/product/#{product_id}"
      end

      # lists server market order transactions
      def server_market_orders?
        perform_get "/order/server_market/transaction"
      end

      # queries a specific server market order transaction
      def server_market_order?(transaction_id)
        perform_get "/order/server_market/transaction/#{transaction_id}"
      end

      # orders a server from the server market
      def order_server_market!(options = {})
        perform_post "/order/server_market/transaction", :query => options
      end

      # lists addon products available for a server
      def server_addon_products?(server_number)
        perform_get "/order/server_addon/#{server_number}/product"
      end

      # lists addon order transactions
      def server_addon_orders?
        perform_get "/order/server_addon/transaction"
      end

      # queries a specific addon order transaction
      def server_addon_order?(transaction_id)
        perform_get "/order/server_addon/transaction/#{transaction_id}"
      end

      # orders an addon for a server
      def order_server_addon!(options = {})
        perform_post "/order/server_addon/transaction", :query => options
      end

      # queries the account currency
      def order_currency?
        perform_get "/order/currency"
      end
    end
  end
end
