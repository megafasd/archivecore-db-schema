-- liquibase formatted sql
-- changeset rag-db:knowledge-004-chunk-override runOnChange:false splitStatements:true
-- A correction that applies in one conversation only: when that conversation's
-- prompt is built, "before" in the chunk is read as "after". Used for library
-- documents, which every conversation searches, so one chat cannot rewrite
-- what the others see. conversation_id points at conversation.conversation
-- without a foreign key (as document.conversation_id does): the knowledge
-- domain removes a conversation's overrides on the conversation.deleted event.

CREATE TABLE knowledge.chunk_override (
    id              UUID NOT NULL DEFAULT gen_random_uuid(),
    chunk_id        UUID NOT NULL,
    conversation_id UUID NOT NULL,
    before          TEXT NOT NULL,
    after           TEXT NOT NULL,
    created_at      TIMESTAMPTZ(6) NOT NULL DEFAULT CURRENT_TIMESTAMP,

    CONSTRAINT chunk_override_pkey PRIMARY KEY (id),
    CONSTRAINT chunk_override_chunk_id_fkey FOREIGN KEY (chunk_id)
        REFERENCES knowledge.chunk (id) ON DELETE CASCADE ON UPDATE CASCADE,
    CONSTRAINT chunk_override_before_check CHECK (before <> '')
);

CREATE INDEX idx_chunk_override_conversation_chunk ON knowledge.chunk_override (conversation_id, chunk_id);

--rollback DROP TABLE IF EXISTS knowledge.chunk_override;
