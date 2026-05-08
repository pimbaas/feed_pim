# frozen_string_literal: true

module FeedPim
  module Resources
    class MediaRoles < Base
      include NameLookup

      operation :listMediaRoles
      def list(page:, size:, sort:)
        request(
          :get, "/v2/media-roles",
          params: { page: page, size: size, sort: sort },
          decoder: :decode_page_of_role
        )
      end

      def each(size: 100, sort: ["sortNo,asc"], &)
        paginate_through(:list, size: size, sort: sort, &)
      end

      operation :createMediaRole
      def create(**body)
        request(:post, "/v2/media-roles", body: body, decoder: :decode_role)
      end

      operation :getMediaRoleById
      def get(id)
        request(:get, "/v2/media-roles/#{id}", decoder: :decode_role)
      end

      operation :updateMediaRole
      def update(id, **body)
        request(:patch, "/v2/media-roles/#{id}", body: body, decoder: :decode_role)
      end

      operation :deleteMediaRole
      def delete(id)
        request(:delete, "/v2/media-roles/#{id}")
        nil
      end

      private

      def decode_role(hash)
        Base.decode_data(FeedPim::Types::MediaRole, hash)
      end

      def decode_page_of_role(body)
        decode_page(body, :decode_role)
      end
    end
  end
end
