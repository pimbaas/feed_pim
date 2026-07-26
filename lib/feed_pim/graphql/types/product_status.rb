# frozen_string_literal: true

module FeedPim
  module GraphQL
    module Types
      # `code` was removed from the PIM schema in mid-2026 (the status is
      # identified by `id` and displayed via `name`).
      ProductStatus = Data.define(:id, :active, :name)
    end
  end
end
