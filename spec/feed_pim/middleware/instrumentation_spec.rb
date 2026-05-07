# frozen_string_literal: true

RSpec.describe FeedPim::Middleware::Instrumentation do
  include_context "with static token config"

  # ActiveSupport::Notifications stand-in for tests. Same `instrument(name, payload) { ... }`
  # contract; lets us use a verified double without requiring activesupport in dev deps.
  let(:fake_instrumenter_class) do
    Class.new do
      def instrument(_name, _payload); end
    end
  end
  let(:instrumenter) { instance_double(fake_instrumenter_class) }

  before do
    config.instrumenter = instrumenter
  end

  it "instruments the request via the configured instrumenter" do
    expected_event = FeedPim::Instrumentation::EVENT_NAME

    allow(instrumenter).to receive(:instrument) do |event, payload, &blk|
      expect(event).to eq(expected_event)
      expect(payload[:method]).to eq("GET")
      expect(payload[:url]).to include("/v2/languages")
      blk.call
    end

    stub_request(:get, "#{config.base_url}/v2/languages")
      .to_return(status: 200, body: "[]", headers: { "Content-Type" => "application/json" })

    FeedPim::Client.new(config: config).languages.list
    expect(instrumenter).to have_received(:instrument)
  end
end
