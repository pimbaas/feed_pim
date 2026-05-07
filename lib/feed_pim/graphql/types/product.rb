# frozen_string_literal: true

module FeedPim
  module GraphQL
    module Types
      Product = Data.define(
        :id,
        :product_no,
        :alt_product_no,
        :modified_time,
        :name,
        :alternative_name,
        :product_status,
        :product_type,
        :attributes,
        :entity_types,
        :etim,
        :relations,
        :linked_to,
        :packaging,
        :media,
        :deleted,
        :base,
        :base_product_id,
        :base_product_no
      )
    end
  end
end
