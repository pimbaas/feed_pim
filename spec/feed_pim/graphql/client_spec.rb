# frozen_string_literal: true

RSpec.describe FeedPim::GraphQL::Client do
  include_context "with client"

  it "POSTs to /api/graphql with query + variables and returns the data section" do
    stub_request(:post, "#{api_url}/graphql")
      .with(headers: { "Authorization" => auth_header })
      .with do |req|
        body = JSON.parse(req.body)
        body["query"].include?("products(") &&
          body["variables"] == { "page" => 0, "size" => 1 }
      end
      .to_return(status: 200,
                 body: { data: { products: { content: [], pageNumber: 0, pageSize: 1,
                                             totalElements: 0, totalPages: 0 } } }.to_json,
                 headers: { "Content-Type" => "application/json" })

    data = client.graphql.execute("query { products(page: $p, size: $s) { content { id } } }",
                                  variables: { page: 0, size: 1 })
    expect(data).to include("products")
    expect(data["products"]).to include("content" => [])
  end

  it "raises GraphQL::Error when the response includes an errors[] array" do
    stub_request(:post, "#{api_url}/graphql")
      .to_return(status: 200,
                 body: { errors: [{ message: "boom", path: ["products"] }],
                         data: { products: nil } }.to_json,
                 headers: { "Content-Type" => "application/json" })

    expect { client.graphql.execute("query { products { id } }") }
      .to raise_error(FeedPim::GraphQL::Error) do |err|
        expect(err.message).to eq("boom")
        expect(err.graphql_errors.first["path"]).to eq(["products"])
        expect(err.data).to eq("products" => nil)
      end
  end

  it "raises InvalidResponseError when the answer is not JSON" do
    config.max_retries = 0
    stub_request(:post, "#{api_url}/graphql")
      .to_return(status: 200, body: "<html></html>", headers: { "Content-Type" => "text/html" })

    expect { client.graphql.execute("query { products { id } }") }.to raise_error(FeedPim::InvalidResponseError)
  end

  it "exposes a memoized .products helper" do
    expect(client.graphql.products).to be_a(FeedPim::GraphQL::Queries::Products)
    expect(client.graphql.products).to be(client.graphql.products)
  end
end
