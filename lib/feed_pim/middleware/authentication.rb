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
        # Faraday keeps the answer where the request body was.
        body = env[:body]
        send_with(token_for(env) { @authenticator.token }, env)
      rescue FeedPim::AuthenticationError
        raise unless @authenticator.refreshable? && env.status == 401

        new_token = token_for(env) { @authenticator.refresh! }
        raise if new_token.nil?

        env[:body] = body
        send_with(new_token, env)
      end

      private

      def send_with(token, env)
        env.request_headers["Authorization"] = "Bearer #{token}"
        @app.call(env)
      end

      # Hands the token server's Retry-After to the retry middleware, which reads it from env.
      def token_for(env)
        yield
      rescue FeedPim::TooManyRequestsError, FeedPim::ServiceUnavailableError => e
        env.response_headers = Faraday::Utils::Headers.new("Retry-After" => e.retry_after.to_s) if e.retry_after
        raise
      end
    end
  end
end

Faraday::Request.register_middleware(feed_pim_authentication: FeedPim::Middleware::Authentication)
