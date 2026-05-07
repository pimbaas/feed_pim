# frozen_string_literal: true

RSpec.describe FeedPim::Resources::FileTypes do
  include_context "with client"

  it "lists, creates, gets, updates, deletes — list returns Array<FileType>" do
    stub_request(:get, "#{api_url}/v2/file-types")
      .to_return(status: 200,
                 body: [{ id: "ft1", fileExtension: "jpg", active: true }].to_json,
                 headers: { "Content-Type" => "application/json" })
    stub_request(:post, "#{api_url}/v2/file-types")
      .to_return(status: 201, body: { id: "ft1" }.to_json,
                 headers: { "Content-Type" => "application/json" })
    stub_request(:get, "#{api_url}/v2/file-types/ft1")
      .to_return(status: 200, body: { id: "ft1" }.to_json,
                 headers: { "Content-Type" => "application/json" })
    stub_request(:patch, "#{api_url}/v2/file-types/ft1")
      .to_return(status: 200, body: { id: "ft1", active: false }.to_json,
                 headers: { "Content-Type" => "application/json" })
    stub_request(:delete, "#{api_url}/v2/file-types/ft1")
      .to_return(status: 204, body: "")

    items = client.file_types.list
    expect(items.first).to be_a(FeedPim::Types::FileType)
    expect(items.first.file_extension).to eq("jpg")

    expect(client.file_types.create(file_extension: "png").id).to eq("ft1")
    expect(client.file_types.get("ft1").id).to eq("ft1")
    expect(client.file_types.update("ft1", active: false).active).to be(false)
    expect(client.file_types.delete("ft1")).to be_nil
  end
end
