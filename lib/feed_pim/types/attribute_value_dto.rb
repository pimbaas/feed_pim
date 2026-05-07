# frozen_string_literal: true

module FeedPim
  module Types
    # The value side of a product attribute. Exactly one field is populated
    # depending on the attribute's data type.
    AttributeValueDto = Data.define(
      :integer,
      :integer_range,
      :decimal,
      :decimal_range,
      :date,
      :date_range,
      :text,
      :universal_text,
      :boolean,
      :data_register_line_key,
      :data_register_line_keys
    )
  end
end
