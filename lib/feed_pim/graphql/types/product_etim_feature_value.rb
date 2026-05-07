# frozen_string_literal: true

module FeedPim
  module GraphQL
    module Types
      ProductEtimFeatureValue = Data.define(
        :alpha_numeric_value_id,
        :alpha_numeric_value_name,
        :boolean_value,
        :numeric_value,
        :range_value
      )
    end
  end
end
