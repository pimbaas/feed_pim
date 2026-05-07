# frozen_string_literal: true

module FeedPim
  module Types
    # Nested fields:
    # - `value`: `ProductEtimFeatureValue` (or nil)
    # - `feature_group`: `ProductEtimFeatureGroup` (or nil)
    # - `values`: array of `ProductEtimFeatureValueOption`
    ProductEtimFeature = Data.define(
      :feature_id,
      :name,
      :feature_type,
      :value,
      :inherited,
      :unit,
      :abbreviation,
      :sort_no,
      :feature_group,
      :values
    )
  end
end
