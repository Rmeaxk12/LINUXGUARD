#!/usr/bin/env bash
lg_audit_services() {
  lg_info "Reviewing listening network sockets..."
  if lg_have ss; then
    local sockets; sockets="$(ss -H -lntup 2>/dev/null || true)"
    if [[ -n "$sockets" ]]; then
      local count; count="$(wc -l <<<"$sockets" | tr -d ' ')"
      lg_add_finding "Info" "Listening sockets discovered" "services" "$count listening socket entries collected; see system output for details" "Confirm each listening service is required and bound to intended interfaces."
      printf '%s\n' "$sockets" | head -n 12
    else
      lg_ok "No listening TCP/UDP socket entries returned"
    fi
  elif lg_have netstat; then
    local sockets; sockets="$(netstat -lntup 2>/dev/null | tail -n +3 || true)"
    lg_add_finding "Info" "Listening socket inventory collected" "services" "$(wc -l <<<"$sockets") entries" "Review services and network bindings."
  else
    lg_add_finding "Low" "Socket inspection utility unavailable" "services" "Neither ss nor netstat found" "Install the distribution package providing ss or netstat if socket inventory is required."
  fi
  if [[ "$LG_INIT_SYSTEM" == "systemd" ]] && lg_have systemctl; then
    local failed; failed="$(systemctl --failed --no-legend 2>/dev/null | head -n 10 || true)"
    if [[ -n "$failed" ]]; then
      lg_add_finding "Low" "Failed systemd units detected" "services" "$(tr '\n' ';' <<<"$failed")" "Investigate failed units and determine whether they indicate an operational or security concern."
    else lg_ok "No failed systemd units reported"; fi
  fi
}
