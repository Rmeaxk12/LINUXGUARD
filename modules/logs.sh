#!/usr/bin/env bash
lg_audit_logs() {
  lg_info "Reviewing available authentication event sources..."
  local found=0
  if [[ "$LG_INIT_SYSTEM" == "systemd" ]] && lg_have journalctl; then
    found=1
    local count; count="$(journalctl -q --since '24 hours ago' --no-pager 2>/dev/null | grep -Eic 'authentication failure|failed password|invalid user|sudo:.*authentication failure' || true)"
    lg_add_finding "Info" "Recent authentication indicators counted" "logs" "$count matching entries in journal over the last 24 hours; output is a keyword count, not a confirmed incident" "Review matching journal events in context and correlate with expected administrative activity."
  fi
  for f in /var/log/auth.log /var/log/secure; do
    if [[ -r "$f" ]]; then
      found=1
      local count; count="$(grep -Eic 'authentication failure|failed password|invalid user|sudo:.*authentication failure' "$f" 2>/dev/null || true)"
      lg_add_finding "Info" "Authentication log indicators counted" "logs" "$f: $count matching lines" "Review events in context; keyword matches alone do not establish malicious activity."
    fi
  done
  if ((found == 0)); then
    lg_add_finding "Low" "Authentication logs unavailable" "logs" "No readable journal or common auth log found" "Review log access permissions and distribution-specific authentication logging."
  fi
}
