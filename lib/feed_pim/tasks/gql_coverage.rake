# frozen_string_literal: true

require "json"
require "feed_pim"

namespace :gql do
  desc "Check every GraphQL type, enum and root query in the gem against the schema"
  task :coverage do
    path = ENV["FEEDPIM_GRAPHQL_SCHEMA"] ||
           File.expand_path("../../../spec/fixtures/graphql_schema.json", __dir__)
    schema = JSON.parse(File.read(path)).dig("data", "__schema") || abort("Failed to load schema from #{path}")

    FeedPim::GraphQLCoverage.print_summary(schema)
    gone = FeedPim::GraphQLCoverage.gone(schema)
    gone.each { |name| puts "GONE from the schema: #{name}" }
    abort if gone.any?

    puts "OK"
  end
end

module FeedPim
  # Compares the gem with an introspected schema. What the schema has and the
  # gem lacks is only listed; what the gem has and the schema lacks is drift.
  module GraphQLCoverage
    module_function

    # @return [Array<String>] what the gem has and the schema lacks
    def gone(schema) = gem_names - schema_names(schema)

    # @return [Array<String>] what the schema has and the gem lacks
    def missing(schema) = schema_names(schema) - gem_names

    def gem_names
      fields = data_classes.flat_map { |const, type| type.members.map { |member| "#{const}.#{member}" } }
      values = GraphQL::Enums.constants.flat_map do |const|
        (GraphQL::Enums.const_get(const).constants - [:ALL]).map { |value| "#{const}.#{value}" }
      end
      (fields + values + root_queries.map { |name| "Query.#{name}" }).sort
    end

    def data_classes
      GraphQL::Types.constants.map { |const| [const, GraphQL::Types.const_get(const)] }
                    .select { |_const, type| type.respond_to?(:members) }
    end

    def root_queries = GraphQL::Client.public_instance_methods(false) - [:execute]

    def schema_names(schema)
      schema["types"].reject { |type| type["name"].start_with?("__") }.flat_map do |type|
        names = (type["fields"] || []).map { |field| Resources::Base.snake_case(field["name"]) }
        names = (type["enumValues"] || []).map { |value| value["name"] } if type["kind"] == "ENUM"
        names = [] if type["kind"] == "INPUT_OBJECT"
        names.map { |name| "#{type["name"]}.#{name}" }
      end.sort
    end

    def print_summary(schema)
      missing = missing(schema)
      puts "GraphQL: #{gem_names.size} names in the gem, #{missing.size} in the schema that the gem lacks"
      puts "  #{missing.join(", ")}" if missing.any?
    end
  end
end
