# frozen_string_literal: true

module FeedPim
  # Top-level client. Builds a Faraday connection from a {Configuration} and
  # exposes lazily-instantiated resource objects:
  #
  # @example
  #   client.products.list(page: 0, size: 100, sort: ["productNo,asc"])
  #   client.product_attributes.list(product_id, page: 0, size: 100)
  #
  # A Client is **not** thread-safe; the underlying Faraday connection is
  # single-threaded. Create one Client per worker thread, or synchronize
  # externally. The `ClientCredentials` authenticator's token cache *is*
  # thread-safe.
  class Client
    # @return [Faraday::Connection]
    attr_reader :connection

    # @return [FeedPim::Configuration]
    attr_reader :config

    def initialize(config: FeedPim.configuration)
      @config = config.dup
      @config.validate!
      @authenticator = build_authenticator
      @connection = build_connection
    end

    # @return [Resources::Products]
    def products = @products ||= Resources::Products.new(self)

    # @return [Resources::ProductAttributes]
    def product_attributes = @product_attributes ||= Resources::ProductAttributes.new(self)

    # @return [Resources::ProductTemplates]
    def product_templates = @product_templates ||= Resources::ProductTemplates.new(self)

    # @return [Resources::Attributes]
    def attributes = @attributes ||= Resources::Attributes.new(self)

    # @return [Resources::AttributeGroups]
    def attribute_groups = @attribute_groups ||= Resources::AttributeGroups.new(self)

    # @return [Resources::ProductStatuses]
    def product_statuses = @product_statuses ||= Resources::ProductStatuses.new(self)

    # @return [Resources::Languages]
    def languages = @languages ||= Resources::Languages.new(self)

    # @return [Resources::Structures]
    def structures = @structures ||= Resources::Structures.new(self)

    # @return [Resources::StructureNodes]
    def structure_nodes = @structure_nodes ||= Resources::StructureNodes.new(self)

    # @return [Resources::StructureProducts]
    def structure_products = @structure_products ||= Resources::StructureProducts.new(self)

    # @return [Resources::ProductMedia]
    def product_media = @product_media ||= Resources::ProductMedia.new(self)

    # @return [Resources::ProductRelations]
    def product_relations = @product_relations ||= Resources::ProductRelations.new(self)

    # @return [Resources::ProductVariants]
    def product_variants = @product_variants ||= Resources::ProductVariants.new(self)

    # @return [Resources::ProductEtimClasses]
    def product_etim_classes = @product_etim_classes ||= Resources::ProductEtimClasses.new(self)

    # @return [Resources::ProductEtimFeatures]
    def product_etim_features = @product_etim_features ||= Resources::ProductEtimFeatures.new(self)

    # @return [Resources::ProductEpds]
    def product_epds = @product_epds ||= Resources::ProductEpds.new(self)

    # @return [Resources::Relations]
    def relations = @relations ||= Resources::Relations.new(self)

    # @return [Resources::EntityTypes]
    def entity_types = @entity_types ||= Resources::EntityTypes.new(self)

    # @return [Resources::Entities]
    def entities = @entities ||= Resources::Entities.new(self)

    # @return [Resources::EntityAttributes]
    def entity_attributes = @entity_attributes ||= Resources::EntityAttributes.new(self)

    # @return [Resources::DataRegisters]
    def data_registers = @data_registers ||= Resources::DataRegisters.new(self)

    # @return [Resources::DataRegisterLines]
    def data_register_lines = @data_register_lines ||= Resources::DataRegisterLines.new(self)

    # @return [Resources::FileTypes]
    def file_types = @file_types ||= Resources::FileTypes.new(self)

    # @return [Resources::MediaRoles]
    def media_roles = @media_roles ||= Resources::MediaRoles.new(self)

    # @return [Resources::ExternalJobConfigs]
    def external_job_configs = @external_job_configs ||= Resources::ExternalJobConfigs.new(self)

    # @return [FeedPim::GraphQL::Client] GraphQL client sharing this connection
    def graphql = @graphql ||= FeedPim::GraphQL::Client.new(self)

    private

    def build_authenticator
      case @config.auth_strategy
      when :static_token
        Auth::StaticToken.new(@config.static_token)
      when :client_credentials
        Auth::ClientCredentials.new(
          client_id: @config.client_id,
          client_secret: @config.client_secret,
          token_url: @config.token_url,
          scope: @config.scope,
          faraday_adapter: @config.faraday_adapter
        )
      end
    end

    def build_connection
      Faraday.new(
        url: @config.url,
        headers: { "User-Agent" => @config.user_agent },
        request: { params_encoder: Faraday::FlatParamsEncoder }
      ) do |f|
        f.use FeedPim::Middleware::NetworkErrors
        f.use FeedPim::Middleware::Instrumentation, instrumenter: @config.instrumenter
        f.request :retry, retry_options
        f.use FeedPim::Middleware::Authentication, authenticator: @authenticator
        f.use FeedPim::Middleware::ErrorMapper
        f.request :json
        f.response :json, content_type: /json/
        f.options.open_timeout = @config.open_timeout
        f.options.read_timeout = @config.read_timeout
        f.options.write_timeout = @config.write_timeout
        f.adapter(*Array(@config.faraday_adapter || Faraday.default_adapter))
      end
    end

    def retry_options
      {
        max: @config.max_retries,
        interval: 0.1,
        backoff_factor: 2,
        max_interval: @config.max_retry_wait,
        methods: %i[get head put delete],
        retry_if: method(:safe_to_repeat?),
        header_parser_block: method(:seconds_to_wait),
        exceptions: [
          # ErrorMapper has already turned 429 and 503 into these when retry sees them.
          FeedPim::TooManyRequestsError, FeedPim::ServiceUnavailableError,
          Errno::ETIMEDOUT, Errno::ECONNRESET, Errno::ECONNREFUSED, Errno::EPIPE,
          Faraday::TimeoutError, Faraday::ConnectionFailed
        ]
      }
    end

    # Decides for POST and PATCH. A 429 was never carried out; any other failure
    # may have been, unless the request is a GraphQL query.
    def safe_to_repeat?(env, error)
      error.is_a?(FeedPim::TooManyRequestsError) || env.request.context&.dig(:read_only) || false
    end

    # @param header [String, nil] a Retry-After or RateLimit-Reset value
    # @return [Float, nil]
    def seconds_to_wait(header)
      Float(header, exception: false) || (Time.httpdate(header) - Time.now if header)
    rescue ArgumentError
      nil
    end
  end
end
