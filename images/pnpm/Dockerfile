# syntax=docker/dockerfile:1
# Node.js + pnpm runtime image for Calagopus eggs.
ARG NODE_VERSION=24
FROM ghcr.io/calagopus/oci-images:nodejs${NODE_VERSION}

ARG PNPM_VERSION=latest
ENV PNPM_HOME=/home/container/.local/share/pnpm \
    PATH=/home/container/.local/share/pnpm:$PATH \
    COREPACK_ENABLE_DOWNLOAD_PROMPT=0

USER root
# npm, not corepack: corepack is no longer bundled in newer Node majors.
RUN npm install -g --no-fund --no-audit pnpm@${PNPM_VERSION} && npm cache clean --force
USER container
WORKDIR /home/container
