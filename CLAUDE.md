# CLAUDE.md

Playwright end-to-end tests in TypeScript against a RealWorld (Conduit) app. This is a public portfolio project. This file is for coding agents working in this repo.

## Where things are

- [README.md](README.md): how to run the apps. Full setup steps arrive with ETP-10.
- [docs/ROADMAP.md](docs/ROADMAP.md): the goal, phases, gates, planned repo layout and decisions. It is a living document.
- [docs/decisions/](docs/decisions/): why things are set up as they are, including known app bugs.
- [.github/pull_request_template.md](.github/pull_request_template.md): the PR body.
- Shared GitHub Actions live in [gha-workflows](https://github.com/fushinoryuu/gha-workflows). Reuse them where possible, and suggest a new shared one when it makes sense.

## Commands

- `npm ci` installs. The Node version is in `.nvmrc`.
- `npx playwright install chromium webkit` downloads the browsers, once per Playwright version.
- `docker compose up --build --wait` starts the frontend (port 4173) and backend (port 3000), and `docker compose down` stops them. Data is cleared on every start. The app commits are pinned in `docker-compose.yml`.
- `npm test` runs the Playwright tests. The projects are `desktop`, `android` and `iphone`.
- `npm run lint` runs ESLint, and `npm run typecheck` runs the TypeScript compiler without output.
- `npm run format:check` checks formatting with Prettier, and `npm run format` fixes it.
- Run the lint, type check and format check before saying work is done.

## How to work with me

**Git**

- Never commit or push. I do that, even when a plan you proposed includes it.
- I create branches. Give me the branch name (`ETP-<n>-short-name`) and the commit commands.
- Split the work into small commits, not one big one. Each holds files that belong together and leaves the branch working. Give a `git add` and `git commit` pair for each.

**Pull requests**

- Keep them small, one ticket each. I open them.
- Fill in `.github/pull_request_template.md`. Every PR gets a "How it works" walkthrough for a reviewer who has not seen the code.
- Hand the PR body over in one four-backtick fenced block with no code fences inside it. Start that message with one short line, "Written for: …", naming the audience.
- When a roadmap item is finished, tick it in `docs/ROADMAP.md` in the same change. A PR with no roadmap item gets a ticked box that says "Not applicable" and why.

**Jira**

- All work on a branch is set by its ticket in the ETP project. Read the ticket before starting, and say where it disagrees with the roadmap.
- Each roadmap phase has an epic. Call `getAccessibleAtlassianResources` once for the `cloudId`. Deferred Atlassian tools are loaded with ToolSearch.
- Keep tickets few. Group related follow-ups into one ticket, with Context, Scope, Out of scope and Acceptance Criteria.
- Ask before creating or editing tickets. Never change a ticket's status and never delete a ticket: I move tickets to Done by hand.

**Secrets**

- Do not read `.env`, and never repeat a key. Tell me what needs to go in it, and I will edit it.
- The secret scanner runs on push only. That is deliberate.

**Tests and apps**

- Do not change the frontend or backend code. If a test hits a real app bug, mark it with `test.fail()` and link an issue.
- Write every test from scratch. Do not copy the apps' own tests.
- Keep tests independent: unique data for each test, and no assertions on counts or ordering in shared lists.
- Use role-based locators and auto-waiting, not fixed sleeps.

**Writing and reporting**

- Plain words and short sentences, in docs, PRs and replies.
- Report what happened, including failures, and say what was not run. Do not say it works when it was not checked.
- Use they/them for anyone whose pronouns are not stated.
