# frozen_string_literal: true

module FeedPim
  module Auth
    # Static bearer token. `#refresh!` is a no-op — the caller is responsible
    # for rotating the token externally.
    class StaticToken
      include Authenticator

      def initialize(token)
        raise ArgumentError, "token must be present" if token.nil? || token.empty?

        @token = token
      end

      attr_reader :token

      def refresh! = @token
    end
  end
end
