# frozen_string_literal: true

module FeedPim
  module Resources
    class ProductEtimFeatures < Base
      operation :listEtimFeatures
      def list(product_id, version, page:, size:)
        request(
          :get, "/v2/products/#{product_id}/etim/#{version}/features",
          params: { page: page, size: size },
          decoder: :decode_page_of_feature
        )
      end

      operation :updateEtimFeature
      def update(product_id, version, **body)
        request(
          :patch, "/v2/products/#{product_id}/etim/#{version}/features",
          body: body,
          decoder: :decode_feature
        )
      end

      operation :getEtimFeature
      def get(product_id, version, feature_id)
        request(
          :get, "/v2/products/#{product_id}/etim/#{version}/features/#{feature_id}",
          decoder: :decode_feature
        )
      end

      operation :deleteEtimFeature
      def delete(product_id, version, feature_id)
        request(:delete, "/v2/products/#{product_id}/etim/#{version}/features/#{feature_id}")
        nil
      end

      private

      def decode_range_value(hash)
        Base.decode_data(FeedPim::Types::ProductEtimRangeValue, hash)
      end

      def decode_feature_value(hash)
        Base.decode_data(
          FeedPim::Types::ProductEtimFeatureValue, hash,
          decoders: { range_value: ->(v) { v && decode_range_value(v) } }
        )
      end

      def decode_feature_group(hash)
        Base.decode_data(FeedPim::Types::ProductEtimFeatureGroup, hash)
      end

      def decode_value_option(hash)
        Base.decode_data(FeedPim::Types::ProductEtimFeatureValueOption, hash)
      end

      def decode_feature(hash)
        Base.decode_data(
          FeedPim::Types::ProductEtimFeature, hash,
          decoders: {
            value: ->(v) { v && decode_feature_value(v) },
            feature_group: ->(v) { v && decode_feature_group(v) },
            values: ->(v) { (v || []).map { |raw| decode_value_option(raw) } }
          }
        )
      end

      def decode_page_of_feature(body)
        decode_page(body, :decode_feature)
      end
    end
  end
end
