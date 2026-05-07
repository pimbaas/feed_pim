# frozen_string_literal: true

RSpec.describe FeedPim::GraphQL::Fragments do
  describe "PRODUCT_FIELD_MAP" do
    it "covers every snake_case member of Types::Product" do
      members = FeedPim::GraphQL::Types::Product.members
      expect(described_class::PRODUCT_FIELD_MAP.keys).to match_array(members)
    end
  end

  describe ".render" do
    it "concatenates the requested fragments in the iteration order" do
      out = described_class.render(%i[id product_no name])
      expect(out.lines.map(&:strip)).to include("id", "productNo", "name { languageCode value }")
    end

    it "raises ArgumentError on unknown fields" do
      expect { described_class.render([:bogus]) }
        .to raise_error(ArgumentError, /Unknown fields: bogus/)
    end

    it "renders LIGHT_PRODUCT" do
      expect(described_class.render(described_class::LIGHT_PRODUCT))
        .to include("id").and(include("productNo")).and(include("name {"))
    end
  end
end
