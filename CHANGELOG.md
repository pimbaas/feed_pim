# Changelog

All notable changes to this gem will be documented in this file.

## [Unreleased]

## [1.0.0]

Phase 4: base data + integrations. **Full surface — 120 of 120 operations covered.**

### Added

- `Resources::Relations` (5 ops) — full CRUD for product-relation type definitions.
- `Resources::EntityTypes` (5 ops) — full CRUD.
- `Resources::Entities` (5 ops) — full CRUD scoped under an entity type.
- `Resources::DataRegisters` (5 ops) — full CRUD.
- `Resources::DataRegisterLines` (5 ops) — full CRUD; `list` accepts an optional `key:` filter.
- `Resources::FileTypes` (5 ops) — `list` returns `Array<FileType>` (no pagination).
- `Resources::MediaRoles` (5 ops) — full CRUD.
- `Resources::ExternalJobConfigs` (5 ops) — full CRUD.
- 8 new typed response classes: `Relation`, `EntityType`, `Entity`, `DataRegister`, `DataRegisterLine`, `FileType`, `MediaRole`, `ExternalJobConfig`.

### Fixed

- `Base.decode_data` now uses `Hash#key?` instead of `||` chains for key lookup, so legitimate `false` values are no longer silently replaced with `nil`. New `Base.pluck(hash, *keys)` helper drives the lookup. The same pattern was retrofitted into `decode_media`.

## [0.3.0]

Phase 3: ETIM + EPD. **80 of 120 operations now covered.**

### Added

- `Resources::ProductEtimClasses` (4 ops) — list, update, get, delete by version.
- `Resources::ProductEtimFeatures` (4 ops) — list, update, get, delete; nested `value` (with `range_value`), `feature_group`, and `values` are recursively decoded.
- `Resources::ProductEpds` (3 ops) — list versions, get by version id, latest. Nested `lca_results` and `modules` are decoded into typed objects.
- 13 new typed response classes covering ETIM (`ProductEtimClass`, `ProductEtimClassWithVersion`, `ProductEtimFeature`, `ProductEtimFeatureValue`, `ProductEtimRangeValue`, `ProductEtimFeatureGroup`, `ProductEtimFeatureValueOption`) and EPD (`ProductEpd`, `ProductEpdVersion`, `ProductEpdLcaResult`, `ProductEpdModuleValue`).

### Changed

- `Base.decode_data` now accepts an optional `decoders:` keyword argument. Pass a `{ field_name => callable }` hash to transform individual fields (e.g. nested types). Eliminates the `hash["x"] || hash[:x]` boilerplate that was creeping into resources with deep object graphs.

## [0.2.0]

Phase 2: structures + media + relations + variants. **69 of 120 operations now covered.**

### Added

- `Resources::Structures` (5 ops) — list, create, get, patch, delete. `list` accepts arbitrary filter kwargs (e.g. `product_duplicate_restriction:`).
- `Resources::StructureNodes` (6 ops) — full CRUD plus `list_children` with optional `node_types:` filter.
- `Resources::StructureProducts` (5 ops) — list / add / replace / delete / delete_all per node.
- `Resources::ProductMedia` (6 ops) — list (returns `Array<ProductMedia>` with nested `ProductMediaInfo`), create, get, patch, delete, sort.
- `Resources::ProductRelations` (7 ops) — list_by_type, upsert, delete, bulk_add, bulk_delete, delete_all_by_type, summary.
- `Resources::ProductVariants` (5 ops) — list, bulk_add, bulk_delete, sort, delete.
- `Types::CountedList` — alternate paginated envelope (`{content, page, size, totalCount}`) used by relation and variant list endpoints.
- 11 new typed response classes: `Structure`, `StructureNode`, `StructureNodeItem`, `StructureNodeChildItem`, `StructureProductItem`, `ProductMedia`, `ProductMediaInfo`, `ProductRelation`, `ProductRelationSummaryItem`, `ProductVariant`.

### Changed

- `Resources::Base#request` now camelCases query parameter keys (not just request bodies). Filter kwargs like `node_types:` now correctly become `nodeTypes` query params.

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
