# frozen_string_literal: true

RSpec.describe FeedPim do
  describe "error hierarchy" do
    it "rooted at Error < StandardError" do
      expect(FeedPim::Error).to be < StandardError
    end

    it "has ConnectionError and TimeoutError" do
      expect(FeedPim::ConnectionError).to be < FeedPim::Error
      expect(FeedPim::TimeoutError).to be < FeedPim::ConnectionError
    end

    it "covers all expected status codes" do
      {
        400 => FeedPim::BadRequestError,
        401 => FeedPim::AuthenticationError,
        403 => FeedPim::ForbiddenError,
        404 => FeedPim::NotFoundError,
        409 => FeedPim::ConflictError,
        422 => FeedPim::UnprocessableEntityError,
        429 => FeedPim::TooManyRequestsError,
        500 => FeedPim::ServerError,
        503 => FeedPim::ServiceUnavailableError
      }.each do |status, klass|
        expect(klass).to be < FeedPim::HttpError
        expect(klass.new.status_code).to eq(status)
      end
    end

    it "TooManyRequestsError exposes retry_after" do
      err = FeedPim::TooManyRequestsError.new("rate limited", retry_after: 30)
      expect(err.retry_after).to eq(30)
    end

    it "ServiceUnavailableError exposes retry_after" do
      err = FeedPim::ServiceUnavailableError.new("down", retry_after: 60)
      expect(err.retry_after).to eq(60)
    end

    it "HttpError exposes status_code, response_body, problem_detail" do
      problem = FeedPim::Types::ProblemDetail.new(
        type: "about:blank", title: "Bad", status: 400,
        detail: "x", instance: nil, properties: nil
      )
      err = FeedPim::BadRequestError.new("bad", response_body: { "k" => "v" }, problem_detail: problem)
      expect(err.status_code).to eq(400)
      expect(err.response_body).to eq("k" => "v")
      expect(err.problem_detail).to eq(problem)
    end

    it "UnexpectedResponseError carries the raw status" do
      err = FeedPim::UnexpectedResponseError.new(status_code: 418)
      expect(err.status_code).to eq(418)
      expect(err.message).to include("418")
    end
  end
end
