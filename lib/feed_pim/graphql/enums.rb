# frozen_string_literal: true

module FeedPim
  module GraphQL
    # All enum values from the Feed PIM GraphQL schema, as plain Ruby modules
    # with frozen string constants. Pass any of these (or the matching Symbol /
    # String) anywhere a GraphQL enum is expected — the query builder upcases
    # symbols and accepts the constant form unchanged.
    module Enums
      module AttributeDataType
        TEXT                = "TEXT"
        UNI_TEXT            = "UNI_TEXT"
        LONG                = "LONG"
        FLOAT               = "FLOAT"
        DATE                = "DATE"
        BOOLEAN             = "BOOLEAN"
        DATA_REGISTER       = "DATA_REGISTER"
        DATA_REGISTER_MULTI = "DATA_REGISTER_MULTI"
        DYNAMIC_TEXT        = "DYNAMIC_TEXT"
        ALL = [TEXT, UNI_TEXT, LONG, FLOAT, DATE, BOOLEAN,
               DATA_REGISTER, DATA_REGISTER_MULTI, DYNAMIC_TEXT].freeze
      end

      module AttributeFilterOperator
        EQ      = "EQ"
        IN      = "IN"
        GT      = "GT"
        GTE     = "GTE"
        LT      = "LT"
        LTE     = "LTE"
        BETWEEN = "BETWEEN"
        EXISTS  = "EXISTS"
        MISSING = "MISSING"
        ALL = [EQ, IN, GT, GTE, LT, LTE, BETWEEN, EXISTS, MISSING].freeze
      end

      module EtimFeatureFilterOperator
        EQ            = "EQ"
        HAS_VALUE     = "HAS_VALUE"
        MISSING_VALUE = "MISSING_VALUE"
        ALL = [EQ, HAS_VALUE, MISSING_VALUE].freeze
      end

      module EtimFeatureValueType
        ALPHA_NUMERIC = "ALPHA_NUMERIC"
        LOGICAL       = "LOGICAL"
        NUMERIC       = "NUMERIC"
        RANGE         = "RANGE"
        ALL = [ALPHA_NUMERIC, LOGICAL, NUMERIC, RANGE].freeze
      end

      module LogicalOperator
        AND = "AND"
        OR  = "OR"
        ALL = [AND, OR].freeze
      end

      module PackagingAttributeDataType
        LONG                = "LONG"
        FLOAT               = "FLOAT"
        DATE                = "DATE"
        BOOLEAN             = "BOOLEAN"
        TEXT                = "TEXT"
        UNI_TEXT            = "UNI_TEXT"
        DATA_REGISTER       = "DATA_REGISTER"
        DATA_REGISTER_MULTI = "DATA_REGISTER_MULTI"
        ALL = [LONG, FLOAT, DATE, BOOLEAN, TEXT, UNI_TEXT,
               DATA_REGISTER, DATA_REGISTER_MULTI].freeze
      end

      module ProductKind
        BASE    = "BASE"
        PRODUCT = "PRODUCT"
        VARIANT = "VARIANT"
        ALL = [BASE, PRODUCT, VARIANT].freeze
      end

      module SortDirection
        ASC  = "ASC"
        DESC = "DESC"
        ALL = [ASC, DESC].freeze
      end
    end
  end
end
