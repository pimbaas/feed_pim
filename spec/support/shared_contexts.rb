# frozen_string_literal: true

RSpec.shared_context "with static token config" do
  let(:base_url) { "https://test.feed-pim.no" }
  let(:api_url) { "#{base_url}/api" }
  let(:static_token) { "test-static-token" }

  let(:config) do
    cfg = FeedPim::Configuration.new
    cfg.url = base_url
    cfg.auth_strategy = :static_token
    cfg.static_token = static_token
    cfg
  end
end

RSpec.shared_context "with client credentials config" do
  let(:base_url) { "https://test.feed-pim.no" }
  let(:api_url) { "#{base_url}/api" }
  let(:client_id) { "test-id" }
  let(:client_secret) { "test-secret" }
  let(:token_url) { "#{base_url}/token-server/oauth/token" }
  let(:access_token) { "test-access-token" }

  let(:config) do
    cfg = FeedPim::Configuration.new
    cfg.url = base_url
    cfg.auth_strategy = :client_credentials
    cfg.client_id = client_id
    cfg.client_secret = client_secret
    cfg.token_url = token_url
    cfg
  end

  before do
    stub_request(:post, token_url)
      .to_return(
        status: 200,
        body: { access_token: access_token, expires_in: 3600, token_type: "Bearer" }.to_json,
        headers: { "Content-Type" => "application/json" }
      )
  end
end

RSpec.shared_context "with client" do
  include_context "with static token config"

  let(:client) { FeedPim::Client.new(config: config) }
  let(:auth_header) { "Bearer #{static_token}" }
end
