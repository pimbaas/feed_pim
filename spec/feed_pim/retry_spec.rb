# frozen_string_literal: true

RSpec.describe "Retries" do
  include_context "with client"

  let(:json) { { "Content-Type" => "application/json" } }
  let(:ok) { { status: 200, body: { id: "x" }.to_json, headers: json } }
  let(:product_url) { "#{api_url}/v2/products/x" }

  before { allow_any_instance_of(Faraday::Retry::Middleware).to receive(:sleep) } # rubocop:disable RSpec/AnyInstance

  def failing_with(status) = { status: status, body: "{}", headers: json }

  [429, 503].each do |status|
    it "repeats a read after #{status}" do
      stub_request(:get, product_url).to_return(failing_with(status), ok)
      expect(client.products.get("x").id).to eq("x")
    end
  end

  it "gives up with the last error" do
    request = stub_request(:get, product_url).to_return(failing_with(503))
    expect { client.products.get("x") }.to raise_error(FeedPim::ServiceUnavailableError)
    expect(request).to have_been_made.times(config.max_retries + 1)
  end

  it "does not wait for a Retry-After above the limit" do
    request = stub_request(:get, product_url)
              .to_return(status: 429, body: "{}", headers: json.merge("Retry-After" => "3600"))
    expect { client.products.get("x") }.to raise_error(FeedPim::TooManyRequestsError)
    expect(request).to have_been_made.once
  end

  it "waits no longer than max_retry_wait" do
    config.max_retry_wait = 1
    request = stub_request(:get, product_url)
              .to_return(status: 429, body: "{}", headers: json.merge("Retry-After" => "5"))
    expect { client.products.get("x") }.to raise_error(FeedPim::TooManyRequestsError)
    expect(request).to have_been_made.once
  end

  it "repeats a read after 502 and 504, but not a create" do
    stub_request(:get, product_url).to_return(failing_with(502), failing_with(504), ok)
    expect(client.products.get("x").id).to eq("x")
    request = stub_request(:post, "#{api_url}/v2/products").to_return(failing_with(504))
    expect { client.products.create(product_no: "1") }.to raise_error(FeedPim::GatewayError)
    expect(request).to have_been_made.once
  end

  context "with client credentials" do
    include_context "with client credentials config"

    let(:client) { FeedPim::Client.new(config: config) }

    it "waits as long as the token server asks for" do
      waits = []
      allow_any_instance_of(Faraday::Retry::Middleware).to receive(:sleep) { |_, seconds| waits << seconds } # rubocop:disable RSpec/AnyInstance
      stub_request(:post, token_url)
        .to_return({ status: 429, headers: { "Retry-After" => "2" } },
                   { status: 200, body: { access_token: "t" }.to_json, headers: json })
      stub_request(:get, product_url).to_return(ok)

      expect(client.products.get("x").id).to eq("x")
      expect(waits).to eq([2])
    end
  end

  it "repeats a read after a page that is not JSON" do
    stub_request(:get, product_url)
      .to_return({ status: 200, body: "<html></html>", headers: { "Content-Type" => "text/html" } }, ok)
    expect(client.products.get("x").id).to eq("x")
  end

  it "repeats a create after 429, which was never carried out" do
    stub_request(:post, "#{api_url}/v2/products").to_return(failing_with(429), ok)
    expect(client.products.create(product_no: "1").id).to eq("x")
  end

  it "does not repeat a create that may have been carried out" do
    request = stub_request(:post, "#{api_url}/v2/products").to_return(failing_with(503))
    expect { client.products.create(product_no: "1") }.to raise_error(FeedPim::ServiceUnavailableError)
    expect(request).to have_been_made.once
  end

  describe "GraphQL" do
    let(:url) { "#{api_url}/graphql" }
    let(:data) { { status: 200, body: { data: { ok: 1 } }.to_json, headers: json } }

    it "repeats a query after 503 and after a timeout, with the same body" do
      request = stub_request(:post, url).with(body: { query: "query { ok }" }.to_json)
                                        .to_return(failing_with(503)).then.to_timeout.then.to_return(data)
      expect(client.graphql.execute("query { ok }")).to eq("ok" => 1)
      expect(request).to have_been_made.times(3)
    end

    it "does not repeat a mutation" do
      request = stub_request(:post, url).to_return(failing_with(503))
      expect { client.graphql.execute("mutation { ok }") }.to raise_error(FeedPim::ServiceUnavailableError)
      expect(request).to have_been_made.once
    end
  end
end
