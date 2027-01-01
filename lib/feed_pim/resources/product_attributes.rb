# frozen_string_literal: true

module FeedPim
  module Resources
    class ProductAttributes < Base
      operation :listProductAttributes
      def list(product_id, page:, size:, sort:)
        request(
          :get, "/v2/products/#{product_id}/attributes",
          params: { page: page, size: size, sort: sort },
          decoder: :decode_page_of_product_attribute
        )
      end

      def each(product_id, size: 100, sort: ["sortNo,asc"], &block)
        return to_enum(:each, product_id, size: size, sort: sort) unless block_given?

        page_index = 0
        loop do
          page = list(product_id, page: page_index, size: size, sort: sort)
          page.content.each(&block)
          break if page.last?

          page_index += 1
        end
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

      # @param async [Boolean, nil] nil leaves it to the API, which defaults to true
      # @return [Array<Types::ProductAttribute>, nil] nil when the API accepted the
      #   values without returning them, as it does for async
      operation :bulkUpsertProductAttributes
      def bulk_upsert(product_id, async: nil, **body)
        request(
          :post, "/v2/products/#{product_id}/attributes/bulk",
          params: async_param(async),
          body: body,
          decoder: :decode_product_attribute_array
        )
      end

      private

      def decode_product_attribute(hash)
        Base.decode_data(FeedPim::Types::ProductAttribute, hash)
      end

      def decode_product_attribute_array(body)
        body&.map { |raw| decode_product_attribute(raw) }
      end

      def decode_page_of_product_attribute(body)
        decode_page(body, :decode_product_attribute)
      end
    end
  end
end
