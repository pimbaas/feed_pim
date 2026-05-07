# frozen_string_literal: true

module FeedPim
  module GraphQL
    module Types
      ProductPackaging = Data.define(
        :id,
        :packaging_id,
        :packaging_name,
        :packaging_type,
        :name,
        :gtin,
        :consists_of_count,
        :consists_of_unit,
        :unit,
        :deliverable,
        :height,
        :length,
        :width,
        :volume,
        :weight,
        :stocked,
        :modified_time,
        :attributes
      )
    end
  end
end
