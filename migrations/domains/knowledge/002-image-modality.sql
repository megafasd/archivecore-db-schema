-- liquibase formatted sql
-- changeset rag-db:knowledge-002-image-modality runOnChange:false splitStatements:true
-- Images (screenshots, photos, slides) are a fourth modality: captioned and
-- transcribed by the vision model at ingestion, and sent to it as pictures at
-- answer time.

ALTER TABLE knowledge.document DROP CONSTRAINT document_modality_check;
ALTER TABLE knowledge.document ADD CONSTRAINT document_modality_check
    CHECK (modality IN ('text', 'audio', 'video', 'image'));

--rollback ALTER TABLE knowledge.document DROP CONSTRAINT document_modality_check;
--rollback ALTER TABLE knowledge.document ADD CONSTRAINT document_modality_check CHECK (modality IN ('text', 'audio', 'video'));
