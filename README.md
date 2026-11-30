# oci-images

Docker images, published to `ghcr.io/powercasgamer/oci-images`.

## Layout

- `images/<name>/Dockerfile` — one dir per published image
- `templates/` — generic Dockerfiles to copy into projects (not published)
- `.github/workflows/build.yml` — matrix build, multi-arch, weekly rebuild

## Images

| Tag | Contents |
|---|---|
| `pnpm-node22`, `pnpm-node24`, `pnpm-node26` | Alpine Node.js + pnpm, `container` user (uid 1000), bash, git, curl |

## Add an image

1. Create `images/<name>/Dockerfile`.
2. Add `include` entries to the matrix in `build.yml`.

Tags are `<name>-<variant>`.

Packages are private by default: set visibility in GitHub package settings if the panel must pull them anonymously.
