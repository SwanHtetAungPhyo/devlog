#!/usr/bin/env bash
set -e

OWNER=$(gh api user --jq '.login')
REPO_NAME="devlog"

echo "→ Creating GitHub Project"
PROJECT_NUMBER=$(gh project create \
  --owner "$OWNER" \
  --title "DevLog Roadmap" \
  --format json | jq -r '.number')
echo "   Project number: $PROJECT_NUMBER"

echo "→ Phase 1 issues"

gh issue create --repo "$OWNER/$REPO_NAME" \
  --title "[P1] Project bootstrap — Go + Next.js + Docker Compose" \
  --label "phase-1,backend,frontend" \
  --body-file - <<'EOF'
Set up the full project skeleton.

**Tasks:**
- [ ] Initialise Go module and Chi router with health check
- [ ] Set up Next.js app with TypeScript strict mode
- [ ] Docker Compose for local PostgreSQL
- [ ] Makefile with `dev`, `build`, `migrate`, `generate` targets
- [ ] Environment variable handling (.env + godotenv)

**Reference:** `features/phase-1-mvp.md` § 1.1
EOF

gh issue create --repo "$OWNER/$REPO_NAME" \
  --title "[P1] OpenAPI contract — define all Phase 1 schemas and endpoints" \
  --label "phase-1,openapi" \
  --body-file - <<'EOF'
Write the full OpenAPI 3.0 spec before implementing any endpoint.

**Tasks:**
- [ ] Create `openapi/openapi.yaml`
- [ ] Define schemas: User, Repository, Commit, PullRequest, WorkEntry
- [ ] Define auth, repository, sync, work-entry, commit, PR endpoints
- [ ] Set up oapi-codegen for Go server interfaces
- [ ] Set up openapi-typescript for Next.js types

**Reference:** `features/phase-1-mvp.md` § 1.2
EOF

gh issue create --repo "$OWNER/$REPO_NAME" \
  --title "[P1] Database schema — migrations + sqlc setup" \
  --label "phase-1,database,backend" \
  --body-file - <<'EOF'
Design and implement the full Phase 1 database schema.

**Tables:** users, repositories, commits, pull_requests, work_entries

**Tasks:**
- [ ] Write golang-migrate migration files
- [ ] Write sqlc queries for all tables
- [ ] Run `sqlc generate`

**Reference:** `features/phase-1-mvp.md` § 1.3
EOF

gh issue create --repo "$OWNER/$REPO_NAME" \
  --title "[P1] GitHub OAuth — sign-in flow + JWT session" \
  --label "phase-1,backend,frontend" \
  --body-file - <<'EOF'
Implement GitHub OAuth and JWT-based session management.

**Tasks:**
- [ ] Register GitHub OAuth App (scopes: repo, read:user)
- [ ] GET /auth/github/redirect and GET /auth/github/callback
- [ ] Encrypt and store GitHub access token in DB
- [ ] JWT (15min access + 7-day refresh with rotation)
- [ ] AuthRequired Chi middleware
- [ ] Next.js: sign-in button, redirect flow, httpOnly cookie

**Reference:** `features/phase-1-mvp.md` § 1.4
EOF

gh issue create --repo "$OWNER/$REPO_NAME" \
  --title "[P1] Repository management — connect and list GitHub repos" \
  --label "phase-1,backend,frontend" \
  --body-file - <<'EOF'
Allow users to connect their GitHub repositories to DevLog.

**Tasks:**
- [ ] GET /repositories — list connected repos
- [ ] POST /repositories — search and connect a repo
- [ ] DELETE /repositories/{id} — soft-delete disconnect
- [ ] Next.js: repo search UI with connect/disconnect

**Reference:** `features/phase-1-mvp.md` § 1.5
EOF

gh issue create --repo "$OWNER/$REPO_NAME" \
  --title "[P1] GitHub sync — cron polling for commits and PRs" \
  --label "phase-1,backend" \
  --body-file - <<'EOF'
Background polling to sync commits and PRs from GitHub every 15 minutes.

**Tasks:**
- [ ] Background worker — poll every 15 minutes per connected repo
- [ ] Fetch commits since last_synced_at via GitHub API
- [ ] Fetch PRs (authored by user) via GitHub API
- [ ] Upsert logic with idempotency (SHA / PR number)
- [ ] POST /repositories/{id}/sync — manual trigger endpoint
- [ ] Next.js: sync now button with last-synced timestamp

**Reference:** `features/phase-1-mvp.md` § 1.6
EOF

gh issue create --repo "$OWNER/$REPO_NAME" \
  --title "[P1] Work entry CRUD — create, list, update, delete" \
  --label "phase-1,backend,frontend" \
  --body-file - <<'EOF'
Core work entry management — the heart of DevLog.

**Tasks:**
- [ ] POST /work-entries
- [ ] GET /work-entries (filters: date, type, repo_id)
- [ ] PATCH /work-entries/{id}
- [ ] DELETE /work-entries/{id} (soft delete)
- [ ] Time field stored as minutes_spent, shown as "2h 30m"
- [ ] Next.js: work entry form with date picker, type selector, PR link

**Reference:** `features/phase-1-mvp.md` § 1.7
EOF

gh issue create --repo "$OWNER/$REPO_NAME" \
  --title "[P1] Daily summary view — calendar + activity timeline" \
  --label "phase-1,frontend" \
  --body-file - <<'EOF'
Build the main daily view — select a day, see all activity.

**Tasks:**
- [ ] Calendar component — click a day to view entries
- [ ] Timeline: entries sorted by time, commits + PRs inline
- [ ] Filter by date via GET /work-entries?date=YYYY-MM-DD

**Reference:** `features/phase-1-mvp.md` § 1.8
EOF

echo "→ Phase 2 issues"

gh issue create --repo "$OWNER/$REPO_NAME" \
  --title "[P2] OpenAPI updates — reflection and tag schemas/endpoints" \
  --label "phase-2,openapi" \
  --body-file - <<'EOF'
Update the OpenAPI spec with Phase 2 additions.

**New schemas:** Reflection, Tag
**New endpoints:** reflection CRUD on work entries, tag management, tag assignment

**Reference:** `features/phase-2-reflection.md` § 2.1
EOF

gh issue create --repo "$OWNER/$REPO_NAME" \
  --title "[P2] Database — reflections and tags schema + migrations" \
  --label "phase-2,database,backend" \
  --body-file - <<'EOF'
Add reflection and tag tables.

**Tables:**
- [ ] reflections (one-to-one with work_entries)
- [ ] tags (scoped per user)
- [ ] work_entry_tags (join table)

**Reference:** `features/phase-2-reflection.md` § 2.2
EOF

gh issue create --repo "$OWNER/$REPO_NAME" \
  --title "[P2] Reflection service — upsert, difficulty, markdown sanitisation" \
  --label "phase-2,backend" \
  --body-file - <<'EOF'
Implement the reflection service layer.

**Tasks:**
- [ ] Upsert reflection (one per work entry)
- [ ] Difficulty validation (1–5)
- [ ] Markdown sanitisation on text fields
- [ ] sqlc queries

**Reference:** `features/phase-2-reflection.md` § 2.3
EOF

gh issue create --repo "$OWNER/$REPO_NAME" \
  --title "[P2] Tag service — create, auto-create, assign to entries" \
  --label "phase-2,backend" \
  --body-file - <<'EOF'
Implement the tag service.

**Tasks:**
- [ ] Create tag (unique label per user)
- [ ] Auto-create tag on first use
- [ ] PUT semantics — replace full tag list on work entry
- [ ] List all user tags for autocomplete

**Reference:** `features/phase-2-reflection.md` § 2.4
EOF

gh issue create --repo "$OWNER/$REPO_NAME" \
  --title "[P2] Import review notes from GitHub PR comments" \
  --label "phase-2,backend,frontend" \
  --body-file - <<'EOF'
Fetch code review comments from GitHub and pre-fill reflection notes.

**Tasks:**
- [ ] Fetch PR reviews from GitHub API
- [ ] GET /pull-requests/{id}/review-suggestions endpoint
- [ ] Next.js: "Import review notes" button pre-fills reflection form

**Reference:** `features/phase-2-reflection.md` § 2.5
EOF

gh issue create --repo "$OWNER/$REPO_NAME" \
  --title "[P2] Reflection UI — panel, difficulty picker, markdown, tag input" \
  --label "phase-2,frontend" \
  --body-file - <<'EOF'
Build the reflection side panel and tag UI.

**Tasks:**
- [ ] Reflection panel (slide-in from right)
- [ ] Difficulty selector (1–5)
- [ ] Three markdown textareas with write/preview toggle
- [ ] Auto-save on blur
- [ ] Tag autocomplete input, create on Enter, color picker
- [ ] Tag chips on work entry cards

**Reference:** `features/phase-2-reflection.md` § 2.6
EOF

echo "→ Phase 3 issues"

gh issue create --repo "$OWNER/$REPO_NAME" \
  --title "[P3] OpenAPI updates — analytics and export endpoints" \
  --label "phase-3,openapi" \
  --body-file - <<'EOF'
Add analytics and export endpoints to the OpenAPI spec.

**Endpoints:** /analytics/time, /analytics/work-types, /analytics/velocity, /analytics/activity, /analytics/difficulty, /analytics/learnings, /reports/export

**Reference:** `features/phase-3-analytics.md` § 3.1
EOF

gh issue create --repo "$OWNER/$REPO_NAME" \
  --title "[P3] Analytics sqlc queries + DB indexes" \
  --label "phase-3,database,backend" \
  --body-file - <<'EOF'
Write optimised sqlc queries and add indexes for analytics.

**Tasks:**
- [ ] Time aggregation, work type breakdown, velocity distribution queries
- [ ] Activity heatmap and difficulty-by-tag queries
- [ ] Indexes: work_entries(user_id, date), commits(repo_id, committed_at), pull_requests(repo_id, opened_at)

**Reference:** `features/phase-3-analytics.md` § 3.2
EOF

gh issue create --repo "$OWNER/$REPO_NAME" \
  --title "[P3] Analytics service layer — time, velocity, activity, difficulty" \
  --label "phase-3,backend" \
  --body-file - <<'EOF'
Implement analytics service methods with date range helpers.

**Services:** TimeAnalytics, WorkType, Velocity, Activity, Difficulty

**Reference:** `features/phase-3-analytics.md` § 3.3
EOF

gh issue create --repo "$OWNER/$REPO_NAME" \
  --title "[P3] Analytics dashboard — charts, heatmap, stat cards" \
  --label "phase-3,frontend" \
  --body-file - <<'EOF'
Build the /analytics dashboard page.

**Components:**
- [ ] Date range picker (presets + custom)
- [ ] Hours worked bar chart
- [ ] Work type donut chart
- [ ] Commit heatmap (GitHub-style grid)
- [ ] Task duration histogram
- [ ] Difficulty by tag bar chart
- [ ] Summary stat cards

**Reference:** `features/phase-3-analytics.md` § 3.4
EOF

gh issue create --repo "$OWNER/$REPO_NAME" \
  --title "[P3] Export — CSV and PDF report generation" \
  --label "phase-3,backend,frontend" \
  --body-file - <<'EOF'
Implement work log export to CSV and PDF.

**Tasks:**
- [ ] CSV: all work entries + reflection fields for date range
- [ ] PDF: cover, stats, charts, entry table (chromedp or gofpdf)
- [ ] POST /reports/export with signed download URL
- [ ] Next.js: export button with format selector

**Reference:** `features/phase-3-analytics.md` § 3.5
EOF

echo "→ Phase 4 issues"

gh issue create --repo "$OWNER/$REPO_NAME" \
  --title "[P4] GitHub webhooks — replace polling with real-time events" \
  --label "phase-4,backend" \
  --body-file - <<'EOF'
Replace cron polling with GitHub webhook delivery.

**Tasks:**
- [ ] Register webhooks on connected repos
- [ ] POST /webhooks/github — receive and verify (X-Hub-Signature-256)
- [ ] Handle push, pull_request, pull_request_review events
- [ ] Async event processing via Go channels
- [ ] Graceful fallback to polling on failure

**Reference:** `features/phase-4-extensibility.md` § 4.1
EOF

gh issue create --repo "$OWNER/$REPO_NAME" \
  --title "[P4] Jira integration — OAuth, issue sync, PR auto-linking" \
  --label "phase-4,backend,frontend" \
  --body-file - <<'EOF'
Connect Jira accounts and sync issues alongside GitHub activity.

**Tasks:**
- [ ] Atlassian OAuth 2.0
- [ ] Jira project connect + issue sync
- [ ] jira_issues table
- [ ] Auto-link via issue key in branch/PR title (e.g. DEV-123)
- [ ] Next.js: Jira issue card in work entry view

**Reference:** `features/phase-4-extensibility.md` § 4.2
EOF

gh issue create --repo "$OWNER/$REPO_NAME" \
  --title "[P4] Team workspace — organisations, invites, roles" \
  --label "phase-4,backend,frontend" \
  --body-file - <<'EOF'
Add multi-user team workspaces with role-based access.

**Tables:** organisations, organisation_members
**Features:** invite flow, owner/member roles, org switcher in UI

**Reference:** `features/phase-4-extensibility.md` § 4.4
EOF

gh issue create --repo "$OWNER/$REPO_NAME" \
  --title "[P4] GitLab support — commits, MRs, webhooks via SourceProvider interface" \
  --label "phase-4,backend" \
  --body-file - <<'EOF'
Add GitLab as a parallel source provider using a Go interface abstraction.

**Tasks:**
- [ ] SourceProvider interface (FetchCommits, FetchPRs, RegisterWebhook)
- [ ] GitLab OAuth + commit/MR sync
- [ ] GitLab webhooks
- [ ] Next.js: connect GitLab in settings

**Reference:** `features/phase-4-extensibility.md` § 4.6
EOF

echo "→ Adding issues to project $PROJECT_NUMBER"
for issue_num in $(gh issue list --repo "$OWNER/$REPO_NAME" --state open --json number --jq '.[].number'); do
  gh project item-add "$PROJECT_NUMBER" \
    --owner "$OWNER" \
    --url "https://github.com/$OWNER/$REPO_NAME/issues/$issue_num" 2>/dev/null || true
done

echo ""
echo "✓ Done!"
echo "  Repo:    https://github.com/$OWNER/$REPO_NAME"
echo "  Project: https://github.com/users/$OWNER/projects/$PROJECT_NUMBER"
