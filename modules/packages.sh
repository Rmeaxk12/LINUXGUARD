#!/usr/bin/env bash
lg_audit_packages() {
  lg_info "Checking package manager availability..."
  case "$LG_PACKAGE_MANAGER" in
    apt|apt-get)
      lg_add_finding "Info" "APT package manager detected" "packages" "Package list refresh is not run by LinuxGuard" "Run your distribution's normal update workflow during an approved maintenance window; LinuxGuard does not install or upgrade packages."
      ;;
    dnf|yum)
      lg_add_finding "Info" "DNF/YUM package manager detected" "packages" "No package changes or repository refresh performed" "Review available security updates using your distribution's package management workflow."
      ;;
    pacman)
      lg_add_finding "Info" "Pacman package manager detected" "packages" "No package database refresh performed" "Review updates using the distribution's supported package management workflow."
      ;;
    zypper)
      lg_add_finding "Info" "Zypper package manager detected" "packages" "No repository refresh performed" "Review updates using the distribution's supported package management workflow."
      ;;
    apk)
      lg_add_finding "Info" "APK package manager detected" "packages" "No repository refresh performed" "Review updates using the distribution's supported package management workflow."
      ;;
    *)
      lg_add_finding "Low" "Package manager not recognized" "packages" "Detected: $LG_PACKAGE_MANAGER" "Manually identify the distribution's supported package manager and update process."
      ;;
  esac
}
