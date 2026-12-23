#!/usr/bin/env bash
set -Eeuo pipefail
ROOT_DIR="$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")/.." && pwd)"
MAIN="$ROOT_DIR/main.sh"
MARKER="# LINUXGUARD_MONITOR"

if ! command -v crontab >/dev/null 2>&1; then
  echo "crontab is not installed. Install cron/cronie first." >&2
  exit 1
fi

existing="$(crontab -l 2>/dev/null || true)"
if grep -Fq "$MARKER" <<< "$existing"; then
  echo "A LinuxGuard cron entry already exists. Remove it manually with: crontab -e"
  exit 0
fi

# Runs one monitoring cycle every five minutes.
{
  printf '%s\n' "$existing"
  printf '*/5 * * * * /bin/bash "%s" monitor >> "%s/logs/cron.log" 2>&1 %s\n' "$MAIN" "$ROOT_DIR" "$MARKER"
} | crontab -

echo "LinuxGuard scheduled every 5 minutes."
echo "View scheduled jobs with: crontab -l"
