#!/usr/bin/env bash

ROOT_DIR="$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")/.." && pwd)"
CONFIG_FILE="${LINUXGUARD_CONFIG:-$ROOT_DIR/config/config.conf}"

if [[ ! -f "$CONFIG_FILE" ]]; then
  echo "Configuration file not found: $CONFIG_FILE" >&2
  exit 1
fi

# shellcheck disable=SC1090
source "$CONFIG_FILE"

: "${CPU_WARNING:=80}" "${CPU_CRITICAL:=95}"
: "${MEMORY_WARNING:=85}" "${MEMORY_CRITICAL:=95}"
: "${DISK_WARNING:=85}" "${DISK_CRITICAL:=95}"
: "${WATCH_INTERVAL:=60}" "${TOP_PROCESSES:=10}"
: "${LOG_FILE:=logs/app.log}" "${METRICS_FILE:=data/metrics.csv}"
: "${INCIDENT_FILE:=logs/incidents.log}" "${APP_LOG_FILE:=logs/linuxguard.log}"
: "${REPORT_DIR:=reports}"

resolve_path() {
  local value="$1"
  if [[ "$value" = /* ]]; then printf '%s\n' "$value"; else printf '%s/%s\n' "$ROOT_DIR" "$value"; fi
}

LOG_FILE="$(resolve_path "$LOG_FILE")"
METRICS_FILE="$(resolve_path "$METRICS_FILE")"
INCIDENT_FILE="$(resolve_path "$INCIDENT_FILE")"
APP_LOG_FILE="$(resolve_path "$APP_LOG_FILE")"
REPORT_DIR="$(resolve_path "$REPORT_DIR")"

mkdir -p "$(dirname "$METRICS_FILE")" "$(dirname "$INCIDENT_FILE")" \
  "$(dirname "$APP_LOG_FILE")" "$REPORT_DIR" "$ROOT_DIR/logs" "$ROOT_DIR/data"

timestamp() { date '+%Y-%m-%d %H:%M:%S'; }
log_info() { printf '[%s] [INFO] %s\n' "$(timestamp)" "$*" | tee -a "$APP_LOG_FILE"; }
log_error() { printf '[%s] [ERROR] %s\n' "$(timestamp)" "$*" | tee -a "$APP_LOG_FILE" >&2; }

is_uint() { [[ "${1:-}" =~ ^[0-9]+$ ]]; }

validate_config() {
  local key value
  for key in CPU_WARNING CPU_CRITICAL MEMORY_WARNING MEMORY_CRITICAL DISK_WARNING DISK_CRITICAL WATCH_INTERVAL TOP_PROCESSES; do
    value="${!key}"
    if ! is_uint "$value"; then
      log_error "Invalid numeric configuration: $key=$value"
      return 1
    fi
  done
  for key in CPU_WARNING CPU_CRITICAL MEMORY_WARNING MEMORY_CRITICAL DISK_WARNING DISK_CRITICAL; do
    value="${!key}"
    if (( value > 100 )); then log_error "$key must be between 0 and 100"; return 1; fi
  done
  if (( WATCH_INTERVAL < 5 )); then log_error "WATCH_INTERVAL must be at least 5 seconds"; return 1; fi
  if (( TOP_PROCESSES < 1 )); then log_error "TOP_PROCESSES must be at least 1"; return 1; fi
}
validate_config
