# frozen_string_literal: true

RSpec.describe FeedPim::Resources::ProductVariants do
  include_context "with client"

  it "lists variants in a CountedList envelope" do
    stub_request(:get, "#{api_url}/v2/products/p1/variants")
      .with(query: { page: "0", size: "10", sort: "sortNo,asc" })
      .to_return(status: 200,
                 body: { content: [{ variantProductId: "v1", productNo: "X-V1", sortNo: 0 }],
                         page: 0, size: 10, totalCount: 1 }.to_json,
                 headers: { "Content-Type" => "application/json" })

    list = client.product_variants.list("p1", page: 0, size: 10, sort: ["sortNo,asc"])
    expect(list).to be_a(FeedPim::Types::CountedList)
    expect(list.content.first).to be_a(FeedPim::Types::ProductVariant)
  end

  it "bulk-adds, bulk-deletes, sorts, and deletes a variant" do
    stub_request(:post, "#{api_url}/v2/products/p1/variants")
      .with(body: { variantProductIds: %w[v1 v2] }.to_json)
      .to_return(status: 200,
                 body: [{ variantProductId: "v1" }, { variantProductId: "v2" }].to_json,
                 headers: { "Content-Type" => "application/json" })
    stub_request(:put, "#{api_url}/v2/products/p1/variants")
      .with(body: { variantProductIds: %w[v1] }.to_json)
      .to_return(status: 200, body: [{ variantProductId: "v1" }].to_json,
                 headers: { "Content-Type" => "application/json" })
    stub_request(:put, "#{api_url}/v2/products/p1/variants/sort")
      .with(body: [{ variantProductId: "v1", sortNo: 0 }].to_json)
      .to_return(status: 200, body: [{ variantProductId: "v1", sortNo: 0 }].to_json,
                 headers: { "Content-Type" => "application/json" })
    stub_request(:delete, "#{api_url}/v2/products/p1/variants/v1")
      .to_return(status: 204, body: "")

    added = client.product_variants.bulk_add("p1", variant_product_ids: %w[v1 v2])
    expect(added.length).to eq(2)
    expect(added.first).to be_a(FeedPim::Types::ProductVariant)

    deleted = client.product_variants.bulk_delete("p1", variant_product_ids: %w[v1])
    expect(deleted.first.variant_product_id).to eq("v1")

    sorted = client.product_variants.sort("p1", [{ variant_product_id: "v1", sort_no: 0 }])
    expect(sorted.first.sort_no).to eq(0)

    expect(client.product_variants.delete("p1", "v1")).to be_nil
  end
end
