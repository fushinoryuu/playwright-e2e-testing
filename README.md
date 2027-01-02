# playwright-e2e-testing

## Run the apps

The app under test is a [RealWorld](https://github.com/realworld-apps/realworld) (Conduit) frontend and backend. You need Docker with Compose. From the repo root:

```bash
docker compose up --build --wait
```

Then open http://localhost:4173. The API is at http://localhost:3000/api.

`docker compose down` stops both. Data is cleared on every start, and no `.env` file is needed. Pinned versions and a known bug are listed in [Running the apps under test](docs/decisions/running-the-apps.md).
