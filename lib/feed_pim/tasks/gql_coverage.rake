# frozen_string_literal: true

require "json"
require "feed_pim"

namespace :gql do
  desc "Diff implemented GraphQL types/enums/queries against spec/fixtures/graphql_schema.json"
  task :coverage do
    spec_path = ENV["FEEDPIM_GRAPHQL_SCHEMA"] ||
                File.expand_path("../../../spec/fixtures/graphql_schema.json", __dir__)
    schema = JSON.parse(File.read(spec_path)).dig("data", "__schema") ||
             abort("Failed to load schema from #{spec_path}")

    problems = FeedPim::GraphQLCoverage.audit(schema)
    FeedPim::GraphQLCoverage.print_summary(schema, problems)
    abort if problems.any?

    puts "OK"
  end

  desc "Refresh spec/fixtures/graphql_schema.json from a live instance"
  task :fetch_schema do
    require "uri"
    require "net/http"

    url    = ENV.fetch("FEEDPIM_URL")        # e.g. https://knexus.feed-pim.no
    token  = ENV.fetch("FEEDPIM_TOKEN")      # bearer token
    target = ENV["FEEDPIM_GRAPHQL_SCHEMA"] ||
             File.expand_path("../../../spec/fixtures/graphql_schema.json", __dir__)

    introspection = <<~GQL
      query IntrospectionQuery {
        __schema {
          queryType { name }
          mutationType { name }
          subscriptionType { name }
          types { ...FullType }
          directives { name description locations args { ...InputValue } }
        }
      }
      fragment FullType on __Type {
        kind name description
        fields(includeDeprecated: true) { name description args { ...InputValue }
          type { ...TypeRef } isDeprecated deprecationReason }
        inputFields { ...InputValue }
        interfaces { ...TypeRef }
        enumValues(includeDeprecated: true) { name description isDeprecated deprecationReason }
        possibleTypes { ...TypeRef }
      }
      fragment InputValue on __InputValue { name description type { ...TypeRef } defaultValue }
      fragment TypeRef on __Type {
        kind name
        ofType { kind name ofType { kind name ofType { kind name ofType { kind name
          ofType { kind name ofType { kind name ofType { kind name } } } } } } }
      }
    GQL

    uri = URI("#{url.chomp("/")}/api/graphql")
    request = Net::HTTP::Post.new(uri)
    request["Authorization"] = "Bearer #{token}"
    request["Content-Type"] = "application/json"
    request.body = JSON.generate(query: introspection)

    response = Net::HTTP.start(uri.hostname, uri.port, use_ssl: uri.scheme == "https") do |http|
      http.request(request)
    end

    abort "Schema fetch failed: HTTP #{response.code}" unless response.code == "200"
    File.write(target, response.body)
    puts "Wrote #{File.size(target)} bytes to #{target}"
  end
end

module FeedPim
  module GraphQLCoverage
    module_function

    def audit(schema)
      problems = []
      problems.concat(check_objects(schema))
      problems.concat(check_enums(schema))
      problems.concat(check_root_query(schema))
      problems
    end

    def check_objects(schema)
      problems = []
      types = schema["types"].reject { |t| t["name"].start_with?("__") }
      objects = types.select { |t| t["kind"] == "OBJECT" && t["name"] != "Query" }

      objects.each do |t|
        const = lookup_const(FeedPim::GraphQL::Types, t["name"])
        unless const
          problems << "Missing OBJECT type: FeedPim::GraphQL::Types::#{t["name"]}"
          next
        end

        members = const.members.to_set(&:to_s)
        missing = []
        (t["fields"] || []).each do |f|
          missing << f["name"] unless members.include?(snake_case(f["name"]))
        end
        problems << "#{t["name"]}: missing fields #{missing.join(", ")}" if missing.any?
      end
      problems
    end

    def check_enums(schema)
      problems = []
      enums = schema["types"].select { |t| t["kind"] == "ENUM" && !t["name"].start_with?("__") }

      enums.each do |t|
        mod = lookup_const(FeedPim::GraphQL::Enums, t["name"])
        unless mod
          problems << "Missing ENUM module: FeedPim::GraphQL::Enums::#{t["name"]}"
          next
        end

        defined_values = mod.constants.reject { |c| c == :ALL }.to_set(&:to_s)
        missing = (t["enumValues"] || []).reject { |ev| defined_values.include?(ev["name"]) }
        next if missing.empty?

        problems << "#{t["name"]}: missing enum values #{missing.map { |m| m["name"] }.join(", ")}"
      end
      problems
    end

    def check_root_query(schema)
      problems = []
      root_name = schema["queryType"]["name"]
      root_type = schema["types"].find { |t| t["name"] == root_name }
      return ["Could not find root Query type"] unless root_type

      gql_client = FeedPim::GraphQL::Client.instance_methods(false).map(&:to_s)
      (root_type["fields"] || []).each do |f|
        problems << "Missing root query helper: FeedPim::GraphQL::Client##{f["name"]}" \
          unless gql_client.include?(f["name"])
      end
      problems
    end

    def print_summary(schema, problems)
      types = schema["types"].reject { |t| t["name"].start_with?("__") }
      objects = types.count { |t| t["kind"] == "OBJECT" && t["name"] != "Query" }
      enums   = types.count { |t| t["kind"] == "ENUM" }
      inputs  = types.count { |t| t["kind"] == "INPUT_OBJECT" }
      root    = (types.find { |t| t["name"] == schema["queryType"]["name"] }["fields"] || []).size

      puts "FeedPim GraphQL coverage:"
      puts "  OBJECTs:       #{objects}"
      puts "  ENUMs:         #{enums}"
      puts "  INPUT_OBJECTs: #{inputs} (passed through as Hashes; not gated)"
      puts "  Root queries:  #{root}"
      return if problems.empty?

      puts
      puts "Problems:"
      problems.each { |p| puts "  - #{p}" }
    end

    def lookup_const(mod, name)
      mod.const_get(name)
    rescue NameError
      nil
    end

    def snake_case(str)
      str.to_s.gsub(/([a-z\d])([A-Z])/, '\1_\2').gsub(/([A-Z]+)([A-Z][a-z])/, '\1_\2').downcase
    end
  end
end
