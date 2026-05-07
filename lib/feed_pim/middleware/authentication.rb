# frozen_string_literal: true

module FeedPim
  module Middleware
    # Faraday middleware that injects `Authorization: Bearer <token>`. When the
    # inner stack raises `FeedPim::AuthenticationError` (mapped by ErrorMapper
    # from a 401), this middleware refreshes the token (if the authenticator
    # supports refresh) and retries the request exactly once.
    #
    # Sits *outside* the `ErrorMapper` middleware in the stack so it can rescue
    # the mapped exception before it bubbles up to the caller.
    class Authentication < Faraday::Middleware
      def initialize(app, authenticator:)
        super(app)
        @authenticator = authenticator
      end

      def call(env)
        env.request_headers["Authorization"] = "Bearer #{@authenticator.token}"
        attempt(env, allow_refresh: @authenticator.refreshable?)
      end

      private

      def attempt(env, allow_refresh:)
        @app.call(env)
      rescue FeedPim::AuthenticationError
        raise unless allow_refresh

        new_token = @authenticator.refresh!
        raise if new_token.nil?

        env.request_headers["Authorization"] = "Bearer #{new_token}"
        attempt(env, allow_refresh: false)
      end
    end
  end
end

Faraday::Request.register_middleware(feed_pim_authentication: FeedPim::Middleware::Authentication)
