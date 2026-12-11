# level02 — secret written to a world-readable temp file

## Flag
qi0mauch9ahksha8b6dfe3p0kq

## TL;DR
A service (`kourier`) running as flag02 writes the flag to a file in `/tmp` that
is **world-readable** (`-rw-r--r--`). We just read it. The weakness is the file
mode, not the service.

## Recon — find what flag02 leaves behind
```sh
id
find / -user flag02 2>/dev/null | grep -v -e /proc -e /sys
# -> kourier.service  AND  /tmp/kourier_delivery.tmp
ls -la /tmp/kourier_delivery.tmp
# -rw-r--r-- 1 flag02 ... kourier_delivery.tmp   <- world-readable
```

## The vulnerability
The file is owned by flag02 but its mode `-rw-r--r--` grants **read to everyone**
(the `r--` for "other"). A secret dropped in a shared directory (`/tmp`) with
world-read permissions is readable by any local user.

## Exploit
```sh
cat /tmp/kourier_delivery.tmp
# -> qi0mauch9ahksha8b6dfe3p0kq
```
```sh
ssh level03@localhost -p 4242
# Password: qi0mauch9ahksha8b6dfe3p0kq
```

## Why it works
There is no access control to defeat: the service itself created a file the whole
system can read. Ownership by flag02 is irrelevant because the "other" permission
bit already allows read. `/tmp` being shared and world-traversable means the path
is reachable by us.

## Likely defense questions
- **How did you know the file existed?** `find / -user flag02` lists everything
  flag02 owns, including the temp file it writes — not just the service binary.
- **Would 600 permissions stop you?** Yes. Mode `-rw-------` (owner-only) would
  make `cat` fail with "Permission denied"; the leak is the world-read bit.
- **Why is `/tmp` part of the problem?** It's world-writable/traversable and
  shared by all users, so anything readable placed there is exposed to everyone.

## Security lesson & fix
Never write secrets to world-readable files, especially in shared directories
like `/tmp`. If a secret must hit disk, write it with mode **600** in a directory
only the owning account can enter, set a strict `umask` (e.g. 077) before
creating it — or better, don't persist the secret at all.
