# frozen_string_literal: true

module FeedPim
  module Auth
    # Common interface for authenticators. Concrete authenticators must respond
    # to `#token` (returns a current Bearer token, refreshing if necessary),
    # `#refresh!` (forces a refresh and returns the new token), and
    # `#refreshable?` (false for static tokens — used by the auth middleware
    # to decide whether to retry on 401).
    module Authenticator
      def token = raise NotImplementedError
      def refresh! = raise NotImplementedError
      def refreshable? = false
    end
  end
end
