# level00 — flag hardcoded in a readable binary

## Flag
f2av5il02puano7naaf6adaf3a

## Context
- /opt/snowcrash/level00/hiro is a SUID binary owned by flag00.
- Permissions -rwsr-x--- flag00 level00: the level00 group can READ it.
- The flag is stored in plaintext inside the binary (.flag_data section).
  The fake restricted shell the binary spawns is only a decoy.

## Walkthrough
# recon: files owned by flag00, and SUID binaries
find / -user flag00 2>/dev/null
find / -perm -4000 2>/dev/null
# hiro appears in BOTH lists

# inspect the binary
ls -la /opt/snowcrash/level00/hiro
file /opt/snowcrash/level00/hiro

# dump the strings of the group-readable binary
strings /opt/snowcrash/level00/hiro
# -> flag: f2av5il02puano7naaf6adaf3a

# next level (the flag is the password)
ssh level01@localhost -p 4242

## Security lesson
Never store a secret in plaintext inside a binary, especially one readable
by other users. A binary is not a black box.
