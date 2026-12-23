#!/usr/bin/env bash
set -Eeuo pipefail
existing="$(crontab -l 2>/dev/null || true)"
filtered="$(grep -v '# LINUXGUARD_MONITOR' <<< "$existing" || true)"
printf '%s\n' "$filtered" | crontab -
echo "LinuxGuard cron entry removed (other cron entries preserved)."
