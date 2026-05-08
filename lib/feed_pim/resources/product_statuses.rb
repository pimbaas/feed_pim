# frozen_string_literal: true

module FeedPim
  module Resources
    class ProductStatuses < Base
      include NameLookup

      operation :listProductStatuses
      def list(page:, size:, sort:)
        request(
          :get, "/v2/product-statuses",
          params: { page: page, size: size, sort: sort },
          decoder: :decode_page_of_status
        )
      end

      def each(size: 100, sort: ["sortNo,asc"], &)
        paginate_through(:list, size: size, sort: sort, &)
      end

      operation :createProductStatus
      def create(**body)
        request(:post, "/v2/product-statuses", body: body, decoder: :decode_status)
      end

      operation :getProductStatusById
      def get(id)
        request(:get, "/v2/product-statuses/#{id}", decoder: :decode_status)
      end

      operation :updateProductStatus
      def update(id, **body)
        request(:patch, "/v2/product-statuses/#{id}", body: body, decoder: :decode_status)
      end

      operation :deleteProductStatus
      def delete(id)
        request(:delete, "/v2/product-statuses/#{id}")
        nil
      end

      operation :defaultProductStatus
      def make_default(id)
        request(:put, "/v2/product-statuses/#{id}/default", decoder: :decode_status)
      end

      private

      def decode_status(hash)
        Base.decode_data(FeedPim::Types::ProductStatus, hash)
      end

      def decode_page_of_status(body)
        decode_page(body, :decode_status)
      end
    end
  end
end
