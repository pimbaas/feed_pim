# frozen_string_literal: true

RSpec.describe FeedPim::GraphQL::Types do
  let(:schema) do
    JSON.parse(File.read(File.expand_path("../../fixtures/graphql_schema.json", __dir__)))
        .dig("data", "__schema")
  end

  it "has a Data class for every OBJECT type in the schema (excluding Query)" do
    objects = schema["types"].select do |t|
      t["kind"] == "OBJECT" && t["name"] != "Query" && !t["name"].start_with?("__")
    end

    objects.each do |t|
      const = described_class.const_get(t["name"])
      expect(const.ancestors).to include(Data), "#{t["name"]} is not a Data class"

      members = const.members.map(&:to_s)
      schema_fields = (t["fields"] || []).map { |f| FeedPim::Resources::Base.snake_case(f["name"]) }
      expect(members).to match_array(schema_fields),
                         "#{t["name"]}: gem=#{members.sort}, schema=#{schema_fields.sort}"
    end
  end
end
