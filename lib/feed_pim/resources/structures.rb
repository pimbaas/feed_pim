# frozen_string_literal: true

module FeedPim
  module Resources
    class Structures < Base
      operation :listStructures
      def list(page:, size:, sort:, **filters)
        request(
          :get, "/v2/structures",
          params: { page: page, size: size, sort: sort, **filters },
          decoder: :decode_page_of_structure
        )
      end

      # NOTE: the structures endpoint rejects the standard ",asc|desc" direction
      # suffix that every other v2 list endpoint accepts. The default sort here
      # is bare ("name:nb") for that reason; pass explicit `sort:` to override.
      def each(size: 100, sort: ["name:nb"], **filters, &)
        paginate_through(:list, size: size, sort: sort, **filters, &)
      end

      operation :createStructure
      def create(**body)
        request(:post, "/v2/structures", body: body, decoder: :decode_structure)
      end

      operation :getStructureById
      def get(id)
        request(:get, "/v2/structures/#{id}", decoder: :decode_structure)
      end

      operation :patchStructure
      def patch(id, **body)
        request(:patch, "/v2/structures/#{id}", body: body, decoder: :decode_structure)
      end

      operation :deleteStructure
      def delete(id)
        request(:delete, "/v2/structures/#{id}")
        nil
      end

      private

      def decode_structure(hash)
        Base.decode_data(FeedPim::Types::Structure, hash)
      end

      def decode_page_of_structure(body)
        decode_page(body, :decode_structure)
      end
    end
  end
end
