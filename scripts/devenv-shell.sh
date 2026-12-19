#!/bin/sh
set -eu

exec msb exec --tty --user 1000:100 backstage-devenv -- devenv shell
