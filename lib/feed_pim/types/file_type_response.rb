# frozen_string_literal: true

module FeedPim
  module Types
    FileType = Data.define(:id, :file_extension, :description, :media_type, :ligature, :active)
  end
end
