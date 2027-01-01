# frozen_string_literal: true

module FeedPim
  module Types
    EntityAttribute = Data.define(
      :attribute_id,
      :data_type,
      :range,
      :value,
      :modified_time
    )
  end
end
