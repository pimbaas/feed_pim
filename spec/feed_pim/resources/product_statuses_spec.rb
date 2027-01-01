# frozen_string_literal: true

RSpec.describe FeedPim::Resources::ProductStatuses do
  include_context "with client"

  it "performs the full CRUD set plus make_default" do
    stub_request(:get, "#{api_url}/v2/product-statuses")
      .with(query: { page: "0", size: "10", sort: "sortNo,asc" })
      .to_return(status: 200,
                 body: { content: [{ id: "s1", default: true, active: true }],
                         totalElements: 1, totalPages: 1, size: 10, number: 0 }.to_json,
                 headers: { "Content-Type" => "application/json" })
    stub_request(:post, "#{api_url}/v2/product-statuses")
      .to_return(status: 201, body: { id: "s1" }.to_json,
                 headers: { "Content-Type" => "application/json" })
    stub_request(:get, "#{api_url}/v2/product-statuses/s1")
      .to_return(status: 200, body: { id: "s1" }.to_json,
                 headers: { "Content-Type" => "application/json" })
    stub_request(:patch, "#{api_url}/v2/product-statuses/s1")
      .to_return(status: 200, body: { id: "s1", sortNo: 1 }.to_json,
                 headers: { "Content-Type" => "application/json" })
    stub_request(:delete, "#{api_url}/v2/product-statuses/s1")
      .to_return(status: 204, body: "")
    stub_request(:put, "#{api_url}/v2/product-statuses/s1/default")
      .to_return(status: 200, body: { id: "s1", default: true }.to_json,
                 headers: { "Content-Type" => "application/json" })

    page = client.product_statuses.list(page: 0, size: 10, sort: ["sortNo,asc"])
    expect(page.content.first).to be_a(FeedPim::Types::ProductStatus)
    expect(page.content.first).to have_attributes(default: true, default_status: true)

    expect(client.product_statuses.create(name: []).id).to eq("s1")
    expect(client.product_statuses.get("s1").id).to eq("s1")
    expect(client.product_statuses.update("s1", sort_no: 1).sort_no).to eq(1)
    expect(client.product_statuses.delete("s1")).to be_nil
    expect(client.product_statuses.make_default("s1").default_status).to be(true)
  end
end
