# Snow Crash

42 security project — exploiting a deliberately vulnerable VM.
Each level `levelNN` must read the flag owned by `flagNN`; that flag is the
SSH password for the next level. Levels 00-10 are mandatory (10 is the boss
fight), plus 5 bonus levels.

## Setup

The VM is an .ova appliance imported into VirtualBox.
Network: NAT with port forwarding (host 4243 -> guest 4242).

    # from the host:
    ssh levelNN@localhost -p 4243
    # from inside the VM:
    ssh levelNN@localhost -p 4242

Entry credentials: level00 / level00.

## Repository structure

    levelNN/
    |-- flag          # the recovered flag
    \-- resources/    # notes, scripts, explanation of the exploit

No binaries are committed (see .gitignore) — required by the subject.

## Progress

| Level   | Status | Technique                                             |
|---------|--------|-------------------------------------------------------|
| level00 | done   | Flag hardcoded in a group-readable binary (strings)   |
| level01 | todo   | -                                                     |
| level02 | todo   | -                                                     |
| level03 | todo   | -                                                     |
| level04 | todo   | -                                                     |
| level05 | todo   | -                                                     |
| level06 | todo   | -                                                     |
| level07 | todo   | -                                                     |
| level08 | todo   | -                                                     |
| level09 | todo   | -                                                     |
| level10 | todo   | Boss fight                                            |
| bonus01 | todo   | -                                                     |
| bonus02 | todo   | -                                                     |
| bonus03 | todo   | -                                                     |
| bonus04 | todo   | -                                                     |
| bonus05 | todo   | -                                                     |

## Note

Every exploit must be fully explainable during the peer-evaluation.
Each resources/ folder documents the reasoning, not just the result.
