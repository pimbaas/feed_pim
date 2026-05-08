# frozen_string_literal: true

module FeedPim
  module Resources
    class Attributes < Base
      include NameLookup

      operation :listAttributes
      def list(page:, size:, sort:)
        request(
          :get, "/v2/attributes",
          params: { page: page, size: size, sort: sort },
          decoder: :decode_page_of_attribute
        )
      end

      def each(size: 100, sort: ["name:nb,asc"], &)
        paginate_through(:list, size: size, sort: sort, &)
      end

      operation :createAttribute
      def create(**body)
        request(:post, "/v2/attributes", body: body, decoder: :decode_attribute)
      end

      operation :getAttributeById
      def get(id)
        request(:get, "/v2/attributes/#{id}", decoder: :decode_attribute)
      end

      operation :updateAttribute
      def update(id, **body)
        request(:patch, "/v2/attributes/#{id}", body: body, decoder: :decode_attribute)
      end

      operation :deleteAttribute
      def delete(id)
        request(:delete, "/v2/attributes/#{id}")
        nil
      end

      private

      def decode_attribute(hash)
        Base.decode_data(FeedPim::Types::Attribute, hash)
      end

      def decode_page_of_attribute(body)
        decode_page(body, :decode_attribute)
      end
    end
  end
end
