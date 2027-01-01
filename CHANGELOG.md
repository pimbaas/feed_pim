# Changelog

All notable changes to this gem will be documented in this file.

## [Unreleased]

## [1.6.0]

### Added

- `client.entity_attributes` reads and writes the attributes of an entity, such as a supplier's import code.
- `system_role` on entity types and attributes, which tells the supplier type and the import code apart from the customer's own.
- `entities.each`, over all pages.
- `single_value` on entity types, and `modified_time` on entity types and entities.

## [1.5.0]

### Changed

- **Network errors are raised as `FeedPim::TimeoutError` and `FeedPim::ConnectionError`.** The Faraday error is the `#cause`. Code that rescues `Faraday::TimeoutError` or `Faraday::ConnectionFailed` around this client must change.
- 429, 502, 503 and 504 are retried, and so are GraphQL queries. A POST or PATCH is only retried after 429.
- 502 and 504 raise `FeedPim::GatewayError`, a `ServiceUnavailableError`, not `UnexpectedResponseError`.
- A 2xx that isn't JSON raises `FeedPim::InvalidResponseError`, a `ServiceUnavailableError`. Deletes used to report success.
- A token server that is down raises `ServiceUnavailableError` or `TooManyRequestsError`, not `AuthenticationError`.
- Error messages hold both the title and the detail from Feed.
- `ProductTemplate#default_type` and `ProductStatus#default_status` are now `default`. The old readers stay until 2.0.0.
- `product_attributes.bulk_upsert` returns nil, not `[]`, when Feed only accepts the values.

### Fixed

- A request that was repeated after a 401 and a new token sent the 401 answer as its body, not its own.

### Added

- `max_retry_wait`, the longest wait before a repeat.
- `async:` on `products.create`, `product_attributes.bulk_upsert` and `product_media.create` and `patch`.
- `parent_id` and `modified_time` on structure node items.
- `script/feed_specs` and a daily workflow that compare the gem with Feed's public specs.

### Known

- 15 calls in the gem are gone from the API, and others lack fields or fail on the answer, such as the lists of languages, file types and EPDs: see `spec/fixtures/known_drift.yml`. They are fixed in 2.0.0.

## [1.4.0]

Realign the GraphQL surface with the mid-2026 PIM schema. The schema drifted server-side and every query selecting `product_status` (including produkt's nightly v2 sync) failed validation with `FieldUndefined: ProductStatus.code` — for ~77 consecutive nights.

### Changed (breaking)

- **`ProductStatus`** loses `code` (removed from the schema; statuses are identified by `id`, displayed via `name`).
- **`ProductHead`** (the `productType` target): `code` → `id`.
- **`AttributeValue`**: the flat `data_register_value_id/_ids/_key/_keys` scalars are replaced by typed `data_register_value` / `data_register_values` (new **`DataRegisterValue`** = `id`, `name`, `key`).
- **`ProductPackaging`** loses the dimension/unit fields (`packaging_type`, `consists_of_*`, `unit`, `deliverable`, `height/length/width/volume/weight`, `stocked`) — they surface as regular attributes now; its `attributes` decode through the standard `Attribute` type (the `PackagingAttribute`/`PackagingAttributeValue` types and the `PackagingAttributeDataType` enum are gone from the schema and removed here).
- **`ProductMedia`** loses `id` (`media_id` remains); **`ProductMediaRole`** loses `code`.
- Fragments updated to match throughout; `spec/fixtures/graphql_schema.json` refreshed from the live API (2026-07-26), which is what the schema-coverage spec verifies against.

## [1.3.0]

Client-side lookup helpers — find base-data resources by name without hardcoding UUIDs.

### Added

- **`Resources::NameLookup`** module providing `find_by_name`, `find_by_name!`, `id_for_name`, and `reset_name_lookup_cache!`. Iterates the resource via the existing `each` helper and matches the localized `name` array entries (case-insensitive by default; `language:` and `case_sensitive:` options). Results are memoized per `(name, language, case_sensitive)` tuple — repeat lookups don't re-iterate.
- Included in **`attributes`**, **`attribute_groups`**, **`relations`**, **`entity_types`**, **`media_roles`**, and **`product_statuses`**.
- **`Languages#find_by_code`** + `find_by_code!` + `reset_code_cache!` — same idea, but keyed by 2-letter code (`"nb"`, `"en"`) since the language items use `code` instead of a localized `name`.
- New **`FeedPim::LookupError`** exception raised by the bang variants when no match is found. Distinct from `NotFoundError` (HTTP 404).

### Why

Live testing surfaced the same friction repeatedly: callers had to hardcode UUIDs like `b6cb0dda-7efd-43a6-911d-f357971a4c53` for "the NOBB Nummer attribute" because there was no name-to-id resolver. With this release the same lookup is `client.attributes.id_for_name("NOBB Nummer")`, with the result cached for the lifetime of the client.

### Live verification

Confirmed against production: `attributes.find_by_name("NOBB Nummer")` returns the right Attribute, case-insensitive lookups work, language filtering works, the bang version raises with a clear message, memoization holds (1 HTTP call across 3 repeat lookups), and `languages.find_by_code("nb")` returns the configured Norwegian language.

## [1.2.0]

GraphQL Phase 2 — selective fetching and a fragment library for the `products` query.

### Added

- **`select:`** parameter on `client.graphql.products.search` and `.each`. Pass an Array of Symbols matching `Types::Product` members to prune the wire query to just those top-level fields. Validates against `Fragments::PRODUCT_FIELD_MAP` and raises `ArgumentError` on unknown fields. Light fetches drop latency dramatically — measured ~5.8× faster end-to-end on a 10-item page (`select: %i[id product_no name]` vs the full Product).
- **`fields:`** escape hatch — pass a raw GraphQL `content { ... }` body. Use this when you need per-field arguments (e.g. `attributes(attributeIds: [...])`) or custom subfield selections. Inline values; for parameterized queries use `client.graphql.execute` directly. `fields:` overrides `select:` if both are given.
- **`FeedPim::GraphQL::Fragments`** module — every top-level Product field is exposed as a named String constant (`ID`, `PRODUCT_NO`, `NAME`, `ATTRIBUTES`, `MEDIA`, etc.) plus presets `LIGHT_PRODUCT` (`%i[id product_no name]`) and `FULL_PRODUCT` (every field). `Fragments.render(fields)` assembles them into a content body. Compose your own selection sets at app level and reuse them across calls.
- Compiled-query cache per `select:` set — repeated `search(select: same_set, …)` calls don't rebuild the query string.

### Changed

- Decoders for array fields on Product now preserve `nil` instead of fabricating `[]`. `select: %i[id]` produces a Product with `attributes: nil` (you didn't ask), distinct from `attributes: []` (asked, none exist). Behavior for fully-fetched queries is unchanged — the server still returns `[]` for empty arrays and the gem still decodes that as `[]`.

### Backward compatibility

- The default code path (no `select:`, no `fields:`) emits an identical query to 1.1.0. All existing 1.1.0 callers see no behavior change.

## [1.1.0]

GraphQL surface — Phase 1. **100 % type coverage of the Feed PIM GraphQL schema** as introspected from production.

### Added

- `FeedPim::GraphQL::Client` — POSTs to `/api/graphql` over the existing Faraday connection (same auth, retry, instrumentation as the REST client). Detects HTTP-200-with-`errors[]` responses and raises `FeedPim::GraphQL::Error`.
- `FeedPim::GraphQL::Queries::Products` — typed helper for the single root `products` query. `search(search:, sort:, page:, size:)` returns `Types::ProductPage` with deeply-decoded `Types::Product` entries (every nested field — attributes, entityTypes, etim, relations, linkedTo, packaging, media). `each` paginates.
- 27 typed `Data` classes under `FeedPim::GraphQL::Types::*` — one per OBJECT type in the schema (`Product`, `ProductPage`, `Attribute`, `AttributeValue`, `Inherit`, `ProductHead`, `ProductStatus`, `ProductEntity`, `ProductEntityType`, `ProductEtimClass`, `ProductEtimFeature`, `ProductEtimFeatureValue`, `ProductEtimRangeValue`, `ProductMedia`, `ProductMediaRole`, `ProductPackaging`, `PackagingAttribute`, `PackagingAttributeValue`, `ProductRelation`, `RelatedProduct`, `RelatedProductRelation`, `LinkedToRelation`, `LinkedToProductRelation`, `TranslationEntry`, `DateRange`, `LongRange`, `FloatRange`).
- 8 enum modules under `FeedPim::GraphQL::Enums::*` with frozen string constants and an `ALL` array (`AttributeDataType`, `AttributeFilterOperator`, `EtimFeatureFilterOperator`, `EtimFeatureValueType`, `LogicalOperator`, `PackagingAttributeDataType`, `ProductKind`, `SortDirection`).
- `client.graphql` accessor on `FeedPim::Client` exposing the GraphQL surface.
- Symbol → enum-token coercion in the GraphQL variable serializer: `operator: :eq` becomes `"EQ"`. All enum values in this schema are uppercase, so this is unambiguous.
- `rake gql:coverage` rake task — diffs `spec/fixtures/graphql_schema.json` against the gem and fails CI when the schema gains a type, field, or enum value the gem doesn't represent.
- `rake gql:fetch_schema` — refreshes the saved introspection from a live instance using `FEEDPIM_URL` + `FEEDPIM_TOKEN` env vars.
- `spec/fixtures/graphql_schema.json` — full introspection captured from production; the source of truth for the coverage gate.

### Out of scope (Phase 2)

- Selective field fetching (every query fetches the full Product).
- Fragments and custom variables for the typed `products.search` helper. Use `client.graphql.execute(query, variables:)` for arbitrary queries.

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
