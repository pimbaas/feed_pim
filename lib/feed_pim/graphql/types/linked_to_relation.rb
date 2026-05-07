# frozen_string_literal: true

module FeedPim
  module GraphQL
    module Types
      LinkedToRelation = Data.define(:id, :name, :count_enabled, :sort_no, :products)
    end
  end
end
