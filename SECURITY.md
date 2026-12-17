# Security

## Reporting a vulnerability

Please don't open a public issue. Use this repository's [private security advisory](../../security/advisories/new) on GitHub and we'll get back to you as soon as possible.

## How the project protects itself

- **Secrets stay out of the code.** `config/master.key` and `.env*` are git-ignored. Production secrets are environment variables.
- **No default password in production.** Seeds only create the sample user in development and test. In production the first admin comes from `ADMIN_EMAIL` and `ADMIN_PASSWORD`.
- **The writing studio requires login**, with rate limiting on sign-in and password reset.
- **AI never publishes.** Drafts created by Claude only go live after a person clicks Publish.
- **CI** runs Brakeman, bundler-audit, `importmap audit`, RuboCop and the test suite on every pull request. Dependabot tracks dependencies.
- **Pre-publish review.** The [`portfolio-guard`](.claude/agents/portfolio-guard.md) agent scans the working tree and the full git history for secrets, personal data and business content.
