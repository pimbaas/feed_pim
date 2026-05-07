# frozen_string_literal: true

RSpec.describe FeedPim::Resources::ProductEtimClasses do
  include_context "with client"

  it "lists ETIM classes with version metadata and decoded nested class" do
    stub_request(:get, "#{api_url}/v2/products/p1/etim")
      .with(query: { page: "0", size: "10" })
      .to_return(status: 200,
                 body: { content: [{ version: 8,
                                     etimClass: { id: 1, classId: "EC000001", name: "Pipe" },
                                     inherited: false }],
                         totalElements: 1, totalPages: 1, size: 10, number: 0 }.to_json,
                 headers: { "Content-Type" => "application/json" })

    page = client.product_etim_classes.list("p1", page: 0, size: 10)
    item = page.content.first
    expect(item).to be_a(FeedPim::Types::ProductEtimClassWithVersion)
    expect(item.etim_class).to be_a(FeedPim::Types::ProductEtimClass)
    expect(item.etim_class.class_id).to eq("EC000001")
    expect(item.version).to eq(8)
  end

  it "updates / gets / deletes by version" do
    stub_request(:put, "#{api_url}/v2/products/p1/etim")
      .with(body: { version: 8, classId: "EC000001" }.to_json)
      .to_return(status: 200,
                 body: { id: 1, classId: "EC000001", name: "Pipe" }.to_json,
                 headers: { "Content-Type" => "application/json" })
    stub_request(:get, "#{api_url}/v2/products/p1/etim/8")
      .to_return(status: 200,
                 body: { etimClass: { id: 1, classId: "EC000001", name: "Pipe" },
                         inherited: false }.to_json,
                 headers: { "Content-Type" => "application/json" })
    stub_request(:delete, "#{api_url}/v2/products/p1/etim/8")
      .to_return(status: 204, body: "")

    updated = client.product_etim_classes.update("p1", version: 8, class_id: "EC000001")
    expect(updated).to be_a(FeedPim::Types::ProductEtimClass)
    expect(updated.class_id).to eq("EC000001")

    fetched = client.product_etim_classes.get("p1", 8)
    expect(fetched).to be_a(FeedPim::Types::ProductEtimClassWithVersion)
    expect(fetched.etim_class.name).to eq("Pipe")

    expect(client.product_etim_classes.delete("p1", 8)).to be_nil
  end
end
