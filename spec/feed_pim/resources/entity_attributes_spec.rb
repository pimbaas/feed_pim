# frozen_string_literal: true

RSpec.describe FeedPim::Resources::EntityAttributes do
  include_context "with client"

  let(:base) { "#{api_url}/v2/entities/e1/attributes" }
  let(:json) { { "Content-Type" => "application/json" } }

  def page(number, *ids)
    { content: ids.map do |id|
      { attributeId: id, dataType: "UNI_TEXT", range: false, value: { universalText: "x-#{id}" } }
    end,
      totalElements: 2, totalPages: 2, size: 1, number: number }.to_json
  end

  it "iterates every attribute across all pages with #each" do
    stub_request(:get, base).with(query: { page: "0", size: "1" }).to_return(status: 200, body: page(0, "a1"),
                                                                             headers: json)
    stub_request(:get, base).with(query: { page: "1", size: "1" }).to_return(status: 200, body: page(1, "a2"),
                                                                             headers: json)

    attributes = client.entity_attributes.each("e1", size: 1).to_a
    expect(attributes).to all(be_a(FeedPim::Types::EntityAttribute))
    expect(attributes.to_h { |a| [a.attribute_id, a.value["universalText"]] }).to eq("a1" => "x-a1", "a2" => "x-a2")
  end

  it "gets, upserts and deletes one attribute" do
    stub_request(:get, "#{base}/a1").to_return(status: 200, body: { attributeId: "a1", value: nil }.to_json,
                                               headers: json)
    stub_request(:put, "#{base}/a1").with(body: { value: { universalText: "726056" } }.to_json)
                                    .to_return(status: 200, body: { attributeId: "a1" }.to_json, headers: json)
    stub_request(:delete, "#{base}/a1").to_return(status: 204, body: "")

    expect(client.entity_attributes.get("e1", "a1").value).to be_nil
    expect(client.entity_attributes.upsert("e1", "a1", value: { universal_text: "726056" }).attribute_id).to eq("a1")
    expect(client.entity_attributes.delete("e1", "a1")).to be_nil
  end

  it "bulk-upserts attributes" do
    stub_request(:post, "#{base}/bulk")
      .with(body: { attributes: [{ attributeId: "a1", value: { integer: 1 } }] }.to_json)
      .to_return(status: 200, body: [{ attributeId: "a1" }].to_json, headers: json)

    list = client.entity_attributes.bulk_upsert("e1", attributes: [{ attribute_id: "a1", value: { integer: 1 } }])
    expect(list.map(&:attribute_id)).to eq(["a1"])
  end
end
