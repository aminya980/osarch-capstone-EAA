#!/usr/bin/env bash
set -euo pipefail
export LC_ALL=C

host=$(hostname)
os=$(. /etc/os-release && echo "$PRETTY_NAME")
cpu=$(lscpu | sed -n 's/^Model name: *//p' | head -n 1)
ram=$(awk '/MemTotal/ {printf "%.0f", $2/1048576}' /proc/meminfo)
total=$(df -k / | awk 'NR==2 {printf "%.0f", $2/1048576}')
free=$(df -k / | awk 'NR==2 {printf "%.0f", $4/1048576}')
now=$(date '+%Y-%m-%d %H:%M')

printf '"%s","%s","%s","%s","%s","%s","%s"\n' "$host" "$os" "$cpu" "$ram" "$total" "$free" "$now"
