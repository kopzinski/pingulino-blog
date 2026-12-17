# Pingulino Aventureiro · travel blog

A travel blog for the Pingulino Aventureiro brand, built to be **useful**: day-by-day itineraries, what worked and what didn't, prices in the original currency with the exchange rate from the day of the trip, and the exact location of every place.

It is also a portfolio project on **building software with AI**. The code is written in pair with [Claude Code](https://claude.com/claude-code), and posts start as drafts written by Claude that people review and publish. See [how AI is used](docs/ai-usage.md).

> The site itself is in Brazilian Portuguese (its audience is Brazilian). Code, comments, docs and commits are in English.

## Features

- **Writing studio** with a visual editor (no Markdown), autosave and preview, for non-technical authors.
- **Post page** with the itinerary by day, tips tied to places and a practical table of opening hours, prices and map links.
- **Trip data model**: a place tree, stops with outcomes, prices with date and source, manual exchange rates per trip.
- **One-command local environment** (`bin/pingo`) with tests and automated screenshots.
- **Next:** an MCP server so the authors' Claude can create drafts directly in the blog.

## Stack

Rails 8.1 · Ruby 3.4 · PostgreSQL 18 · Hotwire · Tailwind v4 · Action Text with Lexxy · Solid Queue/Cache/Cable · Docker Compose for development · Railway (planned).

## Running locally

Only Docker is required:

```bash
bin/pingo start
```

Other commands: `bin/pingo test`, `bin/pingo screenshots`, `bin/pingo reset`, `bin/pingo help`. A step-by-step guide in Portuguese for non-technical collaborators is in [`COMO-RODAR.md`](COMO-RODAR.md). Local data is a **fictional** sample trip.

## Documentation

- [Architecture and data model](docs/architecture.md)
- [AI usage](docs/ai-usage.md)
- [Rules for Claude in this repository](CLAUDE.md)
- [Security](SECURITY.md)

## License

Code under the [MIT license](LICENSE). The brand name, character, logo and blog content are reserved: see [`TRADEMARK.md`](TRADEMARK.md).
