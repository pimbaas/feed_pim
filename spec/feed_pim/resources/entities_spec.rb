# frozen_string_literal: true

RSpec.describe FeedPim::Resources::Entities do
  include_context "with client"

  it "performs the full CRUD set scoped to an entity type" do
    stub_request(:get, "#{api_url}/v2/entity-types/et1/entities")
      .with(query: { page: "0", size: "10", sort: "sortNo,asc" })
      .to_return(status: 200,
                 body: { content: [{ id: "e1", entityTypeId: "et1" }],
                         totalElements: 1, totalPages: 1, size: 10, number: 0 }.to_json,
                 headers: { "Content-Type" => "application/json" })
    stub_request(:post, "#{api_url}/v2/entity-types/et1/entities")
      .to_return(status: 201, body: { id: "e1", entityTypeId: "et1" }.to_json,
                 headers: { "Content-Type" => "application/json" })
    stub_request(:get, "#{api_url}/v2/entity-types/et1/entities/e1")
      .to_return(status: 200, body: { id: "e1" }.to_json,
                 headers: { "Content-Type" => "application/json" })
    stub_request(:patch, "#{api_url}/v2/entity-types/et1/entities/e1")
      .to_return(status: 200, body: { id: "e1", sortNo: 3 }.to_json,
                 headers: { "Content-Type" => "application/json" })
    stub_request(:delete, "#{api_url}/v2/entity-types/et1/entities/e1")
      .to_return(status: 204, body: "")

    page = client.entities.list("et1", page: 0, size: 10, sort: ["sortNo,asc"])
    expect(page.content.first).to be_a(FeedPim::Types::Entity)
    expect(page.content.first.entity_type_id).to eq("et1")
    expect(client.entities.create("et1", name: []).id).to eq("e1")
    expect(client.entities.get("et1", "e1").id).to eq("e1")
    expect(client.entities.update("et1", "e1", sort_no: 3).sort_no).to eq(3)
    expect(client.entities.delete("et1", "e1")).to be_nil
  end

  it "iterates every entity across all pages with #each" do
    %w[e1 e2].each_with_index do |id, number|
      stub_request(:get, "#{api_url}/v2/entity-types/et1/entities")
        .with(query: { page: number.to_s, size: "100", sort: "sortNo,asc" })
        .to_return(status: 200, body: { content: [{ id: id }], totalPages: 2, number: number }.to_json,
                   headers: { "Content-Type" => "application/json" })
    end

    expect(client.entities.each("et1").map(&:id)).to eq(%w[e1 e2])
  end
end
