# frozen_string_literal: true

RSpec.describe FeedPim::Resources::ProductAttributes do
  include_context "with client"

  it "lists product attributes (paginated, with required sort)" do
    stub_request(:get, "#{api_url}/v2/products/p1/attributes")
      .with(query: { page: "0", size: "100", sort: "sortNo,asc" })
      .to_return(status: 200,
                 body: { content: [{ attributeId: "a", dataType: "TEXT" }],
                         totalElements: 1, totalPages: 1, size: 100, number: 0 }.to_json,
                 headers: { "Content-Type" => "application/json" })

    page = client.product_attributes.list("p1", page: 0, size: 100, sort: ["sortNo,asc"])
    expect(page.content.first).to be_a(FeedPim::Types::ProductAttribute)
    expect(page.content.first.attribute_id).to eq("a")
  end

  it "iterates every attribute across all pages with #each" do
    stub_request(:get, "#{api_url}/v2/products/p1/attributes")
      .with(query: { page: "0", size: "200", sort: "sortNo,asc" })
      .to_return(status: 200,
                 body: { content: [{ attributeId: "a1" }], totalElements: 2,
                         totalPages: 2, size: 200, number: 0 }.to_json,
                 headers: { "Content-Type" => "application/json" })
    stub_request(:get, "#{api_url}/v2/products/p1/attributes")
      .with(query: { page: "1", size: "200", sort: "sortNo,asc" })
      .to_return(status: 200,
                 body: { content: [{ attributeId: "a2" }], totalElements: 2,
                         totalPages: 2, size: 200, number: 1 }.to_json,
                 headers: { "Content-Type" => "application/json" })

    ids = client.product_attributes.each("p1", size: 200).map(&:attribute_id)
    expect(ids).to eq(%w[a1 a2])
  end

  it "gets a single product attribute" do
    stub_request(:get, "#{api_url}/v2/products/p1/attributes/a")
      .to_return(status: 200,
                 body: { attributeId: "a", dataType: "TEXT" }.to_json,
                 headers: { "Content-Type" => "application/json" })

    expect(client.product_attributes.get("p1", "a").attribute_id).to eq("a")
  end

  it "upserts a product attribute" do
    stub_request(:put, "#{api_url}/v2/products/p1/attributes/a")
      .with(body: hash_including("value" => hash_including("universalText" => "red")))
      .to_return(status: 200,
                 body: { attributeId: "a", dataType: "TEXT" }.to_json,
                 headers: { "Content-Type" => "application/json" })

    pa = client.product_attributes.upsert("p1", "a", value: { universal_text: "red" })
    expect(pa).to be_a(FeedPim::Types::ProductAttribute)
  end

  it "bulk-upserts product attributes" do
    stub_request(:post, "#{api_url}/v2/products/p1/attributes/bulk")
      .with(body: { attributes: [{ attributeId: "a", value: { universalText: "red" } }] }.to_json)
      .to_return(status: 200,
                 body: [{ attributeId: "a", dataType: "TEXT" }].to_json,
                 headers: { "Content-Type" => "application/json" })

    list = client.product_attributes.bulk_upsert("p1",
                                                 attributes: [{ attribute_id: "a",
                                                                value: { universal_text: "red" } }])
    expect(list.length).to eq(1)
    expect(list.first).to be_a(FeedPim::Types::ProductAttribute)
  end

  it "returns nil when a bulk upsert is only accepted" do
    stub_request(:post, "#{api_url}/v2/products/p1/attributes/bulk?async=true").to_return(status: 202, body: "")

    expect(client.product_attributes.bulk_upsert("p1", async: true, attributes: [])).to be_nil
  end

  it "deletes a product attribute" do
    stub_request(:delete, "#{api_url}/v2/products/p1/attributes/a")
      .to_return(status: 204, body: "")
    expect(client.product_attributes.delete("p1", "a")).to be_nil
  end
end
