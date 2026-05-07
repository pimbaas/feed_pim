# frozen_string_literal: true

module FeedPim
  module Types
    Structure = Data.define(
      :id,
      :name,
      :type,
      :dpi,
      :include_crop_mark,
      :crop_mark_width,
      :crop_mark_height,
      :product_duplicate_restriction
    )
  end
end
