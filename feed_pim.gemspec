# frozen_string_literal: true

require_relative "lib/feed_pim/version"

Gem::Specification.new do |spec|
  spec.name = "feed_pim"
  spec.version = FeedPim::VERSION
  spec.authors = ["Lars O. Overskeid"]
  spec.email = ["lars@pimba.no"]

  spec.summary = "Ruby client for the Feed PIM v2 REST API"
  spec.description = "Full-coverage Ruby client for the Feed PIM v2 REST API. Supports static-token " \
                     "and OAuth client-credentials authentication, automatic retries, RFC 7807 error " \
                     "bodies, typed Data response objects, and optional Rails integration."
  spec.homepage = "https://github.com/pimbaas/feed_pim"
  spec.license = "MIT"
  spec.required_ruby_version = ">= 3.2"

  spec.metadata["homepage_uri"] = spec.homepage
  spec.metadata["source_code_uri"] = "https://github.com/pimbaas/feed_pim"
  spec.metadata["changelog_uri"] = "https://github.com/pimbaas/feed_pim/blob/main/CHANGELOG.md"
  spec.metadata["allowed_push_host"] = "https://no-push.internal"
  spec.metadata["rubygems_mfa_required"] = "true"

  spec.files = Dir.chdir(__dir__) do
    Dir["{lib}/**/*", "LICENSE.txt", "README.md", "CHANGELOG.md"].reject { |f| File.directory?(f) }
  end
  spec.require_paths = ["lib"]

  spec.add_dependency "faraday", "~> 2.9"
  spec.add_dependency "faraday-net_http", "~> 3.1"
  spec.add_dependency "faraday-retry", "~> 2.2"
end
