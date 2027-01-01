# frozen_string_literal: true

require "json"
require "yaml"
require "feed_pim"

namespace :api do
  desc "Check every REST call and response field in the gem against the OpenAPI spec"
  task :coverage do
    root = File.expand_path("../../..", __dir__)
    spec = JSON.parse(File.read(ENV["FEEDPIM_OPENAPI"] || "#{root}/spec/fixtures/openapi.json"))
    known = YAML.load_file("#{root}/spec/fixtures/known_drift.yml")

    drift = FeedPim::ApiCoverage.drift(spec)
    added = drift.to_h { |kind, found| [kind, found - known.fetch(kind)] }
    fixed = drift.to_h { |kind, found| [kind, known.fetch(kind) - found] }

    FeedPim::ApiCoverage.print_summary(spec, drift)
    added.each { |kind, names| names.each { |name| puts "GONE from the API (#{kind}): #{name}" } }
    fixed.each_value { |names| names.each { |name| puts "No longer drift, remove from known_drift.yml: #{name}" } }
    abort if added.values.any?(&:any?) || fixed.values.any?(&:any?)

    puts "OK"
  end
end

module FeedPim
  # Compares the gem with an OpenAPI document. What the API has and the gem
  # lacks is only counted; what the gem has and the API lacks is drift.
  module ApiCoverage
    # Our own envelopes, which are not in the document.
    INTERNAL_TYPES = %i[Page CountedList].freeze
    SCHEMA_NAMES = { AttributeValueDto: "AttributeValueResponse" }.freeze

    # Stands in for the HTTP connection and reports the call instead of making it.
    class Recorder
      %i[get post put patch delete].each do |verb|
        define_method(verb) { |path, *| throw :called, [verb.to_s, path] }
      end
    end

    FakeClient = Struct.new(:connection, :config)
    FakeConfig = Struct.new(:api_path)

    module_function

    # @return [Hash{String=>Array<String>}] sorted names under "operations" and "fields"
    def drift(spec)
      { "operations" => gone_operations(spec), "fields" => gone_fields(spec) }
    end

    def gone_operations(spec)
      live = spec_calls(spec)
      gem_calls.reject { |_name, call| live.include?(call) }.keys.sort
    end

    def gone_fields(spec)
      schemas = spec.dig("components", "schemas")
      (Types.constants - INTERNAL_TYPES).flat_map do |const|
        type = Types.const_get(const)
        next [] unless type.respond_to?(:members)

        properties = schemas.dig(schema_name(const, schemas), "properties") || {}
        gone = type.members.reject { |member| properties.key?(Resources::Base.camel_case(member)) }
        gone.map { |member| "#{const}.#{member}" }
      end.sort
    end

    def schema_name(const, schemas)
      SCHEMA_NAMES[const] || ["#{const}Response", const.to_s, "#{const}Item"].find { |name| schemas.key?(name) }
    end

    # @return [Set<Array(String, String)>] verb and path, with every path parameter as {}
    def spec_calls(spec)
      spec.fetch("paths").flat_map do |path, operations|
        (operations.keys & %w[get post put patch delete]).map { |verb| [verb, path.gsub(/\{[^}]+\}/, "{}")] }
      end.to_set
    end

    # @return [Hash{String=>Array(String, String)}] the call each resource method makes
    def gem_calls
      client = FakeClient.new(Recorder.new, FakeConfig.new(""))
      resource_classes.each_with_object({}) do |klass, calls|
        klass.operations.each_key do |name|
          method = klass.new(client).method(name)
          positional = method.parameters.count { |kind, _| kind == :req }
          keywords = method.parameters.filter_map { |kind, key| [key, 1] if kind == :keyreq }.to_h
          calls["#{klass.name.split("::").last}##{name}"] =
            catch(:called) { method.call(*Array.new(positional, "{}"), **keywords) }
        end
      end
    end

    def resource_classes
      Resources.constants.map { |const| Resources.const_get(const) }
               .select { |const| const.is_a?(Class) && const < Resources::Base }
    end

    def print_summary(spec, drift)
      live = spec_calls(spec)
      covered = gem_calls.values.to_set & live
      puts "REST: #{covered.size} of the API's #{live.size} calls are in the gem, " \
           "#{drift["operations"].size} calls and #{drift["fields"].size} fields in the gem are gone from the API"
    end
  end
end
