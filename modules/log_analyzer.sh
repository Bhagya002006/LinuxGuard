#!/usr/bin/env bash

detect_default_log() {
  if [[ -r /var/log/syslog ]]; then echo /var/log/syslog
  elif [[ -r /var/log/messages ]]; then echo /var/log/messages
  else echo "$LOG_FILE"
  fi
}

analyze_log_file() {
  local file="${1:-$(detect_default_log)}"
  if [[ ! -f "$file" ]]; then
    log_error "Log file does not exist: $file"
    return 1
  fi
  if [[ ! -r "$file" ]]; then
    log_error "Log file is not readable: $file (try an accessible log or appropriate permissions)"
    return 1
  fi

  local total errors warnings critical
  total="$(wc -l < "$file")"
  errors="$(grep -Eic 'error|failed|failure' "$file" || true)"
  warnings="$(grep -Eic 'warn|warning' "$file" || true)"
  critical="$(grep -Eic 'critical|emergency|fatal|panic' "$file" || true)"

  echo "============= LOG ANALYSIS ============="
  echo "File: $file"
  echo "Total lines: $total"
  echo "Errors/failures: $errors"
  echo "Warnings: $warnings"
  echo "Critical entries: $critical"
  echo
  echo "Recent matching entries:"
  grep -Ein 'error|failed|failure|warn|critical|emergency|fatal|panic' "$file" | tail -n 10 || true

  if (( errors + critical > 0 )); then
    printf '[%s] LOG findings: errors=%s warnings=%s critical=%s file=%s\n' \
      "$(timestamp)" "$errors" "$warnings" "$critical" "$file" >> "$INCIDENT_FILE"
  fi
}
