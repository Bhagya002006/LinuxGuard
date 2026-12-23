#!/usr/bin/env bash

cpu_usage() {
  # Calculate CPU utilization from the aggregate /proc/stat counters.
  local idle1 total1 idle2 total2
  read -r idle1 total1 < <(awk '/^cpu / {idle=$5+$6; total=0; for(i=2;i<=NF;i++) total+=$i; print idle, total}' /proc/stat)
  sleep 1
  read -r idle2 total2 < <(awk '/^cpu / {idle=$5+$6; total=0; for(i=2;i<=NF;i++) total+=$i; print idle, total}' /proc/stat)
  local total_delta=$((total2-total1)) idle_delta=$((idle2-idle1))
  if (( total_delta <= 0 )); then echo 0; else echo $(( (100*(total_delta-idle_delta))/total_delta )); fi
}

print_cpu_details() {
  echo "CPU model: $(awk -F: '/model name/ {gsub(/^[ \t]+/,"",$2); print $2; exit}' /proc/cpuinfo 2>/dev/null || echo Unknown)"
  echo "CPU usage: $(cpu_usage)%"
  echo "Load average: $(awk '{print $1, $2, $3}' /proc/loadavg)"
}
