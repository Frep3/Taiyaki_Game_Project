#!/usr/bin/env bash
set -e

cd "$(dirname "$0")"

ROM="${1:?Usage: ./run.sh <binary>}"
LISTING="${ROM%.*}.lst"

make -C vendor/Rosetta-6502

exec ./vendor/Rosetta-6502/main \
    --machine 2600 \
    --bin "$ROM" \
    --listing "$LISTING" \
    --video \
    --monitor \
    --mapper f4 \
    --watch
