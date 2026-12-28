#!/usr/bin/env bash
# Show what decides whether Blood runs natively or under emulation.
root=$(cd "$(dirname "$0")" && pwd)
echo "CPU:            $(grep -m1 'model name' /proc/cpuinfo | cut -d: -f2- | sed 's/^ *//')"
echo "Virtualisation: $(systemd-detect-virt 2>/dev/null || echo unknown)"
missing=""
for f in avx avx2 bmi1 bmi2 fma movbe f16c abm; do
  grep -m1 '^flags' /proc/cpuinfo | grep -qw "$f" || missing="$missing $f"
done
echo "Missing for v3: ${missing:- none}"
if "$root/.blood/toolchains/v0.0.23/blood" --version >/dev/null 2>&1; then
  echo "Mode:           native"
else
  echo "Mode:           emulation"
  echo "QEMU:           $(command -v qemu-x86_64 || echo 'not installed (sudo pacman -S --needed qemu-user)')"
fi
echo "Clang:          $(command -v clang || echo 'not installed (sudo pacman -S --needed clang)')"
