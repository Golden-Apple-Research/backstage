#!/bin/sh
set -eu

NAME=backstage-devenv
IMAGE=ghcr.io/cachix/devenv/devenv:latest
ROOT=$(CDPATH= cd -- "$(dirname -- "$0")/.." && pwd)

if msb inspect "$NAME" >/dev/null 2>&1; then
  STATUS=$(msb inspect "$NAME" | awk '/^Status:/ { print $2 }')
  if [ "$STATUS" != running ]; then
    msb start "$NAME"
  fi
  # msb start boots the VM but does not reliably restart the original command.
  if ! msb exec --user 0:0 "$NAME" -- test -S /var/run/docker.sock >/dev/null 2>&1; then
    msb exec --detach --user 0:0 "$NAME" -- start >/dev/null
  fi
  echo "$NAME is running"
  exit 0
fi

if ! msb image inspect "$IMAGE" >/dev/null 2>&1; then
  echo "Missing $IMAGE. Run scripts/bootstrap-devenv-image.sh first." >&2
  exit 1
fi

msb run --detach --name "$NAME" --user 0:0 \
  --cpus 4 --max-cpus 8 --memory 4G --max-memory 6G \
  --root-disk flat:30G --pull never \
  --mount-dir "$ROOT:/workspace:uid=1000,gid=100" \
  --workdir /workspace --port 3000:3000 --port 7007:7007 \
  --script-path start:"$ROOT/scripts/sandbox-entrypoint.sh" \
  --entrypoint start "$IMAGE"
