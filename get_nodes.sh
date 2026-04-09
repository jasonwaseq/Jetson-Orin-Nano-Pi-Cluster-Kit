#!/bin/bash

INTERFACE=enP8p1s0
OUTPUT=nodes.txt

sudo arp-scan --interface=$INTERFACE --localnet \
| awk '/^10\.0\.0\./ {print $1}' \
> $OUTPUT

echo "Saved IPs to $OUTPUT"
