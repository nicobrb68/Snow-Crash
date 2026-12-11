# level09 — hardcoded token in a readable binary (+ a byte-by-byte oracle)

## Flag
s19q3m3u4toaequegh8ahpicel

## TL;DR
`da5id` is a SUID-flag09 binary: given the correct token it prints
`/home/flag09/.flag`. No source is provided, but the token is **hardcoded in
plaintext** inside the binary — `strings` reveals it (`Iheartpwnage`). The binary
also leaks how far your input matched (an oracle), but the hardcoded string is the
clean solution.

## Recon — inspect the binary
```sh
ls -la /opt/snowcrash/level09/da5id        # SUID flag09
/opt/snowcrash/level09/da5id               # Usage: da5id <token>
strings /opt/snowcrash/level09/da5id       # dump printable strings
```
Among the strings:
- `Iheartpwnage` — a suspiciously password-like literal.
- `checking byte %d`, `rejected at byte %u fp=%08x` — debug messages that hint at
  a per-byte comparison with positional feedback.

## The vulnerability
The accepted token is **embedded in the binary as plaintext**. Since the file is
readable, `strings` recovers it directly — no need to run or brute-force anything.
(Secondary weakness: the per-byte "rejected at byte N" message is an oracle that
leaks how many leading bytes matched.)

## Exploit
```sh
/opt/snowcrash/level09/da5id Iheartpwnage
# -> TOKEN ACCEPTED. Flag: s19q3m3u4toaequegh8ahpicel
```
```sh
ssh level10@localhost -p 4242
```

## Why it works
The program compares the argument to a literal compiled into its data section.
`strings` lists that literal; passing it makes the comparison succeed, and the
SUID binary (running as flag09) reads and prints flag09's flag.

## On the byte-by-byte oracle (be ready to discuss)
The debug messages suggest a timing/oracle attack (reveal one byte at a time by
watching how far the match got). In practice it does **not** give a clean full
break here:
- There is a policy pre-check on the first ~4 bytes, validated **as a block with
  no positional feedback** — only correct 4-byte prefixes ever reach
  `checking byte N`.
- The per-byte leak (`rejected at byte N`) only helps **after** that prefix, so it
  can't peel off the first bytes. The oracle alone isn't a practical full break.

So the intended, reliable path is reading the hardcoded token via `strings`.

## Likely defense questions
- **How did you find the token among all the strings?** It's a human-readable,
  password-shaped literal; the debug messages (`checking byte`, `rejected at
  byte`) confirm the program compares input to a stored token.
- **Is the oracle exploitable?** Only partially — the first ~4 bytes are gated as
  a block with no positional feedback, so the per-byte leak can't recover them.
  That's why `strings` is the clean solution.
- **Why does passing the token read the flag?** `da5id` is SUID flag09; on a
  correct token it reads `/home/flag09/.flag` with flag09's privileges.

## Security lesson & fix
Never hardcode a secret/token in a binary — `strings`, `objdump`, or a debugger
reveal it. And never leak **how far** an input matched: per-byte feedback turns an
infeasible brute force into a linear one (a classic timing/oracle weakness).
Compare secrets in constant time and keep them out of the artifact.
