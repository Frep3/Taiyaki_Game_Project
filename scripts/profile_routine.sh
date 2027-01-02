#!/usr/bin/env bash

set -euo pipefail

if [ "$#" -lt 3 ]; then
    echo "Usage: $0 <symbols> <trace> <routine> ..."
    exit 1
fi

symbols="$1"
trace="$2"

shift 2

for routine in "$@"; do

  entry=$(awk -v name="$routine" \
      '$1 == name {print $2; exit}' "$symbols")

  if [ -z "$entry" ]; then
      echo "[FAIL] Symbol not found: $routine"
      exit 1
  fi

  echo
  echo "Profiling $routine..."

  awk -v entry="$entry" '

  $1 ~ /^[0-9A-Fa-f]+$/ {

      for (i = 1; i < NF; i++) {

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

          total += elapsed

          if (count == 1 || elapsed < min)
              min = elapsed

          if (elapsed > max)
              max = elapsed

          printf "Call %d: %d cycles\n", count, elapsed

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

      if (count == 0 || active) {
          print "[FAIL] Missing or incomplete calls"
          exit 1
      }

      printf "Calls: %d\n", count
      printf "Minimum: %d cycles\n", min
      printf "Average: %.2f cycles\n", total / count
      print "Maximum: %d cycles\n", max
  }

  ' "$trace"

done
