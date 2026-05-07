# frozen_string_literal: true

module FeedPim
  module GraphQL
    # Decoders for every OBJECT type in the GraphQL schema. Each method takes a
    # camelCase Hash and returns a snake_case `Types::*` Data instance (or nil).
    # Composition mirrors the REST decoder pattern: leaf types decode flatly,
    # nested types pass per-field decoders to {Resources::Base.decode_data}.
    module Decoders
      module_function

      def decode_translation_entry(hash)
        Resources::Base.decode_data(Types::TranslationEntry, hash)
      end

      def decode_translation_entry_array(arr)
        return nil if arr.nil?

        Array(arr).map { |h| decode_translation_entry(h) }
      end

      def decode_date_range(hash)
        Resources::Base.decode_data(Types::DateRange, hash)
      end

      def decode_float_range(hash)
        Resources::Base.decode_data(Types::FloatRange, hash)
      end

      def decode_long_range(hash)
        Resources::Base.decode_data(Types::LongRange, hash)
      end

      def decode_inherit(hash)
        Resources::Base.decode_data(Types::Inherit, hash)
      end

      def decode_attribute_value(hash)
        Resources::Base.decode_data(
          Types::AttributeValue, hash,
          decoders: {
            long_range: ->(v) { v && decode_long_range(v) },
            float_range: ->(v) { v && decode_float_range(v) },
            date_range: ->(v) { v && decode_date_range(v) },
            text_value: ->(v) { decode_translation_entry_array(v) }
          }
        )
      end

      def decode_attribute(hash)
        Resources::Base.decode_data(
          Types::Attribute, hash,
          decoders: {
            value: ->(v) { v && decode_attribute_value(v) },
            inherited: ->(v) { v && decode_inherit(v) }
          }
        )
      end

      def decode_packaging_attribute_value(hash)
        Resources::Base.decode_data(
          Types::PackagingAttributeValue, hash,
          decoders: {
            long_range: ->(v) { v && decode_long_range(v) },
            float_range: ->(v) { v && decode_float_range(v) },
            date_range: ->(v) { v && decode_date_range(v) },
            text_value: ->(v) { decode_translation_entry_array(v) }
          }
        )
      end

      def decode_packaging_attribute(hash)
        Resources::Base.decode_data(
          Types::PackagingAttribute, hash,
          decoders: { value: ->(v) { v && decode_packaging_attribute_value(v) } }
        )
      end

      def decode_product_head(hash)
        Resources::Base.decode_data(
          Types::ProductHead, hash,
          decoders: { name: ->(v) { decode_translation_entry_array(v) } }
        )
      end

      def decode_product_status(hash)
        Resources::Base.decode_data(
          Types::ProductStatus, hash,
          decoders: { name: ->(v) { decode_translation_entry_array(v) } }
        )
      end

      def decode_product_entity(hash)
        Resources::Base.decode_data(
          Types::ProductEntity, hash,
          decoders: { name: ->(v) { decode_translation_entry_array(v) } }
        )
      end

      def decode_product_entity_type(hash)
        Resources::Base.decode_data(
          Types::ProductEntityType, hash,
          decoders: {
            name: ->(v) { decode_translation_entry_array(v) },
            entities: ->(v) { (v || []).map { |e| decode_product_entity(e) } }
          }
        )
      end

      def decode_product_etim_range_value(hash)
        Resources::Base.decode_data(Types::ProductEtimRangeValue, hash)
      end

      def decode_product_etim_feature_value(hash)
        Resources::Base.decode_data(
          Types::ProductEtimFeatureValue, hash,
          decoders: {
            alpha_numeric_value_name: ->(v) { decode_translation_entry_array(v) },
            range_value: ->(v) { v && decode_product_etim_range_value(v) }
          }
        )
      end

      def decode_product_etim_feature(hash)
        Resources::Base.decode_data(
          Types::ProductEtimFeature, hash,
          decoders: {
            name: ->(v) { decode_translation_entry_array(v) },
            value: ->(v) { v && decode_product_etim_feature_value(v) }
          }
        )
      end

      def decode_product_etim_class(hash)
        Resources::Base.decode_data(
          Types::ProductEtimClass, hash,
          decoders: {
            name: ->(v) { decode_translation_entry_array(v) },
            features: ->(v) { (v || []).map { |f| decode_product_etim_feature(f) } }
          }
        )
      end

      def decode_product_media_role(hash)
        Resources::Base.decode_data(Types::ProductMediaRole, hash)
      end

      def decode_product_media(hash)
        Resources::Base.decode_data(
          Types::ProductMedia, hash,
          decoders: {
            alternative_text: ->(v) { decode_translation_entry_array(v) },
            media_roles: ->(v) { (v || []).map { |r| decode_product_media_role(r) } }
          }
        )
      end

      def decode_product_packaging(hash)
        Resources::Base.decode_data(
          Types::ProductPackaging, hash,
          decoders: {
            name: ->(v) { decode_translation_entry_array(v) },
            attributes: ->(v) { (v || []).map { |a| decode_packaging_attribute(a) } }
          }
        )
      end

      def decode_related_product(hash)
        Resources::Base.decode_data(
          Types::RelatedProduct, hash,
          decoders: { name: ->(v) { decode_translation_entry_array(v) } }
        )
      end

      def decode_related_product_relation(hash)
        Resources::Base.decode_data(
          Types::RelatedProductRelation, hash,
          decoders: { product: ->(v) { v && decode_related_product(v) } }
        )
      end

      def decode_product_relation(hash)
        Resources::Base.decode_data(
          Types::ProductRelation, hash,
          decoders: {
            name: ->(v) { decode_translation_entry_array(v) },
            products: ->(v) { (v || []).map { |p| decode_related_product_relation(p) } }
          }
        )
      end

      def decode_linked_to_product_relation(hash)
        Resources::Base.decode_data(
          Types::LinkedToProductRelation, hash,
          decoders: { product: ->(v) { v && decode_related_product(v) } }
        )
      end

      def decode_linked_to_relation(hash)
        Resources::Base.decode_data(
          Types::LinkedToRelation, hash,
          decoders: {
            name: ->(v) { decode_translation_entry_array(v) },
            products: ->(v) { (v || []).map { |p| decode_linked_to_product_relation(p) } }
          }
        )
      end

      def decode_product(hash)
        Resources::Base.decode_data(
          Types::Product, hash,
          decoders: {
            name: ->(v) { decode_translation_entry_array(v) },
            alternative_name: ->(v) { decode_translation_entry_array(v) },
            product_status: ->(v) { v && decode_product_status(v) },
            product_type: ->(v) { v && decode_product_head(v) },
            attributes: ->(v) { (v || []).map { |a| decode_attribute(a) } },
            entity_types: ->(v) { (v || []).map { |e| decode_product_entity_type(e) } },
            etim: ->(v) { (v || []).map { |c| decode_product_etim_class(c) } },
            relations: ->(v) { (v || []).map { |r| decode_product_relation(r) } },
            linked_to: ->(v) { (v || []).map { |r| decode_linked_to_relation(r) } },
            packaging: ->(v) { (v || []).map { |p| decode_product_packaging(p) } },
            media: ->(v) { (v || []).map { |m| decode_product_media(m) } }
          }
        )
      end

      def decode_product_page(hash)
        Resources::Base.decode_data(
          Types::ProductPage, hash,
          decoders: { content: ->(v) { (v || []).map { |p| decode_product(p) } } }
        )
      end
    end
  end
end
