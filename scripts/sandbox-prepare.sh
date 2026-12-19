#!/bin/sh
set -eu

command -v dockerd >/tmp/backstage-dockerd.path
printf '%s\n' "$BACKSTAGE_GLIBC_LOADER" >/tmp/backstage-glibc-loader.path
