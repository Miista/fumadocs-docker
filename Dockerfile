FROM oven/bun:1 AS deps
# Declared inside the stage: an ARG before FROM is only visible to FROM lines,
# so it used to be empty here and `bun add fumadocs-core@` installed whatever
# was newest. CI passes the upstream fumadocs release; "latest" = the lockfile.
# @fumadocs/local-md has its own version line (0.x), so it stays on the lockfile.
ARG FUMADOCS_VERSION=latest
WORKDIR /app
COPY package.json bun.lock ./
RUN if [ "$FUMADOCS_VERSION" != "latest" ]; then \
      bun add fumadocs-core@$FUMADOCS_VERSION fumadocs-ui@$FUMADOCS_VERSION; \
    else \
      bun install --frozen-lockfile; \
    fi

FROM oven/bun:1
WORKDIR /app

RUN apt-get update && apt-get install -y inotify-tools && rm -rf /var/lib/apt/lists/*

COPY --from=deps /app/node_modules ./node_modules
COPY . .

# The site itself is built at container start (the content is mounted then),
# so type-check the app code here: an upstream API change must fail this
# image build, not the container on the host that pulls it.
# (next typegen writes the PageProps/LayoutProps route types tsc needs.)
RUN bunx next typegen && bunx tsc --noEmit && rm -rf .next tsconfig.tsbuildinfo

RUN chmod +x /app/entrypoint.sh

ENV NODE_ENV=production
ENV NEXT_TELEMETRY_DISABLED=1
ENV CONTENT_DIR=/content/docs

EXPOSE 3000

# Healthy = the server is up and serving a finished build: /api/search is the
# search index baked into every build, so it exists only once a build has
# succeeded. The site is built at container start, before the server starts,
# so start-period covers that first build; a failed build exits the container.
HEALTHCHECK --interval=30s --timeout=5s --start-period=120s --retries=3 \
  CMD bun -e "fetch('http://127.0.0.1:' + (process.env.PORT || 3000) + '/api/search').then(r => process.exit(r.ok ? 0 : 1), () => process.exit(1))"

ENTRYPOINT ["/app/entrypoint.sh"]
