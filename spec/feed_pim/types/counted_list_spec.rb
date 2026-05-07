# frozen_string_literal: true

RSpec.describe FeedPim::Types::CountedList do
  it "is a Data class" do
    expect(described_class.ancestors).to include(Data)
  end

  describe "#last?" do
    it "is true when (page+1)*size >= total_count" do
      cl = described_class.new(content: [], page: 1, size: 10, total_count: 20)
      expect(cl).to be_last
    end

    it "is false when more pages remain" do
      cl = described_class.new(content: [], page: 0, size: 10, total_count: 25)
      expect(cl).not_to be_last
    end

    it "is true when total_count is nil" do
      cl = described_class.new(content: [], page: 0, size: 10, total_count: nil)
      expect(cl).to be_last
    end
  end
end
