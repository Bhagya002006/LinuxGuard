#!/usr/bin/env bash

print_resource_details() {
  echo "============= CPU ============="
  print_cpu_details
  echo
  echo "============= MEMORY =========="
  print_memory_details
  echo
  echo "============= DISK ============"
  print_disk_details
  echo
  echo "============= PROCESSES ======="
  print_process_summary
}

generate_report() {
  local report_file
  report_file="$REPORT_DIR/health_report_$(date '+%Y%m%d_%H%M%S').txt"
  local cpu mem disk status
  cpu="$(cpu_usage)"
  mem="$(memory_usage)"
  disk="$(disk_usage)"
  status="HEALTHY"
  if (( cpu >= CPU_CRITICAL || mem >= MEMORY_CRITICAL || disk >= DISK_CRITICAL )); then
    status="CRITICAL"
  elif (( cpu >= CPU_WARNING || mem >= MEMORY_WARNING || disk >= DISK_WARNING )); then
    status="WARNING"
  fi

  {
    echo "LINUXGUARD SYSTEM HEALTH REPORT"
    echo "Generated: $(timestamp)"
    echo "Hostname: $(hostname)"
    echo "Kernel: $(uname -r)"
    echo "Overall status: $status"
    echo
    echo "RESOURCE SUMMARY"
    printf 'CPU usage: %s%%\nMemory usage: %s%%\nDisk usage (/): %s%%\n' "$cpu" "$mem" "$disk"
    echo
    echo "UPTIME"
    uptime
    echo
    echo "TOP PROCESSES"
    ps -eo pid,comm,%cpu,%mem --sort=-%cpu | head -n "$((TOP_PROCESSES+1))"
    echo
    echo "RECENT INCIDENTS"
    if [[ -s "$INCIDENT_FILE" ]]; then tail -n 20 "$INCIDENT_FILE"; else echo "No incidents recorded."; fi
    echo
    echo "RECENT METRICS"
    if [[ -s "$METRICS_FILE" ]]; then tail -n 10 "$METRICS_FILE"; else echo "No metric history recorded."; fi
  } > "$report_file"

  echo "Report generated: $report_file"
  cat "$report_file"
}
