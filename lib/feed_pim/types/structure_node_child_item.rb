# frozen_string_literal: true

module FeedPim
  module Types
    StructureNodeChildItem = Data.define(:id, :parent_id, :name, :sort_no, :node_type, :modified_time)
  end
end
