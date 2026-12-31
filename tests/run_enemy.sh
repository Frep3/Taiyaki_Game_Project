#!/usr/bin/env bash

set -euo pipefail

cd "$(git rev-parse --show-toplevel)"

build_dir=$(mktemp -d)
trap 'rm -rf "$build_dir"' EXIT

echo "Building enemy test ROM..."


dasm tests/test_enemy.asm -f3 \
    -o"$build_dir/enemy.bin" \
    -s"$build_dir/enemy.sym"

make -C vendor/Rosetta-6502

echo "Running enemy tests..."

./vendor/Rosetta-6502/main \
    --machine 2600 \
    --bin "$build_dir/enemy.bin" \
    --mapper 4k \
    --frames 1 \
    --shot "$build_dir/frame.ppm" \
    --trace 3000 \
    --no-warnings > "$build_dir/trace.log" 2>&1

pass_addr=$(awk '$1 == "test_pass" {print $2}' \
    "$build_dir/enemy.sym")

fail_addr=$(awk '$1 == "test_fail" {print $2}' \
    "$build_dir/enemy.sym")

if grep -qi "^$fail_addr " "$build_dir/trace.log"; then
  echo "[FAIL] Enemy patrol tests"
  exit 1
fi

if grep -qi "^$pass_addr " "$build_dir/trace.log"; then
  echo "[PASS] Enemy patrol tests (6502)"
else
  echo "[FAIL] No test result found"
  exit 1
fi

entry=$(awk '$1 == "enemy_update" {print $2}' \
    "$build_dir/enemy.sym")

echo
echo "Enemy cycle profiling..."

awk -v entry="$entry" '
$1 ~ /^[0-9A-Fa-f]+$/ {
    for (i = 1; i <= NF; i++) {
        if ($i == "line")
            line = $(i + 1)

        if ($i == "cycle")
            cycle = $(i + 1)

        if ($i ~ /^SP=/)
            sp = $i
    }

    time = line * 76 + cycle

    if (active && sp == start_sp) {
        elapsed = time - start_time
        count++

        printf "Update %d: %d cycles\n", count, elapsed

        if (elapsed > max)
            max = elapsed

        active = 0
    }

    if (!active && $2 == "JSR" &&
        toupper($3) == ("$" toupper(entry))) {

        start_time = time
        start_sp = sp
        active = 1
    }
}
END {
    if (count == 0)
        exit 1

    printf "Maximum cycles: %d\n", max
}
' "$build_dir/trace.log"
