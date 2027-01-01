# frozen_string_literal: true

RSpec.describe FeedPim::Resources::Products do
  include_context "with client"

  describe "#list" do
    it "GETs /v2/products with page/size/sort and decodes a page of Product" do
      page_body = {
        content: [
          {
            id: "p1", productNo: "SKU-1", altProductNo: nil,
            name: [{ languageCode: "nb", value: "Tre" }], description: [],
            productTemplateId: "tpl-1", productStatusId: "st-1",
            baseProductId: nil, type: "ARTICLE"
          }
        ],
        totalElements: 1, totalPages: 1, size: 100, number: 0
      }

      stub_request(:get, "#{api_url}/v2/products")
        .with(query: { page: "0", size: "100", sort: "productNo,asc" },
              headers: { "Authorization" => auth_header })
        .to_return(status: 200, body: page_body.to_json,
                   headers: { "Content-Type" => "application/json" })

      page = client.products.list(page: 0, size: 100, sort: ["productNo,asc"])
      expect(page).to be_a(FeedPim::Types::Page)
      expect(page.total_elements).to eq(1)
      expect(page.content.first).to be_a(FeedPim::Types::Product)
      expect(page.content.first.product_no).to eq("SKU-1")
      expect(page.content.first.product_template_id).to eq("tpl-1")
    end
  end

  describe "#each" do
    it "iterates all pages" do
      stub_request(:get, "#{api_url}/v2/products")
        .with(query: { page: "0", size: "200", sort: "productNo,asc" })
        .to_return(status: 200,
                   body: { content: [{ id: "1", productNo: "A" }], totalElements: 2,
                           totalPages: 2, size: 200, number: 0 }.to_json,
                   headers: { "Content-Type" => "application/json" })
      stub_request(:get, "#{api_url}/v2/products")
        .with(query: { page: "1", size: "200", sort: "productNo,asc" })
        .to_return(status: 200,
                   body: { content: [{ id: "2", productNo: "B" }], totalElements: 2,
                           totalPages: 2, size: 200, number: 1 }.to_json,
                   headers: { "Content-Type" => "application/json" })

      ids = client.products.each(size: 200).map(&:id)
      expect(ids).to eq(%w[1 2])
    end
  end

  describe "#create" do
    it "POSTs camelized body and decodes Product" do
      stub_request(:post, "#{api_url}/v2/products")
        .with(body: hash_including("productNo" => "X-1"),
              headers: { "Content-Type" => "application/json" })
        .to_return(status: 201,
                   body: { id: "new-id", productNo: "X-1" }.to_json,
                   headers: { "Content-Type" => "application/json" })

      product = client.products.create(product_no: "X-1")
      expect(product).to be_a(FeedPim::Types::Product)
      expect(product.id).to eq("new-id")
      expect(product.product_no).to eq("X-1")
    end

    it "sends async in the query, not in the body" do
      stub_request(:post, "#{api_url}/v2/products?async=false")
        .with(body: { "productNo" => "X-1" }.to_json)
        .to_return(status: 201, body: { id: "new-id" }.to_json, headers: { "Content-Type" => "application/json" })

      expect(client.products.create(async: false, product_no: "X-1").id).to eq("new-id")
    end
  end

  describe "#get" do
    it "GETs /v2/products/{id}" do
      stub_request(:get, "#{api_url}/v2/products/abc")
        .to_return(status: 200,
                   body: { id: "abc", productNo: "X" }.to_json,
                   headers: { "Content-Type" => "application/json" })

      expect(client.products.get("abc").id).to eq("abc")
    end
  end

  describe "#patch" do
    it "PATCHes /v2/products/{id} with camelized body" do
      stub_request(:patch, "#{api_url}/v2/products/abc")
        .with(body: { "productNo" => "Y" }.to_json)
        .to_return(status: 200,
                   body: { id: "abc", productNo: "Y" }.to_json,
                   headers: { "Content-Type" => "application/json" })

      expect(client.products.patch("abc", product_no: "Y").product_no).to eq("Y")
    end
  end

  describe "#delete" do
    it "DELETEs /v2/products/{id} and returns nil" do
      stub_request(:delete, "#{api_url}/v2/products/abc")
        .to_return(status: 204, body: "")
      expect(client.products.delete("abc")).to be_nil
    end
  end
end
