#!/usr/bin/env bash

set -euo pipefail

cd "$(dirname "${BASH_SOURCE[0]}")/.."

frames="${1:-60}"
trace_limit=$((frames * 12000 + 20000))

temp_dir=$(mktemp -d)
trap 'rm -rf "$temp_dir"' EXIT

echo "Building game and emulator..."

./build.sh
addr=$(awk '$1 == "music_play"{print $2}' game.sym)

make -C vendor/Rosetta-6502

echo "Profiling audio for $frames frames..."
echo

./vendor/Rosetta-6502/main \
    --machine 2600 \
    --bin game.bin \
    --mapper f4 \
    --frames "$frames" \
    --trace "$trace_limit" \
    --shot "$temp_dir/frame.ppm" \
    2>&1 | awk -v gateway="$addr" -f scripts/profile_audio.awk
