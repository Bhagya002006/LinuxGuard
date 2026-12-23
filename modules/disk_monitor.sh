#!/usr/bin/env bash

disk_usage() {
  local mountpoint="${1:-/}"
  df -P "$mountpoint" 2>/dev/null | awk 'NR==2 {gsub(/%/,"",$5); print $5}'
}

print_disk_details() {
  echo "Disk usage:"
  df -hP
}
