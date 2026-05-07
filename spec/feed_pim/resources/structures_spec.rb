# frozen_string_literal: true

RSpec.describe FeedPim::Resources::Structures do
  include_context "with client"

  it "lists structures and forwards optional filter params (camelized)" do
    # NOTE: the structures endpoint rejects ",asc|desc" direction suffixes
    # that every other v2 list endpoint accepts; we pass bare "name:nb".
    stub_request(:get, "#{api_url}/v2/structures")
      .with(query: { page: "0", size: "10", sort: "name:nb",
                     productDuplicateRestriction: "STRICT" })
      .to_return(status: 200,
                 body: { content: [{ id: "s1", type: "FOLDER" }],
                         totalElements: 1, totalPages: 1, size: 10, number: 0 }.to_json,
                 headers: { "Content-Type" => "application/json" })

    page = client.structures.list(page: 0, size: 10, sort: ["name:nb"],
                                  product_duplicate_restriction: "STRICT")
    expect(page.content.first).to be_a(FeedPim::Types::Structure)
    expect(page.content.first.id).to eq("s1")
  end

  it "performs the full CRUD set" do
    stub_request(:post, "#{api_url}/v2/structures")
      .to_return(status: 201, body: { id: "s1" }.to_json,
                 headers: { "Content-Type" => "application/json" })
    stub_request(:get, "#{api_url}/v2/structures/s1")
      .to_return(status: 200, body: { id: "s1" }.to_json,
                 headers: { "Content-Type" => "application/json" })
    stub_request(:patch, "#{api_url}/v2/structures/s1")
      .to_return(status: 200, body: { id: "s1", dpi: 300 }.to_json,
                 headers: { "Content-Type" => "application/json" })
    stub_request(:delete, "#{api_url}/v2/structures/s1")
      .to_return(status: 204, body: "")

    expect(client.structures.create(name: []).id).to eq("s1")
    expect(client.structures.get("s1").id).to eq("s1")
    expect(client.structures.patch("s1", dpi: 300).dpi).to eq(300)
    expect(client.structures.delete("s1")).to be_nil
  end
end
