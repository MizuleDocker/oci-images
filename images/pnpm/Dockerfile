# syntax=docker/dockerfile:1
# Alpine Node.js + pnpm runtime image for Calagopus eggs.
ARG NODE_VERSION=24
FROM node:${NODE_VERSION}-alpine

ARG PNPM_VERSION=latest
ENV PNPM_HOME=/home/container/.local/share/pnpm \
    PATH=/home/container/.local/share/pnpm:$PATH \
    COREPACK_ENABLE_DOWNLOAD_PROMPT=0

# Tools egg install/startup scripts expect, plus the `container` user (uid 1000, replacing `node`).
# npm, not corepack: corepack is not bundled in Node 25+.
RUN apk add --no-cache bash git curl openssh-client rsync ca-certificates tzdata tini \
    && deluser --remove-home node \
    && adduser -D -u 1000 -h /home/container -s /bin/bash container \
    && npm install -g --no-fund --no-audit pnpm@${PNPM_VERSION} \
    && npm cache clean --force

USER container
WORKDIR /home/container
ENTRYPOINT ["/sbin/tini", "--"]
CMD ["/bin/bash"]
