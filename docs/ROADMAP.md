# Roadmap

A portfolio repo that runs Playwright end-to-end tests in TypeScript against an open-source [RealWorld](https://github.com/gothinkster/realworld) (Conduit) app. It shows test strategy, stable CI, accessibility checks and AI-assisted testing, without writing a frontend.

- [Goal and scope](#goal-and-scope)
- [Test target](#test-target)
- [Phases](#phases)
- [Repo layout](#repo-layout)
- [Decisions](#decisions)
- [Risks](#risks)
- [Open questions](#open-questions)

## Goal and scope

Show how I design, run and report on a reliable end-to-end suite, using an existing app as the test target.

**In scope**

- Playwright with TypeScript against a locally run RealWorld app
- Tests that seed data through the API and run in isolation
- A GitHub Actions workflow with sharding, failure traces and a published report
- Automated accessibility checks and visual regression on a few key pages
- A short write-up of an AI-assisted testing experiment
- Every test passing on desktop and emulated mobile browsers, using Playwright device profiles. A test that hits a real app bug is marked with `test.fail()` and linked to an issue.

**Out of scope**

- Building or changing the frontend or backend
- Native mobile apps and real-device testing (Appium, Maestro, device farms)
- Performance testing

**Success:** a reader can open the README, see a passing CI run and understand why each test layer exists in under five minutes.

## Test target

RealWorld is a Medium-style clone. Its implementations follow one shared API spec, so a frontend and backend can be mixed.

| Part     | Implementation                                                                                                     | Stack                                | Setup                                           |
| -------- | ------------------------------------------------------------------------------------------------------------------ | ------------------------------------ | ----------------------------------------------- |
| Frontend | [mutoe/vue3-realworld-example-app](https://github.com/mutoe/vue3-realworld-example-app)                            | Vue 3, Vite, TypeScript, Pinia, pnpm | `pnpm install`, then `pnpm dev`                 |
| Backend  | [nitro-prisma-zod-realworld-example-app](https://github.com/realworld-apps/nitro-prisma-zod-realworld-example-app) | Nitro, Prisma, Zod, Bun, SQLite      | Clone with submodules, `make setup`, `make run` |

Notes:

- The backend API runs at `http://localhost:3000/api`.
- The RealWorld README lists this backend as passing the full API spec test suite.
- This repo provides the Docker setup for both apps. The backend ships none.
- The backend has no way to delete users or reset data, so each run starts with an empty database.
- The frontend loads fonts and icons from Google Fonts and the Ionicons CDN.
- The frontend has its own `playwright/` folder. Only the app is used here, and every test is written from scratch.
- The API spec (`specs/api`) in the RealWorld repo is a reference for scenarios.

## Phases

Each phase ends with a gate. The next phase starts only when the gate is met.

### Phase 1: Foundation

- [x] Pick the frontend and backend
- [x] Add secret scanning, using the `secret-scanner` workflow from [gha-workflows](https://github.com/fushinoryuu/gha-workflows)
- [x] Scaffold the repo with TypeScript, Playwright config, lint and formatting
- [x] Write Dockerfiles for the backend and frontend, with pinned Bun and Node versions
- [x] Run both apps with Docker Compose, each pinned to a specific commit
- [x] Point the frontend at the backend API by setting `VITE_API_HOST` (without `/api`) in Compose, with defaults so no `.env` is required, and fix CORS if needed
- [ ] Intercept requests for external fonts and icons, and serve local copies
- [x] Confirm the pair covers auth, article CRUD, favorites, follows, comments and tags
- [x] Set up Playwright projects for desktop, Android (Chromium) and iPhone (WebKit)
- [ ] Write one smoke test: create an article through the API, load the home page and see it in the feed

**Gate:** the smoke test passes on desktop and mobile projects, locally and in GitHub Actions.

### Phase 2: Core journeys and test data

- [ ] Add fixtures that create users and articles through the API, with unique data for each test
- [ ] Start each run with a fresh database instead of cleaning up afterward
- [ ] Avoid assertions on counts or ordering in the global feed and tag list, which parallel tests share
- [ ] Reuse a logged-in session instead of logging in through the UI each time
- [ ] Cover sign up and login, article create, edit and delete, favorites, follows and comments
- [ ] Use role-based locators and keep tests independent of each other

**Gate:** the suite passes 10 runs in a row in parallel, on desktop and mobile projects, with no retries.

### Phase 3: CI and reporting

- [ ] Start the apps with Docker Compose inside the workflow
- [ ] Shard tests across jobs
- [ ] Allow retries in CI only, and capture a trace on the first retry
- [ ] Merge the shard reports into one HTML report, publish it and keep traces from failed runs
- [ ] Keep a simple flake log of tests that needed a retry
- [ ] Reuse existing shared actions wherever possible, and create new ones when it makes sense

**Gate:** a pull request run finishes in under 10 minutes (adjust after the first run), and a failure leaves a trace that can be opened.

### Phase 4: Accessibility and visual checks

- [ ] Add axe-core checks to key pages through `@axe-core/playwright`
- [ ] Add screenshot comparisons for three to five stable pages, with a separate baseline for each project
- [ ] Generate and compare baselines in the Playwright Docker image, both locally and in CI, and make sure the apps are reachable from inside the container
- [ ] Mock API responses for screenshots of pages that show shared data, such as the home page
- [ ] List known issues in the README instead of hiding them

**Gate:** both checks run in CI, and every known issue is documented.

### Phase 5: AI experiment and README

- [ ] Try Playwright's AI test agents (planner, generator, healer) or Claude through the Playwright MCP server on one feature, checking the current docs first
- [ ] Review each generated test, and record what it got wrong and what changed
- [ ] Describe what is tested at which layer, and what is deliberately not tested
- [ ] Add the CI badge, setup steps and a link to a sample report

**Gate:** the write-up is committed with real examples, and someone new can run the suite from the README.

## Repo layout

Tests are grouped by feature, and shared setup lives outside the tests.

```text
playwright-e2e-testing/
  .github/workflows/e2e.yml
  docker/                   # Dockerfiles for the backend and frontend
  docker-compose.yml        # frontend and backend, versions pinned
  playwright.config.ts
  tests/
    auth/
    articles/
    social/                 # favorites, follows, comments
    a11y/
    visual/
  fixtures/                 # logged-in session, API seeding, cleanup
  helpers/                  # API client and test data builders
  docs/
    decisions/              # why this app, why these layers
    ai-experiment.md
    ROADMAP.md
  README.md
```

Pinning the app versions keeps results repeatable. When a test fails, a reader can tell whether the app changed or the test did.

## Decisions

| Decision                                            | Reason                                                                    |
| --------------------------------------------------- | ------------------------------------------------------------------------- |
| Nitro backend                                       | TypeScript, and listed as passing the API spec tests                      |
| Vue 3 frontend                                      | TypeScript and Vite, last pushed Aug 2026 when chosen                     |
| Shared GitHub Actions                               | Reuse existing ones, and create new shared ones when it makes sense       |
| App bugs are marked with `test.fail()` and an issue | The apps stay unmodified, the suite stays green and the bug stays visible |
| Fresh database for each run                         | The backend can't delete users or reset data                              |

## Risks

| Risk                                              | Plan                                                                    |
| ------------------------------------------------- | ----------------------------------------------------------------------- |
| The repo looks like a copy of the app's own tests | Write every test from scratch, and explain the strategy in the README   |
| The chosen apps are buggy or unmaintained         | Pin versions, and record any workaround                                 |
| Flaky tests from timing                           | Seed data through the API, rely on auto-waiting and avoid fixed sleeps  |
| The AI agent features change or disappoint        | Keep the experiment to one feature, and report what happened either way |
| The project grows past the time available         | Phases 1 to 3 are enough to stand alone                                 |

## Open questions

- [x] Does the Vue app work with the Nitro backend without code changes? Yes. The frontend has one bug with favorites and follows: see [Running the apps under test](decisions/running-the-apps.md#known-bug).
