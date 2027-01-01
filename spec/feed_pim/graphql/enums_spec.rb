# frozen_string_literal: true

RSpec.describe FeedPim::GraphQL::Enums do
  it "returns a frozen ALL array per enum module" do
    expect(described_class::SortDirection::ALL).to eq(%w[ASC DESC])
    expect(described_class::SortDirection::ALL).to be_frozen
  end
end
