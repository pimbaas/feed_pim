# frozen_string_literal: true

RSpec.describe FeedPim::Resources::StructureProducts do
  include_context "with client"

  it "lists / adds / replaces / deletes node products" do
    stub_request(:get, "#{api_url}/v2/structures/s1/nodes/n1/products")
      .with(query: { page: "0", size: "10", sort: "sortNo,asc" })
      .to_return(status: 200,
                 body: { content: [{ productId: "p1", productNo: "X-1", sortNo: 0 }],
                         totalElements: 1, totalPages: 1, size: 10, number: 0 }.to_json,
                 headers: { "Content-Type" => "application/json" })

    stub_request(:post, "#{api_url}/v2/structures/s1/nodes/n1/products")
      .with(body: { products: [{ productId: "p1", sortNo: 0 }] }.to_json)
      .to_return(status: 200, body: [{ productId: "p1", productNo: "X-1" }].to_json,
                 headers: { "Content-Type" => "application/json" })

    stub_request(:put, "#{api_url}/v2/structures/s1/nodes/n1/products")
      .to_return(status: 200, body: [{ productId: "p1" }].to_json,
                 headers: { "Content-Type" => "application/json" })

    stub_request(:delete, "#{api_url}/v2/structures/s1/nodes/n1/products")
      .to_return(status: 204, body: "")

    stub_request(:delete, "#{api_url}/v2/structures/s1/nodes/n1/products/p1")
      .to_return(status: 204, body: "")

    page = client.structure_products.list("s1", "n1", page: 0, size: 10, sort: ["sortNo,asc"])
    expect(page.content.first).to be_a(FeedPim::Types::StructureProductItem)

    added = client.structure_products.add("s1", "n1", products: [{ product_id: "p1", sort_no: 0 }])
    expect(added.first).to be_a(FeedPim::Types::StructureProductItem)

    replaced = client.structure_products.replace("s1", "n1", products: [{ product_id: "p1", sort_no: 0 }])
    expect(replaced.first.product_id).to eq("p1")

    expect(client.structure_products.delete_all("s1", "n1")).to be_nil
    expect(client.structure_products.delete("s1", "n1", "p1")).to be_nil
  end
end
