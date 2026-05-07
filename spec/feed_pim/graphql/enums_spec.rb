# frozen_string_literal: true

RSpec.describe FeedPim::GraphQL::Enums do
  it "covers every value in every enum from the schema" do
    schema = JSON.parse(File.read(File.expand_path("../../fixtures/graphql_schema.json", __dir__)))
                 .dig("data", "__schema")
    schema_enums = schema["types"].select { |t| t["kind"] == "ENUM" && !t["name"].start_with?("__") }

    schema_enums.each do |t|
      mod = described_class.const_get(t["name"])
      defined = mod.constants.reject { |c| c == :ALL }.map(&:to_s)
      expected = (t["enumValues"] || []).map { |ev| ev["name"] }
      expect(defined).to match_array(expected), "Enum #{t["name"]}: defined=#{defined.sort}, expected=#{expected.sort}"
    end
  end

  it "returns a frozen ALL array per enum module" do
    expect(described_class::SortDirection::ALL).to eq(%w[ASC DESC])
    expect(described_class::SortDirection::ALL).to be_frozen
  end
end
