# frozen_string_literal: true

module FeedPim
  module GraphQL
    module Types
      RelatedProductRelation = Data.define(:product, :quantity, :sort_no)
    end
  end
end
