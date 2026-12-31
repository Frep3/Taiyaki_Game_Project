function hex (s, n, i, digit) {
  s = toupper(s)
  n = 0

  for (i = 1; i <= length(s); i++) {
    digit = index("0123456789ABCDEF", \
                  substr(s, i, 1)) - 1
    n = n * 16 + digit
  }

  return n
}

/warning:.*scanlines/ {
  warnings++
  next
}

$1 ~ /^[0-9A-Fa-f]+$/ {
  for (i = 1; i < NF; i++) {
    if ($i == "line")
      line = $ (i + 1)

    if ($i == "cycle")
      cycle = $(i + 1)

    if ($i == "bank")
      bank = $(i + 1)

    if ($i ~ /^SP=/)
      sp = hex(substr($i, 4))
  }

  time = line * 76 + cycle
  pc = hex($1)

  if (active) {
    if (sp < min_sp)
      min_sp = sp

    if (bank == 7 && pc == return_pc) {
      elapsed = time - start_time
      stack = start_sp - min_sp

      if (count == 0 || elapsed < min_cycles)
        min_cycles = elapsed

      if (elapsed > max_cycles)
        max_cycles = elapsed

      if (stack > max_stack)
        max_stack = stack

      total += elapsed

      count++
      active = 0
    }
  }

  if (!active && bank == 7 &&
      $2 == "JSR" &&
      toupper($3) == ("$" toupper(gateway))) {

      start_time = time
      start_sp = sp
      min_sp = sp
      return_pc = pc + 3
      active = 1

  }
}

END {
  if (count == 0) {
    print "No completed audio calls found."
    exit 1
  }

  printf "Audio calls:       %d\n", count
  printf "Minimun cycles:    %d\n", min_cycles
  printf "Average cycles:    %.2f\n", total / count
  printf "Maximum cycles:    %d\n", max_cycles
  printf "Extra stack bytes: %d\n", max_stack
  printf "Scanline warnings: %d\n", warnings

  printf "Remaining budget:  %d cycles\n", \
          2112 - max_cycles
}
