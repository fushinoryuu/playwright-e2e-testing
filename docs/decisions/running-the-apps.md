# Running the apps under test

Decided 2027-01-01 (ETP-8).

## App code changes

**None were needed.** The Vue frontend works with the Nitro backend as both are written:

- The frontend reads the backend address from `VITE_API_HOST` when it is built. Compose sets it to `http://localhost:3000`.
- The backend already allows requests from other origins on `/api`, so CORS needed no change.

The pair has one bug, described under [Known bug](#known-bug).

## Pinned versions

| What                                                                                                                                | Version                    | Where it is set      |
| ----------------------------------------------------------------------------------------------------------------------------------- | -------------------------- | -------------------- |
| [Frontend](https://github.com/mutoe/vue3-realworld-example-app/commit/741c215ef0f674f90fcb03c5493a1b3a3a7f1b03)                     | `741c215`, 2026-08-29      | `docker-compose.yml` |
| [Backend](https://github.com/realworld-apps/nitro-prisma-zod-realworld-example-app/commit/80a168e455e78cb6f8c17f2d87af4a9ff3616b35) | `80a168e`, 2026-11-20      | `docker-compose.yml` |
| Node image                                                                                                                          | `26.15.1-trixie-slim`      | `docker/`            |
| Bun image                                                                                                                           | `1.4.5-slim`               | `docker/`            |
| pnpm                                                                                                                                | `10.33.0`, as the app asks | `docker/`            |

Dependabot updates the two images. The app commits and pnpm are updated by hand: change the value, run `docker compose up --build --wait` and check the features below again.

## How the setup works

- **Fetched at build time.** Each Dockerfile downloads its app at the pinned commit, so this repo holds no copy of either.
- **Built, not run in dev mode.** The tests run against production builds.
- **Empty database on each start.** The database is held in memory. The backend cannot delete users or reset data, so a restart is the reset.
- **No `.env` needed.** `JWT_SECRET` has a made-up default. It only signs tokens for test data.
- **Local only.** Both ports are bound to `127.0.0.1`.

## What was checked

A browser walkthrough with two users, on the desktop, Android and iPhone device profiles:

| Feature   | Checked                                   | Result                       |
| --------- | ----------------------------------------- | ---------------------------- |
| Auth      | Sign up, log out, log in, change bio      | Works                        |
| Articles  | Publish, read, edit, delete, global feed  | Works                        |
| Favorites | Favorite, unfavorite, favorites list      | Works, but see the known bug |
| Follows   | Follow, unfollow, "Your Feed"             | Works, but see the known bug |
| Comments  | Add, still there after reload, delete     | Works                        |
| Tags      | Tag on an article, popular tags, tag feed | Works                        |

This was a one-off check, not part of the test suite. It ran on an Apple silicon Mac, and on emulated `linux/amd64`.

## Known bug

**The app forgets what you favorited and who you follow when a page loads.**

- **Seen:** after a reload, an article you favorited shows "Favorite" again, and an author you follow shows "Follow" again. The favorite count and "Your Feed" stay correct.
- **Cause:** the frontend sends the login token on some requests only. It leaves it off when it loads articles, profiles and comments, so the backend answers as it would for a visitor. The backend answers correctly when the token is sent.
- **Where:** the frontend's API client, `src/services/api.ts`. Those calls lack `secure: true`.
- **Upstream:** no matching issue was found on 2027-01-01.

The app is not patched. A test that hits this bug is marked with `test.fail()` and linked to an issue.
