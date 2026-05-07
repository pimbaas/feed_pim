# frozen_string_literal: true

module FeedPim
  module Middleware
    # Faraday middleware that converts non-2xx responses into FeedPim::Error
    # subclasses. Extracts RFC 7807 problem-detail bodies and attaches them to
    # the raised exception via `#problem_detail`.
    #
    # Sits *after* the JSON response middleware in the stack so `env.body` is
    # already parsed when this runs.
    class ErrorMapper < Faraday::Middleware
      STATUS_TO_CLASS = {
        400 => FeedPim::BadRequestError,
        401 => FeedPim::AuthenticationError,
        403 => FeedPim::ForbiddenError,
        404 => FeedPim::NotFoundError,
        409 => FeedPim::ConflictError,
        422 => FeedPim::UnprocessableEntityError,
        429 => FeedPim::TooManyRequestsError,
        500 => FeedPim::ServerError,
        503 => FeedPim::ServiceUnavailableError
      }.freeze

      def call(env)
        @app.call(env).on_complete do |response_env|
          next if (200..299).cover?(response_env.status)

          raise build_error(response_env)
        end
      end

      private

      def build_error(env)
        status = env.status
        klass = STATUS_TO_CLASS[status] || FeedPim::UnexpectedResponseError
        problem = problem_detail_from(env)
        kwargs = { status_code: status, response_body: env.body, problem_detail: problem }
        kwargs[:retry_after] = retry_after(env) if [429, 503].include?(status)

        if klass == FeedPim::UnexpectedResponseError
          klass.new(**kwargs)
        else
          klass.new(problem&.title || problem&.detail || "HTTP #{status}", **kwargs)
        end
      end

      def problem_detail_from(env)
        body = env.body
        return nil unless body.is_a?(Hash)

        content_type = env.response_headers&.[]("content-type").to_s
        return nil unless content_type.include?("problem+json") || problem_shape?(body)

        FeedPim::Types::ProblemDetail.new(
          type: dig(body, :type),
          title: dig(body, :title),
          status: dig(body, :status),
          detail: dig(body, :detail),
          instance: dig(body, :instance),
          properties: dig(body, :properties)
        )
      end

      def problem_shape?(body)
        keys = body.keys.map(&:to_s)
        %w[type status title].intersect?(keys)
      end

      def dig(body, key)
        body[key.to_s] || body[key]
      end

      def retry_after(env)
        value = env.response_headers&.[]("retry-after")
        return nil unless value

        Integer(value, 10)
      rescue ArgumentError
        nil
      end
    end
  end
end

Faraday::Response.register_middleware(feed_pim_error_mapper: FeedPim::Middleware::ErrorMapper)
