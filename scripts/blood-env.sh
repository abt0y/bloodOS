# Source from bash:  . scripts/blood-env.sh
# Puts the included Blood toolchain on PATH and points it at the system Clang.
_dir=$(CDPATH= cd -- "$(dirname -- "${BASH_SOURCE[0]:-$0}")" && pwd)
BLOOD_PROJECT_ROOT=$(dirname -- "$_dir")
export BLOOD_PROJECT_ROOT
unset _dir
case ":$PATH:" in
  *":$BLOOD_PROJECT_ROOT/.blood/bin:"*) ;;
  *) export PATH="$BLOOD_PROJECT_ROOT/.blood/bin:$PATH" ;;
esac
# The toolchain is built for x86-64-v3. On an older CPU, run it under QEMU and
# build your programs for baseline x86-64 so they run directly on the CPU.
if ! _probe=$("$BLOOD_PROJECT_ROOT/.blood/toolchains/v0.0.23/blood" --version 2>&1); then
  case $_probe in
    *"CPU ISA level"*)
      if ! command -v qemu-x86_64 >/dev/null 2>&1; then
        echo "blood-env: this CPU is older than x86-64-v3. Install the emulator: sudo pacman -S --needed qemu-user" >&2
        unset _probe
        return 1 2>/dev/null || exit 1
      fi
      export PATH="$BLOOD_PROJECT_ROOT/scripts/compat:$PATH"
      export BLOOD_CPU="${BLOOD_CPU:-generic}"
      echo "blood-env: older CPU: compiler runs under QEMU, BLOOD_CPU=$BLOOD_CPU" >&2
      ;;
    *)
      echo "blood-env: blood cannot start: $_probe" >&2
      unset _probe
      return 1 2>/dev/null || exit 1
      ;;
  esac
fi
unset _probe
# A BLOOD_CC you set yourself wins; otherwise use `clang` from PATH.
if [ -z "${BLOOD_CC:-}" ]; then
  BLOOD_CC=$(command -v clang) || BLOOD_CC=""
fi
if [ -z "$BLOOD_CC" ] || ! "$BLOOD_CC" --version >/dev/null 2>&1; then
  echo "blood-env: no working clang. On Omarchy: sudo pacman -S --needed clang lld" >&2
  unset BLOOD_CC
  return 1 2>/dev/null || exit 1
fi
export BLOOD_CC
echo "blood-env: $(blood --version) | $("$BLOOD_CC" --version | head -1)"
