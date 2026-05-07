# frozen_string_literal: true

RSpec.describe FeedPim::Resources::ProductRelations do
  include_context "with client"

  it "lists relations using the CountedList envelope" do
    stub_request(:get, "#{api_url}/v2/products/p1/relations/rt1")
      .with(query: { page: "0", size: "10" })
      .to_return(status: 200,
                 body: { content: [{ targetProductId: "p2", quantity: 1, sortNo: 0,
                                     inherited: false }],
                         page: 0, size: 10, totalCount: 1 }.to_json,
                 headers: { "Content-Type" => "application/json" })

    list = client.product_relations.list_by_type("p1", "rt1", page: 0, size: 10)
    expect(list).to be_a(FeedPim::Types::CountedList)
    expect(list.total_count).to eq(1)
    expect(list).to be_last
    expect(list.content.first).to be_a(FeedPim::Types::ProductRelation)
    expect(list.content.first.target_product_id).to eq("p2")
  end

  it "upserts / deletes a single relation" do
    stub_request(:put, "#{api_url}/v2/products/p1/relations/rt1/products/p2")
      .with(body: { quantity: 2, sortNo: 1 }.to_json)
      .to_return(status: 200,
                 body: { targetProductId: "p2", quantity: 2 }.to_json,
                 headers: { "Content-Type" => "application/json" })
    stub_request(:delete, "#{api_url}/v2/products/p1/relations/rt1/products/p2")
      .to_return(status: 204, body: "")

    rel = client.product_relations.upsert("p1", "rt1", "p2", quantity: 2, sort_no: 1)
    expect(rel.quantity).to eq(2)
    expect(client.product_relations.delete("p1", "rt1", "p2")).to be_nil
  end

  it "bulk adds, bulk deletes, deletes all by type, and returns a summary" do
    stub_request(:post, "#{api_url}/v2/products/p1/relations/rt1/products")
      .with(body: { relatedProductIds: %w[p2 p3] }.to_json)
      .to_return(status: 200,
                 body: [{ targetProductId: "p2" }, { targetProductId: "p3" }].to_json,
                 headers: { "Content-Type" => "application/json" })
    stub_request(:delete, "#{api_url}/v2/products/p1/relations/rt1/products")
      .with(body: { relatedProductIds: %w[p2] }.to_json)
      .to_return(status: 204, body: "")
    stub_request(:delete, "#{api_url}/v2/products/p1/relations/rt1")
      .to_return(status: 204, body: "")
    stub_request(:get, "#{api_url}/v2/products/p1/relations/summary")
      .to_return(status: 200,
                 body: { relations: [{ relationTypeId: "rt1", count: 2, inherited: false }] }.to_json,
                 headers: { "Content-Type" => "application/json" })

    added = client.product_relations.bulk_add("p1", "rt1", related_product_ids: %w[p2 p3])
    expect(added.length).to eq(2)
    expect(added.first).to be_a(FeedPim::Types::ProductRelation)

    expect(client.product_relations.bulk_delete("p1", "rt1", related_product_ids: %w[p2])).to be_nil
    expect(client.product_relations.delete_all_by_type("p1", "rt1")).to be_nil

    summary = client.product_relations.summary("p1")
    expect(summary.first).to be_a(FeedPim::Types::ProductRelationSummaryItem)
    expect(summary.first.count).to eq(2)
  end
end
