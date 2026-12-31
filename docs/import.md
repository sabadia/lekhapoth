# Importing the old database

The old site's Postgres data is loaded into one tenant, once, from JSON lines.

```sh
psql "$DATABASE_URL" -X -q -At -v ON_ERROR_STOP=1 -f scripts/migrate/export_pg.sql > dump.jsonl
lekhapoth tenant add DATA_DIR lekhapoth adult example.org "Name"
lekhapoth import-pg DATA_DIR lekhapoth dump.jsonl
```

- The export needs `psql` 11 or newer and reads in one read-only transaction.
- The dump holds email addresses and password hashes. Keep it outside the repository and delete it after use.
- The import is all or nothing, only into an empty tenant database. A refusal names a line and a fixed reason, never the row.
- A general tenant refuses a dump with adult content.
- Each item body is compared with a SHA-256 taken in Postgres.
- The command prints rows per table and how many Markdown items contain raw HTML. The new site shows raw HTML as text, so check those items.

Not carried over: sessions and email tokens (everyone signs in again), characters, LLM settings, embeddings, bundle jobs and OAuth identities. Media files are copied separately; only their rows are imported.
