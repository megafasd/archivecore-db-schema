-- liquibase formatted sql
-- changeset rag-db:conversation-002-message-personality runOnChange:false splitStatements:true
-- The personality an assistant answer was written in, so the chat keeps showing
-- who said it after the user switches. Rows from before this change are 'neutral'.
-- The allowed ids are validated by the business layer, so a new personality needs
-- no migration.

ALTER TABLE conversation.message ADD COLUMN personality TEXT NOT NULL DEFAULT 'neutral';

--rollback ALTER TABLE conversation.message DROP COLUMN personality;
