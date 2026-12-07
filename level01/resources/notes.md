# level01 — secret leaked in process command-line arguments

## Flag
kooda7puivaav1idi4f57q8iq0

## Context
- systemd service gargoyle runs as flag01.
- It is started with the flag as a command-line argument:
  ExecStart=/opt/snowcrash/level01/gargoyle kooda7puivaav1idi4f57q8iq0
- Command-line arguments are world-readable via /proc/<pid>/cmdline and ps.

## Walkthrough
id
find / -user flag01 2>/dev/null | grep -v /proc
# -> gargoyle.service

ps aux | grep -i gargoyle
systemctl cat gargoyle
# -> the flag is passed as an argument

# read the argument directly from /proc
cat /proc/$(pgrep -o -f /opt/snowcrash/level01/gargoyle)/cmdline | tr '\0' ' '; echo
# -> kooda7puivaav1idi4f57q8iq0

ssh level02@localhost -p 4242

## Security lesson
Never pass secrets as command-line arguments: any user can read them with ps
or /proc/<pid>/cmdline. Use environment variables, restricted files, or stdin.
