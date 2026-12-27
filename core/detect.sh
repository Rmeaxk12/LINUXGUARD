#!/usr/bin/env bash
lg_detect_platform() {
  LG_OS_ID="unknown"; LG_OS_NAME="Unknown Linux"; LG_OS_FAMILY="unknown"
  if [[ -r /etc/os-release ]]; then
    # shellcheck disable=SC1091
    . /etc/os-release
    LG_OS_ID="${ID:-unknown}"
    LG_OS_NAME="${PRETTY_NAME:-${NAME:-Unknown Linux}}"
    local ids="${ID_LIKE:-} ${ID:-}"
    case " $ids " in
      *" debian "*) LG_OS_FAMILY="debian" ;;
      *" ubuntu "*) LG_OS_FAMILY="debian" ;;
      *" arch "*) LG_OS_FAMILY="arch" ;;
      *" fedora "*) LG_OS_FAMILY="fedora" ;;
      *" rhel "*) LG_OS_FAMILY="rhel" ;;
      *" suse "*) LG_OS_FAMILY="suse" ;;
      *) LG_OS_FAMILY="$LG_OS_ID" ;;
    esac
  fi
  LG_INIT_SYSTEM="unknown"
  [[ -d /run/systemd/system ]] && LG_INIT_SYSTEM="systemd"
  LG_PACKAGE_MANAGER="unknown"
  for pm in apt-get apt dnf yum pacman zypper apk; do
    if command -v "$pm" >/dev/null 2>&1; then LG_PACKAGE_MANAGER="$pm"; break; fi
  done
}
