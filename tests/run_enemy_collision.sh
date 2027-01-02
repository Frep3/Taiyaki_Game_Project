#!/usr/bin/env bash

set -euo pipefail

cd "$(git rev-parse --show-toplevel)"

# Create temporary build directory
build_dir=$(mktemp -d)
trap 'rm -rf "$build_dir"' EXIT

echo "Building enemy collision test ROM..."

dasm tests/test_enemy_collision.asm -f3 \
    -o"$build_dir/collision.bin" \
    -s"$build_dir/collision.sym"

# Build emulator
make -C vendor/Rosetta-6502

echo "Running enemy collision tests..."

./vendor/Rosetta-6502/main \
    --machine 2600 \
    --bin "$build_dir/collision.bin" \
    --mapper 4k \
    --frames 1 \
    --shot "$build_dir/frame.ppm" \
    --trace 3000 \
    --no-warnings \
    > "$build_dir/trace.log" 2>&1

# Extract test result addresses
pass_addr=$(awk '$1 == "test_pass" {print $2}' \
    "$build_dir/collision.sym")

fail_addr=$(awk '$1 == "test_fail" {print $2}' \
    "$build_dir/collision.sym")

# Validate symbols
if [ -z "$pass_addr" ] || [ -z "$fail_addr" ]; then
    echo "[FAIL] Missing test symbols"
    exit 1
fi

# Check failure marker
if grep -qi "^${fail_addr} " \
    "$build_dir/trace.log"; then

      echo "[FAIL] Player-enemy collision tests"

      grep -i -m 1 -B 10 \
          "^${fail_addr} " \
          "$build_dir/trace.log"

      exit 1
fi

# Check success marker
if grep -qi "^${pass_addr} " \
    "$build_dir/trace.log"; then

    echo "[PASS] Player-enemy collision tests (6502)"
else
    echo "[FAIL] No test result found"
    exit 1
fi
