# frozen_string_literal: true

RSpec.describe FeedPim::Client do
  include_context "with client"

  it "exposes the 7 Phase-1 resource accessors" do
    expect(client.products).to be_a(FeedPim::Resources::Products)
    expect(client.product_attributes).to be_a(FeedPim::Resources::ProductAttributes)
    expect(client.product_templates).to be_a(FeedPim::Resources::ProductTemplates)
    expect(client.attributes).to be_a(FeedPim::Resources::Attributes)
    expect(client.attribute_groups).to be_a(FeedPim::Resources::AttributeGroups)
    expect(client.product_statuses).to be_a(FeedPim::Resources::ProductStatuses)
    expect(client.languages).to be_a(FeedPim::Resources::Languages)
  end

  it "memoizes resource instances" do
    expect(client.products).to be(client.products)
  end

  it "validates configuration on construction" do
    bad = FeedPim::Configuration.new
    expect { described_class.new(config: bad) }.to raise_error(ArgumentError)
  end
end
