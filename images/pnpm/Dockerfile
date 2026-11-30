# syntax=docker/dockerfile:1
# Alpine Node.js + pnpm runtime image for Calagopus eggs, on the base_alpine image
# (container user, bash, git, ssh, rsync, dumb-init and the STARTUP entrypoint).
ARG BASE_IMAGE=ghcr.io/mizuledocker/oci-images:base_alpine
ARG NODE_VERSION=24

FROM node:${NODE_VERSION}-alpine AS node

FROM ${BASE_IMAGE}

ARG PNPM_VERSION=latest
ENV PNPM_HOME=/home/container/.local/share/pnpm \
    PATH=/home/container/.local/share/pnpm:$PATH \
    COREPACK_ENABLE_DOWNLOAD_PROMPT=0

COPY --from=node /usr/local /usr/local
COPY --from=node /opt /opt

# libstdc++ (and libatomic, needed since Node 26) is what the musl Node.js build links against.
# npm, not corepack: corepack is not bundled in Node 25+.
USER root
RUN apk add --no-cache libatomic libstdc++ \
    && npm install -g --no-fund --no-audit pnpm@${PNPM_VERSION} \
    && npm cache clean --force
USER container

COPY entrypoint.d/ /entrypoint.d/
