# frozen_string_literal: true

RSpec.describe FeedPim::Resources::ProductMedia do
  include_context "with client"

  let(:list_body) do
    {
      items: [
        { roles: ["primary"],
          media: { mediaId: "m1", sortNo: 0, url: "https://cdn/x.jpg", filename: "x.jpg" } }
      ]
    }
  end

  it "lists product media (returns Array<ProductMedia>) and decodes nested media info" do
    stub_request(:get, "#{api_url}/v2/products/p1/media")
      .with(query: { page: "0", size: "10", sort: "sortNo,asc",
                     mediaType: "IMAGE", roleId: "r1" })
      .to_return(status: 200, body: list_body.to_json,
                 headers: { "Content-Type" => "application/json" })

    items = client.product_media.list("p1",
                                      page: 0, size: 10, sort: ["sortNo,asc"],
                                      media_type: "IMAGE", role_id: "r1")
    expect(items.first).to be_a(FeedPim::Types::ProductMedia)
    expect(items.first.media).to be_a(FeedPim::Types::ProductMediaInfo)
    expect(items.first.media.media_id).to eq("m1")
    expect(items.first.roles).to eq(["primary"])
  end

  it "creates / gets / patches / deletes / sorts media" do
    stub_request(:post, "#{api_url}/v2/products/p1/media")
      .with(body: { mediaId: "m1", roles: ["primary"], sortNo: 0 }.to_json)
      .to_return(status: 201, body: { roles: ["primary"], media: { mediaId: "m1" } }.to_json,
                 headers: { "Content-Type" => "application/json" })
    stub_request(:get, "#{api_url}/v2/products/p1/media/m1")
      .to_return(status: 200, body: { roles: [], media: { mediaId: "m1" } }.to_json,
                 headers: { "Content-Type" => "application/json" })
    stub_request(:patch, "#{api_url}/v2/products/p1/media/m1")
      .to_return(status: 200, body: { roles: ["secondary"], media: { mediaId: "m1" } }.to_json,
                 headers: { "Content-Type" => "application/json" })
    stub_request(:delete, "#{api_url}/v2/products/p1/media/m1")
      .to_return(status: 204, body: "")
    stub_request(:put, "#{api_url}/v2/products/p1/media/sort")
      .with(body: [{ mediaId: "m1", sortNo: 1 }].to_json)
      .to_return(status: 200, body: { items: [{ roles: [], media: { mediaId: "m1" } }] }.to_json,
                 headers: { "Content-Type" => "application/json" })

    expect(client.product_media.create("p1", media_id: "m1", roles: ["primary"], sort_no: 0)).to be_a(FeedPim::Types::ProductMedia)
    expect(client.product_media.get("p1", "m1").media.media_id).to eq("m1")
    expect(client.product_media.patch("p1", "m1", roles: ["secondary"]).roles).to eq(["secondary"])
    expect(client.product_media.delete("p1", "m1")).to be_nil

    sorted = client.product_media.sort("p1", [{ media_id: "m1", sort_no: 1 }])
    expect(sorted.first).to be_a(FeedPim::Types::ProductMedia)
  end
end
