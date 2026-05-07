# frozen_string_literal: true

module FeedPim
  module Resources
    class Entities < Base
      operation :listEntities
      def list(entity_type_id, page:, size:, sort:)
        request(
          :get, "/v2/entity-types/#{entity_type_id}/entities",
          params: { page: page, size: size, sort: sort },
          decoder: :decode_page_of_entity
        )
      end

      operation :createEntity
      def create(entity_type_id, **body)
        request(
          :post, "/v2/entity-types/#{entity_type_id}/entities",
          body: body,
          decoder: :decode_entity
        )
      end

      operation :getEntityById
      def get(entity_type_id, id)
        request(:get, "/v2/entity-types/#{entity_type_id}/entities/#{id}", decoder: :decode_entity)
      end

      operation :updateEntity
      def update(entity_type_id, id, **body)
        request(
          :patch, "/v2/entity-types/#{entity_type_id}/entities/#{id}",
          body: body,
          decoder: :decode_entity
        )
      end

      operation :deleteEntity
      def delete(entity_type_id, id)
        request(:delete, "/v2/entity-types/#{entity_type_id}/entities/#{id}")
        nil
      end

      private

      def decode_entity(hash)
        Base.decode_data(FeedPim::Types::Entity, hash)
      end

      def decode_page_of_entity(body)
        decode_page(body, :decode_entity)
      end
    end
  end
end
