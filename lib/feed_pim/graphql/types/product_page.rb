# frozen_string_literal: true

module FeedPim
  module GraphQL
    module Types
      # The GraphQL paginated envelope. Note GraphQL uses `pageNumber` /
      # `pageSize` while REST uses `number` / `size` — kept distinct in code so
      # the field names match the schema.
      ProductPage = Data.define(:content, :page_number, :page_size, :total_elements, :total_pages) do
        # @return [Boolean] true on the last page or when totals are unknown.
        def last? = total_pages.nil? || (page_number.nil? || page_number + 1 >= total_pages)
      end
    end
  end
end
