#!/usr/bin/env bash
# Check and test every package. Exit status 0 means everything passed.
root=$(cd "$(dirname "$0")" && pwd)
. "$root/scripts/blood-env.sh" || exit 1
failed=0
step() {
  local dir=$1; shift
  if out=$(cd "$root/$dir" && "$@" 2>&1); then
    echo "PASS  $dir: $*"
  else
    echo "FAIL  $dir: $*"; echo "$out"; failed=1
  fi
}
for pkg in blood-demo trial hostos; do
  step $pkg blood check .
  step $pkg env BLOOD_NO_VERDICT_CACHE=1 blood test .
done
step hostos env BLOOD_NO_VERDICT_CACHE=1 blood test --engine vm .
step blood-demo blood run .
[ $failed = 0 ] && echo "ALL PASSED" || echo "SOMETHING FAILED (see above)"
exit $failed
