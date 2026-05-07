# frozen_string_literal: true

module FeedPim
  module GraphQL
    module Types
      ProductEtimFeature = Data.define(:feature_id, :name, :value_type, :sort_no, :value)
    end
  end
end
