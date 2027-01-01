# frozen_string_literal: true

module FeedPim
  # Configuration for FeedPim clients.
  #
  # @example Static token
  #   FeedPim.configure do |c|
  #     c.url           = "https://your-instance.feed-pim.no"
  #     c.auth_strategy = :static_token
  #     c.static_token  = ENV.fetch("FEED_PIM_TOKEN")
  #   end
  #
  # @example OAuth client credentials
  #   FeedPim.configure do |c|
  #     c.url            = "https://your-instance.feed-pim.no"
  #     c.auth_strategy  = :client_credentials
  #     c.client_id      = ENV.fetch("FEED_PIM_CLIENT_ID")
  #     c.client_secret  = ENV.fetch("FEED_PIM_CLIENT_SECRET")
  #     c.token_url      = "https://your-instance.feed-pim.no/token-server/oauth/token"
  #   end
  class Configuration
    DEFAULT_API_PATH = "/api"

    # @return [String, nil]
    attr_accessor :url
    # @return [String]
    attr_accessor :api_path
    # @return [Symbol]
    attr_accessor :auth_strategy
    # @return [String, nil]
    attr_accessor :static_token, :client_id, :client_secret, :token_url, :scope
    # @return [Integer]
    attr_accessor :open_timeout, :read_timeout, :write_timeout, :max_retries
    # @return [Numeric] the longest wait before a repeat. A longer Retry-After is not waited for.
    attr_accessor :max_retry_wait
    # @return [String]
    attr_accessor :user_agent
    # @return [Object, nil]
    attr_accessor :logger, :instrumenter
    # @return [Symbol]
    attr_accessor :faraday_adapter

    def initialize
      @api_path = DEFAULT_API_PATH
      @auth_strategy = :static_token
      @open_timeout = 5
      @read_timeout = 30
      @write_timeout = 30
      @max_retries = 3
      @max_retry_wait = 30
      @user_agent = "feed_pim-ruby/#{FeedPim::VERSION}"
      @faraday_adapter = nil # nil means Faraday.default_adapter at use-time
    end

    # Full base URL (host + api_path) for resource requests.
    # @return [String, nil]
    def base_url
      return nil unless url

      "#{url.chomp("/")}#{api_path}"
    end

    # Returns a duplicate of this configuration.
    # @return [Configuration]
    def dup
      copy = self.class.new
      instance_variables.each { |ivar| copy.instance_variable_set(ivar, instance_variable_get(ivar)) }
      copy
    end

    # @raise [ArgumentError] when required fields are missing for the chosen strategy.
    def validate!
      raise ArgumentError, "url is required" unless url

      case auth_strategy
      when :static_token
        raise ArgumentError, "static_token is required when auth_strategy is :static_token" unless static_token
      when :client_credentials
        raise ArgumentError, "client_id is required for :client_credentials" unless client_id
        raise ArgumentError, "client_secret is required for :client_credentials" unless client_secret
        raise ArgumentError, "token_url is required for :client_credentials" unless token_url
      else
        raise ArgumentError, "auth_strategy must be :static_token or :client_credentials, " \
                             "got #{auth_strategy.inspect}"
      end
    end
  end
end
