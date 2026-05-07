# frozen_string_literal: true

module FeedPim
  # Rails integration. Auto-wires `Rails.logger` and `ActiveSupport::Notifications`
  # when neither has been set explicitly. Only loaded if Rails is defined.
  class Railtie < ::Rails::Railtie
    initializer "feed_pim.configure" do
      FeedPim.configuration.logger ||= Rails.logger
      FeedPim.configuration.instrumenter ||= ActiveSupport::Notifications
    end
  end
end
