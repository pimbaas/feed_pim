# frozen_string_literal: true

module FeedPim
  module Types
    ProductAttribute = Data.define(
      :attribute_id,
      :data_type,
      :range,
      :value,
      :inherited,
      :modified_time
    )
  end
end
