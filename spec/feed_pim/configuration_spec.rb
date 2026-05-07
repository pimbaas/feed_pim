# frozen_string_literal: true

RSpec.describe FeedPim::Configuration do
  subject(:config) { described_class.new }

  describe "defaults" do
    it "has sensible defaults" do
      expect(config.api_path).to eq("/api")
      expect(config.auth_strategy).to eq(:static_token)
      expect(config.open_timeout).to eq(5)
      expect(config.read_timeout).to eq(30)
      expect(config.write_timeout).to eq(30)
      expect(config.max_retries).to eq(3)
      expect(config.user_agent).to include("feed_pim-ruby/")
    end
  end

  describe "#base_url" do
    it "joins url and api_path" do
      config.url = "https://example.com"
      expect(config.base_url).to eq("https://example.com/api")
    end

    it "trims trailing slash from url" do
      config.url = "https://example.com/"
      expect(config.base_url).to eq("https://example.com/api")
    end

    it "respects custom api_path" do
      config.url = "https://example.com"
      config.api_path = "/v2"
      expect(config.base_url).to eq("https://example.com/v2")
    end
  end

  describe "#validate!" do
    context "with :static_token" do
      before do
        config.url = "https://example.com"
        config.auth_strategy = :static_token
      end

      it "passes when static_token is set" do
        config.static_token = "tok"
        expect { config.validate! }.not_to raise_error
      end

      it "raises when static_token is missing" do
        expect { config.validate! }.to raise_error(ArgumentError, /static_token is required/)
      end
    end

    context "with :client_credentials" do
      before do
        config.url = "https://example.com"
        config.auth_strategy = :client_credentials
      end

      it "passes when all credentials are set" do
        config.client_id = "id"
        config.client_secret = "secret"
        config.token_url = "https://example.com/token"
        expect { config.validate! }.not_to raise_error
      end

      it "raises when client_id missing" do
        config.client_secret = "secret"
        config.token_url = "https://example.com/token"
        expect { config.validate! }.to raise_error(ArgumentError, /client_id is required/)
      end

      it "raises when token_url missing" do
        config.client_id = "id"
        config.client_secret = "secret"
        expect { config.validate! }.to raise_error(ArgumentError, /token_url is required/)
      end
    end

    it "raises on missing url" do
      expect { config.validate! }.to raise_error(ArgumentError, /url is required/)
    end

    it "raises on unknown auth_strategy" do
      config.url = "https://example.com"
      config.auth_strategy = :basic
      expect { config.validate! }.to raise_error(ArgumentError, /auth_strategy must be/)
    end
  end

  describe "#dup" do
    it "returns an independent copy" do
      config.url = "https://example.com"
      copy = config.dup
      copy.url = "https://other.com"
      expect(config.url).to eq("https://example.com")
    end
  end
end
