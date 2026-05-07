# frozen_string_literal: true

module FeedPim
  module Auth
    # OAuth 2.0 client-credentials authenticator with thread-safe in-memory
    # token caching and a 30-second expiry buffer.
    #
    # Uses a short-lived Faraday connection with no auth middleware to fetch
    # tokens. Tokens are returned to the caller via `#token`; concurrent
    # callers serialize on a mutex so only one HTTP request is in flight at
    # a time during a refresh.
    class ClientCredentials
      include Authenticator

      TOKEN_EXPIRY_BUFFER = 30
      GRANT_TYPE = "client_credentials"

      def initialize(client_id:, client_secret:, token_url:, scope: nil, faraday_adapter: nil)
        @client_id = client_id
        @client_secret = client_secret
        @token_url = token_url
        @scope = scope
        @faraday_adapter = faraday_adapter
        @token = nil
        @expires_at = nil
        @mutex = Mutex.new
      end

      def token
        return @token if valid?

        @mutex.synchronize { fetch! unless valid? }
        @token
      end

      def refresh!
        @mutex.synchronize { fetch! }
        @token
      end

      def valid?
        @token && @expires_at && Time.now < @expires_at
      end

      def refreshable? = true

      private

      def fetch!
        params = { "grant_type" => GRANT_TYPE, "client_id" => @client_id, "client_secret" => @client_secret }
        params["scope"] = @scope if @scope

        response = connection.post(@token_url, params)
        handle(response)
      end

      def handle(response)
        unless response.status == 200
          raise AuthenticationError.new(
            "Failed to fetch OAuth token: #{response.status}",
            status_code: response.status,
            response_body: response.body
          )
        end

        body = response.body.is_a?(Hash) ? response.body : JSON.parse(response.body)
        @token = body["access_token"] || body[:access_token]
        raise AuthenticationError.new("Token response missing access_token", response_body: body) unless @token

        expires_in = (body["expires_in"] || body[:expires_in] || 3600).to_i
        @expires_at = Time.now + expires_in - TOKEN_EXPIRY_BUFFER
      end

      def connection
        @connection ||= Faraday.new do |f|
          f.request :url_encoded
          f.response :json, content_type: /json/
          f.options.open_timeout = 10
          f.options.read_timeout = 10
          f.options.write_timeout = 10
          f.adapter(*Array(@faraday_adapter || Faraday.default_adapter))
        end
      end
    end
  end
end
