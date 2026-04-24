# Phase 4 — Extensibility: Jira, Team Mode + Webhooks

**Goal:** Extend DevLog beyond individual GitHub use — add Jira integration, real-time GitHub webhooks, team workspaces, and GitLab support. This is the path to organisational value.

**Depends on:** Phases 1–3 complete

**Estimated duration:** 6–8 weeks

---

## Tasks

### 4.1 — GitHub Webhooks (Replace Polling)

Replace the Phase 1 cron-based polling with real-time GitHub webhooks.

- [ ] Register webhook on connected repos via `POST /repos/{owner}/{repo}/hooks`
- [ ] Implement `POST /webhooks/github` endpoint to receive events
- [ ] Verify `X-Hub-Signature-256` header for security
- [ ] Handle events: `push` (commits), `pull_request` (opened/merged/closed), `pull_request_review`
- [ ] Process webhook events asynchronously (queue with Go channels or Redis queue)
- [ ] Graceful fallback to polling if webhook delivery fails
- [ ] Remove cron polling worker once webhooks are stable
- [ ] Next.js: show "Live" indicator when webhook is active for a repo

### 4.2 — Jira Integration

- [ ] Jira OAuth 2.0 (Atlassian) — connect user's Jira account
- [ ] `GET /jira/projects` — list user's Jira projects
- [ ] `POST /jira/projects` — connect a Jira project to DevLog
- [ ] Sync Jira issues assigned to the user: `summary`, `status`, `priority`, `issue_type`, `time_spent`
- [ ] `jira_issues` table: `id`, `user_id`, `jira_id`, `key` (e.g. DEV-123), `summary`, `status`, `priority`, `type`, `time_spent_seconds`, `updated_at`
- [ ] Link Jira issues to GitHub PRs (store `jira_issue_id` FK on `pull_requests`)
- [ ] Auto-link: parse Jira issue key from PR title/branch name (e.g. `feature/DEV-123-auth`)
- [ ] `GET /jira/issues` — list issues filterable by project, status, date
- [ ] Next.js: Jira issue card alongside PR card in work entry view

### 4.3 — GitHub Projects Time Field Sync

- [ ] Use GitHub GraphQL API to read `ProjectV2` fields on issues/PRs
- [ ] Map custom "Time Spent" field (if set in GitHub Projects) to `work_entries.minutes_spent`
- [ ] `POST /repositories/{id}/sync-project` — trigger GitHub Projects field sync
- [ ] Display GitHub Projects status on work entry (column name, iteration)

### 4.4 — Team Workspace

- [ ] `organisations` table: `id`, `name`, `slug`, `created_at`
- [ ] `organisation_members` table: `org_id`, `user_id`, `role` (owner/member)
- [ ] Invite flow: `POST /organisations/{id}/invites` — send email invite
- [ ] Accept invite: `POST /invites/{token}/accept`
- [ ] Organisation-scoped repositories and analytics
- [ ] Role-based access: only owners can manage repos and members
- [ ] `GET /organisations/{id}/analytics` — aggregated analytics across all members
- [ ] Next.js: org switcher in sidebar, member management page

### 4.5 — Shared Team Analytics

- [ ] Team velocity view — compare average task completion time across members
- [ ] Team work type breakdown — who's doing most bug fixing vs feature work
- [ ] PR review load — who is reviewing most / getting most reviews
- [ ] Individual privacy: members can mark reflections as private (not visible to org admins)
- [ ] Export team report (CSV) — one row per work entry, member column included

### 4.6 — GitLab Support

Mirror all Phase 1 GitHub features for GitLab:

- [ ] GitLab OAuth — connect GitLab account
- [ ] Sync commits via GitLab API (`/projects/{id}/repository/commits`)
- [ ] Sync merge requests (equivalent of PRs) via GitLab API
- [ ] GitLab webhooks: `push` and `merge_request` events
- [ ] Abstraction layer: `SourceProvider` interface in Go (methods: `FetchCommits`, `FetchPRs`, `RegisterWebhook`) implemented by both `GitHubProvider` and `GitLabProvider`
- [ ] Next.js: connect GitLab account alongside GitHub in settings

### 4.7 — Notification System

- [ ] Weekly digest email: summary of last 7 days (hours, entries, top tags, learnings)
- [ ] Reminder: if no entry logged in 48h, send a nudge (optional, user-configurable)
- [ ] Email via transactional provider (Resend or SendGrid)
- [ ] `notification_preferences` table per user: digest_enabled, reminder_enabled, digest_day
- [ ] `GET /notifications/preferences` + `PATCH /notifications/preferences`

---

## Definition of Done

- [ ] GitHub webhooks deliver real-time commit and PR updates
- [ ] User can connect a Jira project and see issues alongside GitHub activity
- [ ] Team workspace allows multiple users under one organisation
- [ ] Shared team analytics aggregate across all members
- [ ] GitLab commits and MRs sync correctly
- [ ] Weekly digest email sends correctly for opted-in users
- [ ] All new endpoints match the updated OpenAPI spec
- [ ] Load test: org with 20 members, 6 months of data — analytics < 500ms
