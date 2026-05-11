# Contributing to Devlog

## Prerequisites

- Go 1.25+
- Docker + Docker Compose
- pnpm
- sqlc
- goose (for creating migrations)

## Getting Started

```bash
# Clone and start the dev environment
git clone 
cd devlog
make local-up
```

The API runs at `http://localhost:8081`.

## Project Structure

```
backend/        Go backend (Chi router, SQLC, PostgreSQL)
  cmd/api/      Entry point
  internal/     Domain packages (api, db, manager, projects, ...)
front/          Next.js frontend (App Router, Tailwind, shadcn/ui)
  app/          Routes
  components/   Shared UI components
  lib/api.ts    Generated API hooks (do not edit)
openapi/        OpenAPI spec — source of truth for the API
```

## Development Workflow

### Backend changes

1. If changing the API — update `openapi/openapi.yaml` first, then regenerate:
   ```bash
   make generate-openapi-go
   ```
2. If adding queries — add SQL to `internal/<domain>/queries.sql`, then:
   ```bash
   make generate-sqlc
   ```
3. If adding a migration:
   ```bash
   make migrate-create name=add_users
   ```
4. Run checks before pushing:
   ```bash
   make check
   ```

### Frontend changes

After changing the OpenAPI spec, regenerate the API hooks:
```bash
make generate-orval
# or
cd front && pnpm generate
```

Never edit `front/lib/api.ts` by hand — it is generated.

## Code Generation

```bash
make generate          # Run all generators (sqlc + openapi-go + orval)
make generate-sqlc     # SQLC only
make generate-openapi-go  # OpenAPI Go server only
make generate-orval    # Frontend API hooks only
```

## Testing

E2E tests run inside Docker against a real database:

```bash
make test-up           # Start test environment
make run-e2e-tests     # Run all E2E tests
make run-e2e-test TestProjectCreate  # Run a single test
make test-down         # Tear down test environment
```

Rules:
- Every API change must have an E2E test
- Use the seeder for test data — never hardcode IDs
- Always call `defer seed.Rollback(t)` to clean up seeded data

## How to Contribute

1. **Fork the repository** on GitHub
2. Create a branch from `main` on your fork:
   ```bash
   git checkout -b your-feature-name
   ```
3. Make your changes
4. Run `make check` and confirm it passes
5. **Review your own PR before submitting** — read every line of the diff, remove debug code, check for typos. If you wouldn't approve it yourself, don't open it.
6. Open a pull request from your fork against `main`

## Pull Request Guidelines

- **Keep PRs small** — one feature or one fix per PR. Large PRs are hard to review and slow to merge. If your change is big, break it into smaller independent PRs.
- **Self-review before opening** — leave a comment on your own PR if something needs context or is a known trade-off.
- PR title should describe the change, not the implementation (e.g. "Add project delete endpoint" not "Call DELETE query in service")
- Changes to the API layer must include E2E tests
- Do not open a PR with failing checks

## Architecture Rules

- **OpenAPI spec is the source of truth** — never write routes by hand
- **SQLC for all queries** — no raw SQL in Go code
- **No business logic in the API layer** — it only orchestrates services
- **No cross-domain SQL** — each domain touches only its own tables
- **Generated files are never hand-edited** — regenerate instead
