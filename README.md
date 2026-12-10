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
    \-- resources/    # notes, commands, security lesson per level

No binaries are committed (see .gitignore) — required by the subject.

## Progress

| Level   | Status | Technique                                             |
|---------|--------|-------------------------------------------------------|
| level00 | done   | Flag hardcoded in a group-readable binary (strings)   |
| level01 | done   | Secret leaked in process command-line arguments       |
| level02 | done   | Secret written to a world-readable temp file          |
| level03 | done   | CMake include() injection via a writable workspace    |
| level04 | done   | m4 template injection (syscmd), writable template     |
| level05 | done   | Overwrote a WASM module run by wasmtime --dir=/        |
| level06 | done   | Perl regex code execution via use re 'eval' + config  |
| level07 | done   | Python jail escape via object introspection           |
| level08 | done   | Broken auth check (state >= AUTH) on socket daemon    |
| level09 | done   | Hardcoded token via strings (+ byte-by-byte oracle)   |
| level10 | done   | Command injection via WASM->QuickJS pipeline (boss)   |
| bonus01 | todo   | -                                                     |
| bonus02 | todo   | -                                                     |
| bonus03 | todo   | -                                                     |
| bonus04 | todo   | -                                                     |
| bonus05 | todo   | -                                                     |

## Note

Mandatory part complete (level00 -> level10). Every exploit is explainable at the
peer-evaluation; each resources/ folder documents the reasoning, not just the result.
