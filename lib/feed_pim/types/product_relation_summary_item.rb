# frozen_string_literal: true

module FeedPim
  module Types
    ProductRelationSummaryItem = Data.define(:relation_type_id, :count, :inherited)
  end
end
