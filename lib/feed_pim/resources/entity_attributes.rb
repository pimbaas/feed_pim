# frozen_string_literal: true

module FeedPim
  module Resources
    # The attribute values of an entity, such as a supplier's import code.
    class EntityAttributes < Base
      operation :listEntityAttributes
      def list(entity_id, page:, size:, sort: nil)
        request(
          :get, "/v2/entities/#{entity_id}/attributes",
          params: { page: page, size: size, sort: sort }.compact,
          decoder: :decode_page_of_entity_attribute
        )
      end

      def each(entity_id, size: 100, sort: nil, &block)
        return to_enum(:each, entity_id, size: size, sort: sort) unless block_given?

        page_index = 0
        loop do
          page = list(entity_id, page: page_index, size: size, sort: sort)
          page.content.each(&block)
          break if page.last?

          page_index += 1
        end
      end

      operation :getEntityAttribute
      def get(entity_id, attribute_id)
        request(
          :get, "/v2/entities/#{entity_id}/attributes/#{attribute_id}",
          decoder: :decode_entity_attribute
        )
      end

      operation :upsertEntityAttribute
      def upsert(entity_id, attribute_id, **body)
        request(
          :put, "/v2/entities/#{entity_id}/attributes/#{attribute_id}",
          body: body,
          decoder: :decode_entity_attribute
        )
      end

      operation :deleteEntityAttribute
      def delete(entity_id, attribute_id)
        request(:delete, "/v2/entities/#{entity_id}/attributes/#{attribute_id}")
        nil
      end

      operation :bulkUpsertEntityAttributes
      def bulk_upsert(entity_id, **body)
        request(
          :post, "/v2/entities/#{entity_id}/attributes/bulk",
          body: body,
          decoder: :decode_entity_attribute_array
        )
      end

      private

      def decode_entity_attribute(hash)
        Base.decode_data(FeedPim::Types::EntityAttribute, hash)
      end

      def decode_entity_attribute_array(body)
        body&.map { |raw| decode_entity_attribute(raw) }
      end

      def decode_page_of_entity_attribute(body)
        decode_page(body, :decode_entity_attribute)
      end
    end
  end
end
