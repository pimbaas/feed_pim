# frozen_string_literal: true

module FeedPim
  module Resources
    class Relations < Base
      include NameLookup

      operation :listRelations
      def list(page:, size:, sort:)
        request(
          :get, "/v2/relations",
          params: { page: page, size: size, sort: sort },
          decoder: :decode_page_of_relation
        )
      end

      def each(size: 100, sort: ["sortNo,asc"], &)
        paginate_through(:list, size: size, sort: sort, &)
      end

      operation :createRelation
      def create(**body)
        request(:post, "/v2/relations", body: body, decoder: :decode_relation)
      end

      operation :getRelationById
      def get(id)
        request(:get, "/v2/relations/#{id}", decoder: :decode_relation)
      end

      operation :updateRelation
      def update(id, **body)
        request(:patch, "/v2/relations/#{id}", body: body, decoder: :decode_relation)
      end

      operation :deleteRelation
      def delete(id)
        request(:delete, "/v2/relations/#{id}")
        nil
      end

      private

      def decode_relation(hash)
        Base.decode_data(FeedPim::Types::Relation, hash)
      end

      def decode_page_of_relation(body)
        decode_page(body, :decode_relation)
      end
    end
  end
end
