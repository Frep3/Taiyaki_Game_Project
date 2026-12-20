#!/usr/bin/env bash
set -e

cd "$(dirname "$0")"

make -C vendor/Rosetta-6502

exec ./vendor/Rosetta-6502/main \
    --machine 2600 \
    --bin "${1:?Usage: ./run.sh <binary>}" \
    --video \
    --watch
