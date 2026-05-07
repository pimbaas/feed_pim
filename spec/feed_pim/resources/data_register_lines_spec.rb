# frozen_string_literal: true

RSpec.describe FeedPim::Resources::DataRegisterLines do
  include_context "with client"

  it "lists with optional key filter, then full CRUD" do
    stub_request(:get, "#{api_url}/v2/data-registers/d1/lines")
      .with(query: { page: "0", size: "10", sort: "sortNo,asc", key: "color" })
      .to_return(status: 200,
                 body: { content: [{ id: "l1", key: "color" }],
                         totalElements: 1, totalPages: 1, size: 10, number: 0 }.to_json,
                 headers: { "Content-Type" => "application/json" })
    stub_request(:post, "#{api_url}/v2/data-registers/d1/lines")
      .to_return(status: 201, body: { id: "l1" }.to_json,
                 headers: { "Content-Type" => "application/json" })
    stub_request(:get, "#{api_url}/v2/data-registers/d1/lines/l1")
      .to_return(status: 200, body: { id: "l1" }.to_json,
                 headers: { "Content-Type" => "application/json" })
    stub_request(:patch, "#{api_url}/v2/data-registers/d1/lines/l1")
      .to_return(status: 200, body: { id: "l1", sortNo: 2 }.to_json,
                 headers: { "Content-Type" => "application/json" })
    stub_request(:delete, "#{api_url}/v2/data-registers/d1/lines/l1")
      .to_return(status: 204, body: "")

    page = client.data_register_lines.list("d1", page: 0, size: 10, sort: ["sortNo,asc"], key: "color")
    expect(page.content.first).to be_a(FeedPim::Types::DataRegisterLine)
    expect(client.data_register_lines.create("d1", key: "color").id).to eq("l1")
    expect(client.data_register_lines.get("d1", "l1").id).to eq("l1")
    expect(client.data_register_lines.update("d1", "l1", sort_no: 2).sort_no).to eq(2)
    expect(client.data_register_lines.delete("d1", "l1")).to be_nil
  end
end
