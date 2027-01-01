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

    it "reports a call that moves, even when its operationId stays" do
      spec["paths"]["/v2/items/{id}"] = spec["paths"].delete("/v2/products/{productId}")
      expect(FeedPim::ApiCoverage.drift(spec)["operations"] - known["operations"])
        .to eq(["Products#delete", "Products#get", "Products#patch"])
    end

    it "reports a response field that is renamed" do
      properties = spec.dig("components", "schemas", "ProductTemplateResponse", "properties")
      properties["defaultType"] = properties.delete("default")
      expect(FeedPim::ApiCoverage.drift(spec)["fields"] - known["fields"]).to eq(["ProductTemplate.default"])
    end
  end
end
