# frozen_string_literal: true

RSpec.describe FeedPim::Resources::DataRegisters do
  include_context "with client"

  it "performs the full CRUD set" do
    stub_request(:get, "#{api_url}/v2/data-registers")
      .with(query: { page: "0", size: "10", sort: "sortNo,asc" })
      .to_return(status: 200,
                 body: { content: [{ id: "d1" }],
                         totalElements: 1, totalPages: 1, size: 10, number: 0 }.to_json,
                 headers: { "Content-Type" => "application/json" })
    stub_request(:post, "#{api_url}/v2/data-registers")
      .to_return(status: 201, body: { id: "d1" }.to_json,
                 headers: { "Content-Type" => "application/json" })
    stub_request(:get, "#{api_url}/v2/data-registers/d1")
      .to_return(status: 200, body: { id: "d1" }.to_json,
                 headers: { "Content-Type" => "application/json" })
    stub_request(:patch, "#{api_url}/v2/data-registers/d1")
      .to_return(status: 200, body: { id: "d1", sortNo: 4 }.to_json,
                 headers: { "Content-Type" => "application/json" })
    stub_request(:delete, "#{api_url}/v2/data-registers/d1")
      .to_return(status: 204, body: "")

    page = client.data_registers.list(page: 0, size: 10, sort: ["sortNo,asc"])
    expect(page.content.first).to be_a(FeedPim::Types::DataRegister)
    expect(client.data_registers.create(name: []).id).to eq("d1")
    expect(client.data_registers.get("d1").id).to eq("d1")
    expect(client.data_registers.update("d1", sort_no: 4).sort_no).to eq(4)
    expect(client.data_registers.delete("d1")).to be_nil
  end
end
