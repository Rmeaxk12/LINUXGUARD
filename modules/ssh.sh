#!/usr/bin/env bash
lg_audit_ssh() {
  lg_info "Auditing SSH server configuration..."
  local cfg="/etc/ssh/sshd_config"
  if ! lg_have sshd && [[ ! -r "$cfg" ]]; then
    lg_add_finding "Info" "SSH server configuration not found" "ssh" "No sshd binary or readable $cfg" "Install or configure an SSH server only if remote administration is required."
    return
  fi
  local effective=""
  if lg_have sshd; then effective="$(sshd -T 2>/dev/null || true)"; fi
  local value
  if [[ -n "$effective" ]]; then
    value="$(awk '$1=="passwordauthentication" {print $2; exit}' <<<"$effective")"
  elif [[ -r "$cfg" ]]; then
    value="$(awk 'tolower($1)=="passwordauthentication" {v=tolower($2)} END {print v}' "$cfg")"
  fi
  case "${value:-unset}" in
    no) lg_ok "SSH password authentication disabled" ;;
    yes) lg_add_finding "Medium" "SSH password authentication enabled" "ssh" "PasswordAuthentication yes" "Assess whether key-based authentication is suitable; preserve a tested recovery path before changing access settings." ;;
    *) lg_add_finding "Info" "SSH password authentication state unknown" "ssh" "Effective setting unavailable or unset" "Review the effective sshd configuration, including included files and Match blocks." ;;
  esac
  if [[ -n "$effective" ]]; then
    value="$(awk '$1=="permitrootlogin" {print $2; exit}' <<<"$effective")"
    case "$value" in
      no) lg_ok "SSH root login prohibited" ;;
      prohibit-password|without-password) lg_add_finding "Low" "SSH root login permits key authentication" "ssh" "PermitRootLogin $value" "Prefer named administrator accounts with privilege escalation where practical." ;;
      yes) lg_add_finding "High" "SSH root login permitted" "ssh" "PermitRootLogin yes" "Review the need for direct root SSH access and consider named administrator accounts." ;;
      *) lg_add_finding "Info" "SSH root login state unknown" "ssh" "PermitRootLogin=${value:-unset}" "Review effective SSH server configuration." ;;
    esac
  else
    lg_add_finding "Info" "Effective SSH settings unavailable" "ssh" "sshd -T did not return configuration" "Use the installed SSH server's validation command to inspect effective settings."
  fi
}
