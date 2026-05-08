# frozen_string_literal: true

module FeedPim
  module Resources
    class Languages < Base
      operation :listActiveLanguages
      def list
        request(:get, "/v2/languages", decoder: :decode_language_array)
      end

      # Find a language by its 2-letter code (e.g. "nb", "en"). Memoized.
      # @return [FeedPim::Types::Language, nil]
      def find_by_code(code)
        @code_cache ||= {}
        return @code_cache[code] if @code_cache.key?(code)

        @code_cache[code] = list.find { |lang| lang.code == code }
      end

      # Like {#find_by_code} but raises {FeedPim::LookupError} if no match.
      def find_by_code!(code)
        find_by_code(code) ||
          raise(FeedPim::LookupError, "No Language with code #{code.inspect}")
      end

      def reset_code_cache!
        @code_cache = nil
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
