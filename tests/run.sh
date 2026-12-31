#!/usr/bin/env bash

set -euo pipefail

cd "$(dirname "$0")"

build_dir=$(mktemp -d)
trap 'rm -rf "$build_dir"' EXIT

echo "Building collision tests..."

"${CC:-clang}" \
    -std=c99 \
    -Wall \
    -Wextra \
    -Werror \
    test_collision.c \
    -o "$build_dir/test_collision"

echo "Running collision tests..."

"$build_dir/test_collision"

echo "All tests passed."
