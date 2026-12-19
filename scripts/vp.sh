#!/bin/sh
set -eu

exec msb exec --user 1000:100 backstage-devenv -- devenv shell -- \
  sh -c 'export PATH="$VP_HOME/bin:$PATH"; cd /workspace/portal; exec vp "$@"' sh "$@"
