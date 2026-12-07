# level02 — secret written to a world-readable temp file

## Flag
qi0mauch9ahksha8b6dfe3p0kq

## Context
- systemd service kourier runs as flag02 and writes to /tmp.
- /tmp/kourier_delivery.tmp is mode -rw-r--r-- (world-readable).

## Walkthrough
id
find / -user flag02 2>/dev/null | grep -v -e /proc -e /sys
# -> kourier.service + /tmp/kourier_delivery.tmp

ls -la /tmp/kourier_delivery.tmp
cat /tmp/kourier_delivery.tmp
# -> qi0mauch9ahksha8b6dfe3p0kq

ssh level03@localhost -p 4242

## Security lesson
Never write secrets to world-readable files in shared directories like /tmp.
Use mode 600 in a private directory, or do not write the secret at all.
