# frozen_string_literal: true

module FeedPim
  module Types
    ProductEpdVersion = Data.define(:uuid, :version, :publication_date, :expiration_year)
  end
end
