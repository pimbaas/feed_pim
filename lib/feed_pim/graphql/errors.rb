# frozen_string_literal: true

module FeedPim
  module GraphQL
    # Raised when the GraphQL endpoint returns HTTP 200 but with an `errors`
    # array. `#graphql_errors` is the raw error array; `#data` is whatever
    # partial data the server returned alongside the errors (or nil).
    class Error < FeedPim::Error
      attr_reader :graphql_errors, :data

      def initialize(message, graphql_errors:, data: nil)
        super(message)
        @graphql_errors = graphql_errors
        @data = data
      end
    end
  end
end
