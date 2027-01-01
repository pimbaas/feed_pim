# frozen_string_literal: true

module FeedPim
  module Middleware
    # Faraday middleware that raises network failures as the gem's own errors, so
    # that `rescue FeedPim::Error` covers them. The Faraday error is the `#cause`.
    #
    # Sits outermost, because the retry middleware matches on Faraday's classes.
    class NetworkErrors < Faraday::Middleware
      def call(env)
        @app.call(env)
      rescue Faraday::TimeoutError => e
        raise FeedPim::TimeoutError, e.message
      rescue Faraday::ConnectionFailed, Faraday::SSLError => e
        raise FeedPim::ConnectionError, e.message
      end
    end
  end
end

Faraday::Request.register_middleware(feed_pim_network_errors: FeedPim::Middleware::NetworkErrors)
