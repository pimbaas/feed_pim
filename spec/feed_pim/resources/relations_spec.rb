# frozen_string_literal: true

RSpec.describe FeedPim::Resources::Relations do
  include_context "with client"

  it "performs the full CRUD set" do
    stub_request(:get, "#{api_url}/v2/relations")
      .with(query: { page: "0", size: "10", sort: "sortNo,asc" })
      .to_return(status: 200,
                 body: { content: [{ id: "r1", countEnabled: true }],
                         totalElements: 1, totalPages: 1, size: 10, number: 0 }.to_json,
                 headers: { "Content-Type" => "application/json" })
    stub_request(:post, "#{api_url}/v2/relations")
      .to_return(status: 201, body: { id: "r1" }.to_json,
                 headers: { "Content-Type" => "application/json" })
    stub_request(:get, "#{api_url}/v2/relations/r1")
      .to_return(status: 200, body: { id: "r1" }.to_json,
                 headers: { "Content-Type" => "application/json" })
    stub_request(:patch, "#{api_url}/v2/relations/r1")
      .to_return(status: 200, body: { id: "r1", sortNo: 5 }.to_json,
                 headers: { "Content-Type" => "application/json" })
    stub_request(:delete, "#{api_url}/v2/relations/r1")
      .to_return(status: 204, body: "")

    page = client.relations.list(page: 0, size: 10, sort: ["sortNo,asc"])
    expect(page.content.first).to be_a(FeedPim::Types::Relation)
    expect(page.content.first.count_enabled).to be(true)

    expect(client.relations.create(name: []).id).to eq("r1")
    expect(client.relations.get("r1").id).to eq("r1")
    expect(client.relations.update("r1", sort_no: 5).sort_no).to eq(5)
    expect(client.relations.delete("r1")).to be_nil
  end
end
