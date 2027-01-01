# frozen_string_literal: true

RSpec.describe FeedPim::Resources::StructureNodes do
  include_context "with client"

  it "lists nodes and node children with camelized filter params" do
    stub_request(:get, "#{api_url}/v2/structures/s1/nodes")
      .with(query: { page: "0", size: "10", sort: "sortNo,asc", level: "2" })
      .to_return(status: 200,
                 body: { content: [{ id: "n1", level: 2, parentId: "n0" }],
                         totalElements: 1, totalPages: 1, size: 10, number: 0 }.to_json,
                 headers: { "Content-Type" => "application/json" })

    stub_request(:get, "#{api_url}/v2/structures/s1/nodes/n1/children")
      .with(query: { page: "0", size: "10", sort: "sortNo,asc", nodeTypes: "FOLDER" })
      .to_return(status: 200,
                 body: { content: [{ id: "n2", nodeType: "FOLDER", parentId: "n1" }],
                         totalElements: 1, totalPages: 1, size: 10, number: 0 }.to_json,
                 headers: { "Content-Type" => "application/json" })

    page = client.structure_nodes.list("s1", page: 0, size: 10, sort: ["sortNo,asc"], level: 2)
    expect(page.content.first).to be_a(FeedPim::Types::StructureNodeItem)

    children = client.structure_nodes.list_children("s1", "n1",
                                                    page: 0, size: 10, sort: ["sortNo,asc"],
                                                    node_types: "FOLDER")
    expect(children.content.first).to be_a(FeedPim::Types::StructureNodeChildItem)
  end

  it "creates / gets / patches / deletes a node" do
    stub_request(:post, "#{api_url}/v2/structures/s1/nodes")
      .to_return(status: 201, body: { id: "n1", parentId: nil }.to_json,
                 headers: { "Content-Type" => "application/json" })
    stub_request(:get, "#{api_url}/v2/structures/s1/nodes/n1")
      .to_return(status: 200, body: { id: "n1" }.to_json,
                 headers: { "Content-Type" => "application/json" })
    stub_request(:patch, "#{api_url}/v2/structures/s1/nodes/n1")
      .to_return(status: 200, body: { id: "n1", importCode: "X" }.to_json,
                 headers: { "Content-Type" => "application/json" })
    stub_request(:delete, "#{api_url}/v2/structures/s1/nodes/n1")
      .to_return(status: 204, body: "")

    expect(client.structure_nodes.create("s1", name: []).id).to eq("n1")
    expect(client.structure_nodes.get("s1", "n1").id).to eq("n1")
    expect(client.structure_nodes.patch("s1", "n1", import_code: "X").import_code).to eq("X")
    expect(client.structure_nodes.delete("s1", "n1")).to be_nil
  end
end
