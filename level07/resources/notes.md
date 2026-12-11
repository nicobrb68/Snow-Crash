# level07 — Python jail escape via object introspection

## Flag
fiumuikeil8rung8ahcuiperb

## TL;DR
level07's login shell is a SUID-flag07 binary that drops into a **restricted
Python interpreter** running as flag07. The jail blocks `import` and `open`, but
**not object introspection**. Walking the class graph
(`__class__` → `__subclasses__` → `__globals__`) reaches `os.system` without ever
typing `import`.

## Recon — understand the jail
```sh
# /opt/snowcrash/level07/snowcrash is SUID flag07 and is level07's login shell.
# Logging in drops straight into the restricted Python prompt (jail.py + prisonlib.pyc).
# Probe what's blocked:
import os        # -> blocked
open('/etc/passwd')   # -> blocked
```
So the obvious routes are closed. But introspection is open:
```python
().__class__.__base__.__subclasses__()   # lists every loaded class
```

## The vulnerability
The jail filters **names** (`import`, `open`) but leaves Python's object graph
intact. From any object you can climb to `object`, enumerate every loaded class,
and reach a class defined **inside the `os` module** — whose `__globals__` is the
`os` namespace, giving you `os.system`. Name-filtering is not a sandbox.

## Exploit
One line, run at the jail prompt:
```python
[c for c in ().__class__.__base__.__subclasses__() if c.__name__=='_wrap_close'][0].__init__.__globals__['system']('cat /home/flag07/.flag')
# -> runs as flag07, prints: fiumuikeil8rung8ahcuiperb
```
```sh
ssh level08@localhost -p 4242
```

## Why it works (step by step)
- `()` is a tuple; `().__class__` is `tuple`; `.__base__` is `object` — the root
  of every class.
- `object.__subclasses__()` lists **all loaded classes**, including
  `os._wrap_close` (defined inside the `os` module).
- `_wrap_close.__init__.__globals__` **is** the `os` module's global namespace, so
  `['system']` is `os.system` — reached without writing `import`.
- `snowcrash` is SUID flag07, so the Python process runs as flag07, and
  `os.system('cat /home/flag07/.flag')` reads flag07's flag.

## Likely defense questions
- **Why `_wrap_close` specifically?** It's a class defined in `os`, so its
  `__init__.__globals__` exposes the whole `os` namespace (including `system`).
  Any class defined in a module with `system` in scope would do; `_wrap_close` is
  a reliable, commonly-present one.
- **The list index might shift — is it stable?** We don't hardcode an index into
  `__subclasses__()`; we filter by `__name__=='_wrap_close'`, so reordering
  doesn't break it.
- **Why doesn't blocking `import`/`open` stop this?** Because we never call them.
  We reach `os.system` through already-loaded objects, bypassing the name filter
  entirely.

## Security lesson & fix
Blocking dangerous names is **not** enough to sandbox Python: the object graph
(`__class__` / `__subclasses__` / `__globals__`) always leaks back to `os`. Real
isolation needs a separate, locked-down process (seccomp, containers, dropped
privileges) — not an in-process blocklist of identifiers. Don't run an
interactive interpreter SUID.
