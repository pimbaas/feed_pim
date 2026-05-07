# frozen_string_literal: true

module FeedPim
  module GraphQL
    module Queries
      # Typed helper for the single root `products` query. Builds a fixed
      # full-Product GraphQL query (every field in the spec, recursively),
      # passes filters through as variables, and decodes results into typed
      # `Types::*` objects.
      #
      # Selective field fetching, fragments, and custom variables are
      # intentionally out of scope here — drop down to
      # {FeedPim::GraphQL::Client#execute} for those (Phase 2 will introduce a
      # typed selector API).
      class Products
        # Search products. Snake_case kwargs are camelCased on the wire to
        # match the GraphQL schema. Enum values may be passed as Symbol or
        # String — they're upcased and emitted as bare GraphQL enum tokens.
        #
        # @param search [Hash, nil] a `ProductSearchInput` value
        # @param sort [Array<Hash>, nil] zero or more `ProductSortInput` values
        # @param page [Integer]
        # @param size [Integer]
        # @return [FeedPim::GraphQL::Types::ProductPage]
        def initialize(client)
          @client = client
        end

        def search(search: nil, sort: nil, page: 0, size: 50)
          variables = {
            "page" => page,
            "size" => size
          }
          variables["productSearch"] = camelize(search) if search
          variables["sort"] = Array(sort).map { |s| camelize(s) } if sort

          data = @client.execute(QUERY, variables: variables)
          Decoders.decode_product_page(data["products"])
        end

        # Iterate every product across all pages. Returns an Enumerator when
        # called without a block.
        def each(search: nil, sort: nil, size: 200, &block)
          return to_enum(:each, search: search, sort: sort, size: size) unless block_given?

          page = 0
          loop do
            result = search(search: search, sort: sort, page: page, size: size)
            result.content.each(&block)
            break if result.last?

            page += 1
          end
        end

        private

        # Recursively prepares a GraphQL variable value:
        # - Hash keys snake_case → camelCase
        # - Symbol values → upcased String (so `:eq` becomes `"EQ"`, matching
        #   GraphQL enum tokens). All enum values in this schema are uppercase.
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

        # The single canonical query: full Product, full Page envelope.
        # Variables: $productSearch, $sort, $page, $size.
        QUERY = <<~GQL
          query FeedPimProducts(
            $productSearch: ProductSearchInput,
            $sort: [ProductSortInput!],
            $page: Int,
            $size: Int
          ) {
            products(productSearch: $productSearch, sort: $sort, page: $page, size: $size) {
              pageNumber
              pageSize
              totalElements
              totalPages
              content {
                id
                productNo
                altProductNo
                modifiedTime
                deleted
                base
                baseProductId
                baseProductNo
                name { languageCode value }
                alternativeName { languageCode value }
                productStatus { id code active name { languageCode value } }
                productType { code name { languageCode value } }
                attributes {
                  id
                  dataType
                  range
                  modifiedTime
                  inherited { inheritedLanguages inheritedValue }
                  value {
                    longValue
                    longRange { from to }
                    floatValue
                    floatRange { from to }
                    dateValue
                    dateRange { from to }
                    booleanValue
                    textValue { languageCode value }
                    uniTextValue
                    dataRegisterValueId
                    dataRegisterValueIds
                    dataRegisterValueKey
                    dataRegisterValueKeys
                  }
                }
                entityTypes {
                  entityTypeId
                  name { languageCode value }
                  sortNo
                  inherited
                  entities { id name { languageCode value } sortNo }
                }
                etim {
                  version
                  classId
                  name { languageCode value }
                  features {
                    featureId
                    name { languageCode value }
                    valueType
                    sortNo
                    value {
                      alphaNumericValueId
                      alphaNumericValueName { languageCode value }
                      booleanValue
                      numericValue
                      rangeValue { from to }
                    }
                  }
                }
                relations {
                  id
                  name { languageCode value }
                  countEnabled
                  sortNo
                  inherited
                  products {
                    quantity
                    sortNo
                    product { id productNo name { languageCode value } }
                  }
                }
                linkedTo {
                  id
                  name { languageCode value }
                  countEnabled
                  sortNo
                  products {
                    quantity
                    sortNo
                    product { id productNo name { languageCode value } }
                  }
                }
                packaging {
                  id
                  packagingId
                  packagingName
                  packagingType
                  name { languageCode value }
                  gtin
                  consistsOfCount
                  consistsOfUnit
                  unit
                  deliverable
                  height
                  length
                  width
                  volume
                  weight
                  stocked
                  modifiedTime
                  attributes {
                    id
                    dataType
                    range
                    modifiedTime
                    value {
                      longValue
                      longRange { from to }
                      floatValue
                      floatRange { from to }
                      dateValue
                      dateRange { from to }
                      booleanValue
                      textValue { languageCode value }
                      uniTextValue
                      dataRegisterValueId
                      dataRegisterValueIds
                      dataRegisterValueKey
                      dataRegisterValueKeys
                    }
                  }
                }
                media {
                  id
                  mediaId
                  sortNo
                  mediaType
                  fileName
                  checksum
                  sourceId
                  modifiedTime
                  description
                  publicUrl
                  alternativeText { languageCode value }
                  mediaRoles { id code }
                }
              }
            }
          }
        GQL
        private_constant :QUERY
      end
    end
  end
end
