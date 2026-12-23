#!/usr/bin/env bash

memory_usage() {
  awk '/MemTotal:/ {total=$2} /MemAvailable:/ {available=$2} END {
    if (total > 0) printf "%d\n", ((total-available)*100)/total;
    else print 0
  }' /proc/meminfo
}

print_memory_details() {
  awk '
    /MemTotal:/ {total=$2}
    /MemAvailable:/ {available=$2}
    END {
      used=total-available
      printf "Total RAM:     %.2f GiB\n", total/1048576
      printf "Used RAM:      %.2f GiB\n", used/1048576
      printf "Available RAM: %.2f GiB\n", available/1048576
      if (total>0) printf "RAM usage:     %.0f%%\n", used*100/total
    }' /proc/meminfo
}
