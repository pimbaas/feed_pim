# frozen_string_literal: true

module FeedPim
  module Types
    # Localized text entry: `{ language_code: "nb", value: "Tre" }`.
    TranslationEntry = Data.define(:language_code, :value)
  end
end
