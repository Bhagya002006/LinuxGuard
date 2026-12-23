#!/usr/bin/env bash

record_alert() {
  local severity="$1" metric="$2" value="$3" threshold="$4"
  local message="[$(timestamp)] [$severity] $metric usage is ${value}% (threshold ${threshold}%)"
  echo "$message" | tee -a "$INCIDENT_FILE"
  log_info "$message"
}

evaluate_one_metric() {
  local metric="$1" value="$2" warning="$3" critical="$4"
  if (( value >= critical )); then
    record_alert CRITICAL "$metric" "$value" "$critical"
  elif (( value >= warning )); then
    record_alert WARNING "$metric" "$value" "$warning"
  fi
}

evaluate_metric_alerts() {
  local cpu="$1" mem="$2" disk="$3"
  evaluate_one_metric CPU "$cpu" "$CPU_WARNING" "$CPU_CRITICAL"
  evaluate_one_metric MEMORY "$mem" "$MEMORY_WARNING" "$MEMORY_CRITICAL"
  evaluate_one_metric DISK "$disk" "$DISK_WARNING" "$DISK_CRITICAL"
}

save_metric_snapshot() {
  local cpu="$1" mem="$2" disk="$3"
  if [[ ! -s "$METRICS_FILE" ]]; then
    echo "timestamp,cpu_percent,memory_percent,disk_percent" > "$METRICS_FILE"
  fi
  printf '"%s",%s,%s,%s\n' "$(timestamp)" "$cpu" "$mem" "$disk" >> "$METRICS_FILE"
}
