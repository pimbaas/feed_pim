# frozen_string_literal: true

module FeedPim
  module GraphQL
    module Types
      PackagingAttribute = Data.define(:id, :data_type, :range, :value, :modified_time)
    end
  end
end
