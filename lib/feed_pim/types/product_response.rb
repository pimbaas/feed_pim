# frozen_string_literal: true

module FeedPim
  module Types
    Product = Data.define(
      :id,
      :product_no,
      :alt_product_no,
      :name,
      :description,
      :product_template_id,
      :product_status_id,
      :base_product_id,
      :type
    )
  end
end
