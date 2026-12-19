# AI usage in this project

This repository doubles as a portfolio of AI-assisted development. AI usage is not hidden: it is documented and traceable.

## In the code

- The project is built in pair with [Claude Code](https://claude.com/claude-code). A person decides what to build, reviews and approves; Claude proposes, writes code, runs tests and takes screenshots.
- Commits made with Claude carry the `Co-Authored-By: Claude ... <noreply@anthropic.com>` trailer. To see them:

  ```bash
  git log --grep "Co-Authored-By: Claude" --oneline
  ```

- The rules Claude follows here are in [`CLAUDE.md`](../CLAUDE.md).
- Before each publish, the [`portfolio-guard`](../.claude/agents/portfolio-guard.md) agent reviews the repository for secrets, personal data, business content and disorganization.

## In the product

- Posts start as drafts written by Claude in each author's voice (`Author#voice_guide`).
- Every post records where it came from (`origin: claude` or `panel`).
- **AI never publishes.** Publishing is always a person's click in the studio, after checking the text, prices and opening hours.
- Next phase: an MCP server so each author's Claude can create and edit drafts directly, with draft-only permissions.

## What the AI does not get

- Secrets (`config/master.key`, `.env`, tokens) are never read or pasted into conversations.
- Real trip content stays out of the repository; examples are fictional (`db/seeds/sample_trip.rb`).
