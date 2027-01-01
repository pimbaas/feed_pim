# frozen_string_literal: true

module FeedPim
  module Types
    Entity = Data.define(:id, :name, :sort_no, :entity_type_id, :modified_time)
  end
end
