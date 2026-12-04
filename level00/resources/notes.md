# level00 — flag hardcoded in a readable binary

## Flag
f2av5il02puano7naaf6adaf3a

## Context
- SUID binary owned by flag00: /opt/snowcrash/level00/hiro
- Permissions: -rwsr-x--- flag00 level00
  -> the `level00` group has READ access to the binary.

## Method
1. Recon:
   - find / -user flag00 2>/dev/null     -> /opt/snowcrash/level00/hiro
   - find / -perm -4000 2>/dev/null       -> hiro is SUID
2. hiro spawns a fake restricted shell (run_restricted_shell) that blocks
   reading the flag -> decoy / distraction.
3. Real vulnerability: the flag is stored in plaintext inside the binary
   (.flag_data section). Since hiro is readable by the level00 group:
   - strings /opt/snowcrash/level00/hiro
   -> reveals the string: f2av5il02puano7naaf6adaf3a
4. Verification: this string is the SSH password for level01. OK

## Security lesson
Never store a secret in plaintext inside a binary, especially one readable
by other users. A binary is not a black box.
