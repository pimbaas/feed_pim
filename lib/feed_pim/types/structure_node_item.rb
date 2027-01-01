# frozen_string_literal: true

module FeedPim
  module Types
    StructureNodeItem = Data.define(:id, :parent_id, :name, :level, :sort_no, :modified_time)
  end
end
