-- liquibase formatted sql
-- changeset rag-db:knowledge-001-tables runOnChange:false splitStatements:true
-- Documents and their chunks (text + 1024-dim embedding), with hybrid-search indexes.
-- knowledge.document.conversation_id points at conversation.conversation without a
-- foreign key: the domains are kept consistent by the conversation.deleted event.

CREATE TABLE knowledge.document (
    id              UUID NOT NULL,
    filename        TEXT NOT NULL,
    mime            TEXT NOT NULL,
    modality        TEXT NOT NULL,
    scope           TEXT NOT NULL,
    conversation_id UUID,
    status          TEXT NOT NULL DEFAULT 'queued',
    error           TEXT NOT NULL DEFAULT '',
    duration_ms     BIGINT,
    size_bytes      BIGINT NOT NULL DEFAULT 0,
    created_at      TIMESTAMPTZ(6) NOT NULL DEFAULT CURRENT_TIMESTAMP,
    note            TEXT NOT NULL DEFAULT '',

    CONSTRAINT document_pkey PRIMARY KEY (id),
    CONSTRAINT document_modality_check CHECK (modality IN ('text', 'audio', 'video')),
    CONSTRAINT document_scope_check CHECK (scope IN ('library', 'conversation')),
    -- Conversation attachments must name their conversation; library documents must not.
    CONSTRAINT document_scope_conversation_check CHECK ((scope = 'conversation') = (conversation_id IS NOT NULL))
);

CREATE INDEX idx_document_conversation_id ON knowledge.document (conversation_id);

CREATE TABLE knowledge.chunk (
    id          UUID NOT NULL DEFAULT gen_random_uuid(),
    document_id UUID NOT NULL,
    chunk_index INTEGER NOT NULL,
    content     TEXT NOT NULL,
    token_count INTEGER NOT NULL,
    start_ms    BIGINT,
    end_ms      BIGINT,
    frame_path  TEXT,
    edited      BOOLEAN NOT NULL DEFAULT false,
    -- Must match the embedding model (EMBED_DIM in the service and business layers).
    embedding   public.vector(1024) NOT NULL,
    -- Full-text vector kept in sync with content by Postgres.
    tsv         tsvector GENERATED ALWAYS AS (to_tsvector('english', content)) STORED,

    CONSTRAINT chunk_pkey PRIMARY KEY (id),
    CONSTRAINT chunk_document_id_fkey FOREIGN KEY (document_id)
        REFERENCES knowledge.document (id) ON DELETE CASCADE ON UPDATE CASCADE
);

CREATE UNIQUE INDEX uq_chunk_document_id_chunk_index ON knowledge.chunk (document_id, chunk_index);

-- Approximate nearest-neighbour index for cosine distance (<=>).
CREATE INDEX idx_chunk_embedding_hnsw ON knowledge.chunk USING hnsw (embedding public.vector_cosine_ops);

-- Full-text index.
CREATE INDEX idx_chunk_tsv_gin ON knowledge.chunk USING gin (tsv);

--rollback DROP TABLE IF EXISTS knowledge.chunk;
--rollback DROP TABLE IF EXISTS knowledge.document;
