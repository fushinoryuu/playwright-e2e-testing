# The RealWorld frontend: Vue 3, built and served with Vite.
# The app is fetched at the commit set in docker-compose.yml. Its code is not changed.
FROM node:26.15.1-trixie-slim

ARG APP_COMMIT
# Vite writes this into the built files, so it cannot be changed after the build.
ARG VITE_API_HOST
# Without a commit, ADD would silently fetch whatever is newest.
RUN test -n "$APP_COMMIT" && test -n "$VITE_API_HOST"

# Keep in step with "packageManager" in the app's package.json.
RUN npm install --global pnpm@10.33.0

WORKDIR /app
RUN chown node:node /app
USER node
ADD --chown=node:node https://github.com/mutoe/vue3-realworld-example-app.git#${APP_COMMIT} /app

# The app's install step sets up git hooks, and there is no git repository here.
RUN SKIP_SIMPLE_GIT_HOOKS=1 pnpm install --frozen-lockfile && pnpm build

CMD ["node_modules/.bin/vite", "preview", "--host", "0.0.0.0", "--port", "4173", "--strictPort"]
