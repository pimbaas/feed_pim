# frozen_string_literal: true

RSpec.describe FeedPim::Resources::MediaRoles do
  include_context "with client"

  it "performs the full CRUD set" do
    stub_request(:get, "#{api_url}/v2/media-roles")
      .with(query: { page: "0", size: "10", sort: "sortNo,asc" })
      .to_return(status: 200,
                 body: { content: [{ id: "mr1", defaultRole: true }],
                         totalElements: 1, totalPages: 1, size: 10, number: 0 }.to_json,
                 headers: { "Content-Type" => "application/json" })
    stub_request(:post, "#{api_url}/v2/media-roles")
      .to_return(status: 201, body: { id: "mr1" }.to_json,
                 headers: { "Content-Type" => "application/json" })
    stub_request(:get, "#{api_url}/v2/media-roles/mr1")
      .to_return(status: 200, body: { id: "mr1" }.to_json,
                 headers: { "Content-Type" => "application/json" })
    stub_request(:patch, "#{api_url}/v2/media-roles/mr1")
      .to_return(status: 200, body: { id: "mr1", sortNo: 1 }.to_json,
                 headers: { "Content-Type" => "application/json" })
    stub_request(:delete, "#{api_url}/v2/media-roles/mr1")
      .to_return(status: 204, body: "")

    page = client.media_roles.list(page: 0, size: 10, sort: ["sortNo,asc"])
    expect(page.content.first).to be_a(FeedPim::Types::MediaRole)
    expect(client.media_roles.create(name: []).id).to eq("mr1")
    expect(client.media_roles.get("mr1").id).to eq("mr1")
    expect(client.media_roles.update("mr1", sort_no: 1).sort_no).to eq(1)
    expect(client.media_roles.delete("mr1")).to be_nil
  end
end
