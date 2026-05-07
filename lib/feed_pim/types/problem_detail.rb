# frozen_string_literal: true

module FeedPim
  module Types
    # RFC 7807 problem detail body. Attached to {FeedPim::HttpError#problem_detail}
    # whenever the server returns a problem-detail-shaped error response.
    ProblemDetail = Data.define(:type, :title, :status, :detail, :instance, :properties)
  end
end
