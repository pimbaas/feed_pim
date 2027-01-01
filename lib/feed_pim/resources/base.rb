# frozen_string_literal: true

module FeedPim
  module Resources
    # Shared base for every resource class. Provides:
    #
    # - `connection` (Faraday::Connection from the owning client)
    # - `request(method, path, ...)` for one-shot requests with optional decoding
    # - `paginate_through(list_method, ...)` for page-by-page iteration via Enumerator
    # - the `operation` macro that registers a method's OpenAPI operationId for
    #   the `rake api:coverage` diff
    # - key-style helpers (`camelize_keys` for outgoing bodies, `decode_data`
    #   for parsing camelCase JSON into snake_case `Data` instances)
    class Base
      class << self
        # Declare that the next-defined method implements a given operationId.
        # @param operation_id [Symbol, String] the OpenAPI operationId
        def operation(operation_id)
          @next_operation_id = operation_id.to_s
        end

        # @return [Hash{Symbol=>String}] map of method name to operationId
        def operations
          @operations ||= {}
        end

        def method_added(method_name)
          super
          return unless @next_operation_id

          operations[method_name.to_sym] = @next_operation_id
          @next_operation_id = nil
        end

        # Convert a snake_case identifier to lowerCamelCase.
        def camel_case(str)
          parts = str.to_s.split("_")
          ([parts.first] + parts[1..].map(&:capitalize)).join
        end

        # Convert a camelCase identifier to snake_case.
        def snake_case(str)
          str.to_s
             .gsub(/([a-z\d])([A-Z])/, '\1_\2')
             .gsub(/([A-Z]+)([A-Z][a-z])/, '\1_\2')
             .downcase
        end

        # Recursively convert a Hash/Array's keys from snake_case to camelCase.
        def camelize_keys(value)
          case value
          when Hash
            value.each_with_object({}) { |(k, v), out| out[camel_case(k.to_s)] = camelize_keys(v) }
          when Array
            value.map { |v| camelize_keys(v) }
          else
            value
          end
        end

        # Build a Data.define instance from a Hash with camelCase keys. Each
        # `Data` member name is converted to camelCase for the lookup. Pass
        # `decoders:` to transform individual fields (e.g. nested types):
        #
        #   Base.decode_data(Types::Foo, hash, decoders: {
        #     value: ->(v) { decode_value(v) },
        #     items: ->(v) { v.map { |x| decode_item(x) } }
        #   })
        def decode_data(data_class, hash, decoders: {})
          return nil if hash.nil?

          attrs = data_class.members.each_with_object({}) do |snake_key, out|
            camel_key = camel_case(snake_key.to_s)
            raw = pluck(hash, camel_key, camel_key.to_sym, snake_key.to_s, snake_key)
            out[snake_key] = decoders.key?(snake_key) ? decoders[snake_key].call(raw) : raw
          end
          data_class.new(**attrs)
        end

        # Return the value for the first matching key in `hash`. Treats `false`
        # and `nil` as legitimate values (unlike `||` chains).
        def pluck(hash, *keys)
          keys.each { |k| return hash[k] if hash.key?(k) }
          nil
        end
      end

      def initialize(client)
        @client = client
      end

      private

      attr_reader :client

      def connection
        @client.connection
      end

      # Perform a single request. Returns the parsed body — pass `decoder` to
      # transform it.
      #
      # @param method [Symbol] :get/:post/:put/:patch/:delete
      # @param path [String] path under the API base URL
      # @param params [Hash, nil]
      # @param body [Hash, nil] request body (Hash with snake_case keys; converted
      #   to camelCase JSON automatically)
      # @param decoder [Symbol, Proc, nil]
      def request(method, path, params: nil, body: nil, decoder: nil)
        encoded_body = body && Base.camelize_keys(body)
        encoded_params = params && Base.camelize_keys(params)
        full_path = "#{client.config.api_path}#{path}"
        response = connection.public_send(method, full_path) do |req|
          req.params.update(encoded_params) if encoded_params
          req.body = encoded_body if encoded_body
        end
        decode(present_body(method, response), decoder)
      end

      # An empty body is nil to the decoders, and never a valid answer to a read.
      def present_body(method, response)
        body = response.body
        return body unless body.nil? || body == ""
        raise FeedPim::InvalidResponseError.new("Empty response", status_code: response.status) if method == :get

        nil
      end

      def async_param(async) = async.nil? ? nil : { async: async }

      # Enumerate every item across all pages of a paginated endpoint.
      # `list_method` must accept `page:` and `size:` and return a `Types::Page`.
      def paginate_through(list_method, size: 100, **kwargs, &block)
        return to_enum(:paginate_through, list_method, size: size, **kwargs) unless block_given?

        page_index = 0
        loop do
          page = public_send(list_method, page: page_index, size: size, **kwargs)
          page.content.each(&block)
          break if page.last?

          page_index += 1
        end
      end

      def decode(value, decoder)
        return value if decoder.nil?

        decoder.is_a?(Symbol) ? send(decoder, value) : decoder.call(value)
      end

      # Decode a {content, totalElements, totalPages, size, number} hash into
      # a `Types::Page` whose `content` items are passed through `item_decoder`.
      def decode_page(body, item_decoder)
        return nil if body.nil?

        items = (body["content"] || body[:content] || []).map { |raw| send(item_decoder, raw) }
        FeedPim::Types::Page.new(
          content: items,
          total_elements: body["totalElements"] || body[:totalElements],
          total_pages: body["totalPages"] || body[:totalPages],
          size: body["size"] || body[:size],
          number: body["number"] || body[:number]
        )
      end
    end
  end
end
