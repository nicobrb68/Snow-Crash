# level09 — hardcoded token in a readable binary (+ byte-by-byte oracle)

## Flag
s19q3m3u4toaequegh8ahpicel

## Context
- /opt/snowcrash/level09/da5id is a SUID flag09 binary: "Usage: da5id <token>".
- On the correct token it reads /home/flag09/.flag and prints it.
- No source provided -> analyze the binary with strings.

## Walkthrough
strings /opt/snowcrash/level09/da5id
# reveals a hardcoded value: Iheartpwnage
# (plus telling messages: "checking byte %d", "rejected at byte %u fp=%08x")

/opt/snowcrash/level09/da5id Iheartpwnage
# -> TOKEN ACCEPTED. Flag: s19q3m3u4toaequegh8ahpicel

ssh level10@localhost -p 4242

## Notes
- There is a format/policy pre-check; only tokens passing it reach the per-byte
  comparison (observed: only correct prefixes got to "checking byte N").
- The real token "Iheartpwnage" was hardcoded and recovered with strings.
- Even without it, the validator leaks progress ("rejected at byte N"), enabling a
  byte-at-a-time oracle: brute-force one byte at a time (256 * length) instead of
  the whole keyspace.

## Security lesson
Never hardcode a secret/token in a binary (strings reveals it). And never leak how
far an input matched: per-byte feedback turns an infeasible brute force into a
linear one (classic timing/oracle weakness).
