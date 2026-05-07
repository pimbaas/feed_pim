# frozen_string_literal: true

module FeedPim
  module GraphQL
    module Types
      ProductEtimClass = Data.define(:version, :class_id, :name, :features)
    end
  end
end
