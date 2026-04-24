# DevLog

A personal work logger for developers — track commits, pull requests, time spent, learnings, and difficulties. GitHub-first, extensible to Jira and GitLab.

## Stack

| Layer | Technology |
|---|---|
| API Server | Go · Chi router |
| API Contract | OpenAPI 3.0 (contract-first) |
| Database | PostgreSQL · sqlc |
| Frontend | Next.js · TypeScript |
| Auth | GitHub OAuth · JWT |

## Contract-First Approach

The OpenAPI spec at `openapi/openapi.yaml` is the single source of truth.

- Go server interfaces are generated with `oapi-codegen`
- TypeScript client types are generated with `openapi-typescript`
- No endpoint is implemented before it exists in the spec

## Project Phases

| Phase | Focus | Status |
|---|---|---|
| [Phase 1](./features/phase-1-mvp.md) | MVP — GitHub sync, work entries, daily view | 🔲 Not started |
| [Phase 2](./features/phase-2-reflection.md) | Reflection — difficulty, learnings, review notes | 🔲 Not started |
| [Phase 3](./features/phase-3-analytics.md) | Analytics — charts, heatmap, export | 🔲 Not started |
| [Phase 4](./features/phase-4-extensibility.md) | Extensibility — Jira, team mode, GitLab, webhooks | 🔲 Not started |

## Getting Started

```bash
# Clone
git clone https://github.com/<your-username>/devlog.git
cd devlog

# Start local Postgres
docker compose up -d

# Run migrations
make migrate

# Generate code from OpenAPI spec
make generate

# Start Go API server
make dev-api

# Start Next.js frontend
make dev-web
```

## Directory Structure (planned)

```
devlog/
├── openapi/              # OpenAPI 3.0 spec (source of truth)
│   └── openapi.yaml
├── api/                  # Go API server
│   ├── cmd/
│   ├── internal/
│   │   ├── handler/
│   │   ├── service/
│   │   ├── repository/
│   │   └── db/           # sqlc generated code
│   └── migrations/
├── web/                  # Next.js frontend
│   ├── app/
│   ├── components/
│   └── lib/
├── features/             # Phase and feature documentation
└── docker-compose.yml
```
