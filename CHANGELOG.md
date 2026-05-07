# Changelog

All notable changes to this gem will be documented in this file.

## [Unreleased]

## [0.1.0]

Initial release. Phase 1 of the Feed PIM v2 REST API client.

### Foundation

- `FeedPim::Client` with lazy resource accessors
- `FeedPim::Configuration` with `:static_token` and `:client_credentials` auth strategies
- `FeedPim::Auth::StaticToken` and `FeedPim::Auth::ClientCredentials` (mutex-guarded token cache, 30s expiry buffer)
- Faraday middleware stack: instrumentation, retry, authentication (with 401-refresh-and-retry), JSON, error mapper
- Full RFC 7807 ProblemDetail extraction on error responses
- `FeedPim::Error` hierarchy: ConnectionError, TimeoutError, HttpError (BadRequest, Authentication, Forbidden, NotFound, Conflict, UnprocessableEntity, TooManyRequests, ServerError, ServiceUnavailable), UnexpectedResponseError
- `Types::Page` generic page wrapper, snake_case `Data.define` value objects
- Optional Rails integration via Railtie (auto-wires `Rails.logger` and `ActiveSupport::Notifications`)
- `request.feed_pim` instrumentation event with `{method, url, status, duration}`

### Resources (35 / 120 operations)

- `Resources::Products` (5 ops)
- `Resources::ProductAttributes` (5 ops)
- `Resources::ProductTemplates` (8 ops)
- `Resources::Attributes` (5 ops)
- `Resources::AttributeGroups` (5 ops)
- `Resources::ProductStatuses` (6 ops)
- `Resources::Languages` (1 op)

### Tooling

- `rake api:coverage` diffs declared resource methods against the OpenAPI spec at `spec/fixtures/openapi.json`. Phase-gated: fails CI when an endpoint of a shipped controller is not covered.
- RSpec + WebMock test suite, SimpleCov 85% minimum
