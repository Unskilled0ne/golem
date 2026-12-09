> **Moved.** This guard is now `golem` in [appsec-gates](https://github.com/Unskilled0ne/appsec-gates), alongside the other application-security guards and an AST scanner. This repository is archived.

# golem

**Safe deserialization, proven both ways in CI — including the pickle RCE it prevents.**

Hand attacker-controlled bytes to `pickle.loads` and you have handed over code
execution. `golem` shows the attack **actually running**, then shows two safe
alternatives refusing it — all on every push.

```
pickle.loads(malicious)      ─► runs `touch pwned`         → CODE EXECUTED (the risk)
safe_loads(malicious)   (JSON)   ─► JSONDecodeError, no exec  → REFUSED
signed_loads(unsigned)  (HMAC)   ─► BadSignature, no exec     → REFUSED
signed_loads(wrong-key)          ─► BadSignature              → REFUSED
safe_loads / signed_loads (benign) ─► round-trips              → OK
```

## How it works

[`golem.py`](golem.py):

- **`safe_dumps` / `safe_loads`** — JSON. Data, never code. This is the right
  default: a JSON parser physically cannot instantiate an arbitrary object, so a
  pickle payload is simply rejected.
- **`signed_dumps` / `signed_loads`** — for when a richer format is truly
  unavoidable. The payload is HMAC-SHA256 signed, and `signed_loads` **verifies
  the MAC before touching the bytes**. An attacker without the server-held key
  cannot forge a valid signature, so their payload is dropped before any pickle
  byte is interpreted.
- **`UNSAFE_loads`** — raw `pickle.loads`, included only to demonstrate the RCE
  in the tests; named to be impossible to use by accident.

Showing the exploit fire *and* the mitigation stop it is the point: a test that
only loads clean data proves nothing about safety.

## Run it

Requires Docker.

```bash
bash tests/run_deser.sh
```

Expected tail:

```
 golem deserialization: 8 passed, 0 failed
```

## Layout

```
golem.py            safe_loads (JSON) + signed_loads (HMAC) + UNSAFE_loads (the demo)
tests/test_golem.py the two-way proof (RCE demonstrated, then refused; benign round-trips)
tests/run_deser.sh  runs it in a pinned Python image
.github/workflows/  CI: the deserialization proof + shellcheck
```

## Limits (what this does and does not prove)

- **It is about the deserializer, not the whole threat.** Insecure
  deserialization also hits YAML (`yaml.load`), Java/`ObjectInputStream`, .NET
  `BinaryFormatter`, Ruby `Marshal` and others. golem shows the pattern — prefer
  a data-only codec; if you must use a code-capable one, authenticate the bytes
  first — which transfers to each.
- **Signing protects integrity, not confidentiality.** `signed_*` proves the
  payload came from a holder of the key; it does not hide its contents. Encrypt
  as well if the data is sensitive, and protect the key.
- **`UNSAFE_loads` is a teaching device.** It exists to make the RCE visible in
  CI and must never be called in real code.
- **JSON is less expressive than pickle on purpose.** That reduced expressivity
  *is* the security property; map rich objects to/from plain data explicitly.

## License

MIT — see [LICENSE](LICENSE).
