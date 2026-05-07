# frozen_string_literal: true

module FeedPim
  module Resources
    class DataRegisters < Base
      operation :listDataRegisters
      def list(page:, size:, sort:)
        request(
          :get, "/v2/data-registers",
          params: { page: page, size: size, sort: sort },
          decoder: :decode_page_of_register
        )
      end

      def each(size: 100, sort: ["sortNo,asc"], &)
        paginate_through(:list, size: size, sort: sort, &)
      end

      operation :createDataRegister
      def create(**body)
        request(:post, "/v2/data-registers", body: body, decoder: :decode_register)
      end

      operation :getDataRegisterById
      def get(id)
        request(:get, "/v2/data-registers/#{id}", decoder: :decode_register)
      end

      operation :updateDataRegister
      def update(id, **body)
        request(:patch, "/v2/data-registers/#{id}", body: body, decoder: :decode_register)
      end

      operation :deleteDataRegister
      def delete(id)
        request(:delete, "/v2/data-registers/#{id}")
        nil
      end

      private

      def decode_register(hash)
        Base.decode_data(FeedPim::Types::DataRegister, hash)
      end

      def decode_page_of_register(body)
        decode_page(body, :decode_register)
      end
    end
  end
end
