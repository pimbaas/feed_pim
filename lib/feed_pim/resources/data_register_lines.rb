# frozen_string_literal: true

module FeedPim
  module Resources
    class DataRegisterLines < Base
      operation :listDataRegisterLines
      def list(register_id, page:, size:, sort:, key: nil)
        params = { page: page, size: size, sort: sort }
        params[:key] = key unless key.nil?
        request(
          :get, "/v2/data-registers/#{register_id}/lines",
          params: params,
          decoder: :decode_page_of_line
        )
      end

      operation :createDataRegisterLine
      def create(register_id, **body)
        request(
          :post, "/v2/data-registers/#{register_id}/lines",
          body: body,
          decoder: :decode_line
        )
      end

      operation :getDataRegisterLineById
      def get(register_id, line_id)
        request(:get, "/v2/data-registers/#{register_id}/lines/#{line_id}", decoder: :decode_line)
      end

      operation :updateDataRegisterLine
      def update(register_id, line_id, **body)
        request(
          :patch, "/v2/data-registers/#{register_id}/lines/#{line_id}",
          body: body,
          decoder: :decode_line
        )
      end

      operation :deleteDataRegisterLine
      def delete(register_id, line_id)
        request(:delete, "/v2/data-registers/#{register_id}/lines/#{line_id}")
        nil
      end

      private

      def decode_line(hash)
        Base.decode_data(FeedPim::Types::DataRegisterLine, hash)
      end

      def decode_page_of_line(body)
        decode_page(body, :decode_line)
      end
    end
  end
end
