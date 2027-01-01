# frozen_string_literal: true

module FeedPim
  module Types
    Attribute = Data.define(
      :id,
      :name,
      :group_id,
      :data_type,
      :sort_no,
      :data_register_id,
      :max_length,
      :read_only,
      :required,
      :range,
      :uom_code,
      :tooltip,
      :unique,
      :system_attribute,
      :system_role,
      :rte
    )
  end
end
