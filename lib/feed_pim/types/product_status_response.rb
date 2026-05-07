# frozen_string_literal: true

module FeedPim
  module Types
    ProductStatus = Data.define(
      :id,
      :name,
      :description,
      :sort_no,
      :default_status,
      :active
    )
  end
end
