#!/usr/bin/env bash
lg_integrity_create() {
  if (($# == 0)); then lg_warn "Provide at least one path."; return 2; fi
  local baseline="$LG_DATA_DIR/baselines/$(date +%Y%m%d-%H%M%S).sha256"
  : > "$baseline"
  local path
  for path in "$@"; do
    if [[ -f "$path" ]]; then
      if lg_have sha256sum; then sha256sum -- "$path" >> "$baseline"
      elif lg_have shasum; then shasum -a 256 -- "$path" >> "$baseline"
      else lg_error "No SHA-256 utility found."; return 1; fi
    elif [[ -d "$path" ]]; then
      while IFS= read -r -d '' f; do
        if lg_have sha256sum; then sha256sum -- "$f" >> "$baseline"
        else shasum -a 256 -- "$f" >> "$baseline"; fi
      done < <(find "$path" -type f -readable -print0 2>/dev/null)
    else lg_warn "Skipping missing or inaccessible path: $path"; fi
  done
  lg_ok "Integrity baseline created: $baseline"
}
lg_integrity_verify() {
  local baseline
  baseline="$(find "$LG_DATA_DIR/baselines" -maxdepth 1 -type f -name '*.sha256' -printf '%T@ %p\n' 2>/dev/null | sort -nr | head -n1 | cut -d' ' -f2-)"
  if [[ -z "$baseline" || ! -r "$baseline" ]]; then lg_warn "No baseline found. Create one first."; return 1; fi
  lg_info "Verifying baseline: $baseline"
  if lg_have sha256sum; then sha256sum --check "$baseline" || true
  elif lg_have shasum; then
    while read -r hash file; do
      actual="$(shasum -a 256 -- "$file" 2>/dev/null | awk '{print $1}')"
      [[ "$actual" == "$hash" ]] && printf 'OK %s\n' "$file" || printf 'CHANGED/MISSING %s\n' "$file"
    done < "$baseline"
  fi
}
