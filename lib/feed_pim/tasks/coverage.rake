# frozen_string_literal: true

require "json"
require "feed_pim"

namespace :api do
  desc "Diff implemented operationIds against the OpenAPI spec at spec/fixtures/openapi.json"
  task :coverage do
    spec_path = ENV["FEEDPIM_OPENAPI"] ||
                File.expand_path("../../../spec/fixtures/openapi.json", __dir__)
    spec = JSON.parse(File.read(spec_path))

    spec_ops = FeedPim::CoverageReport.collect_spec_operations(spec)
    gem_ops = FeedPim::CoverageReport.collect_gem_operations
    gem_op_ids = gem_ops.values.to_set
    shipped_tags = ENV["FEEDPIM_SHIPPED_TAGS"]&.split(",")&.map(&:strip) ||
                   FeedPim::CoverageReport.shipped_tags(spec_ops, gem_op_ids)

    expected = spec_ops.select { |_op, tag| shipped_tags.include?(tag) }
    missing = expected.keys - gem_op_ids.to_a
    extra = gem_op_ids.to_a - spec_ops.keys

    FeedPim::CoverageReport.print_summary(expected, gem_op_ids, shipped_tags)

    if missing.any? || extra.any?
      puts
      if missing.any?
        puts "Missing operations (in spec for shipped tags but not in gem):"
        missing.each { |op| puts "  - #{op}  (#{spec_ops[op]})" }
      end
      if extra.any?
        puts "Unknown operations (declared in gem but not in spec):"
        extra.each { |op| puts "  - #{op}" }
      end
      abort
    end

    puts "OK"
  end
end

module FeedPim
  module CoverageReport
    module_function

    def collect_spec_operations(spec)
      result = {}
      spec.fetch("paths", {}).each_value do |ops|
        ops.each do |method, op|
          next unless %w[get post put patch delete].include?(method)
          next unless (op_id = op["operationId"])

          tag = (op["tags"] || []).first
          result[op_id] = tag
        end
      end
      result
    end

    def collect_gem_operations
      resource_classes.each_with_object({}) do |klass, out|
        klass.operations.each { |method, op_id| out["#{klass}##{method}"] = op_id }
      end
    end

    def resource_classes
      FeedPim::Resources.constants
                        .map { |c| FeedPim::Resources.const_get(c) }
                        .select { |c| c.is_a?(Class) && c < FeedPim::Resources::Base }
    end

    def shipped_tags(spec_ops, gem_op_ids)
      spec_ops.slice(*gem_op_ids).values.uniq.compact
    end

    def print_summary(expected, gem_op_ids, shipped_tags)
      by_tag = expected.group_by { |_op, tag| tag }
      puts "FeedPim API coverage (shipped tags: #{shipped_tags.join(", ")})"
      by_tag.sort_by { |tag, _| tag.to_s }.each do |tag, ops|
        covered = ops.count { |op_id, _| gem_op_ids.include?(op_id) }
        puts "  #{tag}: #{covered} / #{ops.size}"
      end
    end
  end
end
