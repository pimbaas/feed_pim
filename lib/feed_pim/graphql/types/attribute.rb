# frozen_string_literal: true

module FeedPim
  module GraphQL
    module Types
      # A per-product attribute value. Distinct from REST `Types::Attribute`,
      # which represents an attribute *definition*. The two namespaces don't
      # collide because GraphQL types live under `FeedPim::GraphQL::Types::*`.
      Attribute = Data.define(
        :id,
        :data_type,
        :range,
        :value,
        :modified_time,
        :inherited
      )
    end
  end
end
