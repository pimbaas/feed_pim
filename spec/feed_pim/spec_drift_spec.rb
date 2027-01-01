# frozen_string_literal: true

require "rake"

RSpec.describe "Spec drift" do # rubocop:disable RSpec/DescribeClass
  before(:all) do # rubocop:disable RSpec/BeforeAfterAll
    Dir[File.expand_path("../../lib/feed_pim/tasks/*.rake", __dir__)].each { |file| load file }
  end

  def fixture(name) = JSON.parse(File.read(File.expand_path("../fixtures/#{name}", __dir__)))

  describe "GraphQL" do
    let(:schema) { fixture("graphql_schema.json").dig("data", "__schema") }

    it "has nothing in the gem that is gone from the schema" do
      expect(FeedPim::GraphQLCoverage.gone(schema)).to eq([])
    end

    it "reports a field that disappears" do
      schema["types"].find { |type| type["name"] == "ProductStatus" }["fields"].reject! { |f| f["name"] == "active" }
      expect(FeedPim::GraphQLCoverage.gone(schema)).to eq(["ProductStatus.active"])
    end
  end

  describe "REST" do
    let(:spec) { fixture("openapi.json") }
    let(:known) { YAML.load_file(File.expand_path("../fixtures/known_drift.yml", __dir__)) }

    it "has only the known drift" do
      expect(FeedPim::ApiCoverage.drift(spec)).to eq(known)
    end

    def new_drift(kind) = FeedPim::ApiCoverage.drift(spec)[kind] - known[kind]

    def properties_of(schema) = spec.dig("components", "schemas", schema, "properties")

    it "reports a call that moves, even when its operationId stays" do
      spec["paths"]["/v2/items/{id}"] = spec["paths"].delete("/v2/products/{productId}")
      expect(new_drift("operations")).to eq(["Products#delete", "Products#get", "Products#patch"])
    end

    it "reports a response field that is renamed" do
      properties = properties_of("ProductTemplateResponse")
      properties["defaultType"] = properties.delete("default")
      expect(new_drift("fields")).to include("ProductTemplates#list: ProductTemplate.default")
    end

    it "reports a page field that is renamed" do
      properties = properties_of("PageResponseStructureNodeItem")
      properties["pageCount"] = properties.delete("totalPages")
      expect(new_drift("fields")).to eq(["StructureNodes#list: Page.total_pages"])
    end

    it "reports a call that answers with another schema" do
      answer = spec.dig("paths", "/v2/products/{productId}", "get", "responses", "200", "content").values.first
      answer["schema"] = { "type" => "object", "properties" => { "sku" => { "type" => "string" } } }
      expect(new_drift("fields")).to include("Products#get: Product.product_no")
    end

    it "reports a key that is renamed inside an attribute value" do
      properties = properties_of("AttributeValueResponse")
      properties["long"] = properties.delete("integer")
      expect(new_drift("fields")).to eq(["AttributeValueDto.integer"])
    end

    it "reports a create that stops answering with what it made" do
      spec.dig("paths", "/v2/products", "post")["responses"] = { "202" => { "description" => "Accepted" } }
      expect(new_drift("fields")).to eq(["Products#create: no answer"])
    end

    it "reports a field that Produkt sends and the API no longer takes, or that it now requires" do
      properties = properties_of("ProductCreateRequest")
      properties["number"] = properties.delete("productNo")
      spec.dig("components", "schemas", "ProductCreateRequest")["required"] = ["number"]
      expect(new_drift("sent")).to eq(["Products#create: number is required", "Products#create: productNo"])
    end

    it "reports a parameter that is renamed, or that is now required" do
      parameters = spec.dig("paths", "/v2/structures/{structureId}/nodes", "get", "parameters")
      parameters.find { |parameter| parameter["name"] == "page" }.merge!("name" => "pageNumber", "required" => true)
      expect(new_drift("sent")).to eq(["StructureNodes#list: ?page", "StructureNodes#list: ?pageNumber is required"])
    end
  end
end
