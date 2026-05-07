# frozen_string_literal: true

module FeedPim
  module Types
    # `modules` is an Array of `ProductEpdModuleValue`.
    ProductEpdLcaResult = Data.define(:uuid, :version, :description, :unit, :modules)
  end
end
