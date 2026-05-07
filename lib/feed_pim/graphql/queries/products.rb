# frozen_string_literal: true

module FeedPim
  module GraphQL
    module Queries
      # Typed helper for the single root `products` query.
      #
      # By default fetches every Product field (the same query as 1.1.0). Pass
      # `select:` to prune the top-level field list, or `fields:` to provide a
      # raw GraphQL content body for full control over per-field args and
      # nested selections.
      #
      # @example Default — full Product
      #   client.graphql.products.search(
      #     search: { head: { product_no: "1" } },
      #     sort: [{ property: "productNo", direction: :asc }],
      #     page: 0, size: 50
      #   )
      #
      # @example Top-level pruning
      #   client.graphql.products.search(
      #     search: { ... }, page: 0, size: 50,
      #     select: %i[id product_no name attributes]
      #   )
      #
      # @example Raw selection (per-field args, custom nested fields)
      #   client.graphql.products.search(
      #     search: { ... }, page: 0, size: 50,
      #     fields: <<~GQL
      #       id productNo
      #       attributes(attributeIds: ["#{nobb_uuid}"]) {
      #         id value { longValue }
      #       }
      #     GQL
      #   )
      class Products
        def initialize(client)
          @client = client
        end

        # @param search [Hash, nil] a `ProductSearchInput` value
        # @param sort [Array<Hash>, nil] zero or more `ProductSortInput` values
        # @param page [Integer]
        # @param size [Integer]
        # @param select [Array<Symbol>, nil] subset of {Fragments::FULL_PRODUCT}
        # @param fields [String, nil] raw GraphQL `content { ... }` body
        # @return [FeedPim::GraphQL::Types::ProductPage]
        def search(search: nil, sort: nil, page: 0, size: 50, select: nil, fields: nil)
          variables = { "page" => page, "size" => size }
          variables["productSearch"] = camelize(search) if search
          variables["sort"] = Array(sort).map { |s| camelize(s) } if sort

          data = @client.execute(build_query(select: select, fields: fields), variables: variables)
          Decoders.decode_product_page(data["products"])
        end

        # Iterate every product across all pages. Returns an Enumerator when
        # called without a block. All `search` keyword arguments are accepted.
        def each(search: nil, sort: nil, size: 200, select: nil, fields: nil, &)
          enum = Enumerator.new do |y|
            page = 0
            loop do
              result = search(search: search, sort: sort, page: page, size: size,
                              select: select, fields: fields)
              result.content.each { |p| y << p }
              break if result.last?

              page += 1
            end
          end
          block_given? ? enum.each(&) : enum
        end

        private

        # Recursively prepares a GraphQL variable value:
        # - Hash keys snake_case → camelCase
        # - Symbol values → upcased String (so `:eq` becomes `"EQ"`).
        def camelize(value)
          case value
          when Hash
            value.each_with_object({}) do |(k, v), out|
              out[Resources::Base.camel_case(k.to_s)] = camelize(v)
            end
          when Array  then value.map { |v| camelize(v) }
          when Symbol then value.to_s.upcase
          else             value
          end
        end

        # @return [String] the cached query for the requested selection.
        def build_query(select:, fields:)
          if fields
            wrap_query(fields)
          elsif select
            @select_cache ||= {}
            key = select.sort.freeze
            @select_cache[key] ||= wrap_query(Fragments.render(select))
          else
            FULL_QUERY
          end
        end

        # Wraps a content body in the standard products() envelope with the
        # ProductPage page metadata (pageNumber/pageSize/totalElements/totalPages).
        def wrap_query(content_body)
          <<~GQL
            query FeedPimProducts(
              $productSearch: ProductSearchInput,
              $sort: [ProductSortInput!],
              $page: Int,
              $size: Int
            ) {
              products(productSearch: $productSearch, sort: $sort, page: $page, size: $size) {
                pageNumber pageSize totalElements totalPages
                content {
                  #{content_body}
                }
              }
            }
          GQL
        end

        # Pre-rendered full-Product query (preserves 1.1.0 behavior exactly).
        FULL_QUERY = <<~GQL.freeze
          query FeedPimProducts(
            $productSearch: ProductSearchInput,
            $sort: [ProductSortInput!],
            $page: Int,
            $size: Int
          ) {
            products(productSearch: $productSearch, sort: $sort, page: $page, size: $size) {
              pageNumber pageSize totalElements totalPages
              content {
                #{Fragments.render(Fragments::FULL_PRODUCT)}
              }
            }
          }
        GQL
        private_constant :FULL_QUERY
      end
    end
  end
end
