#!/usr/bin/env bash
# MAKIBA LinuxGuard - Linux security auditing and hardening guidance
set -Eeuo pipefail
IFS=$'\n\t'

LG_ROOT="$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")" && pwd -P)"
export LG_ROOT
source "$LG_ROOT/core/common.sh"
source "$LG_ROOT/core/detect.sh"
source "$LG_ROOT/core/findings.sh"
source "$LG_ROOT/modules/system.sh"
source "$LG_ROOT/modules/users.sh"
source "$LG_ROOT/modules/ssh.sh"
source "$LG_ROOT/modules/firewall.sh"
source "$LG_ROOT/modules/services.sh"
source "$LG_ROOT/modules/packages.sh"
source "$LG_ROOT/modules/logs.sh"
source "$LG_ROOT/modules/integrity.sh"
source "$LG_ROOT/reports/report.sh"

lg_init() {
  mkdir -p "$LG_OUTPUT_DIR" "$LG_DATA_DIR/baselines" "$LG_LOG_DIR"
  lg_detect_platform
  lg_load_config
}

lg_banner() {
  lg_clear
  printf '%s\n' "${LG_RED}╔══════════════════════════════════════════════════════════════╗${LG_RESET}"
  printf '%s\n' "${LG_RED}║${LG_RESET}                 ${LG_BOLD}MAKIBA LINUXGUARD${LG_RESET}                           ${LG_RED}║${LG_RESET}"
  printf '%s\n' "${LG_RED}║${LG_RESET}          Linux Security Auditing & Intelligence             ${LG_RED}║${LG_RESET}"
  printf '%s\n' "${LG_RED}╚══════════════════════════════════════════════════════════════╝${LG_RESET}"
  printf '  Host: %s | OS: %s | Kernel: %s\n\n' "$(hostname 2>/dev/null || echo unknown)" "$LG_OS_NAME" "$(uname -r 2>/dev/null || echo unknown)"
}

lg_menu() {
  while true; do
    lg_banner
    cat <<'MENU'
  [1] Full security audit
  [2] System information
  [3] User and privilege audit
  [4] SSH configuration audit
  [5] Firewall audit
  [6] Service exposure audit
  [7] Package update audit
  [8] Authentication log review
  [9] File integrity baseline / verification
  [10] View findings and recommendations
  [11] Generate reports
  [12] Hardening guidance
  [0] Exit
MENU
    printf '\n'
    read -r -p "linuxguard > " choice
    case "$choice" in
      1) lg_run_full_audit; lg_pause ;;
      2) lg_audit_system; lg_pause ;;
      3) lg_audit_users; lg_pause ;;
      4) lg_audit_ssh; lg_pause ;;
      5) lg_audit_firewall; lg_pause ;;
      6) lg_audit_services; lg_pause ;;
      7) lg_audit_packages; lg_pause ;;
      8) lg_audit_logs; lg_pause ;;
      9) lg_integrity_menu; lg_pause ;;
      10) lg_show_findings; lg_pause ;;
      11) lg_generate_reports; lg_pause ;;
      12) lg_hardening_guidance; lg_pause ;;
      0|q|quit|exit) printf 'Goodbye.\n'; return 0 ;;
      *) lg_warn "Unknown option." ; sleep 1 ;;
    esac
  done
}

lg_run_full_audit() {
  lg_reset_findings
  lg_info "Starting read-only security assessment..."
  lg_audit_system
  lg_audit_users
  lg_audit_ssh
  lg_audit_firewall
  lg_audit_services
  lg_audit_packages
  lg_audit_logs
  lg_info "Assessment complete. Findings: ${#LG_FINDINGS[@]}"
  lg_generate_reports
}

lg_integrity_menu() {
  printf '\nFile integrity\n'
  printf '  [1] Create baseline for selected paths\n'
  printf '  [2] Verify baseline\n'
  read -r -p "Select: " c
  case "$c" in
    1)
      read -r -p "Paths (space-separated; e.g. /etc/ssh /etc/passwd): " -a paths
      lg_integrity_create "${paths[@]}"
      ;;
    2) lg_integrity_verify ;;
    *) lg_warn "Cancelled." ;;
  esac
}

lg_show_findings() {
  if ((${#LG_FINDINGS[@]} == 0)); then
    lg_info "No findings collected in this session. Run an audit first."
    return
  fi
  printf '\n%-12s %-14s %-34s %s\n' "ID" "SEVERITY" "TITLE" "MODULE"
  printf '%s\n' "-------------------------------------------------------------------------------"
  local f
  for f in "${LG_FINDINGS[@]}"; do
    IFS='|' read -r id severity title module _ <<<"$f"
    printf '%-12s %-14s %-34.34s %s\n' "$id" "$severity" "$title" "$module"
  done
}

lg_hardening_guidance() {
  cat <<'GUIDE'
MANUAL HARDENING GUIDANCE
------------------------
LinuxGuard does not change system settings automatically.

1. Review each finding and its evidence.
2. Confirm the machine's role and operational requirements.
3. Back up the relevant configuration before editing it.
4. Apply one change at a time using your distribution's documentation.
5. Validate the service/configuration before closing the finding.

Common areas to review:
- SSH: disable password authentication only after confirming key-based access.
- Firewall: define an allowlist before enabling or changing firewall rules.
- Accounts: review unnecessary accounts and privileged group membership.
- Updates: use the distribution's supported package manager and maintenance window.
- Services: disable services only when their purpose is understood.
- Integrity: create baselines after a trusted, known-good state.
GUIDE
}

lg_main() {
  lg_init
  case "${1:-}" in
    --help|-h) lg_usage ;;
    --version|-V) printf 'MAKIBA LinuxGuard %s\n' "$LG_VERSION" ;;
    --audit) lg_run_full_audit ;;
    --system) lg_reset_findings; lg_audit_system; lg_generate_reports ;;
    --users) lg_reset_findings; lg_audit_users; lg_generate_reports ;;
    --ssh) lg_reset_findings; lg_audit_ssh; lg_generate_reports ;;
    --firewall) lg_reset_findings; lg_audit_firewall; lg_generate_reports ;;
    --services) lg_reset_findings; lg_audit_services; lg_generate_reports ;;
    --packages) lg_reset_findings; lg_audit_packages; lg_generate_reports ;;
    --logs) lg_reset_findings; lg_audit_logs; lg_generate_reports ;;
    --menu|"") lg_menu ;;
    *) lg_usage; return 2 ;;
  esac
}

lg_usage() {
  cat <<EOF
MAKIBA LinuxGuard $LG_VERSION
Usage: ./linuxguard.sh [option]
  --menu       Interactive terminal (default)
  --audit      Run all read-only audits
  --system     System information and configuration checks
  --users      User and privilege audit
  --ssh        SSH configuration audit
  --firewall   Firewall status audit
  --services   Listening services audit
  --packages   Package update audit
  --logs       Authentication log review
  --version    Show version
  --help       Show this help

Reports and logs are stored under: $LG_ROOT/output and $LG_ROOT/logs
EOF
}

lg_main "$@"
