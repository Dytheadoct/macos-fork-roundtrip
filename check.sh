#!/bin/bash
set -euo pipefail
cd "$(dirname "$0")"
work=$(mktemp -d)
trap 'rm -rf "$work"' EXIT
sw_vers
uname -m
file north-export
echo 'bb66d2bbae770c01e076d1ad53431a58fb82722d39325a6d3480a5402dd2d3d0  north-export' | shasum -a 256 -c -
ditto -x -k --rsrc sample.zip "$work"
volumes=("$work"/NORTH-17/*.nvol)
test "${#volumes[@]}" -eq 16
for f in "${volumes[@]}"; do
  bytes=$(wc -c < "$f/..namedfork/rsrc")
  test "$bytes" -gt 0
done
./north-export "$work/NORTH-17" "$work/export"
manifest="$PWD/expected.sha256"
cd "$work/export"
test "$(find . -type f | wc -l)" -eq 641
shasum -a 256 -c "$manifest" > "$work/summary"
echo 'Verified 16 resource forks and 641 output files.'
