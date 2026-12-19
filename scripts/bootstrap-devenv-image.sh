#!/bin/sh
set -eu

# Work around a microsandbox 0.8.4 registry-import failure (invalid gzip header)
# by letting Docker normalize the image before loading it into microsandbox.
NAME=backstage-image-builder
IMAGE=ghcr.io/cachix/devenv/devenv:latest
ROOT=$(CDPATH= cd -- "$(dirname -- "$0")/.." && pwd)
ARCHIVE="$ROOT/.cache/devenv.tar"

cleanup() {
  msb rm -f "$NAME" >/dev/null 2>&1 || true
  rm -f "$ARCHIVE"
}
trap cleanup EXIT INT TERM

mkdir -p "$ROOT/.cache"
msb run --detach --replace --name "$NAME" --user 0:0 \
  --cpus 2 --memory 2G --root-disk flat:20G \
  --mount-dir "$ROOT/.cache:/cache" \
  --entrypoint /bin/sh docker:dind -- \
  -c 'dockerd >/tmp/dockerd.log 2>&1 & exec sleep infinity'

ready=0
for _ in $(seq 1 90); do
  if msb exec --user 0:0 "$NAME" -- docker info >/dev/null 2>&1; then
    ready=1
    break
  fi
  sleep 2
done
if [ "$ready" != 1 ]; then
  msb logs "$NAME"
  exit 1
fi

msb exec --user 0:0 "$NAME" -- docker pull "$IMAGE"
msb exec --user 0:0 "$NAME" -- docker save --output /cache/devenv.tar "$IMAGE"
msb image remove "$IMAGE" >/dev/null 2>&1 || true
msb image load --input "$ARCHIVE" --materialize flat
