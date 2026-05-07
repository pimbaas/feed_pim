# frozen_string_literal: true

module FeedPim
  module Resources
    class ProductEtimClasses < Base
      operation :listEtimClass
      def list(product_id, page:, size:)
        request(
          :get, "/v2/products/#{product_id}/etim",
          params: { page: page, size: size },
          decoder: :decode_page_of_class_with_version
        )
      end

      operation :updateEtimClassByVersion
      def update(product_id, **body)
        request(
          :put, "/v2/products/#{product_id}/etim",
          body: body,
          decoder: :decode_etim_class
        )
      end

      operation :getEtimClassByVersion
      def get(product_id, version)
        request(
          :get, "/v2/products/#{product_id}/etim/#{version}",
          decoder: :decode_class_with_version
        )
      end

      operation :deleteEtimClassByVersion
      def delete(product_id, version)
        request(:delete, "/v2/products/#{product_id}/etim/#{version}")
        nil
      end

      private

      def decode_etim_class(hash)
        Base.decode_data(FeedPim::Types::ProductEtimClass, hash)
      end

      def decode_class_with_version(hash)
        Base.decode_data(
          FeedPim::Types::ProductEtimClassWithVersion, hash,
          decoders: { etim_class: ->(v) { v && decode_etim_class(v) } }
        )
      end

      def decode_page_of_class_with_version(body)
        decode_page(body, :decode_class_with_version)
      end
    end
  end
end
