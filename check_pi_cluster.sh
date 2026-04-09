#!/usr/bin/env bash

set -u

PIS=(
  10.0.0.114
  10.0.0.116
  10.0.0.124
  10.0.0.144
  10.0.0.172
  10.0.0.175
  10.0.0.180
  10.0.0.187
  10.0.0.191
  10.0.0.192
)

PING_COUNT="${PING_COUNT:-1}"
PING_WAIT="${PING_WAIT:-1}"
SSH_TIMEOUT="${SSH_TIMEOUT:-2}"

printf "%-15s %-8s %-22s\n" "IP" "PING" "SSH"
printf "%-15s %-8s %-22s\n" "---------------" "--------" "----------------------"

for ip in "${PIS[@]}"; do
  if ping -c "$PING_COUNT" -W "$PING_WAIT" "$ip" >/dev/null 2>&1; then
    ping_status="ok"
  else
    ping_status="fail"
  fi

  if timeout "$SSH_TIMEOUT" bash -lc "</dev/tcp/$ip/22" >/dev/null 2>&1; then
    ssh_status="open"
  else
    ssh_status="closed/filtered"
  fi

  printf "%-15s %-8s %-22s\n" "$ip" "$ping_status" "$ssh_status"
done
