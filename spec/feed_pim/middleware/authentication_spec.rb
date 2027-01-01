# frozen_string_literal: true

RSpec.describe FeedPim::Middleware::Authentication do
  describe "static-token client" do
    include_context "with client"

    it "sends Authorization header" do
      stub = stub_request(:get, "#{api_url}/v2/languages")
             .with(headers: { "Authorization" => auth_header })
             .to_return(status: 200, body: "[]", headers: { "Content-Type" => "application/json" })

      client.languages.list
      expect(stub).to have_been_requested
    end

    it "does NOT retry on 401 with a static token (refresh is a no-op)" do
      stub = stub_request(:get, "#{api_url}/v2/languages")
             .to_return(status: 401, body: "{}", headers: { "Content-Type" => "application/json" })

      expect { client.languages.list }.to raise_error(FeedPim::AuthenticationError)
      expect(stub).to have_been_requested.once
    end
  end

  describe "client-credentials client" do
    include_context "with client credentials config"

    let(:client) { FeedPim::Client.new(config: config) }

    it "refreshes the token and retries once on 401" do
      stub_request(:post, token_url)
        .to_return(
          { status: 200, body: { access_token: "first", expires_in: 3600 }.to_json,
            headers: { "Content-Type" => "application/json" } },
          { status: 200, body: { access_token: "second", expires_in: 3600 }.to_json,
            headers: { "Content-Type" => "application/json" } }
        )

      first_call = stub_request(:get, "#{api_url}/v2/languages")
                   .with(headers: { "Authorization" => "Bearer first" })
                   .to_return(status: 401, body: "{}",
                              headers: { "Content-Type" => "application/json" })
      second_call = stub_request(:get, "#{api_url}/v2/languages")
                    .with(headers: { "Authorization" => "Bearer second" })
                    .to_return(status: 200, body: "[]",
                               headers: { "Content-Type" => "application/json" })

      client.languages.list
      expect(first_call).to have_been_requested
      expect(second_call).to have_been_requested
    end

    it "repeats a write with its own body, not with the 401 answer" do
      stub_request(:post, token_url)
        .to_return(status: 200, body: { access_token: "t" }.to_json, headers: { "Content-Type" => "application/json" })
      bodies = []
      stub_request(:patch, "#{api_url}/v2/products/x").to_return do |request|
        bodies << request.body
        { status: bodies.one? ? 401 : 200, body: { title: "Unauthorized" }.to_json,
          headers: { "Content-Type" => "application/json" } }
      end

      client.products.patch("x", product_no: "1")
      expect(bodies).to eq([{ productNo: "1" }.to_json] * 2)
    end
  end
end
