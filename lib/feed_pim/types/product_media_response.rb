# frozen_string_literal: true

module FeedPim
  module Types
    # `media` is a `ProductMediaInfo`. The `roles` array holds string ids.
    ProductMedia = Data.define(:roles, :media)
  end
end
