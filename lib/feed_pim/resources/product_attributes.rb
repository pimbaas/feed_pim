# frozen_string_literal: true

module FeedPim
  module Resources
    class ProductAttributes < Base
      operation :listProductAttributes
      def list(product_id, page:, size:)
        request(
          :get, "/v2/products/#{product_id}/attributes",
          params: { page: page, size: size },
          decoder: :decode_page_of_product_attribute
        )
      end

      operation :getProductAttribute
      def get(product_id, attribute_id)
        request(
          :get, "/v2/products/#{product_id}/attributes/#{attribute_id}",
          decoder: :decode_product_attribute
        )
      end

      operation :upsertProductAttribute
      def upsert(product_id, attribute_id, **body)
        request(
          :put, "/v2/products/#{product_id}/attributes/#{attribute_id}",
          body: body,
          decoder: :decode_product_attribute
        )
      end

      operation :deleteProductAttribute
      def delete(product_id, attribute_id)
        request(:delete, "/v2/products/#{product_id}/attributes/#{attribute_id}")
        nil
      end

      operation :bulkUpsertProductAttributes
      def bulk_upsert(product_id, **body)
        request(
          :post, "/v2/products/#{product_id}/attributes/bulk",
          body: body,
          decoder: :decode_product_attribute_array
        )
      end

      private

      def decode_product_attribute(hash)
        Base.decode_data(FeedPim::Types::ProductAttribute, hash)
      end

      def decode_product_attribute_array(body)
        Array(body).map { |raw| decode_product_attribute(raw) }
      end

      def decode_page_of_product_attribute(body)
        decode_page(body, :decode_product_attribute)
      end
    end
  end
end
