# Memory audit

## RAM

44/128 bytes allocated on main.

Candidate free ranges:
- $9A-$9B
- $9F-A5
- $BE-$BF
- $C9-$DF

$E0-$FF: provisional stack reservation.
Title and action themes share RAM.

## ROM

| Bank | Free bytes |
|------|------------|
| 0 | 2703 |
| 1 | 3840 |
| 2 | 2041 |
| 3 | 3840 |
| 4 | 3840 |
| 5 | 3840 |
| 6 | 3840 |
| 7 | 3087 |
Total free: 27031 bytes (82.5%).

## Audit
```shell

dasm main.asm -f3 -ogame.bin -lgame.lst -sgame.sym
rg -i '^\S+\s+00[89a-f][0-9a-f]\s' game.sym
rg -n 'ds\s+music_init-\*' game.lst
```

Runtime stack and ROM breakdowm: pending
Rosetta monitor validation.
