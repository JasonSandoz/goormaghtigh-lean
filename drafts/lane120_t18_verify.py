#!/usr/bin/env python3
"""Independent verify lane120 t18: diff vs lane118 is ONLY the 2 fix
sites (+header), theorem names/statements preserved, no banned tokens
outside comments, decide counts unchanged. Python only, no Lean."""
import difflib, hashlib, json, pathlib, re, sys
D = pathlib.Path(__file__).parent
fails = []
man = json.loads((D / "lane120_t18_manifest.json").read_text())
for dst, m in sorted(man.items()):
    out = (D / dst).read_text(); src = (D / m["src"]).read_text()
    if hashlib.sha256(out.encode()).hexdigest() != m["sha256"]: fails.append(f"{dst} sha")
    if out.count("decide +kernel") != src.count("decide +kernel"): fails.append(f"{dst} decide count")
    # theorem/def names identical
    names = lambda t: re.findall(r"^(?:theorem|def) (\S+)", t, re.M)
    if names(out) != names(src): fails.append(f"{dst} names {names(out)} vs {names(src)}")
    # changed lines only at fix sites/header
    diff = [l for l in difflib.unified_diff(src.splitlines(), out.splitlines(), lineterm="")
            if l[:1] in "+-" and l[:3] not in ("+++", "---")]
    allowed = ("mem_cons_self", "mem_append", "cases hx", "hx' :", "lane120 t18", "lane118 t18")
    bad = [l for l in diff if not any(a in l for a in allowed)]
    if bad: fails.append(f"{dst} unexpected diff {bad[:4]}")
    if len(diff) > 9: fails.append(f"{dst} diff lines={len(diff)}")
    body = re.sub(r"/-.*?-/", "", out, flags=re.S)
    for tok in ("sorry", "native_decide", "axiom "):
        if tok in body: fails.append(f"{dst} banned {tok}")
    if re.search(r"^import ", out, re.M): fails.append(f"{dst} import")
    # fixed forms present exactly once, old forms absent
    if out.count("h1 a List.mem_cons_self") != 1: fails.append(f"{dst} fix1")
    if out.count("rw [List.mem_append] at hx'") != 1: fails.append(f"{dst} fix2")
print("fails:", fails)
print(f"RESULT lane120_t18_verify files={len(man)} checks_failed={len(fails)} "
      f"EXIT:{1 if fails else 0}")
sys.exit(1 if fails else 0)
