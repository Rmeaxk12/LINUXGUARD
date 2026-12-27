#!/usr/bin/env bash
lg_generate_reports() {
  local stamp base txt json html
  stamp="$(date +%Y%m%d-%H%M%S)"
  base="$LG_OUTPUT_DIR/linuxguard-$stamp"
  txt="$base.txt"; json="$base.json"; html="$base.html"
  {
    echo "MAKIBA LinuxGuard $LG_VERSION"
    echo "Generated: $(date -Is 2>/dev/null || date)"
    echo "Host: $(hostname 2>/dev/null || echo unknown)"
    echo "OS: $LG_OS_NAME"
    echo "Kernel: $(uname -r 2>/dev/null || echo unknown)"
    echo
    printf '%-12s %-10s %-30s %-12s\n' ID SEVERITY TITLE MODULE
    local f
    for f in "${LG_FINDINGS[@]}"; do
      IFS='|' read -r id severity title module evidence recommendation <<<"$f"
      printf '%-12s %-10s %-30s %-12s\n' "$id" "$severity" "$title" "$module"
      printf '  Evidence: %s\n  Recommendation: %s\n' "$evidence" "$recommendation"
    done
  } > "$txt"
  {
    printf '{\n  "tool": "MAKIBA LinuxGuard",\n  "version": "%s",\n' "$LG_VERSION"
    printf '  "generated": "%s",\n' "$(date -Is 2>/dev/null || date)"
    printf '  "host": "%s",\n' "$(hostname 2>/dev/null | sed 's/\\/\\\\/g;s/"/\\"/g' || echo unknown)"
    printf '  "os": "%s",\n' "$(printf '%s' "$LG_OS_NAME" | sed 's/\\/\\\\/g;s/"/\\"/g')"
    printf '  "findings": ['
    local first=1 f
    for f in "${LG_FINDINGS[@]}"; do
      IFS='|' read -r id severity title module evidence recommendation <<<"$f"
      ((first)) || printf ','
      first=0
      printf '\n    {"id":"%s","severity":"%s","title":"%s","module":"%s","evidence":"%s","recommendation":"%s"}' \
        "$(lg_json_escape "$id")" "$(lg_json_escape "$severity")" "$(lg_json_escape "$title")" \
        "$(lg_json_escape "$module")" "$(lg_json_escape "$evidence")" "$(lg_json_escape "$recommendation")"
    done
    printf '\n  ]\n}\n'
  } > "$json"
  {
    cat <<'HTML'
<!doctype html><html lang="en"><head><meta charset="utf-8"><meta name="viewport" content="width=device-width,initial-scale=1">
<title>MAKIBA LinuxGuard Report</title><style>
body{font:15px system-ui,sans-serif;background:#101114;color:#eee;margin:0;padding:32px}
main{max-width:1050px;margin:auto}h1{color:#e45b5b}.meta,.finding{background:#1b1d22;border:1px solid #34363d;border-radius:10px;padding:16px;margin:12px 0}
.sev{font-weight:700;color:#f0bd67}.muted{color:#aaa}code{color:#f1a0a0}
</style></head><body><main>
HTML
    printf '<h1>MAKIBA LinuxGuard</h1><div class="meta"><b>Host:</b> %s<br><b>OS:</b> %s<br><b>Generated:</b> %s<br><b>Version:</b> %s</div>\n' \
      "$(lg_html_escape "$(hostname 2>/dev/null || echo unknown)")" "$(lg_html_escape "$LG_OS_NAME")" "$(date -Is 2>/dev/null || date)" "$LG_VERSION"
    local f
    for f in "${LG_FINDINGS[@]}"; do
      IFS='|' read -r id severity title module evidence recommendation <<<"$f"
      printf '<section class="finding"><div class="sev">%s · %s</div><h3>%s</h3><p class="muted">Module: %s</p><p><b>Evidence:</b> %s</p><p><b>Recommendation:</b> %s</p></section>\n' \
        "$(lg_html_escape "$severity")" "$(lg_html_escape "$id")" "$(lg_html_escape "$title")" \
        "$(lg_html_escape "$module")" "$(lg_html_escape "$evidence")" "$(lg_html_escape "$recommendation")"
    done
    echo '</main></body></html>'
  } > "$html"
  lg_ok "Reports generated:"
  printf '  TXT:  %s\n  JSON: %s\n  HTML: %s\n' "$txt" "$json" "$html"
}
lg_json_escape() {
  local s="$1"
  s="${s//\\/\\\\}"; s="${s//\"/\\\"}"; s="${s//$'\n'/\\n}"; s="${s//$'\r'/\\r}"; s="${s//$'\t'/\\t}"
  printf '%s' "$s"
}
lg_html_escape() {
  local s="$1"
  s="${s//&/&amp;}"; s="${s//</&lt;}"; s="${s//>/&gt;}"; s="${s//\"/&quot;}"; s="${s//\'/&#39;}"
  printf '%s' "$s"
}
