# frozen_string_literal: true

RSpec.describe FeedPim::GraphQL::Queries::Products do
  include_context "with client"

  def page_payload(content:, page_number: 0, total_pages: 1, total_elements: nil)
    {
      data: {
        products: {
          pageNumber: page_number, pageSize: 50,
          totalPages: total_pages, totalElements: total_elements || content.size,
          content: content
        }
      }
    }
  end

  describe "#search" do
    it "POSTs camelCased variables and decodes ProductPage with typed Product entries" do
      stub_request(:post, "#{api_url}/graphql")
        .with do |req|
          body = JSON.parse(req.body)
          body["variables"] == {
            "page" => 0,
            "size" => 50,
            "productSearch" => { "head" => { "productNo" => "1" } },
            "sort" => [{ "property" => "productNo", "direction" => "ASC" }]
          }
        end
        .to_return(status: 200,
                   headers: { "Content-Type" => "application/json" },
                   body: page_payload(content: [
                                        {
                                          id: "p1", productNo: "1", base: false,
                                          name: [{ languageCode: "nb", value: "Foo" }],
                                          productStatus: { id: "s", code: "REG", active: true,
                                                           name: [{ languageCode: "nb", value: "Reg" }] },
                                          productType: { code: "tpl", name: [] },
                                          attributes: [
                                            { id: "a1", dataType: "LONG", range: false,
                                              value: { longValue: "60504444", textValue: [],
                                                       longRange: nil, floatValue: nil, floatRange: nil,
                                                       dateValue: nil, dateRange: nil, booleanValue: nil,
                                                       uniTextValue: nil, dataRegisterValueId: nil,
                                                       dataRegisterValueIds: nil, dataRegisterValueKey: nil,
                                                       dataRegisterValueKeys: nil },
                                              inherited: { inheritedValue: false, inheritedLanguages: [] } }
                                          ],
                                          entityTypes: [],
                                          etim: [],
                                          relations: [],
                                          linkedTo: [],
                                          packaging: [],
                                          media: []
                                        }
                                      ]).to_json)

      page = client.graphql.products.search(
        search: { head: { product_no: "1" } },
        sort: [{ property: "productNo", direction: "ASC" }],
        page: 0, size: 50
      )

      expect(page).to be_a(FeedPim::GraphQL::Types::ProductPage)
      expect(page.total_elements).to eq(1)
      product = page.content.first
      expect(product).to be_a(FeedPim::GraphQL::Types::Product)
      expect(product.product_no).to eq("1")
      expect(product.product_status).to be_a(FeedPim::GraphQL::Types::ProductStatus)
      expect(product.product_status.code).to eq("REG")
      expect(product.product_status.active).to be(true)
      expect(product.attributes.first).to be_a(FeedPim::GraphQL::Types::Attribute)
      expect(product.attributes.first.value).to be_a(FeedPim::GraphQL::Types::AttributeValue)
      expect(product.attributes.first.value.long_value).to eq("60504444")
      expect(product.attributes.first.inherited).to be_a(FeedPim::GraphQL::Types::Inherit)
      expect(product.name.first).to be_a(FeedPim::GraphQL::Types::TranslationEntry)
    end
  end

  describe "Symbol → enum-token coercion" do
    it "uppercases Symbol values when serializing variables (so :eq becomes EQ)" do
      stub = stub_request(:post, "#{api_url}/graphql")
             .with do |req|
               body = JSON.parse(req.body)
               body["variables"]["productSearch"] == {
                 "attributes" => [{ "attributeId" => "uuid", "operator" => "EQ", "value" => "1" }]
               } &&
                 body["variables"]["sort"] == [{ "property" => "productNo", "direction" => "ASC" }]
             end
             .to_return(status: 200, headers: { "Content-Type" => "application/json" },
                        body: page_payload(content: []).to_json)

      client.graphql.products.search(
        search: { attributes: [{ attribute_id: "uuid", operator: :eq, value: "1" }] },
        sort: [{ property: "productNo", direction: :asc }],
        page: 0, size: 1
      )

      expect(stub).to have_been_requested
    end
  end

  describe "select: pruning" do
    it "emits only the requested top-level fields in the wire query" do
      stub = stub_request(:post, "#{api_url}/graphql")
             .with do |req|
               q = JSON.parse(req.body)["query"]
               q.include?("id") && q.include?("productNo") &&
                 !q.include?("attributes {") && !q.include?("media {") &&
                 !q.include?("etim {")
             end
             .to_return(status: 200, headers: { "Content-Type" => "application/json" },
                        body: page_payload(
                          content: [{ id: "p1", productNo: "X" }]
                        ).to_json)

      page = client.graphql.products.search(
        search: { head: { product_no: "X" } }, page: 0, size: 1,
        select: %i[id product_no]
      )

      expect(stub).to have_been_requested
      expect(page.content.first.id).to eq("p1")
      expect(page.content.first.product_no).to eq("X")
      # Unselected fields are nil rather than fabricated:
      expect(page.content.first.media).to be_nil
      expect(page.content.first.attributes).to be_nil
    end

    it "raises ArgumentError on an unknown field" do
      expect do
        client.graphql.products.search(select: [:not_a_field], page: 0, size: 1)
      end.to raise_error(ArgumentError, /Unknown fields: not_a_field/)
    end

    it "caches the assembled query per select set" do
      stub_request(:post, "#{api_url}/graphql")
        .to_return(status: 200, headers: { "Content-Type" => "application/json" },
                   body: page_payload(content: []).to_json)

      products = client.graphql.products
      products.search(select: %i[id], page: 0, size: 1)
      products.search(select: %i[id], page: 0, size: 1)

      cache = products.send(:instance_variable_get, :@select_cache)
      expect(cache.size).to eq(1)
    end
  end

  describe "fields: raw escape hatch" do
    it "uses the caller-provided content body verbatim" do
      stub = stub_request(:post, "#{api_url}/graphql")
             .with do |req|
               q = JSON.parse(req.body)["query"]
               q.include?('attributes(attributeIds: ["uuid"])') &&
                 q.include?("longValue") &&
                 !q.include?("media {")
             end
             .to_return(status: 200, headers: { "Content-Type" => "application/json" },
                        body: page_payload(content: []).to_json)

      client.graphql.products.search(
        page: 0, size: 1,
        fields: <<~GQL
          id productNo
          attributes(attributeIds: ["uuid"]) {
            id value { longValue }
          }
        GQL
      )

      expect(stub).to have_been_requested
    end

    it "takes precedence over `select:` when both are given" do
      stub = stub_request(:post, "#{api_url}/graphql")
             .with { |req| JSON.parse(req.body)["query"].include?("only_this_field") }
             .to_return(status: 200, headers: { "Content-Type" => "application/json" },
                        body: page_payload(content: []).to_json)

      client.graphql.products.search(
        page: 0, size: 1,
        select: %i[id media], # would normally include media
        fields: "only_this_field"
      )
      expect(stub).to have_been_requested
    end
  end

  describe "#each" do
    it "iterates all pages until ProductPage#last? is true" do
      stub_request(:post, "#{api_url}/graphql")
        .with { |req| JSON.parse(req.body)["variables"]["page"] == 0 }
        .to_return(status: 200, headers: { "Content-Type" => "application/json" },
                   body: page_payload(
                     content: [empty_product("a"), empty_product("b")],
                     page_number: 0, total_pages: 2, total_elements: 3
                   ).to_json)
      stub_request(:post, "#{api_url}/graphql")
        .with { |req| JSON.parse(req.body)["variables"]["page"] == 1 }
        .to_return(status: 200, headers: { "Content-Type" => "application/json" },
                   body: page_payload(
                     content: [empty_product("c")],
                     page_number: 1, total_pages: 2, total_elements: 3
                   ).to_json)

      ids = client.graphql.products.each(size: 200).map(&:id)
      expect(ids).to eq(%w[a b c])
    end
  end

  def empty_product(id)
    {
      id: id, productNo: id, base: false, name: [], alternativeName: [],
      productStatus: nil, productType: nil,
      attributes: [], entityTypes: [], etim: [], relations: [],
      linkedTo: [], packaging: [], media: []
    }
  end
end
