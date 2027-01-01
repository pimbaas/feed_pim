# frozen_string_literal: true

module FeedPim
  module Types
    ProductStatus = Data.define(
      :id,
      :name,
      :description,
      :sort_no,
      :default,
      :active
    ) do
      # Renamed to `default` in the API; removed in 2.0.0.
      def default_status = default
    end
  end
end
