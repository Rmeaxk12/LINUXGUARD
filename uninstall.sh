#!/usr/bin/env bash
set -Eeuo pipefail
PREFIX="${PREFIX:-/usr/local}"
if [[ ! -w "$PREFIX/bin" || ! -w "$PREFIX/share" ]]; then
  echo "Uninstall requires write access to $PREFIX. Try: sudo ./uninstall.sh" >&2
  exit 1
fi
rm -f "$PREFIX/bin/linuxguard"
rm -rf "$PREFIX/share/makiba-linuxguard"
echo "MAKIBA LinuxGuard removed. User-created reports and baselines in the project directory are untouched."
