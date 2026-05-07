# frozen_string_literal: true

module FeedPim
  module Resources
    class ExternalJobConfigs < Base
      operation :listExternalJobConfigs
      def list(page:, size:, sort:)
        request(
          :get, "/v2/external-jobs/configurations",
          params: { page: page, size: size, sort: sort },
          decoder: :decode_page_of_config
        )
      end

      def each(size: 100, sort: ["name,asc"], &)
        paginate_through(:list, size: size, sort: sort, &)
      end

      operation :createExternalJobConfig
      def create(**body)
        request(:post, "/v2/external-jobs/configurations", body: body, decoder: :decode_config)
      end

      operation :getExternalJobConfigById
      def get(id)
        request(:get, "/v2/external-jobs/configurations/#{id}", decoder: :decode_config)
      end

      operation :updateExternalJobConfig
      def update(id, **body)
        request(:patch, "/v2/external-jobs/configurations/#{id}", body: body, decoder: :decode_config)
      end

      operation :deleteExternalJobConfig
      def delete(id)
        request(:delete, "/v2/external-jobs/configurations/#{id}")
        nil
      end

      private

      def decode_config(hash)
        Base.decode_data(FeedPim::Types::ExternalJobConfig, hash)
      end

      def decode_page_of_config(body)
        decode_page(body, :decode_config)
      end
    end
  end
end
