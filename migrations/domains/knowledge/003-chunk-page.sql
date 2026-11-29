-- liquibase formatted sql
-- changeset rag-db:knowledge-003-chunk-page runOnChange:false splitStatements:true
-- The PDF page a chunk comes from (1-based), so a citation can name it.
-- NULL for anything that is not a paged document. Existing rows stay NULL until
-- the document is re-indexed.

ALTER TABLE knowledge.chunk ADD COLUMN page INTEGER;

--rollback ALTER TABLE knowledge.chunk DROP COLUMN page;
