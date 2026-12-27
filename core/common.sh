#!/usr/bin/env bash
LG_VERSION="1.0.0"
LG_OUTPUT_DIR="${LG_OUTPUT_DIR:-$LG_ROOT/output}"
LG_DATA_DIR="${LG_DATA_DIR:-$LG_ROOT/data}"
LG_LOG_DIR="${LG_LOG_DIR:-$LG_ROOT/logs}"
LG_CONFIG_FILE="${LG_CONFIG_FILE:-$LG_ROOT/config/linuxguard.conf}"
LG_RED=$'\033[0;31m'; LG_GREEN=$'\033[0;32m'; LG_YELLOW=$'\033[0;33m'
LG_BLUE=$'\033[0;34m'; LG_BOLD=$'\033[1m'; LG_RESET=$'\033[0m'
declare -ag LG_FINDINGS=()
LG_FINDING_COUNTER=0

lg_clear() { [[ -t 1 ]] && command -v clear >/dev/null 2>&1 && clear || true; }
lg_info() { printf '%b[INFO]%b %s\n' "$LG_BLUE" "$LG_RESET" "$*"; }
lg_ok() { printf '%b[ OK ]%b %s\n' "$LG_GREEN" "$LG_RESET" "$*"; }
lg_warn() { printf '%b[WARN]%b %s\n' "$LG_YELLOW" "$LG_RESET" "$*"; }
lg_error() { printf '%b[ERR ]%b %s\n' "$LG_RED" "$LG_RESET" "$*" >&2; }
lg_pause() { read -r -p "Press Enter to continue..." _ || true; }
lg_have() { command -v "$1" >/dev/null 2>&1; }
lg_log() { printf '[%s] %s\n' "$(date -Is 2>/dev/null || date)" "$*" >> "$LG_LOG_DIR/linuxguard.log"; }
lg_load_config() {
  if [[ -r "$LG_CONFIG_FILE" ]]; then
    # Config is a simple KEY=value file maintained by the project.
    # shellcheck disable=SC1090
    source "$LG_CONFIG_FILE"
  fi
}
lg_trim() { sed 's/^[[:space:]]*//;s/[[:space:]]*$//'; }
lg_safe_name() { printf '%s' "$1" | tr -c 'A-Za-z0-9._-' '_'; }
