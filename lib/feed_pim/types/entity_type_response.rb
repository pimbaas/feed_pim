# frozen_string_literal: true

module FeedPim
  module Types
    EntityType = Data.define(:id, :name, :sort_no, :single_value, :system_role, :modified_time)
  end
end
