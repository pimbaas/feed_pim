# frozen_string_literal: true

module FeedPim
  module Types
    # Alternate paginated-list envelope used by relation and variant list
    # endpoints: `{content, page, size, totalCount}`. Distinct from the
    # canonical `Page`, which uses `{number, totalElements, totalPages, size}`.
    CountedList = Data.define(:content, :page, :size, :total_count) do
      def last?
        return true if total_count.nil? || size.nil? || size.zero?

        ((page || 0) + 1) * size >= total_count
      end
    end
  end
end
