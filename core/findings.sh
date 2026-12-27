#!/usr/bin/env bash
lg_reset_findings() { LG_FINDINGS=(); LG_FINDING_COUNTER=0; }
lg_add_finding() {
  local severity="$1" title="$2" module="$3" evidence="$4" recommendation="$5"
  ((LG_FINDING_COUNTER+=1))
  local id
  printf -v id 'LG-%s-%03d' "$(printf '%s' "$module" | tr '[:lower:]' '[:upper:]' | cut -c1-4)" "$LG_FINDING_COUNTER"
  local clean_title clean_evidence clean_recommendation
  clean_title="${title//|//}"; clean_evidence="${evidence//|//}"; clean_recommendation="${recommendation//|//}"
  LG_FINDINGS+=("$id|$severity|$clean_title|$module|$clean_evidence|$clean_recommendation")
  lg_log "$id [$severity] $title"
  case "$severity" in
    Critical|High) lg_warn "$severity: $title" ;;
    Medium) lg_info "$severity: $title" ;;
    *) lg_ok "$title" ;;
  esac
}
