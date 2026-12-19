#!/bin/sh
set -eu

# Evaluate devenv exclusively as its unprivileged owner so all Nix state keeps
# the correct ownership. The helper records paths needed by the root-only part.
su devenv -c "cd /workspace && devenv shell -- sh /workspace/scripts/sandbox-prepare.sh"
read -r DOCKERD </tmp/backstage-dockerd.path
read -r GLIBC_LOADER </tmp/backstage-glibc-loader.path
DOCKER_BIN_DIR=$(dirname "$DOCKERD")
PATH="$DOCKER_BIN_DIR:$PATH"
export PATH

mkdir -p /var/lib/docker /var/lib/backstage/node_modules /home/devenv/.vite-plus /lib64
chown 1000:100 /workspace
ln -sf "$GLIBC_LOADER" /lib64/ld-linux-x86-64.so.2

# virtiofs host mounts do not allow executing native Node binaries. Keep
# dependencies on the executable, persistent sandbox disk instead. The target
# must end in node_modules so Node's realpath-based module resolution works.
if [ -d /workspace/portal ] && [ -d /workspace/portal/node_modules ] && [ ! -L /workspace/portal/node_modules ]; then
  cp -a /workspace/portal/node_modules/. /var/lib/backstage/node_modules/
  rm -rf /workspace/portal/node_modules
fi
if [ -d /workspace/portal ] && [ ! -e /workspace/portal/node_modules ] && [ ! -L /workspace/portal/node_modules ]; then
  su devenv -c "ln -s /var/lib/backstage/node_modules /workspace/portal/node_modules"
fi
chown -R 1000:100 /var/lib/backstage/node_modules /home/devenv/.vite-plus

dockerd >/tmp/dockerd.log 2>&1 &
timeout 90 sh -c "until docker info >/dev/null 2>&1; do sleep 1; done" || {
  tail -n 100 /tmp/dockerd.log
  exit 1
}

# The socket is private to this microVM; allow the unprivileged dev user.
chmod 0755 /var/run
chmod 0666 /var/run/docker.sock
exec su devenv -c "sleep infinity"
