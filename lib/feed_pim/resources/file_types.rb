# frozen_string_literal: true

module FeedPim
  module Resources
    class FileTypes < Base
      operation :listFileTypes
      def list
        request(:get, "/v2/file-types", decoder: :decode_file_type_array)
      end

      operation :createFileType
      def create(**body)
        request(:post, "/v2/file-types", body: body, decoder: :decode_file_type)
      end

      operation :getFileTypeById
      def get(id)
        request(:get, "/v2/file-types/#{id}", decoder: :decode_file_type)
      end

      operation :updateFileType
      def update(id, **body)
        request(:patch, "/v2/file-types/#{id}", body: body, decoder: :decode_file_type)
      end

      operation :deleteFileType
      def delete(id)
        request(:delete, "/v2/file-types/#{id}")
        nil
      end

      private

      def decode_file_type(hash)
        Base.decode_data(FeedPim::Types::FileType, hash)
      end

      def decode_file_type_array(body)
        Array(body).map { |raw| decode_file_type(raw) }
      end
    end
  end
end
