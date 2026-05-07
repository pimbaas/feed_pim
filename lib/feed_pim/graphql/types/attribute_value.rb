# frozen_string_literal: true

module FeedPim
  module GraphQL
    module Types
      # The value side of a per-product attribute. Exactly one field is
      # populated depending on the attribute's data type.
      AttributeValue = Data.define(
        :long_value,
        :long_range,
        :float_value,
        :float_range,
        :date_value,
        :date_range,
        :boolean_value,
        :text_value,
        :uni_text_value,
        :data_register_value_id,
        :data_register_value_ids,
        :data_register_value_key,
        :data_register_value_keys
      )
    end
  end
end
