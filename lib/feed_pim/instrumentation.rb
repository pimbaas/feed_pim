# frozen_string_literal: true

module FeedPim
  # Optional instrumentation support.
  #
  # When an instrumenter is configured (e.g. ActiveSupport::Notifications),
  # emits `request.feed_pim` events for every HTTP request.
  module Instrumentation
    EVENT_NAME = "request.feed_pim"
  end
end
