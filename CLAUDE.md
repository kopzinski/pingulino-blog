# Project rules for Claude

Pingulino Aventureiro travel blog. Read [`docs/architecture.md`](docs/architecture.md) before changing the data model.

## Language

- **English** for everything a developer reads: identifiers, comments, test names, docs, commit messages, PR titles and descriptions.
- **Brazilian Portuguese** for everything a site user reads: views, flash messages, emails, validation messages (via `config/locales/pt-BR.yml`), and blog content. Internationalization comes later; keep user-facing strings easy to extract.
- Exception: material aimed at non-technical Brazilian collaborators (`COMO-RODAR.md` and the output of `bin/pingo`) stays in Portuguese.

## This repository is public

Everything committed is public forever, including history. Before committing:

- **No secrets.** Never commit `config/master.key`, `config/credentials/*.key`, `.env*`, tokens, API keys, database dumps or cookies. Production secrets live in Railway environment variables.
- **No personal data.** No real emails, phone numbers, addresses, or names of authors, readers, family members or third parties. Use `@pingulino.test` / `example.com` in tests and seeds.
- **No real business content.** Real drafts, itineraries, photos, negotiated prices, traffic metrics, the authors' real voice guides and business plans stay in the production database, never in the repo. Seeds and fixtures are **fictional** (`db/seeds/sample_trip.rb`).
- **No local clutter.** Screenshots, logs, `tmp/`, `storage/` and editor files stay out.
- When in doubt, run the `portfolio-guard` agent before committing.

## Architecture and code

- Rails 8 monolith with Hotwire. No SPA, no JS build step, no off-the-shelf admin gem: the writing studio is hand-built in `app/controllers/studio` (served under `/painel`).
- String-backed enums (`enum :x, { a: "a" }`), with `prefix:` when names collide.
- Prices in cents and in the original currency; exchange rates are entered by hand per trip. Never convert on save.
- Claude (in the code and in the product) never publishes a post: publishing is a human action in the studio.
- Production seeds must never create a default password (see `db/seeds.rb`).

## Running and verifying

- `bin/pingo start`, `bin/pingo test`, `bin/pingo screenshots` (see [`COMO-RODAR.md`](COMO-RODAR.md)).
- Before calling something done: tests pass, `bin/rubocop` is clean and, for UI changes, screenshots were checked.

## Commits and PRs

- English, imperative mood, subject line under ~72 characters, saying what changes and why.
- Commits made with Claude carry the `Co-Authored-By: Claude ...` trailer. AI usage is part of the portfolio and is never hidden (see [`docs/ai-usage.md`](docs/ai-usage.md)).
