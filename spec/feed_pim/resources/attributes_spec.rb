# frozen_string_literal: true

RSpec.describe FeedPim::Resources::Attributes do
  include_context "with client"

  it "performs the full CRUD set" do
    stub_request(:get, "#{api_url}/v2/attributes")
      .with(query: { page: "0", size: "10", sort: "sortNo,asc" })
      .to_return(status: 200,
                 body: { content: [{ id: "a", name: [], dataType: "TEXT" }],
                         totalElements: 1, totalPages: 1, size: 10, number: 0 }.to_json,
                 headers: { "Content-Type" => "application/json" })
    stub_request(:post, "#{api_url}/v2/attributes")
      .with(body: hash_including("dataType" => "TEXT"))
      .to_return(status: 201, body: { id: "a" }.to_json,
                 headers: { "Content-Type" => "application/json" })
    stub_request(:get, "#{api_url}/v2/attributes/a")
      .to_return(status: 200, body: { id: "a" }.to_json,
                 headers: { "Content-Type" => "application/json" })
    stub_request(:patch, "#{api_url}/v2/attributes/a")
      .to_return(status: 200, body: { id: "a", sortNo: 5 }.to_json,
                 headers: { "Content-Type" => "application/json" })
    stub_request(:delete, "#{api_url}/v2/attributes/a")
      .to_return(status: 204, body: "")

    page = client.attributes.list(page: 0, size: 10, sort: ["sortNo,asc"])
    expect(page.content.first).to be_a(FeedPim::Types::Attribute)
    expect(client.attributes.create(data_type: "TEXT").id).to eq("a")
    expect(client.attributes.get("a").id).to eq("a")
    expect(client.attributes.update("a", sort_no: 5).sort_no).to eq(5)
    expect(client.attributes.delete("a")).to be_nil
  end
end
