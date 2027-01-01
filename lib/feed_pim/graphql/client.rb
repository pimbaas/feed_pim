# frozen_string_literal: true

module FeedPim
  module GraphQL
    # Thin wrapper around the Feed PIM GraphQL endpoint. Reuses the same Faraday
    # connection (and thus auth, retry, and instrumentation middleware) as the
    # REST resources — so REST and GraphQL share token cache, headers, retries,
    # and notifications.
    #
    # GraphQL responses always return HTTP 200 even when the operation failed;
    # this client inspects the `errors` array in the response body and raises
    # {FeedPim::GraphQL::Error} when present.
    class Client
      ENDPOINT = "/graphql"

      def initialize(client)
        @client = client
      end

      # Execute a raw GraphQL query against `/api/graphql`.
      #
      # @param query [String] the GraphQL query/mutation document
      # @param variables [Hash, nil] variable values keyed by GraphQL variable name
      # @param operation_name [String, nil] the named operation to run
      # @return [Hash] the `data` portion of the response (parsed Hash)
      # @raise [FeedPim::GraphQL::Error] when the response includes an `errors` array
      # @raise [FeedPim::InvalidResponseError] when the response is not a JSON object
      def execute(query, variables: nil, operation_name: nil)
        body = { query: query }
        body[:variables] = variables if variables
        body[:operationName] = operation_name if operation_name

        path = "#{@client.config.api_path}#{ENDPOINT}"
        response = @client.connection.post(path) do |req|
          req.body = body
          req.options.context = { read_only: !query.match?(/^\s*mutation\b/) }
        end
        parsed = response.body
        unless parsed.is_a?(Hash)
          raise FeedPim::InvalidResponseError.new(status_code: response.status, response_body: parsed)
        end

        errors = parsed["errors"] || parsed[:errors]
        if errors.is_a?(Array) && errors.any?
          message = errors.first["message"] || errors.first[:message] || "GraphQL error"
          raise FeedPim::GraphQL::Error.new(message,
                                            graphql_errors: errors,
                                            data: parsed["data"] || parsed[:data])
        end
        parsed["data"] || parsed[:data] || {}
      end

      # @return [FeedPim::GraphQL::Queries::Products]
      def products
        @products ||= Queries::Products.new(self)
      end
    end
  end
end
