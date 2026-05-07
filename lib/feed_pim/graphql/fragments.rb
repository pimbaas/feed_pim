# frozen_string_literal: true

module FeedPim
  module GraphQL
    # Reusable GraphQL selection fragments for the Product type. Each constant
    # is a String containing the fields for one top-level Product attribute,
    # exactly as it appears inside `content { ... }`.
    #
    # Two ways to use them:
    #
    # 1. Top-level pruning via `Queries::Products#search(select: [...])` —
    #    the gem assembles a query from these fragments based on the Symbol
    #    list you provide. This is the 80% case.
    #
    # 2. Custom selection via `search(fields: ...)` — pass a raw String
    #    containing your full content body. Compose from these constants
    #    (`Fragments::ID + Fragments::ATTRIBUTES`) or write your own.
    #
    # @example Light fetch (just identity + name)
    #   client.graphql.products.search(
    #     search: { ... }, page: 0, size: 100,
    #     select: %i[id product_no name]
    #   )
    #
    # @example Custom selection with subfield args
    #   nobb_uuid = "..."
    #   client.graphql.products.search(
    #     search: { ... }, page: 0, size: 100,
    #     fields: <<~GQL
    #       id productNo
    #       attributes(attributeIds: ["#{nobb_uuid}"]) {
    #         id value { longValue }
    #       }
    #     GQL
    #   )
    module Fragments
      ID = "id"
      PRODUCT_NO = "productNo"
      ALT_PRODUCT_NO = "altProductNo"
      MODIFIED_TIME = "modifiedTime"
      DELETED = "deleted"
      BASE = "base"
      BASE_PRODUCT_ID = "baseProductId"
      BASE_PRODUCT_NO = "baseProductNo"

      NAME = "name { languageCode value }"
      ALTERNATIVE_NAME = "alternativeName { languageCode value }"

      PRODUCT_STATUS = <<~GQL.strip
        productStatus { id code active name { languageCode value } }
      GQL

      PRODUCT_TYPE = <<~GQL.strip
        productType { code name { languageCode value } }
      GQL

      ATTRIBUTE_VALUE = <<~GQL.strip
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
      GQL

      ATTRIBUTES = <<~GQL.strip
        attributes {
          id
          dataType
          range
          modifiedTime
          inherited { inheritedLanguages inheritedValue }
          #{ATTRIBUTE_VALUE}
        }
      GQL

      ENTITY_TYPES = <<~GQL.strip
        entityTypes {
          entityTypeId
          name { languageCode value }
          sortNo
          inherited
          entities { id name { languageCode value } sortNo }
        }
      GQL

      ETIM = <<~GQL.strip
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
      GQL

      RELATIONS = <<~GQL.strip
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
      GQL

      LINKED_TO = <<~GQL.strip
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
      GQL

      PACKAGING = <<~GQL.strip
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
            #{ATTRIBUTE_VALUE}
          }
        }
      GQL

      MEDIA = <<~GQL.strip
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
      GQL

      # Maps every top-level `Product` field name (snake_case Symbol, matching
      # `Types::Product` members) to its rendered fragment String. The order
      # here is the canonical order used in the assembled query.
      PRODUCT_FIELD_MAP = {
        id: ID,
        product_no: PRODUCT_NO,
        alt_product_no: ALT_PRODUCT_NO,
        modified_time: MODIFIED_TIME,
        deleted: DELETED,
        base: BASE,
        base_product_id: BASE_PRODUCT_ID,
        base_product_no: BASE_PRODUCT_NO,
        name: NAME,
        alternative_name: ALTERNATIVE_NAME,
        product_status: PRODUCT_STATUS,
        product_type: PRODUCT_TYPE,
        attributes: ATTRIBUTES,
        entity_types: ENTITY_TYPES,
        etim: ETIM,
        relations: RELATIONS,
        linked_to: LINKED_TO,
        packaging: PACKAGING,
        media: MEDIA
      }.freeze

      # Convenience preset: identity + display name.
      LIGHT_PRODUCT = %i[id product_no name].freeze

      # Convenience preset: every top-level field — equivalent to passing nil.
      FULL_PRODUCT = PRODUCT_FIELD_MAP.keys.freeze

      # Render the `content { ... }` body for a list of top-level field names.
      # @param fields [Array<Symbol>] subset of `PRODUCT_FIELD_MAP.keys`
      # @raise [ArgumentError] when an unknown field is requested
      # @return [String]
      def self.render(fields)
        unknown = fields - PRODUCT_FIELD_MAP.keys
        raise ArgumentError, "Unknown fields: #{unknown.join(", ")}" if unknown.any?

        fields.map { |f| PRODUCT_FIELD_MAP.fetch(f) }.join("\n")
      end
    end
  end
end
