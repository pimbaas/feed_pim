# frozen_string_literal: true

module FeedPim
  module Resources
    class Products < Base
      operation :listProducts
      def list(page:, size:, sort:)
        request(:get, "/v2/products", params: { page: page, size: size, sort: sort }, decoder: :decode_page_of_product)
      end

      # Iterate every product across all pages.
      def each(size: 100, sort: ["productNo,asc"], &)
        paginate_through(:list, size: size, sort: sort, &)
      end

      # @param async [Boolean, nil] false waits until the product is searchable;
      #   nil leaves it to the API, which defaults to true
      operation :createProduct
      def create(async: nil, **body)
        request(:post, "/v2/products", params: async_param(async), body: body, decoder: :decode_product)
      end

      operation :exportProductById
      def get(id)
        request(:get, "/v2/products/#{id}", decoder: :decode_product)
      end

      operation :patchProduct
      def patch(id, **body)
        request(:patch, "/v2/products/#{id}", body: body, decoder: :decode_product)
      end

      operation :deleteProduct
      def delete(id)
        request(:delete, "/v2/products/#{id}")
        nil
      end

      private

      def decode_product(hash)
        Base.decode_data(FeedPim::Types::Product, hash)
      end

      def decode_page_of_product(body)
        decode_page(body, :decode_product)
      end
    end
  end
end
