# Archive Core: database schema (archivecore-db-schema)

Part of **Archive Core**, a six-repo project (archivecore-bl-api, archivecore-sl-service, archivecore-web, archivecore-infra, archivecore-db-schema, archivecore-common-proto) cloned side by side in one folder; see [Get the code](https://github.com/megafasd/archivecore-infra#2-get-the-code).

The source of truth for Archive Core's PostgreSQL database: every schema, table, index and extension, versioned and applied with **Liquibase**. It follows the reference project's `reference-db-schema`: the database has its own repo, and the services only read its schema.

| Schema | Domain | Tables | Used by |
|---|---|---|---|
| `knowledge` | documents and their chunks (pgvector embeddings, full-text vectors) | `document`, `chunk` | service-layer `knowledge-domain` |
| `conversation` | chats and their messages | `conversation`, `message` | service-layer `conversation-domain` |

The `vector` extension lives in `public`. Liquibase keeps its own tables (`databasechangelog`, `databasechangeloglock`) in `public` too.

## Who uses it

- **[`../archivecore-infra`](https://github.com/megafasd/archivecore-infra):** its compose file builds `Dockerfile.liquibase` as the one-off `db-schema` service. It runs `update` before `service-layer` starts, on every `docker compose up`.
- **[`../archivecore-sl-service`](https://github.com/megafasd/archivecore-sl-service):** never migrates. After a change here, it runs `npm run prisma:pull` (introspection) and `npm run prisma:generate`.

## Layout

```
migrations/
  changelog-root.json                          # run order: one include per file
  domains/
    utility/001-setup-schemas-extensions.sql   # CREATE SCHEMA knowledge, conversation; CREATE EXTENSION vector
    knowledge/001-knowledge-tables.sql         # document, chunk, HNSW + GIN indexes, CHECK constraints
    conversation/001-conversation-tables.sql   # conversation, message
diagrams/<domain>/<domain>-schema.dbml          # logical data model per domain (dbdiagram.io)
Dockerfile.liquibase                            # liquibase 4.29 + Postgres JDBC driver, migrations baked in
docker-compose.yml                              # standalone Postgres (port 5433) + liquibase (profile "tools")
liquibase.properties                            # changelog path for a host CLI; no secrets
```

## Making a change

1. **Design it in DBML.** Update `diagrams/<domain>/<domain>-schema.dbml`.
2. **Write the migration.** Add a new file; never edit one that has been applied, because Liquibase checksums it. Name it `migrations/domains/<domain>/<NNN>-<what>.sql`, with the next number in that domain:
   ```sql
   -- liquibase formatted sql
   -- changeset rag-db:<domain>-<NNN>-<what> runOnChange:false splitStatements:true
   ALTER TABLE knowledge.document ADD COLUMN language TEXT;

   --rollback ALTER TABLE knowledge.document DROP COLUMN language;
   ```
   Every changeset needs `--rollback` statements. Qualify every object with its schema.
3. **Register it.** Append an `include` for the file to `migrations/changelog-root.json`. Order matters: a file must come after anything it references.
4. **Apply it locally** (see below), then check `status` and `history`.
5. **Update the service layer.** In `../archivecore-sl-service`, run `npm run prisma:pull && npm run prisma:generate`, and commit the pulled `schema.prisma`.

## Running Liquibase

Everything runs in Docker; there is nothing to install. Against this repo's own throwaway database:

```
cp .env.example .env
docker compose up -d postgres
docker compose --profile tools build liquibase          # after every change under migrations/
docker compose --profile tools run --rm liquibase                    # update
docker compose --profile tools run --rm liquibase status --verbose   # pending changesets
docker compose --profile tools run --rm liquibase history            # applied changesets
docker compose --profile tools run --rm liquibase rollbackCount 1    # undo the last changeset
docker compose down -v                                               # discard the database
```

Against the app stack's database, from `../archivecore-infra`: `docker compose build db-schema && docker compose run --rm db-schema [command]`.

Any other database: run the image with `LIQUIBASE_COMMAND_URL=jdbc:postgresql://<host>:<port>/<db>`, `LIQUIBASE_COMMAND_USERNAME` and `LIQUIBASE_COMMAND_PASSWORD`.

## Conventions

These follow `reference-db-schema`:

| Element | Convention | Example |
|---|---|---|
| Schema | lowercase, singular, one per domain | `knowledge`, `conversation` |
| Table | `snake_case`, singular | `document`, `chunk` |
| Column | `snake_case` | `conversation_id`, `created_at` |
| FK column | `<referenced_table>_id` | `document_id` |
| Boolean | `is_`/`has_` prefix for new columns | `edited` predates the rule |
| Timestamp | `_at` suffix, `TIMESTAMPTZ` | `created_at` |
| Unique index | `uq_<table>_<columns>` | `uq_chunk_document_id_chunk_index` |
| Index | `idx_<table>_<purpose>` | `idx_chunk_embedding_hnsw` |
| Changeset id | `<domain>-<NNN>-<what>`, author `rag-db` | `knowledge-001-tables` |

**Not yet adopted:** the reference project's table standards (UUIDv7 ids, `created_by`/`updated_*`/`deleted_*` audit columns, soft delete with partial unique indexes). The tables were moved unchanged from the service layer's former Prisma migration. Adopting those standards would also need service-layer changes.

**Cross-domain links:** `knowledge.document.conversation_id` has no foreign key, by design. The service layer keeps it consistent through the `conversation.deleted` event.
