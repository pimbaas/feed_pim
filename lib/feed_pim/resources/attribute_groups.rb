# frozen_string_literal: true

module FeedPim
  module Resources
    class AttributeGroups < Base
      include NameLookup

      operation :listAttributeGroups
      def list(page:, size:, sort:)
        request(
          :get, "/v2/attribute-groups",
          params: { page: page, size: size, sort: sort },
          decoder: :decode_page_of_attribute_group
        )
      end

      def each(size: 100, sort: ["sortNo,asc"], &)
        paginate_through(:list, size: size, sort: sort, &)
      end

      operation :createAttributeGroup
      def create(**body)
        request(:post, "/v2/attribute-groups", body: body, decoder: :decode_attribute_group)
      end

      operation :getAttributeGroupById
      def get(id)
        request(:get, "/v2/attribute-groups/#{id}", decoder: :decode_attribute_group)
      end

      operation :updateAttributeGroup
      def update(id, **body)
        request(:patch, "/v2/attribute-groups/#{id}", body: body, decoder: :decode_attribute_group)
      end

      operation :deleteAttributeGroup
      def delete(id)
        request(:delete, "/v2/attribute-groups/#{id}")
        nil
      end

      private

      def decode_attribute_group(hash)
        Base.decode_data(FeedPim::Types::AttributeGroup, hash)
      end

      def decode_page_of_attribute_group(body)
        decode_page(body, :decode_attribute_group)
      end
    end
  end
end
