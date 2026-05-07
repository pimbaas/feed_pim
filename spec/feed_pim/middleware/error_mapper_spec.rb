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
    stub_request(:get, "#{api_url}/v2/products/x")
      .to_return(status: 429, body: "{}", headers: { "Content-Type" => "application/json", "Retry-After" => "30" })
    expect { client.products.get("x") }.to raise_error(FeedPim::TooManyRequestsError) { |err|
      expect(err.retry_after).to eq(30)
    }
  end

  it "maps unknown 4xx to UnexpectedResponseError" do
    stub_request(:get, "#{api_url}/v2/products/x")
      .to_return(status: 418, body: "")
    expect { client.products.get("x") }.to raise_error(FeedPim::UnexpectedResponseError) { |err|
      expect(err.status_code).to eq(418)
    }
  end
end
