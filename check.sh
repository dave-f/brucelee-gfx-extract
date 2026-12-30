#!/bin/sh
# Assemble bruce1.6502 with baron and check it matches the original
cd "$(dirname "$0")" || exit 1
tmp=$(mktemp -d) || exit 1
trap 'rm -rf "$tmp"' EXIT
baron -p "$tmp" bruce1.6502 || exit 1
cmp "$tmp/BRUCE1" org/BRUCE1 && echo "bruce1.6502 matches org/BRUCE1"
