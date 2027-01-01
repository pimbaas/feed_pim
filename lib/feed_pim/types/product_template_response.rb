# frozen_string_literal: true

module FeedPim
  module Types
    ProductTemplate = Data.define(:id, :name, :default, :sort_no) do
      # Renamed to `default` in the API; removed in 2.0.0.
      def default_type = default
    end
  end
end
