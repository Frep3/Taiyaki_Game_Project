#!/usr/bin/env bash
set -e

cd "$(dirname "$0")"
export PATH="/opt/homebrew/bin:/usr/local/bin:$HOME/.local/bin:$PATH"

if ! command -v dasm > /dev/null 2>&1; then
  echo "Error: DASM is not installed ( or you're on windows :) )"
  exit 1
fi

dasm main.asm -f3 -ogame.bin -lgame.lst
