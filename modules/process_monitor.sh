#!/usr/bin/env bash

show_top_processes() {
  echo "Top processes by CPU and memory:"
  ps -eo pid,ppid,comm,%cpu,%mem,stat --sort=-%cpu | head -n "$((TOP_PROCESSES+1))" |
    awk 'BEGIN {printf "%-8s %-8s %-22s %-8s %-8s %s\n","PID","PPID","COMMAND","CPU%","MEM%","STATE"}
         NR>1 {printf "%-8s %-8s %-22.22s %-8s %-8s %s\n",$1,$2,$3,$4,$5,$6}'
}

print_process_summary() {
  printf 'Running processes: '
  ps -e --no-headers | wc -l
  printf 'Top CPU processes:\n'
  ps -eo pid,comm,%cpu --sort=-%cpu | head -n 6
}
