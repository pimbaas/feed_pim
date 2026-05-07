# frozen_string_literal: true

module FeedPim
  module Types
    ExternalJobConfig = Data.define(
      :id,
      :name,
      :import_code,
      :description,
      :auth_method,
      :url_to_call,
      :url_body,
      :abort_url_to_call,
      :abort_url_body,
      :basic_username,
      :basic_password,
      :token_url,
      :client_id,
      :client_secret,
      :allow_specific_product_execution,
      :allow_multiple_triggers
    )
  end
end
