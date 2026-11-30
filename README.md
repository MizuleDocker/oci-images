# oci-images

Docker images, published to `ghcr.io/powercasgamer/oci-images`.

## Layout

- `images/<name>/Dockerfile` — one dir per published image
- `templates/` — generic Dockerfiles to copy into projects (not published)
- `base/`, `installers/`, `bun/`, `nodejs/` — copied from [calagopus/oci-images](https://github.com/calagopus/oci-images) (MIT), with `openssh-client` and `rsync` added to the base images so `git pull` over SSH works at startup
- `.github/workflows/build.yml` — builds every image to GHCR (amd64 and arm64), but only the ones whose directory changed. A change to `base/`, `.github/actions/` or the workflow rebuilds all of them, as do the weekly schedule and manual runs

## Images

| Tag | Contents |
|---|---|
| `base_alpine`, `base_debian`, `base_ubuntu` | Calagopus base images plus `openssh-client` and `rsync` |
| `installers_alpine`, `installers_debian`, `installers_ubuntu` | Installer images on those bases |
| `bun1` | Bun on `base_debian` |
| `nodejs22`, `nodejs24`, `nodejs26` | Node.js LTS on `base_debian` |
| `pnpm-node22`, `pnpm-node24`, `pnpm-node26` | Node.js + pnpm on `base_alpine` (`container` user, bash, git, curl, ssh, rsync, STARTUP entrypoint) |

## Add an image

1. Create `images/<name>/Dockerfile`.
2. Add a job for it to `build.yml`, a flag for it in the `changes` job, and a path to the `on.push.paths` and `on.pull_request.paths` lists.

Tags are `<name>-<variant>`.

Packages are private by default: set visibility in GitHub package settings if the panel must pull them anonymously.
