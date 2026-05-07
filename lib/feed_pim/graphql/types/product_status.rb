# frozen_string_literal: true

module FeedPim
  module GraphQL
    module Types
      ProductStatus = Data.define(:id, :code, :active, :name)
    end
  end
end
