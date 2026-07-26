# frozen_string_literal: true

module FeedPim
  module GraphQL
    module Types
      # The mid-2026 schema moved the dimension/unit fields off the packaging
      # object (they surface as regular attributes instead).
      ProductPackaging = Data.define(
        :id,
        :packaging_id,
        :packaging_name,
        :name,
        :gtin,
        :modified_time,
        :attributes
      )
    end
  end
end
