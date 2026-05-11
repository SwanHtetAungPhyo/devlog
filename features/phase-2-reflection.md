# Phase 2 — Reflection: Learnings, Difficulties + Review Notes

**Goal:** Enrich each work entry with structured reflection — what was hard, what was learned, and what feedback came from code review. This turns DevLog from a tracker into a personal growth journal.

**Depends on:** Phase 1 complete (work entries, PRs, commits in DB)

**Estimated duration:** 3–4 weeks

---

## New Concepts

- **Reflection** — a structured note attached to a `work_entry`. Contains difficulty, blockers, learnings, and review notes.
- **Tag** — a label attached to a `work_entry` (e.g. `#typescript`, `#auth`, `#performance`). Many-to-many.
- **Review note** — a specific type of reflection capturing feedback received from a PR code review.

---

## Tasks

### 2.1 — OpenAPI Contract Updates

- [ ] Add `Reflection` schema: `id`, `work_entry_id`, `difficulty` (1–5), `blockers` (text), `what_i_learned` (text), `review_notes` (text), `created_at`, `updated_at`
- [ ] Add `Tag` schema: `id`, `user_id`, `label`, `color`
- [ ] Add endpoints:
  - `POST /work-entries/{id}/reflection` — create or upsert reflection
  - `PATCH /work-entries/{id}/reflection` — update reflection
  - `GET /work-entries/{id}/reflection` — get reflection for an entry
  - `GET /tags` — list user's tags
  - `POST /tags` — create a tag
  - `PUT /work-entries/{id}/tags` — replace tag list on an entry
- [ ] Regenerate Go interfaces and TypeScript types from updated spec

### 2.2 — Database Schema Updates

- [ ] `reflections` table: `id`, `work_entry_id` (FK, unique), `difficulty` (smallint 1–5), `blockers` (text, nullable), `what_i_learned` (text, nullable), `review_notes` (text, nullable), `created_at`, `updated_at`
- [ ] `tags` table: `id`, `user_id`, `label`, `color` (hex string), `created_at`
- [ ] `work_entry_tags` join table: `work_entry_id`, `tag_id`
- [ ] Write sqlc queries: upsert reflection, list tags by user, attach/detach tags
- [ ] Migration scripts

### 2.3 — Reflection Service

- [ ] Upsert reflection on a work entry (one reflection per entry, created or updated)
- [ ] Validate difficulty is in range 1–5
- [ ] Markdown rendering: `blockers`, `what_i_learned`, `review_notes` accept Markdown; sanitize on write
- [ ] Service method: `GetReflectionByWorkEntry(workEntryID)` — returns null if none yet

### 2.4 — Tag Service

- [ ] Create tag (scoped to user, label unique per user)
- [ ] Auto-create tags on first use (if user types a new tag in the UI, create it)
- [ ] Replace tags on work entry (PUT semantics — send full desired set)
- [ ] List all tags for user (for autocomplete)

### 2.5 — Review Notes from GitHub PR

- [ ] When a PR is synced, fetch PR review comments: `GET /repos/{owner}/{repo}/pulls/{pr_number}/reviews`
- [ ] Store a flattened summary of review comments as a suggested `review_notes` draft
- [ ] API: `GET /pull-requests/{id}/review-suggestions` — returns raw GitHub review comments
- [ ] Next.js: button "Import review notes" pre-fills the reflection form with fetched comments

### 2.6 — Next.js: Reflection UI

- [ ] Reflection panel — slides in from the right when opening a work entry
- [ ] Difficulty selector — 5-star or 1–5 dot rating component
- [ ] Three textarea fields: "What made this hard?", "What did I learn?", "Review feedback"
- [ ] Markdown preview toggle (write / preview tabs)
- [ ] Auto-save on blur (PATCH reflection endpoint)
- [ ] Tag input with autocomplete — fuzzy search existing tags, create new on Enter
- [ ] Tag color picker — choose from 8 preset colors
- [ ] Visual tag chips on work entry cards in the daily view

### 2.7 — Work Entry Card Enhancements

- [ ] Show difficulty badge (color-coded 1–5) on entry card
- [ ] Show tag chips on entry card
- [ ] Show "has reflection" indicator (pen icon) on entry card
- [ ] Filter entries by tag in daily / list view
- [ ] Filter entries by difficulty range

---

## Definition of Done

- [ ] User can add a reflection to any work entry
- [ ] Difficulty rating saves and displays correctly on cards
- [ ] Tags can be created, applied, and used to filter entries
- [ ] Review notes can be imported from a linked GitHub PR
- [ ] Markdown in reflection fields renders correctly in preview mode
- [ ] All new endpoints match the updated OpenAPI spec
- [ ] Unit tests for reflection and tag service layer
