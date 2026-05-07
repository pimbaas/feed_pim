# frozen_string_literal: true

module FeedPim
  module Types
    ProductVariant = Data.define(:variant_product_id, :product_no, :name, :sort_no)
  end
end
