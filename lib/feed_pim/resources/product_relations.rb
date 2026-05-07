# frozen_string_literal: true

module FeedPim
  module Resources
    class ProductRelations < Base
      operation :listProductRelationsByType
      def list_by_type(product_id, relation_type_id, page: nil, size: nil)
        params = {}
        params[:page] = page unless page.nil?
        params[:size] = size unless size.nil?
        request(
          :get, "/v2/products/#{product_id}/relations/#{relation_type_id}",
          params: params.empty? ? nil : params,
          decoder: :decode_relation_list
        )
      end

      operation :upsertProductRelationByTypeAndTarget
      def upsert(product_id, relation_type_id, related_product_id, **body)
        request(
          :put, "/v2/products/#{product_id}/relations/#{relation_type_id}/products/#{related_product_id}",
          body: body,
          decoder: :decode_relation
        )
      end

      operation :deleteProductRelationByTypeAndTarget
      def delete(product_id, relation_type_id, related_product_id)
        request(:delete, "/v2/products/#{product_id}/relations/#{relation_type_id}/products/#{related_product_id}")
        nil
      end

      operation :bulkAddProductRelationsByType
      def bulk_add(product_id, relation_type_id, **body)
        request(
          :post, "/v2/products/#{product_id}/relations/#{relation_type_id}/products",
          body: body,
          decoder: :decode_relation_array
        )
      end

      operation :bulkDeleteProductRelationsByType
      def bulk_delete(product_id, relation_type_id, **body)
        request(:delete, "/v2/products/#{product_id}/relations/#{relation_type_id}/products", body: body)
        nil
      end

      operation :deleteAllProductRelationsByType
      def delete_all_by_type(product_id, relation_type_id)
        request(:delete, "/v2/products/#{product_id}/relations/#{relation_type_id}")
        nil
      end

      operation :getProductRelationSummary
      def summary(product_id)
        request(
          :get, "/v2/products/#{product_id}/relations/summary",
          decoder: :decode_summary_array
        )
      end

      private

      def decode_relation(hash)
        Base.decode_data(FeedPim::Types::ProductRelation, hash)
      end

      def decode_relation_array(body)
        Array(body).map { |raw| decode_relation(raw) }
      end

      def decode_relation_list(body)
        return nil if body.nil?

        items = (body["content"] || body[:content] || []).map { |raw| decode_relation(raw) }
        FeedPim::Types::CountedList.new(
          content: items,
          page: body["page"] || body[:page],
          size: body["size"] || body[:size],
          total_count: body["totalCount"] || body[:totalCount]
        )
      end

      def decode_summary_item(hash)
        Base.decode_data(FeedPim::Types::ProductRelationSummaryItem, hash)
      end

      def decode_summary_array(body)
        return nil if body.nil?

        rels = body["relations"] || body[:relations] || []
        rels.map { |raw| decode_summary_item(raw) }
      end
    end
  end
end
