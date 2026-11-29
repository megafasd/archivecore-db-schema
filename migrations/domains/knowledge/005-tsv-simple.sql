-- liquibase formatted sql
-- changeset rag-db:knowledge-005-tsv-simple runOnChange:false splitStatements:true
-- Full-text search matches stemmed English words and, through the 'simple'
-- configuration, every word as written: names, codes and non-English
-- transcripts (Whisper detects other languages) are found too. The query side
-- ORs both configurations.

DROP INDEX knowledge.idx_chunk_tsv_gin;
ALTER TABLE knowledge.chunk DROP COLUMN tsv;
ALTER TABLE knowledge.chunk ADD COLUMN tsv tsvector
    GENERATED ALWAYS AS (to_tsvector('english', content) || to_tsvector('simple', content)) STORED;
CREATE INDEX idx_chunk_tsv_gin ON knowledge.chunk USING gin (tsv);

--rollback DROP INDEX knowledge.idx_chunk_tsv_gin;
--rollback ALTER TABLE knowledge.chunk DROP COLUMN tsv;
--rollback ALTER TABLE knowledge.chunk ADD COLUMN tsv tsvector GENERATED ALWAYS AS (to_tsvector('english', content)) STORED;
--rollback CREATE INDEX idx_chunk_tsv_gin ON knowledge.chunk USING gin (tsv);
