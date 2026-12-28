#!/usr/bin/env bash
# Build and boot the hosted OS. `./run.sh -x` also echoes piped input.
set -e
root=$(cd "$(dirname "$0")" && pwd)
. "$root/scripts/blood-env.sh"
cd "$root/hostos"
blood build hostos.main -o "$root/hostos.bin"
exec "$root/hostos.bin" "$@"
