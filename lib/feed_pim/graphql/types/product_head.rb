# frozen_string_literal: true

module FeedPim
  module GraphQL
    module Types
      # The product *kind* / template — its `code` matches the product template
      # code on the REST side. Distinct from {Product#productHead} in REST v1.
      ProductHead = Data.define(:code, :name)
    end
  end
end
