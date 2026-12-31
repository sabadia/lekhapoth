# Public API

Read-only, per tenant (the `Host` header picks it), under `/api/v1`. It shows what the pages show: published, public content.

| Path | Query |
|---|---|
| `/items` | `size` (1-100, default 20), `sort` (`newest`, `az`, `order`), `cursor`, `collection`, `tag`, `kind`, `slugs` (comma separated) |
| `/items/popular` | `days` (1-90, default 30), `limit` (1-50, default 12) |
| `/items/{slug}` | |
| `/items/{slug}/similar` | `limit` (1-50, default 6) |
| `/collections`, `/collections/{slug}`, `/collections/{slug}/items` | as `/items` for the last |
| `/tags`, `/tags/aliases` | `kind` |
| `/slug-aliases/{item\|collection}/{alias}` | |
| `/stats` | |
| `/search` | `q` (1-200 characters), `size` (1-50), `offset`, `collection`, `tag`, `kind`, `sort` (`newest`, `oldest`, `popular`, `liked`; default relevance) |

Field names and the error envelope follow the previous service. Each caller (by `CF-Connecting-IP`) may make 300 requests a minute per tenant; more answers 429 with `Retry-After`. A search counts as ten requests. Every word of a query must appear in the title, tags, synopsis or body.

Adult tenants label responses with the `Rating` and `X-Content-Rating` headers.

## Differences from the previous service

- Cursors are opaque and unsigned; they only position a query. Old cursors are refused.
- `coverUrl` is `null` until media is served; `assets` is empty.
- `related` holds similar items by shared tags, rarer tags counting for more.
- No `ETag`, conditional requests or `HEAD` yet.
- `meta` fields are `null`.
- Search matches substrings, returns no `facets`, and its snippets carry no highlighting.
