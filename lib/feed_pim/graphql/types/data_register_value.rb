# frozen_string_literal: true

module FeedPim
  module GraphQL
    module Types
      # A data-register selection on an attribute value. Replaced the flat
      # dataRegisterValueId/Ids/Key/Keys scalars in the mid-2026 schema.
      DataRegisterValue = Data.define(:id, :name, :key)
    end
  end
end
