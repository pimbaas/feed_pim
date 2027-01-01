# feed_pim

Ruby client for the Feed PIM v2 [REST API](https://knexus.feed-pim.no/api/swagger-ui/index.html) and GraphQL endpoint. Faraday-based, with typed `Data.define` response objects, RFC 7807 problem-detail extraction, automatic retries, and optional Rails integration.

This gem replaces the older [`feed_pim_api`](https://github.com/pimbaas/feed_pim_api) gem (which targeted the v1 split Export/Import API). The two can coexist during migration.

## Status

**1.3.0 — full REST + GraphQL + client-side lookup helpers.** Every one of the 120 REST operations across 24 controllers is implemented (gated by `rake api:coverage`), and every OBJECT type, ENUM, and the single root query of the GraphQL schema is implemented (gated by `rake gql:coverage`). The `products` query supports top-level pruning via `select:`, raw content via `fields:`, and a `Fragments` library. Base-data resources expose `find_by_name` / `id_for_name` so callers don't have to hardcode UUIDs. See [`CHANGELOG.md`](CHANGELOG.md) for the per-phase history.

### Looking things up by name

```ruby
# Resolve "the NOBB Nummer attribute" once; cached for the client's lifetime
nobb_attr_uuid = client.attributes.id_for_name("NOBB Nummer")

# Or get the full Attribute (case-insensitive by default; `language: "nb"` to restrict)
client.attributes.find_by_name("nrf nummer", language: "nb")

# Bang version raises FeedPim::LookupError on miss
client.relations.find_by_name!("Tilbehør")

# Languages key by code, not localized name
client.languages.find_by_code("nb")
```

Available on: `attributes`, `attribute_groups`, `relations`, `entity_types`, `media_roles`, `product_statuses` (`find_by_name`), and `languages` (`find_by_code`).

### GraphQL quick start

```ruby
client = FeedPim.client

# Search by productNo
page = client.graphql.products.search(
  search: { head: { product_no: "60504444" } },
  sort: [{ property: "productNo", direction: :asc }],
  page: 0, size: 50
)
page.content.first.attributes.first.value.long_value   # fully typed

# Filter by attribute value (NOBB / NRF / supplier number)
client.graphql.products.search(
  search: {
    attributes: [
      { attribute_id: nobb_attr_uuid, operator: :eq, value: "60504444" }
    ]
  },
  page: 0, size: 10
)

# Iterate every match across pages
client.graphql.products.each(search: { ... }, size: 200) { |product| ... }

# Top-level pruning — only the listed fields appear in the wire query.
# Unselected Product fields decode as nil (distinct from [] for "asked but empty").
client.graphql.products.search(
  search: { ... }, page: 0, size: 100,
  select: %i[id product_no name attributes]
)

# Use the LIGHT_PRODUCT preset for fast id/no/name pulls
client.graphql.products.search(
  search: { ... }, page: 0, size: 100,
  select: FeedPim::GraphQL::Fragments::LIGHT_PRODUCT
)

# Raw content selection (per-field args, custom subfield trees)
client.graphql.products.search(
  search: { ... }, page: 0, size: 100,
  fields: <<~GQL
    id productNo
    attributes(attributeIds: ["#{nobb_attr_uuid}"]) {
      id value { longValue }
    }
  GQL
)

# Raw escape hatch — variable-parameterized custom queries
client.graphql.execute(<<~GQL, variables: { x: "..." })
  query Foo($x: String!) { products(...) { ... } }
GQL
```

GraphQL errors (HTTP 200 with `errors[]`) raise `FeedPim::GraphQL::Error`. Symbol values are coerced to uppercased GraphQL enum tokens automatically — `operator: :eq` → `"EQ"`, `direction: :asc` → `"ASC"`.

## Installation

```ruby
gem "feed_pim"
```

Ruby 3.2+ required.

## Quick start

### Static token

```ruby
FeedPim.configure do |c|
  c.url            = "https://your-instance.feed-pim.no"
  c.auth_strategy  = :static_token
  c.static_token   = ENV.fetch("FEED_PIM_TOKEN")
end

client = FeedPim.client
```

### OAuth client credentials

The Feed PIM platform issues client keys; you exchange them at the token-server endpoint your installation uses. There is no default token URL — set it explicitly.

```ruby
FeedPim.configure do |c|
  c.url             = "https://your-instance.feed-pim.no"
  c.auth_strategy   = :client_credentials
  c.client_id       = ENV.fetch("FEED_PIM_CLIENT_ID")
  c.client_secret   = ENV.fetch("FEED_PIM_CLIENT_SECRET")
  c.token_url       = "https://your-instance.feed-pim.no/token-server/oauth/token"
end

client = FeedPim.client
```

The token is cached in-process; refresh is mutex-guarded with a 30 s expiry buffer. A `401 Unauthorized` mid-request triggers exactly one refresh-and-retry.

## Usage

```ruby
# List
page = client.products.list(page: 0, size: 100, sort: ["productNo,asc"])
page.total_elements   # => 1234
page.content.first    # => FeedPim::Types::Product (Data instance with snake_case attrs)

# Iterate every product, all pages
client.products.each(size: 200) { |product| puts product.product_no }

# Get / Create / Patch / Delete
product = client.products.get("a1b2c3")
new     = client.products.create(product_no: "X-1", name: [{ language_code: "nb", value: "Foo" }])
patched = client.products.patch("a1b2c3", name: [{ language_code: "nb", value: "Bar" }])
client.products.delete("a1b2c3")

# Per-product attributes
client.product_attributes.list(product_id, page: 0, size: 100)
client.product_attributes.bulk_upsert(product_id, attributes: [
  { attribute_id: "color", value: { universal_text: "red" } }
])

# Per-entity attributes: find the type and the attribute by system role, not by name
supplier = client.entity_types.each.find { |type| type.system_role == "SUPPLIER" }
client.entities.each(supplier.id).to_a
client.entity_attributes.each(entity_id).to_a
```

### Errors

All errors descend from `FeedPim::Error`.

```ruby
begin
  client.products.create(product_no: "")
rescue FeedPim::UnprocessableEntityError => e
  e.status_code           # 422
  e.problem_detail        # FeedPim::Types::ProblemDetail (or nil)
  e.problem_detail.title  # "Validation failed"
  e.response_body         # raw parsed body (Hash)
end
```

Hierarchy:

| Class | When |
|---|---|
| `FeedPim::ConnectionError` | network failure |
| `FeedPim::TimeoutError` | open/read/write timeout |
| `FeedPim::BadRequestError` | 400 |
| `FeedPim::AuthenticationError` | 401 |
| `FeedPim::ForbiddenError` | 403 |
| `FeedPim::NotFoundError` | 404 |
| `FeedPim::ConflictError` | 409 |
| `FeedPim::UnprocessableEntityError` | 422 |
| `FeedPim::TooManyRequestsError` | 429 (`#retry_after`) |
| `FeedPim::ServerError` | 500 |
| `FeedPim::ServiceUnavailableError` | 503 (`#retry_after`), or the token server is down |
| `FeedPim::GatewayError` | 502 and 504. A `ServiceUnavailableError`, but the request may have been carried out |
| `FeedPim::InvalidResponseError` | 2xx that isn't JSON, such as a maintenance page. A `ServiceUnavailableError` |
| `FeedPim::UnexpectedResponseError` | other |

The message holds the problem's title and detail. Network errors carry the Faraday error as `#cause`.

Retried up to `max_retries` times: network errors, 429, 502, 503 and 504 on GET, PUT, DELETE and GraphQL queries. A POST or PATCH is only retried after 429, because anything else may have been carried out. A `Retry-After` above `max_retry_wait` (30 seconds) is not waited for.

Every `HttpError` exposes `#status_code`, `#response_body`, and `#problem_detail` (parsed `Types::ProblemDetail` when the response matches RFC 7807).

### PATCH semantics

PATCH endpoints accept a partial product / attribute / etc. body — only the fields you include are updated. The Content-Type is plain `application/json` (not `application/merge-patch+json`).

### Rails integration

The gem ships a Railtie that auto-wires `Rails.logger` and `ActiveSupport::Notifications`. To observe requests:

```ruby
ActiveSupport::Notifications.subscribe("request.feed_pim") do |_name, _start, _finish, _id, payload|
  Rails.logger.info("[FeedPim] #{payload[:method]} #{payload[:url]} => #{payload[:status]} (#{payload[:duration]}ms)")
end
```

## Spec coverage

`bundle exec rake api:coverage gql:coverage` checks every call, the parameters and fields it sends and reads, and every GraphQL name in the gem against the specs in `spec/fixtures/`, and fails when one is gone from the API. Differences we know about are in `spec/fixtures/known_drift.yml`.

`script/feed_specs check` does the same against Feed's live, public specs, and validates every GraphQL query and the searches Produkt makes. It runs every day in GitHub Actions. `script/feed_specs refresh` stores the live specs as the fixtures.

## Development

```bash
bundle install
bundle exec rspec
bundle exec rubocop
bundle exec rake api:coverage
```

## License

MIT
