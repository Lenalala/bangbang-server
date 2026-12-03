# Contributing to BangBang Server

Thank you for your interest in contributing!

## Development Setup

1. Install **Go** (matching `go.mod`) and **Docker** (or local PostgreSQL 16+).
2. Start PostgreSQL and run the server:
   ```bash
   cp .env.example .env
   docker compose up -d postgres
   ./run.sh
   ```
3. Verify code formatting, static analysis, and tests before opening a PR:
   ```bash
   gofmt -w .
   go vet ./...
   go test -race ./...
   ```

## Pull Request Guidelines

- Keep PRs focused and well-scoped.
- Add or update unit/integration tests for any gameplay, protocol, or transport changes.
- Never commit secrets, `.env` files, personal domains, or copyrighted third-party game assets (`*.swf`, `*.dat`, `www/rez/`).
- All contributions are licensed under the project's [AGPL-3.0 License](LICENSE).
