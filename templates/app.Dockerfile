# syntax=docker/dockerfile:1
# Generic pnpm app template, following https://pnpm.io/docker

ARG NODE_VERSION=24
ARG PNPM_VERSION=latest
ARG BASE=alpine

# ---- base: node + pnpm ----
FROM node:${NODE_VERSION}-${BASE} AS base
ARG PNPM_VERSION
ENV CI=true
# npm, not corepack: corepack is not bundled in Node 25+.
RUN npm install -g --no-fund --no-audit pnpm@${PNPM_VERSION}
WORKDIR /app

# ---- fetch: lockfile only, so this layer is cached until deps change ----
FROM base AS fetch
COPY pnpm-lock.yaml pnpm-workspace.yaml* .npmrc* ./
RUN --mount=type=cache,id=pnpm,target=/var/cache/pnpm \
    pnpm fetch --store-dir /var/cache/pnpm

# ---- build: all deps + build ----
FROM fetch AS build
COPY . .
RUN --mount=type=cache,id=pnpm,target=/var/cache/pnpm \
    pnpm install --offline --frozen-lockfile --store-dir /var/cache/pnpm
RUN pnpm run --if-present build

# ---- prod-deps: production deps only ----
FROM fetch AS prod-deps
COPY package.json ./
RUN --mount=type=cache,id=pnpm,target=/var/cache/pnpm \
    pnpm install --offline --frozen-lockfile --prod --store-dir /var/cache/pnpm

# ---- prod: lean runtime, non-root ----
FROM node:${NODE_VERSION}-${BASE} AS prod
ENV NODE_ENV=production
WORKDIR /app
COPY --from=prod-deps --chown=node:node /app/node_modules ./node_modules
COPY --from=build --chown=node:node /app/dist ./dist
COPY --chown=node:node package.json ./
USER node
EXPOSE 3000
# Adjust COPY paths and CMD for your app.
CMD ["node", "dist/index.js"]
