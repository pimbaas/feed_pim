# frozen_string_literal: true

module FeedPim
  module Resources
    class ProductMedia < Base
      operation :listProductMedia
      def list(product_id, page:, size:, sort:, media_type: nil, role_id: nil)
        params = { page: page, size: size, sort: sort }
        params[:media_type] = media_type unless media_type.nil?
        params[:role_id] = role_id unless role_id.nil?
        request(
          :get, "/v2/products/#{product_id}/media",
          params: params,
          decoder: :decode_media_list
        )
      end

      operation :createProductMedia
      def create(product_id, **body)
        request(
          :post, "/v2/products/#{product_id}/media",
          body: body,
          decoder: :decode_media
        )
      end

      operation :getProductMedia
      def get(product_id, id)
        request(:get, "/v2/products/#{product_id}/media/#{id}", decoder: :decode_media)
      end

      operation :patchProductMedia
      def patch(product_id, id, **body)
        request(
          :patch, "/v2/products/#{product_id}/media/#{id}",
          body: body,
          decoder: :decode_media
        )
      end

      operation :deleteProductMedia
      def delete(product_id, id)
        request(:delete, "/v2/products/#{product_id}/media/#{id}")
        nil
      end

      operation :sortProductMedia
      def sort(product_id, items)
        request(
          :put, "/v2/products/#{product_id}/media/sort",
          body: items,
          decoder: :decode_media_list
        )
      end

      private

      def decode_media_info(hash)
        Base.decode_data(FeedPim::Types::ProductMediaInfo, hash)
      end

      def decode_media(hash)
        return nil if hash.nil?

        nested = hash["media"] || hash[:media]
        FeedPim::Types::ProductMedia.new(
          roles: hash["roles"] || hash[:roles],
          media: nested && decode_media_info(nested)
        )
      end

      def decode_media_list(body)
        return nil if body.nil?

        (body["items"] || body[:items] || []).map { |raw| decode_media(raw) }
      end
    end
  end
end
