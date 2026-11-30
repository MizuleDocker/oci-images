# syntax=docker/dockerfile:1

ARG NODE_VERSION=24
ARG PNPM_VERSION=latest
ARG BASE=slim

# ---- base: node + pnpm via corepack ----
FROM node:${NODE_VERSION}-${BASE} AS base
ARG PNPM_VERSION
ENV PNPM_HOME=/pnpm \
    PATH=/pnpm:$PATH \
    COREPACK_ENABLE_DOWNLOAD_PROMPT=0 \
    CI=true
# Honours "packageManager" in package.json; falls back to PNPM_VERSION.
RUN corepack enable && corepack install -g pnpm@${PNPM_VERSION}
WORKDIR /app

# ---- fetch: resolve deps from the lockfile only (cache-friendly) ----
FROM base AS fetch
COPY pnpm-lock.yaml pnpm-workspace.yaml* .npmrc* ./
RUN --mount=type=cache,id=pnpm-store,target=/pnpm/store \
    pnpm fetch

# ---- build: install all deps offline, run build ----
FROM fetch AS build
COPY . .
RUN --mount=type=cache,id=pnpm-store,target=/pnpm/store \
    pnpm install --frozen-lockfile --offline
# Skipped if there is no "build" script.
RUN pnpm run --if-present build
# Production-only node_modules (workspace-aware: use `pnpm deploy` for monorepos)
RUN --mount=type=cache,id=pnpm-store,target=/pnpm/store \
    pnpm prune --prod

# ---- prod: lean runtime, non-root ----
FROM node:${NODE_VERSION}-${BASE} AS prod
ENV NODE_ENV=production
WORKDIR /app
COPY --from=build --chown=node:node /app /app
USER node
EXPOSE 3000
# Override with your own entrypoint/command as needed.
CMD ["node", "."]
