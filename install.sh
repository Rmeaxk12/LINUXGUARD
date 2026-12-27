#!/usr/bin/env bash
set -Eeuo pipefail
ROOT="$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")" && pwd -P)"
PREFIX="${PREFIX:-/usr/local}"
BIN_DIR="$PREFIX/bin"
SHARE_DIR="$PREFIX/share/makiba-linuxguard"
if [[ ! -w "$BIN_DIR" || ! -w "$PREFIX" ]]; then
  echo "Install requires write access to $PREFIX. Try: sudo PREFIX=/usr/local ./install.sh" >&2
  exit 1
fi
install -d "$BIN_DIR" "$SHARE_DIR"
cp -R "$ROOT/." "$SHARE_DIR/"
cat > "$BIN_DIR/linuxguard" <<EOF
#!/usr/bin/env bash
exec "$SHARE_DIR/linuxguard.sh" "\$@"
EOF
chmod 755 "$BIN_DIR/linuxguard" "$SHARE_DIR/linuxguard.sh"
echo "Installed. Run: linuxguard"
