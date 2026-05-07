# frozen_string_literal: true

module FeedPim
  module GraphQL
    module Types
      ProductMedia = Data.define(
        :id,
        :media_id,
        :sort_no,
        :media_type,
        :file_name,
        :checksum,
        :source_id,
        :modified_time,
        :description,
        :public_url,
        :alternative_text,
        :media_roles
      )
    end
  end
end
