# frozen_string_literal: true

RSpec.describe FeedPim::Resources::AttributeGroups do
  include_context "with client"

  it "performs the full CRUD set" do
    stub_request(:get, "#{api_url}/v2/attribute-groups")
      .with(query: { page: "0", size: "10", sort: "sortNo,asc" })
      .to_return(status: 200,
                 body: { content: [{ id: "g1", name: [], sortNo: 0 }],
                         totalElements: 1, totalPages: 1, size: 10, number: 0 }.to_json,
                 headers: { "Content-Type" => "application/json" })
    stub_request(:post, "#{api_url}/v2/attribute-groups")
      .to_return(status: 201, body: { id: "g1" }.to_json,
                 headers: { "Content-Type" => "application/json" })
    stub_request(:get, "#{api_url}/v2/attribute-groups/g1")
      .to_return(status: 200, body: { id: "g1" }.to_json,
                 headers: { "Content-Type" => "application/json" })
    stub_request(:patch, "#{api_url}/v2/attribute-groups/g1")
      .to_return(status: 200, body: { id: "g1", sortNo: 9 }.to_json,
                 headers: { "Content-Type" => "application/json" })
    stub_request(:delete, "#{api_url}/v2/attribute-groups/g1")
      .to_return(status: 204, body: "")

    page = client.attribute_groups.list(page: 0, size: 10, sort: ["sortNo,asc"])
    expect(page.content.first).to be_a(FeedPim::Types::AttributeGroup)
    expect(client.attribute_groups.create(name: []).id).to eq("g1")
    expect(client.attribute_groups.get("g1").id).to eq("g1")
    expect(client.attribute_groups.update("g1", sort_no: 9).sort_no).to eq(9)
    expect(client.attribute_groups.delete("g1")).to be_nil
  end
end
