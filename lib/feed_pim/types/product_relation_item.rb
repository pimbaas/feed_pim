# frozen_string_literal: true

module FeedPim
  module Types
    ProductRelation = Data.define(:target_product_id, :quantity, :sort_no, :inherited)
  end
end
