#!/usr/bin/env bash
lg_audit_system() {
  lg_info "Auditing host configuration..."
  local os="$LG_OS_NAME" kernel
  kernel="$(uname -r 2>/dev/null || echo unknown)"
  lg_add_finding "Info" "Operating system identified" "system" "$os; kernel=$kernel" "Confirm the OS is supported and receives security updates."
  if [[ -r /etc/os-release ]]; then lg_ok "OS release metadata available"; else
    lg_add_finding "Low" "OS release metadata unavailable" "system" "/etc/os-release is not readable" "Check the distribution's OS identification files."
  fi
  if [[ -r /etc/passwd && -r /etc/group ]]; then lg_ok "Local account databases readable"; else
    lg_add_finding "Medium" "Account database access limited" "system" "Cannot read passwd or group database" "Run the audit with appropriate read permissions."
  fi
  if [[ -d /run/systemd/system ]]; then lg_ok "systemd detected"; else
    lg_add_finding "Info" "systemd not detected" "system" "No systemd runtime directory" "Use the native service manager when reviewing services."
  fi
  if [[ -r /proc/sys/kernel/randomize_va_space ]]; then
    local aslr; read -r aslr < /proc/sys/kernel/randomize_va_space || aslr=unknown
    if [[ "$aslr" == 2 ]]; then lg_ok "Address-space layout randomization fully enabled"; else
      lg_add_finding "Medium" "Kernel ASLR is not fully enabled" "system" "randomize_va_space=$aslr" "Review kernel ASLR policy for this host."
    fi
  fi
  if [[ -r /proc/sys/kernel/kptr_restrict ]]; then
    local kptr; read -r kptr < /proc/sys/kernel/kptr_restrict || kptr=unknown
    [[ "$kptr" =~ ^[1-2]$ ]] && lg_ok "Kernel pointer restriction enabled" || lg_add_finding "Low" "Kernel pointer restriction may be relaxed" "system" "kptr_restrict=$kptr" "Review kernel pointer disclosure settings."
  fi
}
