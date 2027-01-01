# frozen_string_literal: true

RSpec.describe FeedPim::Resources::ProductTemplates do
  include_context "with client"

  it "lists templates" do
    stub_request(:get, "#{api_url}/v2/product-templates")
      .with(query: { page: "0", size: "100", sort: "name:nb,asc" })
      .to_return(status: 200,
                 body: { content: [{ id: "t1", name: [], default: true, sortNo: 0 }],
                         totalElements: 1, totalPages: 1, size: 100, number: 0 }.to_json,
                 headers: { "Content-Type" => "application/json" })

    page = client.product_templates.list(page: 0, size: 100, sort: ["name:nb,asc"])
    expect(page.content.first).to be_a(FeedPim::Types::ProductTemplate)
    expect(page.content.first).to have_attributes(default: true, default_type: true)
  end

  it "creates / gets / updates / deletes a template" do
    stub_request(:post, "#{api_url}/v2/product-templates")
      .to_return(status: 201, body: { id: "t1" }.to_json,
                 headers: { "Content-Type" => "application/json" })
    stub_request(:get, "#{api_url}/v2/product-templates/t1")
      .to_return(status: 200, body: { id: "t1" }.to_json,
                 headers: { "Content-Type" => "application/json" })
    stub_request(:patch, "#{api_url}/v2/product-templates/t1")
      .to_return(status: 200, body: { id: "t1", sortNo: 5 }.to_json,
                 headers: { "Content-Type" => "application/json" })
    stub_request(:delete, "#{api_url}/v2/product-templates/t1")
      .to_return(status: 204, body: "")

    expect(client.product_templates.create(name: []).id).to eq("t1")
    expect(client.product_templates.get("t1").id).to eq("t1")
    expect(client.product_templates.update("t1", sort_no: 5).sort_no).to eq(5)
    expect(client.product_templates.delete("t1")).to be_nil
  end

  it "lists / attaches / removes attached attributes" do
    stub_request(:get, "#{api_url}/v2/product-templates/t1/attributes")
      .with(query: { page: "0", size: "10", sort: "sortNo,asc" })
      .to_return(status: 200,
                 body: { content: [{ id: "a1", name: [], dataType: "TEXT", range: false }],
                         totalElements: 1, totalPages: 1, size: 10, number: 0 }.to_json,
                 headers: { "Content-Type" => "application/json" })

    stub_request(:patch, "#{api_url}/v2/product-templates/t1/attributes")
      .with(body: %w[a1 a2].to_json)
      .to_return(status: 200, body: [{ id: "a1" }, { id: "a2" }].to_json,
                 headers: { "Content-Type" => "application/json" })

    stub_request(:delete, "#{api_url}/v2/product-templates/t1/attributes")
      .with(body: %w[a1].to_json)
      .to_return(status: 204, body: "")

    page = client.product_templates.list_attached_attributes("t1", page: 0, size: 10, sort: ["sortNo,asc"])
    expect(page.content.first).to be_a(FeedPim::Types::BasicAttribute)
    expect(page.content.first.data_type).to eq("TEXT")

    attached = client.product_templates.attach_attributes("t1", %w[a1 a2])
    expect(attached.first).to be_a(FeedPim::Types::SimpleAttribute)

    expect(client.product_templates.remove_attributes("t1", %w[a1])).to be_nil
  end
end
