# frozen_string_literal: true

module FeedPim
  module Types
    # Exactly one of these fields is populated, depending on the feature type.
    # `range_value` (when present) is a `ProductEtimRangeValue`.
    ProductEtimFeatureValue = Data.define(
      :alpha_numeric_value_id,
      :alpha_numeric_value_name,
      :boolean_value,
      :numeric_value,
      :range_value
    )
  end
end
