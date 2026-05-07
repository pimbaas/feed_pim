# frozen_string_literal: true

RSpec.describe FeedPim::Auth::StaticToken do
  it "returns the configured token" do
    auth = described_class.new("abc")
    expect(auth.token).to eq("abc")
  end

  it "refresh! is a no-op returning the same token" do
    auth = described_class.new("abc")
    expect(auth.refresh!).to eq("abc")
    expect(auth.token).to eq("abc")
  end

  it "raises on empty token" do
    expect { described_class.new("") }.to raise_error(ArgumentError)
    expect { described_class.new(nil) }.to raise_error(ArgumentError)
  end
end
