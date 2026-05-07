# frozen_string_literal: true

module FeedPim
  module Resources
    class StructureProducts < Base
      operation :listStructureProducts
      def list(structure_id, node_id, page:, size:, sort:)
        request(
          :get, "/v2/structures/#{structure_id}/nodes/#{node_id}/products",
          params: { page: page, size: size, sort: sort },
          decoder: :decode_page_of_structure_product
        )
      end

      operation :createStructureProducts
      def add(structure_id, node_id, **body)
        request(
          :post, "/v2/structures/#{structure_id}/nodes/#{node_id}/products",
          body: body,
          decoder: :decode_structure_product_array
        )
      end

      operation :replaceStructureProducts
      def replace(structure_id, node_id, **body)
        request(
          :put, "/v2/structures/#{structure_id}/nodes/#{node_id}/products",
          body: body,
          decoder: :decode_structure_product_array
        )
      end

      operation :deleteAllStructureProducts
      def delete_all(structure_id, node_id)
        request(:delete, "/v2/structures/#{structure_id}/nodes/#{node_id}/products")
        nil
      end

      operation :deleteStructureProduct
      def delete(structure_id, node_id, product_id)
        request(:delete, "/v2/structures/#{structure_id}/nodes/#{node_id}/products/#{product_id}")
        nil
      end

      private

      def decode_structure_product(hash)
        Base.decode_data(FeedPim::Types::StructureProductItem, hash)
      end

      def decode_structure_product_array(body)
        Array(body).map { |raw| decode_structure_product(raw) }
      end

      def decode_page_of_structure_product(body)
        decode_page(body, :decode_structure_product)
      end
    end
  end
end
