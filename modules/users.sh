#!/usr/bin/env bash
lg_audit_users() {
  lg_info "Auditing local users and privilege groups..."
  if [[ ! -r /etc/passwd ]]; then
    lg_add_finding "Medium" "Cannot read local user database" "users" "/etc/passwd unavailable" "Repeat with sufficient read permissions."
    return
  fi
  local uid0
  uid0="$(awk -F: '$3==0 {print $1}' /etc/passwd | paste -sd, -)"
  if [[ "$uid0" == "root" ]]; then lg_ok "Only root account has UID 0"; else
    lg_add_finding "High" "Additional UID 0 accounts detected" "users" "UID 0 accounts: $uid0" "Investigate every UID 0 account and retain only explicitly authorized accounts."
  fi
  if getent group sudo >/dev/null 2>&1; then
    local sudoers; sudoers="$(getent group sudo | awk -F: '{print $4}')"
    lg_add_finding "Info" "Sudo group membership collected" "users" "sudo members: ${sudoers:-none listed}" "Review privileged group membership against approved administrator access."
  elif getent group wheel >/dev/null 2>&1; then
    local wheelers; wheelers="$(getent group wheel | awk -F: '{print $4}')"
    lg_add_finding "Info" "Wheel group membership collected" "users" "wheel members: ${wheelers:-none listed}" "Review privileged group membership against approved administrator access."
  fi
  local nologin
  nologin="$(awk -F: '$7 ~ /(nologin|false)$/ {n++} END {print n+0}' /etc/passwd)"
  lg_add_finding "Info" "Non-interactive account count" "users" "$nologin accounts use nologin/false shells" "Confirm service accounts do not have unnecessary interactive access."
}
