# frozen_string_literal: true

module FeedPim
  module Types
    # `etim_class` is a `ProductEtimClass`. Used by both the paginated list
    # endpoint and the get-by-version endpoint (the latter omits `version`).
    ProductEtimClassWithVersion = Data.define(:version, :etim_class, :inherited)
  end
end
