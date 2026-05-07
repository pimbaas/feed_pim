# frozen_string_literal: true

RSpec.describe FeedPim do
  describe "VERSION" do
    it "is a non-empty string" do
      expect(FeedPim::VERSION).to be_a(String).and(be_present_string)
    end
  end

  describe ".configure / .configuration / .reset!" do
    it "yields and stores a Configuration" do
      described_class.configure do |c|
        c.url = "https://example.com"
        c.auth_strategy = :static_token
        c.static_token = "tok"
      end

      expect(described_class.configuration.url).to eq("https://example.com")
    end

    it "memoizes the client and resets on reset!" do
      described_class.configure do |c|
        c.url = "https://example.com"
        c.auth_strategy = :static_token
        c.static_token = "tok"
      end

      first = described_class.client
      expect(described_class.client).to be(first)

      described_class.reset!
      expect(described_class.instance_variable_get(:@configuration)).to be_nil
    end
  end

  RSpec::Matchers.define :be_present_string do
    match { |s| s.is_a?(String) && !s.empty? }
  end
end
