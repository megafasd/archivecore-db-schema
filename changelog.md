# Changelog

All notable changes to this project are documented in this file.
The format follows [Keep a Changelog](https://keepachangelog.com/en/1.1.0/), and versions follow [Semantic Versioning](https://semver.org/).

## [1.0.0] - 2026-11-29

### Summary
The database schema moves out of the service layer into its own repo, managed with Liquibase like the reference project's `reference-db-schema`.

### Added
- **Changesets:** `utility-001-schemas-extensions` (the `knowledge` and `conversation` schemas and the `vector` extension), `knowledge-001-tables` (`document`, `chunk`, HNSW/GIN indexes, CHECK constraints) and `conversation-001-tables` (`conversation`, `message`).
- **Tooling:** `Dockerfile.liquibase`, a standalone `docker-compose.yml`, and DBML diagrams per domain.

### Changed
N/A

### Fixed
N/A

### Deprecated
N/A

### Removed
N/A

### Security
N/A
