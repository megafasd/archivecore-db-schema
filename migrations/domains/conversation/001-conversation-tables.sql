-- liquibase formatted sql
-- changeset rag-db:conversation-001-tables runOnChange:false splitStatements:true
-- Chats and their messages. citations and attachments are opaque JSON arrays.

CREATE TABLE conversation.conversation (
    id         UUID NOT NULL,
    title      TEXT NOT NULL,
    created_at TIMESTAMPTZ(6) NOT NULL DEFAULT CURRENT_TIMESTAMP,

    CONSTRAINT conversation_pkey PRIMARY KEY (id)
);

CREATE TABLE conversation.message (
    id                UUID NOT NULL,
    conversation_id   UUID NOT NULL,
    role              TEXT NOT NULL,
    content           TEXT NOT NULL,
    citations         JSONB NOT NULL DEFAULT '[]',
    prompt_tokens     INTEGER NOT NULL DEFAULT 0,
    completion_tokens INTEGER NOT NULL DEFAULT 0,
    attachments       JSONB NOT NULL DEFAULT '[]',
    created_at        TIMESTAMPTZ(6) NOT NULL DEFAULT CURRENT_TIMESTAMP,

    CONSTRAINT message_pkey PRIMARY KEY (id),
    CONSTRAINT message_conversation_id_fkey FOREIGN KEY (conversation_id)
        REFERENCES conversation.conversation (id) ON DELETE CASCADE ON UPDATE CASCADE
);

CREATE INDEX idx_message_conversation_created ON conversation.message (conversation_id, created_at);

--rollback DROP TABLE IF EXISTS conversation.message;
--rollback DROP TABLE IF EXISTS conversation.conversation;
