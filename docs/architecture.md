# Architecture

Travel blog for Pingulino Aventureiro. A Rails monolith with no SPA, designed for non-technical authors and for drafts written by AI.

## Overview

```
Reader ──► public pages (/, /posts/:slug)               ─┐
Author ──► writing studio (/painel), Lexxy visual editor ─┼─► Rails 8 ──► PostgreSQL
Claude ──► MCP server (next phase) → creates/edits drafts ┘          └─► Active Storage (R2 in production)
```

| Layer | Choice | Why |
|---|---|---|
| App | Rails 8.1, Ruby 3.4 | A simple monolith that a small team can maintain |
| Front end | Hotwire (Turbo + Stimulus), importmap, Tailwind v4 | No JS build; only small interactions (autosave) |
| Editor | Action Text + Lexxy | Visual editing without Markdown, for non-technical authors |
| Studio | Hand-built in `app/controllers/studio` | Avo and similar admin gems were rejected: too hard for writers |
| Database | PostgreSQL 18 | `jsonb`, precise decimals for coordinates and exchange rates |
| Jobs, cache, cable | Solid Queue / Cache / Cable | Everything in Postgres, no Redis |
| Hosting | Railway (planned) | Simple deploys with managed Postgres |
| Local dev | Docker Compose + `bin/pingo` | One command to run, test and take screenshots |

The UI is in Brazilian Portuguese (`config/locales/pt-BR.yml`, time zone Brasília). Code and docs are in English.

## Domain rules

- **Claude writes, a person publishes.** AI-created posts have `origin: claude` and start as drafts. Only a person, in the studio, can change the status to published.
- **Prices always in the original currency.** `Price` stores cents, an ISO currency, the date the price was observed and its source. Never convert on save.
- **Exchange rates are manual and per trip.** `ExchangeRate` belongs to a `Trip` and records the rate on the day the trip happened (notation `1 base = rate quote`). Conversion uses the latest rate on or before the price date and can go through USD. Rates flagged `reference_only` (e.g. Argentina's "blue" dollar) are displayed but never used to convert.
- **Places are precise and reusable.** `Place` is a tree (country → state → region → city → spot), with coordinates extracted from Google Maps links, and an `info_checked_on` date so stale info can be flagged.
- **Useful before pretty.** The post page builds the itinerary by day, what worked and what didn't (`Stop#outcome`), and a practical table with hours, prices and map links.
- **Cookie-free metrics.** `PostStat` and `UsefulClick` count daily reads and useful clicks without identifying readers.

## Data model

```mermaid
erDiagram
  USER ||--o{ AUTHOR_MEMBERSHIP : ""
  AUTHOR ||--o{ AUTHOR_MEMBERSHIP : ""
  AUTHOR ||--o{ POST : signs
  USER ||--o{ POST : "created_by"
  TRIP ||--o{ POST : ""
  TRIP ||--o{ ITINERARY_DAY : ""
  ITINERARY_DAY ||--o{ STOP : ""
  PLACE ||--o{ STOP : ""
  PLACE ||--o{ PLACE : "parent"
  TRIP ||--o{ EXCHANGE_RATE : ""
  TRIP ||--o{ PRICE : ""
  PLACE ||--o{ PRICE : ""
  STOP ||--o{ PRICE : ""
  POST ||--o{ TIP : ""
  PLACE ||--o{ TIP : ""
  TRIP ||--o{ PHOTO : ""
  PLACE ||--o{ PHOTO : ""
  POST ||--o{ POST_TAG : ""
  TAG ||--o{ POST_TAG : ""
  POST ||--o{ POST_STAT : ""
  POST ||--o{ USEFUL_CLICK : ""
```

`Author` is the public byline (it can be a character, like Pingo); `User` is who signs in to the studio. One person can write for several authors, and one author can have several people.

## Code layout

- `app/controllers/studio/`: the writing studio, behind login, served under `/painel`.
- `app/controllers/posts_controller.rb` and `home_controller.rb`: public pages, visible posts only.
- `app/models/concerns/sluggable.rb`: stable slugs (a post's slug stops changing once it is published).
- `app/helpers/posts_helper.rb`: formatting for prices, exchange rates, periods and maps.
- `db/seeds/sample_trip.rb`: a **fictional** trip for development. Real data lives only in the production database.
- `bin/pingo` and `lib/tasks/screenshots.rake`: local environment and screenshots.

## Next phases

1. MCP server so each author's Claude can create and edit drafts (per-author token, no permission to publish).
2. Photo library and studio CRUD for trips, places, prices and exchange rates.
3. Deploy to Railway, with secrets only in environment variables.
