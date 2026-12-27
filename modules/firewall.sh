#!/usr/bin/env bash
lg_audit_firewall() {
  lg_info "Checking firewall tooling and status..."
  local found=0
  if lg_have ufw; then
    found=1
    local status; status="$(ufw status 2>/dev/null | head -n 1 || true)"
    if grep -qi 'Status: active' <<<"$status"; then lg_ok "UFW reports active"; else
      lg_add_finding "Medium" "UFW is not active" "firewall" "${status:-Unable to determine UFW status}" "Review host exposure and configure an appropriate firewall policy for the machine's role."
    fi
  fi
  if lg_have firewall-cmd; then
    found=1
    if firewall-cmd --state >/dev/null 2>&1; then lg_ok "firewalld reports running"; else
      lg_add_finding "Medium" "firewalld is not running" "firewall" "firewall-cmd --state did not report running" "Review whether firewalld or another firewall manager is intended."
    fi
  fi
  if lg_have nft; then
    found=1
    local rules; rules="$(nft list ruleset 2>/dev/null || true)"
    if [[ -n "$rules" ]]; then lg_add_finding "Info" "nftables ruleset detected" "firewall" "$(printf '%s' "$rules" | wc -l) lines of rules returned" "Review ruleset policy and ensure default behavior matches the host's exposure requirements."
    else lg_add_finding "Low" "No readable nftables ruleset detected" "firewall" "nft list ruleset returned no data" "Confirm whether nftables is managed by another firewall frontend."; fi
  fi
  if ((found == 0)); then
    lg_add_finding "Medium" "No supported firewall frontend detected" "firewall" "ufw, firewalld, and nft not found" "Determine the firewall technology appropriate for this distribution and environment."
  fi
}
