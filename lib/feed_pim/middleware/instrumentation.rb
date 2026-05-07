# frozen_string_literal: true

module FeedPim
  module Middleware
    # Faraday middleware that emits `request.feed_pim` instrumentation events
    # via the configured instrumenter (e.g. `ActiveSupport::Notifications`).
    # No-op when the instrumenter is nil.
    class Instrumentation < Faraday::Middleware
      def initialize(app, instrumenter: nil)
        super(app)
        @instrumenter = instrumenter
      end

      def call(env)
        return @app.call(env) unless @instrumenter

        payload = { method: env.method.to_s.upcase, url: env.url.to_s, status: nil, duration: nil }
        start_time = Process.clock_gettime(Process::CLOCK_MONOTONIC)

        result = @instrumenter.instrument(FeedPim::Instrumentation::EVENT_NAME, payload) do
          response = @app.call(env)
          payload[:status] = response.status
          response
        end

        payload[:duration] = ((Process.clock_gettime(Process::CLOCK_MONOTONIC) - start_time) * 1000).round(1)
        result
      end
    end
  end
end

Faraday::Request.register_middleware(feed_pim_instrumentation: FeedPim::Middleware::Instrumentation)
