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
- The real token "Iheartpwnage" is hardcoded in the binary and recovered with strings.
- There is a policy pre-check on the first ~4 bytes, validated as a block with NO
  positional feedback (observed: only correct 4-byte prefixes reach "checking byte N").
- The per-byte leak ("rejected at byte N") only helps AFTER that prefix, so it can't
  peel off the first bytes -> the oracle alone is not a practical full break here.
  The intended/clean solution is reading the hardcoded token via strings.

## Security lesson
Never hardcode a secret/token in a binary (strings reveals it). And never leak how
far an input matched: per-byte feedback turns an infeasible brute force into a
linear one (classic timing/oracle weakness).
