#!/usr/bin/env bash
set -Eeuo pipefail

ROOT_DIR="$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")" && pwd)"
source "$ROOT_DIR/lib/common.sh"
source "$ROOT_DIR/modules/cpu_monitor.sh"
source "$ROOT_DIR/modules/memory_monitor.sh"
source "$ROOT_DIR/modules/disk_monitor.sh"
source "$ROOT_DIR/modules/process_monitor.sh"
source "$ROOT_DIR/modules/log_analyzer.sh"
source "$ROOT_DIR/modules/alert_manager.sh"
source "$ROOT_DIR/modules/report_generator.sh"

usage() {
  cat <<'EOF'
LinuxGuard - Linux System Health & Incident Monitoring Platform

Usage:
  ./main.sh                 Open interactive menu
  ./main.sh monitor         Collect metrics, evaluate alerts, save snapshot
  ./main.sh monitor --watch Run monitoring repeatedly (uses WATCH_INTERVAL)
  ./main.sh report          Generate a system health report
  ./main.sh processes       Show top processes
  ./main.sh logs [FILE]     Analyze a log file
  ./main.sh status          Show current system health
  ./main.sh test            Run basic project tests
  ./main.sh help            Show this help
EOF
}

show_status() {
  local cpu mem disk overall
  cpu="$(cpu_usage)"
  mem="$(memory_usage)"
  disk="$(disk_usage)"
  overall="HEALTHY"
  (( cpu >= CPU_CRITICAL || mem >= MEMORY_CRITICAL || disk >= DISK_CRITICAL )) && overall="CRITICAL" ||
    { (( cpu >= CPU_WARNING || mem >= MEMORY_WARNING || disk >= DISK_WARNING )) && overall="WARNING"; }
  printf '\nLinuxGuard status: %s\nCPU: %s%% | Memory: %s%% | Disk: %s%%\n\n' "$overall" "$cpu" "$mem" "$disk"
}

run_monitor_once() {
  local cpu mem disk
  cpu="$(cpu_usage)"
  mem="$(memory_usage)"
  disk="$(disk_usage)"
  save_metric_snapshot "$cpu" "$mem" "$disk"
  evaluate_metric_alerts "$cpu" "$mem" "$disk"
  analyze_log_file "${1:-$LOG_FILE}" >/dev/null || true
  printf '[%s] CPU=%s%% RAM=%s%% Disk=%s%%\n' "$(timestamp)" "$cpu" "$mem" "$disk"
}

monitor_command() {
  if [[ "${1:-}" == "--watch" ]]; then
    log_info "Continuous monitoring started. Press Ctrl+C to stop."
    while true; do
      run_monitor_once
      sleep "$WATCH_INTERVAL"
    done
  else
    run_monitor_once
  fi
}

menu() {
  while true; do
    cat <<'EOF'
================ LINUXGUARD ================
1. System health overview
2. Show CPU, memory and disk details
3. Show top processes
4. Analyze a log file
5. Generate health report
6. Run one monitoring cycle
7. Run continuous monitoring
8. Exit
============================================
EOF
    read -r -p "Choose an option: " choice
    case "$choice" in
      1) show_status ;;
      2) print_resource_details ;;
      3) show_top_processes ;;
      4) read -r -p "Log file path [configured default]: " path; analyze_log_file "${path:-$LOG_FILE}" ;;
      5) generate_report ;;
      6) run_monitor_once ;;
      7) monitor_command --watch ;;
      8) echo "Goodbye."; return 0 ;;
      *) echo "Invalid option. Choose 1-8." ;;
    esac
    read -r -p "Press Enter to continue..." _
  done
}

command="${1:-menu}"
case "$command" in
  menu) menu ;;
  monitor) shift; monitor_command "${1:-}" ;;
  report) generate_report ;;
  processes) show_top_processes ;;
  logs) analyze_log_file "${2:-$LOG_FILE}" ;;
  status) show_status ;;
  test) "$ROOT_DIR/tests/run_tests.sh" ;;
  help|-h|--help) usage ;;
  *) echo "Unknown command: $command"; usage; exit 2 ;;
esac
