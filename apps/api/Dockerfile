# One image for the API, the worker and the migrations. The command decides:
#   node dist/main.js      API (default)
#   node dist/worker.js    background worker
#   node dist/migrate.js   run once before a new version
FROM node:24-slim AS build
WORKDIR /app
COPY package.json package-lock.json ./
RUN npm ci
COPY . .
RUN npm run build && npm prune --omit=dev

FROM node:24-slim
ENV NODE_ENV=production
WORKDIR /srv/apps/api
COPY --from=build /app/package.json ./
COPY --from=build /app/node_modules ./node_modules
COPY --from=build /app/dist ./dist
COPY assets ./assets
COPY migrations ./migrations
# The demo diary is for development only.
RUN rm -rf dist/dev
USER node
EXPOSE 3000
CMD ["node", "--enable-source-maps", "dist/main.js"]
