# frozen_string_literal: true

require "bundler/gem_tasks"
require "rspec/core/rake_task"

RSpec::Core::RakeTask.new(:spec)

Dir.glob("lib/feed_pim/tasks/*.rake").each { |f| load(f) }

task default: %i[spec]
