# frozen_string_literal: true

module FeedPim
  module GraphQL
    module Types
      # GraphQL `ProductRelation` is the relation *type* for a given product,
      # with the actual related products embedded under `products`. Distinct
      # from REST `Types::ProductRelation`, which is a single product-to-product
      # link (target_product_id, quantity, sort_no, inherited).
      ProductRelation = Data.define(:id, :name, :count_enabled, :sort_no, :inherited, :products)
    end
  end
end
