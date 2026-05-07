# frozen_string_literal: true

module FeedPim
  module Types
    # Generic page wrapper for paginated list endpoints.
    #
    # The Feed PIM v2 API returns lists in this Spring-style envelope. Items in
    # `content` are decoded by the calling resource into the appropriate
    # `Types::*` Data instance.
    Page = Data.define(:content, :total_elements, :total_pages, :size, :number) do
      # @return [Boolean] true when this is the last page or pagination metadata is missing.
      def last? = total_pages.nil? || (number.nil? || number + 1 >= total_pages)
    end
  end
end
