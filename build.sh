#!/usr/bin/env bash
set -e

cd "$(dirname "$0")"

"$HOME/.local/bin/dasm" main.asm -f3 -ogame.bin -lgame.lst
