# frozen_string_literal: true

RSpec.describe FeedPim::Types::Page do
  it "is a Data class" do
    expect(described_class.ancestors).to include(Data)
  end

  describe "#last?" do
    it "is true when number+1 == total_pages" do
      page = described_class.new(content: [], total_elements: 0, total_pages: 3, size: 10, number: 2)
      expect(page).to be_last
    end

    it "is false when more pages remain" do
      page = described_class.new(content: [], total_elements: 0, total_pages: 3, size: 10, number: 1)
      expect(page).not_to be_last
    end

    it "is true when total_pages is missing" do
      page = described_class.new(content: [], total_elements: nil, total_pages: nil, size: nil, number: nil)
      expect(page).to be_last
    end
  end
end
