# frozen_string_literal: true

module FeedPim
  module GraphQL
    module Types
      # The product *kind* / template. The PIM schema replaced its `code`
      # with `id` in mid-2026. Distinct from {Product#productHead} in REST v1.
      ProductHead = Data.define(:id, :name)
    end
  end
end
