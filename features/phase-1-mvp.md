# Phase 1 — MVP: Core Logging + GitHub Sync

**Goal:** A working personal work logger with GitHub integration. Users can connect their GitHub account, see their commits and PRs, and manually log time spent on tasks.

**Stack:** Go (Chi router) · PostgreSQL (sqlc) · Next.js (TypeScript) · OpenAPI 3.0 (contract-first)

**Estimated duration:** 4–6 weeks

---

## Architecture Overview

```
Client (Next.js)
    ↕ OpenAPI contract (REST)
API Server (Go + Chi)
    ↕
PostgreSQL (sqlc)
    ↕
GitHub REST API v3
```

The OpenAPI spec is the source of truth. Go server implements the spec; Next.js client is typed against the generated schema.

---

## Tasks

### 1.1 — Project Bootstrap

- [ ] Initialise Go module (`go mod init github.com/<user>/devlog`)
- [ ] Set up Chi router with health check endpoint (`GET /health`)
- [ ] Set up Next.js app with TypeScript (`app/` directory, strict mode)
- [ ] Configure environment variable handling (`.env`, `godotenv` for Go)
- [ ] Docker Compose for local PostgreSQL instance
- [ ] Makefile with targets: `dev`, `build`, `migrate`, `generate`

### 1.2 — OpenAPI Contract (Contract-First)

Write the full OpenAPI 3.0 spec before implementing any endpoint.

- [ ] Create `openapi/openapi.yaml` as the root spec
- [ ] Define schemas: `User`, `Repository`, `Commit`, `PullRequest`, `WorkEntry`
- [ ] Define auth endpoints: `POST /auth/github` (OAuth exchange), `POST /auth/refresh`, `DELETE /auth/logout`
- [ ] Define repository endpoints: `GET /repositories`, `POST /repositories`, `DELETE /repositories/{id}`
- [ ] Define sync endpoints: `POST /repositories/{id}/sync`
- [ ] Define work entry endpoints: `GET /work-entries`, `POST /work-entries`, `GET /work-entries/{id}`, `PATCH /work-entries/{id}`, `DELETE /work-entries/{id}`
- [ ] Define commit endpoints: `GET /commits` (filterable by repo, date range)
- [ ] Define PR endpoints: `GET /pull-requests` (filterable by repo, status)
- [ ] Set up `oapi-codegen` to generate Go server interfaces from spec
- [ ] Set up `openapi-typescript` to generate TypeScript types for Next.js client

### 1.3 — Database Schema

- [ ] Design and write migrations using `golang-migrate`
- [ ] `users` table: `id`, `github_id`, `username`, `avatar_url`, `access_token_enc`, `created_at`
- [ ] `repositories` table: `id`, `user_id`, `github_id`, `full_name`, `url`, `synced_at`
- [ ] `commits` table: `id`, `repo_id`, `sha`, `message`, `author_name`, `committed_at`, `url`
- [ ] `pull_requests` table: `id`, `repo_id`, `github_pr_number`, `title`, `state`, `opened_at`, `merged_at`, `url`
- [ ] `work_entries` table: `id`, `user_id`, `title`, `description`, `type` (enum: feature/bug/review/refactor/chore), `minutes_spent`, `date`, `linked_pr_id` (nullable FK), `linked_commit_sha` (nullable), `created_at`, `updated_at`
- [ ] Write sqlc queries for all tables
- [ ] Run `sqlc generate` to produce Go database layer

### 1.4 — GitHub OAuth

- [ ] Register GitHub OAuth App (scope: `repo`, `read:user`)
- [ ] `GET /auth/github/redirect` — redirect user to GitHub OAuth
- [ ] `GET /auth/github/callback` — exchange code for token, upsert user, issue session JWT
- [ ] Store encrypted GitHub access token in DB (`access_token_enc`)
- [ ] Middleware: `AuthRequired` — validate JWT, attach user to context
- [ ] Next.js: GitHub sign-in button → redirect flow → store JWT in httpOnly cookie

### 1.5 — Repository Management

- [ ] `GET /repositories` — list user's connected repos
- [ ] `POST /repositories` — search user's GitHub repos and connect one (store in DB)
- [ ] `DELETE /repositories/{id}` — disconnect repo (soft delete, keep historical data)
- [ ] Next.js: repository connection UI — search GitHub repos, connect/disconnect

### 1.6 — GitHub Sync (Polling)

Use a background cron worker (not webhooks) for MVP simplicity.

- [ ] `POST /repositories/{id}/sync` — trigger manual sync for a repo
- [ ] Background worker: poll GitHub API every 15 minutes for connected repos
  - Fetch commits since `last_synced_at` via `GET /repos/{owner}/{repo}/commits`
  - Fetch PRs (authored by user) via `GET /repos/{owner}/{repo}/pulls?state=all`
  - Upsert commits and PRs into DB
  - Update `synced_at` timestamp
- [ ] Conflict handling: use GitHub SHA / PR number as idempotency key
- [ ] Next.js: manual "Sync now" button per repo with last-synced timestamp

### 1.7 — Work Entry CRUD

- [ ] `POST /work-entries` — create a work entry (manual or linked to PR/commit)
- [ ] `GET /work-entries` — list entries, filterable by `date`, `type`, `repo_id`
- [ ] `PATCH /work-entries/{id}` — update title, description, time, tags
- [ ] `DELETE /work-entries/{id}` — soft delete
- [ ] Time field: stored as `minutes_spent` integer; UI shows "2h 30m" format
- [ ] Next.js: work entry form with date picker, type selector, optional PR/commit link

### 1.8 — Daily Summary View

- [ ] `GET /work-entries?date=YYYY-MM-DD` — entries for a specific day
- [ ] Next.js: calendar-based daily view — click a day, see all entries + commits + PRs
- [ ] Timeline display: entries sorted by time, with commit/PR metadata shown inline

### 1.9 — Auth & Security

- [ ] JWT with 15-minute access token + 7-day refresh token
- [ ] Refresh token rotation on each use
- [ ] Access token stored encrypted at rest in DB
- [ ] CORS config: allow only frontend origin
- [ ] Rate limiting middleware on all API routes (Chi middleware)

---

## Definition of Done

- [ ] User can sign in with GitHub
- [ ] User can connect at least one repository
- [ ] Commits and PRs appear in DevLog after sync
- [ ] User can create a manual work entry and link it to a PR
- [ ] User can view a day's activity in the daily summary view
- [ ] All endpoints match the OpenAPI spec (validated with `kin-openapi` or similar)
- [ ] Unit tests for service layer (>60% coverage)
- [ ] Integration test: full sync flow with mocked GitHub API
