# frozen_string_literal: true

require "json"
require "yaml"
require "feed_pim"

namespace :api do
  desc "Check every REST call in the gem, what it sends and what it reads, against the OpenAPI spec"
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
  # Compares the gem with an OpenAPI document. Every call is made against a made-up
  # answer with all the fields in the document, so what the gem then lacks is drift.
  # What the API has and the gem lacks is only counted.
  module ApiCoverage
    VERBS = %w[get post put patch delete].freeze
    # The fields that callers usually send. The gem passes a body on as it is.
    SENT_BODIES = {
      "Products#create" => { product_no: 1, alt_product_no: 1, name: [{ language_code: 1, value: 1 }],
                             product_template_id: 1, product_status_id: 1, type: 1 },
      "Products#patch" => { product_no: 1, alt_product_no: 1, product_status_id: 1, product_template_id: 1 },
      "ProductAttributes#upsert" => { value: { integer: 1, boolean: 1 } },
      "EntityAttributes#upsert" => { value: { universal_text: 1 } },
      "StructureProducts#add" => { products: [{ product_id: 1 }] }
    }.freeze

    # Values that the gem hands on as plain hashes, with these keys.
    VALUE_SCHEMAS = { AttributeValueDto: "AttributeValueResponse", LongRangeDto: "LongRangeDto",
                      DecimalRangeDto: "DecimalRangeDto", DateRangeDto: "DateRangeDto" }.freeze

    Call = Struct.new(:verb, :path, :params, :body, :result)
    Request = Struct.new(:params, :body)
    Response = Struct.new(:body, :status)
    FakeClient = Struct.new(:connection, :config)
    FakeConfig = Struct.new(:api_path)

    # Stands in for the HTTP connection, and answers from the document.
    class FakeConnection
      attr_reader :call

      def initialize(document) = @document = document

      VERBS.each do |verb|
        define_method(verb) do |path, *, &block|
          request = Request.new({})
          block&.call(request)
          @call = Call.new(verb, path, request.params.keys.map(&:to_s), request.body)
          Response.new(@document.answer(verb, path), 200)
        end
      end
    end

    # The parts of an OpenAPI document that the check needs.
    class Document
      def initialize(spec)
        @schemas = spec.dig("components", "schemas")
        @operations = spec.fetch("paths").flat_map do |path, operations|
          operations.slice(*VERBS).map { |verb, operation| [[verb, path.gsub(/\{[^}]+\}/, "{}")], operation] }
        end.to_h
      end

      def calls = @operations.keys.to_set
      def operation(verb, path) = @operations[[verb, path]]

      def field?(schema, name) = @schemas.dig(schema, "properties")&.key?(name) || false

      # @return [Object, nil] an answer with every field the document has
      def answer(verb, path)
        responses = operation(verb, path)&.fetch("responses", {}) || {}
        _, success = responses.find { |status, _| status.start_with?("2") }
        schema = content_schema(success)
        sample(schema) if schema
      end

      def sample(schema, seen = [])
        name = schema["$ref"]
        return {} if name && seen.include?(name)

        seen += [name] if name
        schema = resolve(schema)
        return [sample(schema["items"], seen)] if schema["type"] == "array"
        return schema["enum"]&.first || "x" unless schema["properties"]

        schema["properties"].transform_values { |property| sample(property, seen) }
      end

      def resolve(schema)
        schema = @schemas.fetch(schema["$ref"].split("/").last) while schema["$ref"]
        parts = schema["allOf"] or return schema
        parts.map { |part| resolve(part) }.reduce(schema.except("allOf")) do |whole, part|
          whole.merge(part) { |key, old, new| key == "properties" ? old.merge(new) : new }
        end
      end

      # @return [Array<String>] what is wrong with the parameters and body of a call
      def refusals(call)
        operation = operation(call.verb, call.path)
        query = (operation["parameters"] || []).select { |parameter| parameter["in"] == "query" }
        required = query.select { |parameter| parameter["required"] }.map { |parameter| parameter["name"] }
        unknown = call.params - query.map { |parameter| parameter["name"] }
        unknown.map { |name| "?#{name}" } + (required - call.params).map { |name| "?#{name} is required" } +
          body_refusals(operation, call.body)
      end

      private

      # @param part [Hash, nil] a request body or a response
      def content_schema(part)
        _, content = part&.fetch("content", nil)&.first
        content&.fetch("schema", nil)
      end

      def body_refusals(operation, body)
        schema = content_schema(operation["requestBody"])
        return [] if body.nil? || body == {} || schema.nil?

        unfit(body, schema)
      end

      def unfit(value, schema)
        schema = resolve(schema)
        return value.flat_map { |item| unfit(item, schema["items"] || {}) } if value.is_a?(Array)
        return [] unless value.is_a?(Hash) && schema["properties"]

        unknown = value.keys - schema["properties"].keys
        missing = (schema["required"] || []) - value.keys
        unknown + missing.map { |name| "#{name} is required" } +
          value.except(*unknown).flat_map { |key, inner| unfit(inner, schema["properties"][key]) }
      end
    end

    module_function

    # @return [Hash{String=>Array<String>}] sorted names under "operations", "sent" and "fields"
    def drift(spec)
      document = Document.new(spec)
      gone, live = gem_calls(document).partition { |_name, call| document.operation(call.verb, call.path).nil? }
      { "operations" => gone.map(&:first).sort,
        "sent" => live.flat_map { |name, call| document.refusals(call).map { |fault| "#{name}: #{fault}" } }.sort,
        "fields" => (live.flat_map { |name, call| unread(call).map { |part| "#{name}: #{part}" } } +
                     gone_value_keys(document)).sort }
    end

    def unread(call)
      return ["no answer"] if call.result.nil? && call.verb != "delete"

      empty_parts(call.result)
    end

    def gone_value_keys(document)
      VALUE_SCHEMAS.flat_map do |type, schema|
        gone = Types.const_get(type).members.reject { |key| document.field?(schema, Resources::Base.camel_case(key)) }
        gone.map { |key| "#{type}.#{key}" }
      end
    end

    # @return [Hash{String=>Call}] the call each resource method makes, with what it returned
    def gem_calls(document)
      resource_classes.each_with_object({}) do |klass, calls|
        klass.operations.each_key do |method|
          connection = FakeConnection.new(document)
          name = "#{klass.name.split("::").last}##{method}"
          result = invoke(klass.new(FakeClient.new(connection, FakeConfig.new(""))).method(method), name)
          calls[name] = connection.call.tap { |call| call.result = result }
        end
      end
    end

    def invoke(method, name)
      positional = method.parameters.count { |kind, _| kind == :req }
      keywords = method.parameters.filter_map { |kind, key| [key, 1] if %i[key keyreq].include?(kind) }.to_h
      method.call(*Array.new(positional, "{}"), **keywords, **SENT_BODIES.fetch(name, {}))
    rescue NoMethodError, TypeError, FeedPim::Error => e
      e
    end

    # @return [Array<String>] the parts of a result that got nothing out of a full answer
    def empty_parts(result)
      case result
      when Exception then ["raises #{result.class}"]
      when [] then ["empty list"]
      when Array then result.flat_map { |item| empty_parts(item) }.uniq
      when Data
        type = result.class.name.split("::").last
        result.to_h.flat_map { |member, value| value.nil? ? ["#{type}.#{member}"] : empty_parts(value) }.uniq
      else []
      end
    end

    def resource_classes
      Resources.constants.map { |const| Resources.const_get(const) }
               .select { |const| const.is_a?(Class) && const < Resources::Base }
    end

    def print_summary(spec, drift)
      document = Document.new(spec)
      covered = gem_calls(document).values.to_set { |call| [call.verb, call.path] } & document.calls
      puts "REST: #{covered.size} of the API's #{document.calls.size} calls are in the gem. Gone from the API: " \
           "#{drift["operations"].size} calls, #{drift["sent"].size} sent fields, #{drift["fields"].size} read fields"
    end
  end
end
