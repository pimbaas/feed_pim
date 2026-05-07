# frozen_string_literal: true

module FeedPim
  module Resources
    class ProductVariants < Base
      operation :listProductVariants
      def list(product_id, page:, size:, sort:)
        request(
          :get, "/v2/products/#{product_id}/variants",
          params: { page: page, size: size, sort: sort },
          decoder: :decode_variant_list
        )
      end

      operation :bulkAddProductVariants
      def bulk_add(product_id, **body)
        request(
          :post, "/v2/products/#{product_id}/variants",
          body: body,
          decoder: :decode_variant_array
        )
      end

      operation :bulkDeleteProductVariants
      def bulk_delete(product_id, **body)
        request(
          :put, "/v2/products/#{product_id}/variants",
          body: body,
          decoder: :decode_variant_array
        )
      end

      operation :sortProductVariants
      def sort(product_id, items)
        request(
          :put, "/v2/products/#{product_id}/variants/sort",
          body: items,
          decoder: :decode_variant_array
        )
      end

      operation :deleteProductVariant
      def delete(product_id, variant_product_id)
        request(:delete, "/v2/products/#{product_id}/variants/#{variant_product_id}")
        nil
      end

      private

      def decode_variant(hash)
        Base.decode_data(FeedPim::Types::ProductVariant, hash)
      end

      def decode_variant_array(body)
        Array(body).map { |raw| decode_variant(raw) }
      end

      def decode_variant_list(body)
        return nil if body.nil?

        items = (body["content"] || body[:content] || []).map { |raw| decode_variant(raw) }
        FeedPim::Types::CountedList.new(
          content: items,
          page: body["page"] || body[:page],
          size: body["size"] || body[:size],
          total_count: body["totalCount"] || body[:totalCount]
        )
      end
    end
  end
end
