# frozen_string_literal: true

module FeedPim
  module Types
    StructureNode = Data.define(:id, :parent_id, :name, :sort_no, :import_code)
  end
end
