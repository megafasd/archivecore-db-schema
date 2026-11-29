-- liquibase formatted sql
-- changeset rag-db:utility-001-schemas-extensions runOnChange:false splitStatements:true
-- One schema per domain, and pgvector for chunk embeddings.
-- The extension lives in public so `::vector` resolves from every schema.
CREATE SCHEMA IF NOT EXISTS knowledge;
CREATE SCHEMA IF NOT EXISTS conversation;

CREATE EXTENSION IF NOT EXISTS vector SCHEMA public;

--rollback DROP EXTENSION IF EXISTS vector;
--rollback DROP SCHEMA IF EXISTS conversation;
--rollback DROP SCHEMA IF EXISTS knowledge;
