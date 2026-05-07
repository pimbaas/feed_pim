# frozen_string_literal: true

module FeedPim
  module Types
    # `lca_results` is an Array of `ProductEpdLcaResult`.
    ProductEpd = Data.define(:uuid, :version, :publication_date, :expiration_year, :lca_results)
  end
end
