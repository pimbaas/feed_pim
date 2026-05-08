# frozen_string_literal: true

module FeedPim
  module Resources
    # Mixin for resources whose items have a localized `name` field
    # (e.g. Attributes, Relations, EntityTypes, MediaRoles, ProductStatuses,
    # AttributeGroups). Provides client-side name → id lookup with memoization
    # so repeat calls don't re-iterate the resource.
    #
    # The host class must:
    # - respond to `each` (yielding items)
    # - yield items whose `name` is an Array of TranslationEntry-shaped objects
    #   (either `Types::TranslationEntry` instances or raw `{languageCode, value}`
    #   hashes; both are accepted)
    # - yield items that respond to `id`
    #
    # @example
    #   nobb_attr = client.attributes.find_by_name("NOBB Nummer")
    #   # => Types::Attribute
    #
    #   nobb_uuid = client.attributes.id_for_name("NOBB Nummer")
    #   # => "b6cb0dda-7efd-43a6-911d-f357971a4c53"
    #
    #   client.attributes.find_by_name!("does-not-exist")
    #   # raises FeedPim::LookupError
    module NameLookup
      # Find the first item whose localized name matches.
      #
      # @param name [String] the name to match
      # @param language [String, nil] restrict matching to this language code
      #   (e.g. `"nb"`). When nil, any language matches.
      # @param case_sensitive [Boolean] default false (case-insensitive match)
      # @return [Object, nil] the first matching item, or nil
      def find_by_name(name, language: nil, case_sensitive: false)
        cache_key = [name, language, case_sensitive].freeze
        return name_lookup_cache[cache_key] if name_lookup_cache.key?(cache_key)

        target = case_sensitive ? name : name.to_s.downcase
        match = each.find do |item|
          NameLookup.matches?(item, target: target, language: language, case_sensitive: case_sensitive)
        end
        name_lookup_cache[cache_key] = match
      end

      # Like {#find_by_name} but raises {FeedPim::LookupError} if nothing matches.
      def find_by_name!(name, **)
        find_by_name(name, **) ||
          raise(FeedPim::LookupError, "No #{self.class.name.split("::").last} with name #{name.inspect}")
      end

      # Convenience for the common "I just want the id" use case.
      # @return [String, nil]
      def id_for_name(name, **)
        item = find_by_name(name, **)
        item&.id
      end

      # Clears the in-process lookup cache. Useful in long-running processes
      # if upstream data changed.
      def reset_name_lookup_cache!
        @name_lookup_cache = nil
      end

      private

      def name_lookup_cache
        @name_lookup_cache ||= {}
      end

      class << self
        # Class-level helpers so per-instance methods stay tight.
        def matches?(item, target:, language:, case_sensitive:)
          entries = item.respond_to?(:name) ? item.name : nil
          return false unless entries.is_a?(Array)

          entries.any? do |entry|
            next false if language && entry_lang(entry) != language

            v = entry_value(entry).to_s
            v = v.downcase unless case_sensitive
            v == target
          end
        end

        private

        def entry_lang(entry)
          return entry.language_code if entry.respond_to?(:language_code)

          entry["languageCode"] || entry[:languageCode] ||
            entry["language_code"] || entry[:language_code]
        end

        def entry_value(entry)
          return entry.value if entry.respond_to?(:value)

          entry["value"] || entry[:value]
        end
      end
    end
  end
end
