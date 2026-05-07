# frozen_string_literal: true

module FeedPim
  module Resources
    class StructureNodes < Base
      operation :listStructureNodes
      def list(structure_id, page:, size:, sort:, level: nil)
        params = { page: page, size: size, sort: sort }
        params[:level] = level unless level.nil?
        request(
          :get, "/v2/structures/#{structure_id}/nodes",
          params: params,
          decoder: :decode_page_of_node_item
        )
      end

      operation :createStructureNode
      def create(structure_id, **body)
        request(
          :post, "/v2/structures/#{structure_id}/nodes",
          body: body,
          decoder: :decode_node
        )
      end

      operation :getStructureNode
      def get(structure_id, node_id)
        request(:get, "/v2/structures/#{structure_id}/nodes/#{node_id}", decoder: :decode_node)
      end

      operation :patchStructureNode
      def patch(structure_id, node_id, **body)
        request(
          :patch, "/v2/structures/#{structure_id}/nodes/#{node_id}",
          body: body,
          decoder: :decode_node
        )
      end

      operation :deleteStructureNode
      def delete(structure_id, node_id)
        request(:delete, "/v2/structures/#{structure_id}/nodes/#{node_id}")
        nil
      end

      operation :listStructureNodeChildren
      def list_children(structure_id, node_id, page:, size:, sort:, node_types: nil)
        params = { page: page, size: size, sort: sort }
        params[:node_types] = node_types unless node_types.nil?
        request(
          :get, "/v2/structures/#{structure_id}/nodes/#{node_id}/children",
          params: params,
          decoder: :decode_page_of_child_item
        )
      end

      private

      def decode_node(hash)
        Base.decode_data(FeedPim::Types::StructureNode, hash)
      end

      def decode_node_item(hash)
        Base.decode_data(FeedPim::Types::StructureNodeItem, hash)
      end

      def decode_page_of_node_item(body)
        decode_page(body, :decode_node_item)
      end

      def decode_child_item(hash)
        Base.decode_data(FeedPim::Types::StructureNodeChildItem, hash)
      end

      def decode_page_of_child_item(body)
        decode_page(body, :decode_child_item)
      end
    end
  end
end
