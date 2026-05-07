# frozen_string_literal: true

module FeedPim
  module Resources
    class ProductEpds < Base
      operation :listProductEpds
      def list(product_id)
        request(
          :get, "/v2/products/#{product_id}/epds",
          decoder: :decode_version_array
        )
      end

      operation :getProductEpdByVersion
      def get(product_id, epd_version_id)
        request(
          :get, "/v2/products/#{product_id}/epds/#{epd_version_id}",
          decoder: :decode_epd
        )
      end

      operation :getLatestProductEpd
      def latest(product_id)
        request(
          :get, "/v2/products/#{product_id}/epds/latest",
          decoder: :decode_epd
        )
      end

      private

      def decode_version(hash)
        Base.decode_data(FeedPim::Types::ProductEpdVersion, hash)
      end

      def decode_version_array(body)
        Array(body).map { |raw| decode_version(raw) }
      end

      def decode_module(hash)
        Base.decode_data(FeedPim::Types::ProductEpdModuleValue, hash)
      end

      def decode_lca_result(hash)
        Base.decode_data(
          FeedPim::Types::ProductEpdLcaResult, hash,
          decoders: { modules: ->(v) { (v || []).map { |raw| decode_module(raw) } } }
        )
      end

      def decode_epd(hash)
        Base.decode_data(
          FeedPim::Types::ProductEpd, hash,
          decoders: { lca_results: ->(v) { (v || []).map { |raw| decode_lca_result(raw) } } }
        )
      end
    end
  end
end
