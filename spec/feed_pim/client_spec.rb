# frozen_string_literal: true

RSpec.describe FeedPim::Client do
  include_context "with client"

  {
    products: FeedPim::Resources::Products,
    product_attributes: FeedPim::Resources::ProductAttributes,
    product_templates: FeedPim::Resources::ProductTemplates,
    attributes: FeedPim::Resources::Attributes,
    attribute_groups: FeedPim::Resources::AttributeGroups,
    product_statuses: FeedPim::Resources::ProductStatuses,
    languages: FeedPim::Resources::Languages,
    structures: FeedPim::Resources::Structures,
    structure_nodes: FeedPim::Resources::StructureNodes,
    structure_products: FeedPim::Resources::StructureProducts,
    product_media: FeedPim::Resources::ProductMedia,
    product_relations: FeedPim::Resources::ProductRelations,
    product_variants: FeedPim::Resources::ProductVariants,
    product_etim_classes: FeedPim::Resources::ProductEtimClasses,
    product_etim_features: FeedPim::Resources::ProductEtimFeatures,
    product_epds: FeedPim::Resources::ProductEpds
  }.each do |accessor, klass|
    it "exposes #{accessor} as a #{klass}" do
      expect(client.public_send(accessor)).to be_a(klass)
    end
  end

  it "memoizes resource instances" do
    expect(client.products).to be(client.products)
  end

  it "validates configuration on construction" do
    bad = FeedPim::Configuration.new
    expect { described_class.new(config: bad) }.to raise_error(ArgumentError)
  end
end
