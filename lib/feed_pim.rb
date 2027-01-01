# frozen_string_literal: true

require "faraday"
require "faraday/retry"
require "json"
require "time"

require_relative "feed_pim/version"
require_relative "feed_pim/instrumentation"
require_relative "feed_pim/errors"
require_relative "feed_pim/configuration"

require_relative "feed_pim/types/page"
require_relative "feed_pim/types/counted_list"
require_relative "feed_pim/types/problem_detail"
require_relative "feed_pim/types/translation_entry"
require_relative "feed_pim/types/attribute_value_dto"
require_relative "feed_pim/types/date_range_dto"
require_relative "feed_pim/types/decimal_range_dto"
require_relative "feed_pim/types/long_range_dto"
require_relative "feed_pim/types/product_attribute_inheritance_dto"
require_relative "feed_pim/types/attribute_response"
require_relative "feed_pim/types/attribute_group_response"
require_relative "feed_pim/types/basic_attribute_response"
require_relative "feed_pim/types/simple_attribute_response"
require_relative "feed_pim/types/language_response"
require_relative "feed_pim/types/product_response"
require_relative "feed_pim/types/product_attribute_response"
require_relative "feed_pim/types/product_status_response"
require_relative "feed_pim/types/product_template_response"
require_relative "feed_pim/types/structure_response"
require_relative "feed_pim/types/structure_node_response"
require_relative "feed_pim/types/structure_node_item"
require_relative "feed_pim/types/structure_node_child_item"
require_relative "feed_pim/types/structure_product_item"
require_relative "feed_pim/types/product_media_info_response"
require_relative "feed_pim/types/product_media_response"
require_relative "feed_pim/types/product_relation_item"
require_relative "feed_pim/types/product_relation_summary_item"
require_relative "feed_pim/types/product_variant_item"
require_relative "feed_pim/types/product_etim_class_response"
require_relative "feed_pim/types/product_etim_class_with_version_response"
require_relative "feed_pim/types/product_etim_feature_group_response"
require_relative "feed_pim/types/product_etim_range_value"
require_relative "feed_pim/types/product_etim_feature_value"
require_relative "feed_pim/types/product_etim_feature_value_option_response"
require_relative "feed_pim/types/product_etim_feature_response"
require_relative "feed_pim/types/product_epd_module_value_response"
require_relative "feed_pim/types/product_epd_lca_result_response"
require_relative "feed_pim/types/product_epd_version_response"
require_relative "feed_pim/types/product_epd_response"
require_relative "feed_pim/types/relation_response"
require_relative "feed_pim/types/entity_type_response"
require_relative "feed_pim/types/entity_response"
require_relative "feed_pim/types/entity_attribute_response"
require_relative "feed_pim/types/data_register_response"
require_relative "feed_pim/types/data_register_line_response"
require_relative "feed_pim/types/file_type_response"
require_relative "feed_pim/types/media_role_response"
require_relative "feed_pim/types/external_job_config_response"

require_relative "feed_pim/auth/authenticator"
require_relative "feed_pim/auth/static_token"
require_relative "feed_pim/auth/client_credentials"

require_relative "feed_pim/middleware/network_errors"
require_relative "feed_pim/middleware/instrumentation"
require_relative "feed_pim/middleware/authentication"
require_relative "feed_pim/middleware/error_mapper"

require_relative "feed_pim/resources/base"
require_relative "feed_pim/resources/name_lookup"
require_relative "feed_pim/resources/products"
require_relative "feed_pim/resources/product_attributes"
require_relative "feed_pim/resources/product_templates"
require_relative "feed_pim/resources/attributes"
require_relative "feed_pim/resources/attribute_groups"
require_relative "feed_pim/resources/product_statuses"
require_relative "feed_pim/resources/languages"
require_relative "feed_pim/resources/structures"
require_relative "feed_pim/resources/structure_nodes"
require_relative "feed_pim/resources/structure_products"
require_relative "feed_pim/resources/product_media"
require_relative "feed_pim/resources/product_relations"
require_relative "feed_pim/resources/product_variants"
require_relative "feed_pim/resources/product_etim_classes"
require_relative "feed_pim/resources/product_etim_features"
require_relative "feed_pim/resources/product_epds"
require_relative "feed_pim/resources/relations"
require_relative "feed_pim/resources/entity_types"
require_relative "feed_pim/resources/entities"
require_relative "feed_pim/resources/entity_attributes"
require_relative "feed_pim/resources/data_registers"
require_relative "feed_pim/resources/data_register_lines"
require_relative "feed_pim/resources/file_types"
require_relative "feed_pim/resources/media_roles"
require_relative "feed_pim/resources/external_job_configs"

# GraphQL surface — separate Types/Enums namespace under FeedPim::GraphQL::*
require_relative "feed_pim/graphql/errors"
require_relative "feed_pim/graphql/enums"
require_relative "feed_pim/graphql/types/translation_entry"
require_relative "feed_pim/graphql/types/date_range"
require_relative "feed_pim/graphql/types/float_range"
require_relative "feed_pim/graphql/types/long_range"
require_relative "feed_pim/graphql/types/inherit"
require_relative "feed_pim/graphql/types/attribute_value"
require_relative "feed_pim/graphql/types/data_register_value"
require_relative "feed_pim/graphql/types/attribute"
require_relative "feed_pim/graphql/types/product_head"
require_relative "feed_pim/graphql/types/product_status"
require_relative "feed_pim/graphql/types/product_entity"
require_relative "feed_pim/graphql/types/product_entity_type"
require_relative "feed_pim/graphql/types/product_etim_range_value"
require_relative "feed_pim/graphql/types/product_etim_feature_value"
require_relative "feed_pim/graphql/types/product_etim_feature"
require_relative "feed_pim/graphql/types/product_etim_class"
require_relative "feed_pim/graphql/types/product_media_role"
require_relative "feed_pim/graphql/types/product_media"
require_relative "feed_pim/graphql/types/product_packaging"
require_relative "feed_pim/graphql/types/related_product"
require_relative "feed_pim/graphql/types/related_product_relation"
require_relative "feed_pim/graphql/types/product_relation"
require_relative "feed_pim/graphql/types/linked_to_product_relation"
require_relative "feed_pim/graphql/types/linked_to_relation"
require_relative "feed_pim/graphql/types/product"
require_relative "feed_pim/graphql/types/product_page"
require_relative "feed_pim/graphql/decoders"
require_relative "feed_pim/graphql/fragments"
require_relative "feed_pim/graphql/queries/products"
require_relative "feed_pim/graphql/client"

require_relative "feed_pim/client"
require_relative "feed_pim/railtie" if defined?(Rails::Railtie)

# Top-level entry point for the FeedPim Ruby client.
#
# @example
#   FeedPim.configure do |c|
#     c.url           = "https://your-instance.feed-pim.no"
#     c.auth_strategy = :static_token
#     c.static_token  = ENV.fetch("FEED_PIM_TOKEN")
#   end
#   FeedPim.client.products.list(page: 0, size: 100, sort: ["productNo,asc"])
module FeedPim
  class << self
    # The global Configuration instance.
    # @return [FeedPim::Configuration]
    def configuration
      @configuration ||= Configuration.new
    end

    # Yield the configuration for setup.
    # @yieldparam [FeedPim::Configuration] configuration
    # @return [FeedPim::Configuration]
    def configure
      yield(configuration)
      configuration
    end

    # Return a memoized client built from the global configuration.
    # @return [FeedPim::Client]
    def client
      @client ||= Client.new(config: configuration)
    end

    # Reset the global configuration and memoized client. Mostly useful for tests.
    # @return [void]
    def reset!
      @configuration = nil
      @client = nil
    end
  end
end
