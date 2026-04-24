# Phase 3 — Analytics: Work Pattern Analysis + Reporting

**Goal:** Give users meaningful insight into how they spend their time, what types of work they do most, how long tasks take, and what they struggle with. This is the payoff for all the logging.

**Depends on:** Phase 1 + Phase 2 complete

**Estimated duration:** 3–4 weeks

---

## Analytics Dimensions

| Dimension | What it measures |
|---|---|
| Time | Hours logged per day / week / month |
| Work type | Feature vs bug vs review vs refactor vs chore |
| Velocity | Task completion time distribution |
| Activity | Commit frequency and PR throughput |
| Difficulty | Which tasks/tags are consistently rated hard |
| Growth | What learnings appear most frequently |

---

## Tasks

### 3.1 — OpenAPI Contract: Analytics Endpoints

- [ ] `GET /analytics/time` — hours worked, grouped by `period` (day/week/month) and optional `date_from`/`date_to`
- [ ] `GET /analytics/work-types` — breakdown of entries by `type`, with counts and total minutes
- [ ] `GET /analytics/velocity` — p50/p75/p90 completion times by work type and difficulty
- [ ] `GET /analytics/activity` — commit count and PR count per day (for heatmap)
- [ ] `GET /analytics/difficulty` — average difficulty by tag, by work type
- [ ] `GET /analytics/learnings` — most recent and most frequent learning themes (text, no NLP needed)
- [ ] `POST /reports/export` — trigger PDF/CSV export, returns download URL
- [ ] Regenerate Go and TypeScript types

### 3.2 — Database: Analytics Queries

All analytics are computed at query time from existing tables (no pre-aggregation for MVP).

- [ ] `sqlc` query: total minutes by day for a date range
- [ ] `sqlc` query: count and sum minutes by `work_entry.type` for a date range
- [ ] `sqlc` query: average `difficulty` grouped by tag label
- [ ] `sqlc` query: commit counts per day for a date range (for heatmap)
- [ ] `sqlc` query: PR count grouped by `state` (open/merged/closed)
- [ ] `sqlc` query: distribution of `minutes_spent` (for velocity histogram)
- [ ] Add DB indexes: `work_entries(user_id, date)`, `commits(repo_id, committed_at)`, `pull_requests(repo_id, opened_at)`

### 3.3 — Analytics Service Layer

- [ ] `TimeAnalyticsService` — aggregate minutes, convert to hours, build period series
- [ ] `WorkTypeService` — calculate % breakdown, sort by frequency
- [ ] `VelocityService` — bucket `minutes_spent` into histogram bins; compute percentiles
- [ ] `ActivityService` — build day-keyed map of commit + PR counts (for heatmap data)
- [ ] `DifficultyService` — rank tags by average difficulty score
- [ ] Date range helpers: `thisWeek()`, `thisMonth()`, `lastNDays(n)` utility functions in Go

### 3.4 — Next.js: Analytics Dashboard

A dedicated `/analytics` route with a date range picker at the top controlling all widgets.

- [ ] Date range picker (presets: This week / This month / Last 30 days / Custom)
- [ ] **Hours worked chart** — bar chart, one bar per day/week, total displayed above
- [ ] **Work type donut chart** — % breakdown by type with legend
- [ ] **Commit heatmap** — GitHub contribution-style grid (52 columns × 7 rows), color intensity = commit count
- [ ] **Velocity histogram** — distribution of task durations, x-axis in hours, bars by work type color
- [ ] **Difficulty by tag** — horizontal bar chart, tags sorted by avg difficulty score
- [ ] **Recent learnings** — scrollable list of latest `what_i_learned` excerpts with entry link
- [ ] Summary stat cards at top: total hours, entries logged, PRs merged, avg difficulty
- [ ] All charts use a consistent color palette matching the app design system

### 3.5 — Export / Report

- [ ] CSV export: all work entries in date range with reflection fields flattened
- [ ] PDF report: cover page, summary stats, charts as static images, work entry table
- [ ] PDF generation: use `chromedp` (Go) to render a print-optimised HTML page to PDF, or use a Go PDF library (`gofpdf`/`fpdf2`)
- [ ] `POST /reports/export` accepts `{ format: "pdf" | "csv", date_from, date_to }`
- [ ] Returns a signed short-lived download URL (store temp file, serve from Go, delete after download)
- [ ] Next.js: "Export" button in analytics header with format selector

### 3.6 — Performance & Caching

- [ ] Cache analytics query results in memory (or Redis if available) with 5-minute TTL
- [ ] Invalidate cache on new work entry write
- [ ] Add `Cache-Control` headers on analytics endpoints
- [ ] Load test analytics endpoints with realistic data volumes (1 year of daily entries)

---

## Definition of Done

- [ ] Analytics dashboard loads with correct data for selected date range
- [ ] All 6 chart/widget types render correctly
- [ ] CSV export produces a valid, correctly structured file
- [ ] PDF export produces a readable report with all key stats
- [ ] Analytics endpoints respond in < 200ms for 1 year of data
- [ ] All endpoints match OpenAPI spec
