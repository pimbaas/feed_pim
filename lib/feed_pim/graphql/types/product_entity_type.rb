# frozen_string_literal: true

module FeedPim
  module GraphQL
    module Types
      ProductEntityType = Data.define(:entity_type_id, :name, :sort_no, :inherited, :entities)
    end
  end
end
