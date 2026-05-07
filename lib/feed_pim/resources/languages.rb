# frozen_string_literal: true

module FeedPim
  module Resources
    class Languages < Base
      operation :listActiveLanguages
      def list
        request(:get, "/v2/languages", decoder: :decode_language_array)
      end

      private

      def decode_language(hash)
        Base.decode_data(FeedPim::Types::Language, hash)
      end

      def decode_language_array(body)
        Array(body).map { |raw| decode_language(raw) }
      end
    end
  end
end
