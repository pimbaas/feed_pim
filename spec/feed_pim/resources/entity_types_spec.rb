# frozen_string_literal: true

RSpec.describe FeedPim::Resources::EntityTypes do
  include_context "with client"

  it "performs the full CRUD set" do
    stub_request(:get, "#{api_url}/v2/entity-types")
      .with(query: { page: "0", size: "10", sort: "sortNo,asc" })
      .to_return(status: 200,
                 body: { content: [{ id: "et1" }],
                         totalElements: 1, totalPages: 1, size: 10, number: 0 }.to_json,
                 headers: { "Content-Type" => "application/json" })
    stub_request(:post, "#{api_url}/v2/entity-types")
      .to_return(status: 201, body: { id: "et1" }.to_json,
                 headers: { "Content-Type" => "application/json" })
    stub_request(:get, "#{api_url}/v2/entity-types/et1")
      .to_return(status: 200, body: { id: "et1" }.to_json,
                 headers: { "Content-Type" => "application/json" })
    stub_request(:patch, "#{api_url}/v2/entity-types/et1")
      .to_return(status: 200, body: { id: "et1", sortNo: 7 }.to_json,
                 headers: { "Content-Type" => "application/json" })
    stub_request(:delete, "#{api_url}/v2/entity-types/et1")
      .to_return(status: 204, body: "")

    page = client.entity_types.list(page: 0, size: 10, sort: ["sortNo,asc"])
    expect(page.content.first).to be_a(FeedPim::Types::EntityType)
    expect(client.entity_types.create(name: []).id).to eq("et1")
    expect(client.entity_types.get("et1").id).to eq("et1")
    expect(client.entity_types.update("et1", sort_no: 7).sort_no).to eq(7)
    expect(client.entity_types.delete("et1")).to be_nil
  end
end
