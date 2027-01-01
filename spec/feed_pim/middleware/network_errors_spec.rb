# frozen_string_literal: true

RSpec.describe FeedPim::Middleware::NetworkErrors do
  include_context "with client"

  before { config.max_retries = 0 }

  {
    Faraday::TimeoutError => FeedPim::TimeoutError,
    Faraday::ConnectionFailed => FeedPim::ConnectionError,
    Faraday::SSLError => FeedPim::ConnectionError
  }.each do |raised, expected|
    it "raises #{raised} as #{expected}, with the cause" do
      stub_request(:get, "#{api_url}/v2/products/x").to_raise(raised.new("no answer"))

      expect { client.products.get("x") }.to raise_error(an_instance_of(expected)) { |err|
        expect(err.message).to eq("no answer")
        expect(err.cause).to be_a(raised)
      }
    end
  end
end
