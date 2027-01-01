# frozen_string_literal: true

RSpec.describe FeedPim::Auth::ClientCredentials do
  let(:token_url) { "https://test.feed-pim.no/token-server/oauth/token" }
  let(:auth) do
    described_class.new(
      client_id: "id",
      client_secret: "secret",
      token_url: token_url
    )
  end

  describe "#token" do
    it "fetches and caches the token" do
      stub = stub_request(:post, token_url)
             .with(body: hash_including("grant_type" => "client_credentials",
                                        "client_id" => "id",
                                        "client_secret" => "secret"))
             .to_return(
               status: 200,
               body: { access_token: "tok-1", expires_in: 3600 }.to_json,
               headers: { "Content-Type" => "application/json" }
             )

      expect(auth.token).to eq("tok-1")
      expect(auth.token).to eq("tok-1")
      expect(stub).to have_been_requested.once
    end

    it "raises AuthenticationError on non-200" do
      stub_request(:post, token_url).to_return(status: 401, body: "no")
      expect { auth.token }.to raise_error(FeedPim::AuthenticationError)
    end

    it "raises the outage errors when the token server is down" do
      stub_request(:post, token_url).to_return({ status: 503, body: "" }, { status: 502, body: "" }, { status: 429 })
      2.times { expect { auth.token }.to raise_error(FeedPim::ServiceUnavailableError) }
      expect { auth.token }.to raise_error(FeedPim::TooManyRequestsError)
    end

    it "raises AuthenticationError for a refusal that is labelled JSON but isn't" do
      stub_request(:post, token_url)
        .to_return(status: 401, body: "<html>", headers: { "Content-Type" => "application/json" })
      expect { auth.token }.to raise_error(FeedPim::AuthenticationError)
    end

    it "raises InvalidResponseError when the answer is not JSON" do
      stub_request(:post, token_url)
        .to_return({ status: 200, body: "<html></html>", headers: { "Content-Type" => "text/html" } },
                   { status: 200, body: "{oops", headers: { "Content-Type" => "application/json" } })
      2.times { expect { auth.token }.to raise_error(FeedPim::InvalidResponseError) }
    end

    it "raises when access_token missing in response" do
      stub_request(:post, token_url)
        .to_return(status: 200, body: { foo: "bar" }.to_json,
                   headers: { "Content-Type" => "application/json" })
      expect { auth.token }.to raise_error(FeedPim::AuthenticationError, /missing access_token/)
    end
  end

  describe "#refresh!" do
    it "always re-fetches" do
      stub = stub_request(:post, token_url)
             .to_return(
               { status: 200, body: { access_token: "a", expires_in: 3600 }.to_json,
                 headers: { "Content-Type" => "application/json" } },
               { status: 200, body: { access_token: "b", expires_in: 3600 }.to_json,
                 headers: { "Content-Type" => "application/json" } }
             )

      expect(auth.token).to eq("a")
      expect(auth.refresh!).to eq("b")
      expect(stub).to have_been_requested.times(2)
    end
  end

  describe "expiry" do
    it "becomes invalid after the cached expiry has passed" do
      stub_request(:post, token_url)
        .to_return(
          status: 200,
          body: { access_token: "tok", expires_in: 60 }.to_json,
          headers: { "Content-Type" => "application/json" }
        )

      auth.token
      expect(auth).to be_valid

      auth.instance_variable_set(:@expires_at, Time.now - 1)
      expect(auth).not_to be_valid
    end
  end
end
