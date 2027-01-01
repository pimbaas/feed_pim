# frozen_string_literal: true

module FeedPim
  # Base error class for all FeedPim errors.
  class Error < StandardError; end

  # Raised when a client-side lookup helper (find_by_name!, find_by_code!,
  # etc.) finds no matching record after iterating the resource. Distinct
  # from {NotFoundError}, which is for HTTP 404 responses.
  class LookupError < Error; end

  # Raised when a network connection cannot be established.
  class ConnectionError < Error; end

  # Raised when a request times out (open, read, or write).
  class TimeoutError < ConnectionError; end

  # Base class for HTTP error responses (any non-2xx).
  #
  # @attr_reader status_code [Integer, nil]
  # @attr_reader response_body [Object, nil] parsed body (Hash/Array/String) or raw body if parsing failed
  # @attr_reader problem_detail [FeedPim::Types::ProblemDetail, nil] RFC 7807 detail when present
  class HttpError < Error
    attr_reader :status_code, :response_body, :problem_detail

    def initialize(message, status_code: nil, response_body: nil, problem_detail: nil)
      @status_code = status_code
      @response_body = response_body
      @problem_detail = problem_detail
      super(message)
    end
  end

  class BadRequestError < HttpError
    def initialize(message = "Bad request", status_code: 400, **opts)
      super
    end
  end

  class AuthenticationError < HttpError
    def initialize(message = "Authentication failed", status_code: 401, **opts)
      super
    end
  end

  class ForbiddenError < HttpError
    def initialize(message = "Forbidden", status_code: 403, **opts)
      super
    end
  end

  class NotFoundError < HttpError
    def initialize(message = "Not found", status_code: 404, **opts)
      super
    end
  end

  class ConflictError < HttpError
    def initialize(message = "Conflict", status_code: 409, **opts)
      super
    end
  end

  class UnprocessableEntityError < HttpError
    def initialize(message = "Unprocessable entity", status_code: 422, **opts)
      super
    end
  end

  # Raised on 429. `#retry_after` is the `Retry-After` header value (seconds), if provided.
  class TooManyRequestsError < HttpError
    attr_reader :retry_after

    def initialize(message = "Too many requests", status_code: 429, retry_after: nil, **)
      @retry_after = retry_after
      super(message, status_code: status_code, **)
    end
  end

  class ServerError < HttpError
    def initialize(message = "Server error", status_code: 500, **opts)
      super
    end
  end

  # Raised on 503. `#retry_after` is the `Retry-After` header value (seconds), if provided.
  class ServiceUnavailableError < HttpError
    attr_reader :retry_after

    def initialize(message = "Service unavailable", status_code: 503, retry_after: nil, **)
      @retry_after = retry_after
      super(message, status_code: status_code, **)
    end
  end

  # Raised on 502 and 504: the gateway got no answer from Feed, which may still have
  # carried out the request.
  class GatewayError < ServiceUnavailableError
    def initialize(message = "No answer through the gateway", status_code: 502, **)
      super
    end
  end

  # Raised when a 2xx answer is not the JSON we asked for, such as a maintenance
  # or login page. A kind of {ServiceUnavailableError}, so that callers who wait
  # out an outage wait this out too. `#status_code` is the status that was sent.
  class InvalidResponseError < ServiceUnavailableError
    def initialize(message = "Feed PIM answered with something other than JSON", status_code: 200, **)
      super
    end
  end

  # Raised for any HTTP status not covered by a specific error class.
  class UnexpectedResponseError < HttpError
    def initialize(status_code:, **)
      super("Unexpected response status: #{status_code}", status_code: status_code, **)
    end
  end
end
