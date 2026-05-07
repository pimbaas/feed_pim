# frozen_string_literal: true

module FeedPim
  module Resources
    class ProductTemplates < Base
      operation :listProductTemplates
      def list(page:, size:, sort:)
        request(
          :get, "/v2/product-templates",
          params: { page: page, size: size, sort: sort },
          decoder: :decode_page_of_template
        )
      end

      def each(size: 100, sort: ["name:nb,asc"], &)
        paginate_through(:list, size: size, sort: sort, &)
      end

      operation :createProductTemplate
      def create(**body)
        request(:post, "/v2/product-templates", body: body, decoder: :decode_template)
      end

      operation :getProductTemplateById
      def get(id)
        request(:get, "/v2/product-templates/#{id}", decoder: :decode_template)
      end

      operation :updateProductTemplate
      def update(id, **body)
        request(:patch, "/v2/product-templates/#{id}", body: body, decoder: :decode_template)
      end

      operation :deleteProductTemplate
      def delete(id)
        request(:delete, "/v2/product-templates/#{id}")
        nil
      end

      operation :listAttributesAttachedToProductTemplate
      def list_attached_attributes(template_id, page:, size:, sort:)
        request(
          :get, "/v2/product-templates/#{template_id}/attributes",
          params: { page: page, size: size, sort: sort },
          decoder: :decode_page_of_basic_attribute
        )
      end

      operation :attachAttributesToProductTemplate
      def attach_attributes(template_id, attribute_ids)
        request(
          :patch, "/v2/product-templates/#{template_id}/attributes",
          body: attribute_ids,
          decoder: :decode_simple_attribute_array
        )
      end

      operation :removeAttributesFromProductTemplate
      def remove_attributes(template_id, attribute_ids)
        request(:delete, "/v2/product-templates/#{template_id}/attributes", body: attribute_ids)
        nil
      end

      private

      def decode_template(hash)
        Base.decode_data(FeedPim::Types::ProductTemplate, hash)
      end

      def decode_page_of_template(body)
        decode_page(body, :decode_template)
      end

      def decode_basic_attribute(hash)
        Base.decode_data(FeedPim::Types::BasicAttribute, hash)
      end

      def decode_page_of_basic_attribute(body)
        decode_page(body, :decode_basic_attribute)
      end

      def decode_simple_attribute(hash)
        Base.decode_data(FeedPim::Types::SimpleAttribute, hash)
      end

      def decode_simple_attribute_array(body)
        Array(body).map { |raw| decode_simple_attribute(raw) }
      end
    end
  end
end
