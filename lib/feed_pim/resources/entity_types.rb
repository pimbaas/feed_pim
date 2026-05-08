# frozen_string_literal: true

module FeedPim
  module Resources
    class EntityTypes < Base
      include NameLookup

      operation :listEntityTypes
      def list(page:, size:, sort:)
        request(
          :get, "/v2/entity-types",
          params: { page: page, size: size, sort: sort },
          decoder: :decode_page_of_entity_type
        )
      end

      def each(size: 100, sort: ["sortNo,asc"], &)
        paginate_through(:list, size: size, sort: sort, &)
      end

      operation :createEntityType
      def create(**body)
        request(:post, "/v2/entity-types", body: body, decoder: :decode_entity_type)
      end

      operation :getEntityTypeById
      def get(id)
        request(:get, "/v2/entity-types/#{id}", decoder: :decode_entity_type)
      end

      operation :updateEntityType
      def update(id, **body)
        request(:patch, "/v2/entity-types/#{id}", body: body, decoder: :decode_entity_type)
      end

      operation :deleteEntityType
      def delete(id)
        request(:delete, "/v2/entity-types/#{id}")
        nil
      end

      private

      def decode_entity_type(hash)
        Base.decode_data(FeedPim::Types::EntityType, hash)
      end

      def decode_page_of_entity_type(body)
        decode_page(body, :decode_entity_type)
      end
    end
  end
end
