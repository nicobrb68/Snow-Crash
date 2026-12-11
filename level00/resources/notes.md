# level00 — flag hardcoded in a group-readable binary

## Flag
f2av5il02puano7naaf6adaf3a

## TL;DR
`/opt/snowcrash/level00/hiro` is SUID flag00 but **group-readable by level00**.
The flag is stored in **plaintext inside the binary**, so `strings` recovers it
without ever running the program. The fake restricted shell it spawns is a decoy.

## Recon — find what flag00 owns
```sh
id                                        # who am I, which groups
find / -user flag00 2>/dev/null           # files owned by flag00  -> /opt/snowcrash/level00/hiro
find / -perm -4000 2>/dev/null            # SUID binaries          -> hiro appears here too
```
`hiro` shows up in **both** lists → it's a SUID binary owned by flag00, the obvious
target. Inspect it:
```sh
ls -la /opt/snowcrash/level00/hiro
# -rwsr-x--- 1 flag00 level00 ... hiro
file /opt/snowcrash/level00/hiro
# ELF ... executable
```

## The vulnerability
Permissions `-rwsr-x--- flag00 level00`:
- owner `flag00`: read/write/execute (and the `s` = SUID → runs *as* flag00)
- group `level00`: **read + execute**

So we (group level00) can **read the raw bytes** of the binary. Anything stored as
plaintext inside it — including a secret — is exposed. Here the flag sits in a
`.flag_data` section. Running `hiro` just drops a locked-down fake shell (a decoy
to make you think the flag must be unlocked at runtime); you never need to run it.

## Exploit
```sh
strings /opt/snowcrash/level00/hiro
# ... scan the output ...
# -> f2av5il02puano7naaf6adaf3a
```
Narrow it if the output is noisy:
```sh
strings /opt/snowcrash/level00/hiro | grep -E '^[a-z0-9]{20,}$'
```
Use the flag as the SSH password for the next account:
```sh
ssh level01@localhost -p 4242
# Password: f2av5il02puano7naaf6adaf3a
```

## Why it works
`strings` dumps every printable run of bytes in the file. Because the flag is
stored literally (not encrypted, not computed), and the file is readable by our
group, the secret is right there in the static data — no execution, no SUID abuse
needed. A binary is **not** a black box: readable code and data can always be read.

## Likely defense questions
- **What does the SUID bit (`s`) do here?** It makes the program run as its owner
  (flag00). It would matter if we had to *trick the running program* into reading
  the flag — but we don't, because we can read the file directly.
- **Why not just run `hiro`?** It only spawns a restricted decoy shell. The flag
  never needs the program to run; it's static data inside the file.
- **Why `strings` and not a debugger?** `strings` is the fastest way to surface
  plaintext. `objdump -s -j .flag_data hiro` or `xxd` would show the same bytes.

## Security lesson & fix
Never store a secret in plaintext inside a binary, especially one readable by
other users. Secrets belong outside the artifact (a file readable only by the
owning account, an env var injected at runtime, a secrets manager). And remember
a binary is not obfuscation: `strings`, `objdump`, and a debugger read it freely.
