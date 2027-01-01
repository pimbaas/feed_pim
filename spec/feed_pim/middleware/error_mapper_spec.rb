# frozen_string_literal: true

RSpec.describe FeedPim::Middleware::ErrorMapper do
  include_context "with client"

  before do
    stub_request(:post, "#{api_url}/token").to_return(status: 401)
    stub_request(:get, "#{api_url}/v2/products?page=0&size=1&sort=productNo,asc")
      .to_return(status: 200, body: { content: [], totalElements: 0, totalPages: 1, size: 1, number: 0 }.to_json,
                 headers: { "Content-Type" => "application/json" })
  end

  it "maps 400 to BadRequestError with parsed problem detail" do
    stub_request(:get, "#{api_url}/v2/products/abc")
      .to_return(
        status: 400,
        body: {
          type: "about:blank", title: "Bad request",
          status: 400, detail: "Invalid input", instance: "/v2/products/abc"
        }.to_json,
        headers: { "Content-Type" => "application/problem+json" }
      )

    expect { client.products.get("abc") }
      .to raise_error(FeedPim::BadRequestError) { |err|
        expect(err.status_code).to eq(400)
        expect(err.problem_detail).not_to be_nil
        expect(err.problem_detail.title).to eq("Bad request")
        expect(err.problem_detail.detail).to eq("Invalid input")
        expect(err.message).to eq("Bad request: Invalid input")
      }
  end

  it "maps 404 to NotFoundError" do
    stub_request(:get, "#{api_url}/v2/products/missing")
      .to_return(status: 404, body: "{}", headers: { "Content-Type" => "application/json" })
    expect { client.products.get("missing") }.to raise_error(FeedPim::NotFoundError)
  end

  it "maps 422 to UnprocessableEntityError with problem-detail shape detection" do
    stub_request(:patch, "#{api_url}/v2/products/x")
      .to_return(
        status: 422,
        body: { type: "about:blank", title: "Validation failed", status: 422 }.to_json,
        headers: { "Content-Type" => "application/json" }
      )
    expect { client.products.patch("x", product_no: "a") }
      .to raise_error(FeedPim::UnprocessableEntityError) { |err|
        expect(err.problem_detail.title).to eq("Validation failed")
      }
  end

  it "maps 429 with Retry-After" do
    config.max_retries = 0
    stub_request(:get, "#{api_url}/v2/products/x")
      .to_return(status: 429, body: "{}", headers: { "Content-Type" => "application/json", "Retry-After" => "30" })
    expect { client.products.get("x") }.to raise_error(FeedPim::TooManyRequestsError) { |err|
      expect(err.retry_after).to eq(30)
    }
  end

  it "raises InvalidResponseError for a page whose bytes don't match its charset" do
    config.max_retries = 0
    stub_request(:get, "#{api_url}/v2/products/x")
      .to_return(status: 200, body: "p\xE5g\xE5r".dup.force_encoding("UTF-8"),
                 headers: { "Content-Type" => "text/html; charset=utf-8" })
    expect { client.products.get("x") }.to raise_error(FeedPim::InvalidResponseError)
  end

  it "maps unknown 4xx to UnexpectedResponseError" do
    stub_request(:get, "#{api_url}/v2/products/x")
      .to_return(status: 418, body: "")
    expect { client.products.get("x") }.to raise_error(FeedPim::UnexpectedResponseError) { |err|
      expect(err.status_code).to eq(418)
    }
  end

  describe "a 2xx that is not JSON" do
    let(:url) { "#{api_url}/v2/products/x" }
    let(:html) { { status: 200, body: "<html>Vedlikehold</html>", headers: { "Content-Type" => "text/html" } } }

    before { config.max_retries = 0 }

    it "raises InvalidResponseError with the body" do
      stub_request(:get, url).to_return(html)
      expect { client.products.get("x") }.to raise_error(FeedPim::InvalidResponseError) { |err|
        expect(err).to be_a(FeedPim::ServiceUnavailableError)
        expect(err.status_code).to eq(200)
        expect(err.response_body).to include("Vedlikehold")
      }
    end

    it "does not report a delete as done" do
      stub_request(:delete, url).to_return(html)
      expect { client.products.delete("x") }.to raise_error(FeedPim::InvalidResponseError)
    end

    it "raises it for malformed JSON" do
      stub_request(:get, url).to_return(status: 200, body: "{oops", headers: { "Content-Type" => "application/json" })
      expect { client.products.get("x") }.to raise_error(FeedPim::InvalidResponseError)
    end

    it "raises it for a read with an empty body" do
      stub_request(:get, url).to_return(status: 200, body: "")
      expect { client.products.get("x") }.to raise_error(FeedPim::InvalidResponseError)
    end

    it "keeps the status of an error with malformed JSON" do
      stub_request(:get, url).to_return(status: 404, body: "{oops", headers: { "Content-Type" => "application/json" })
      expect { client.products.get("x") }.to raise_error(FeedPim::NotFoundError)
    end
  end
end
