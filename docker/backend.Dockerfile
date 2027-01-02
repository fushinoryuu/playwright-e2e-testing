# The RealWorld backend: Nitro, Prisma and SQLite, run with Bun.
# The app is fetched at the commit set in docker-compose.yml. Its code is not changed.
FROM oven/bun:1.4.5-slim

ARG APP_COMMIT
# Without a commit, ADD would silently fetch whatever is newest.
RUN test -n "$APP_COMMIT"

WORKDIR /app
ADD https://github.com/realworld-apps/nitro-prisma-zod-realworld-example-app.git#${APP_COMMIT} /app

# The database is created here, empty, and copied into place on each start.
RUN bun install --frozen-lockfile \
    && bun run db:generate \
    && bun run build \
    && DATABASE_URL=file:/app/empty.db bun run db:push

# /data is held in memory (see docker-compose.yml), so every start begins with an empty database.
ENV DATABASE_URL=file:/data/app.db
USER bun
CMD ["sh", "-c", "cp /app/empty.db /data/app.db && exec bun .output/server/index.mjs"]
