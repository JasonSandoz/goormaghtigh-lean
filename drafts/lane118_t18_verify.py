#!/usr/bin/env python3
"""Independent verification, lane118 Lane3 t18 resplit.
Checks emitted union == original 8 obligations (bijection, no
dup/missing); pi rows identical to lane116; literal code segments
== recomputed LSB codes in order; segment codes distinct; bit
24/25/26 bounds true for every assembly node; manifest sha/bytes;
decide count 23/file; no sorry/native_decide/import.
RESULT template: RESULT lane118_t18_verify checks_failed=0 EXIT:0
"""
import hashlib, json, re, sys
from pathlib import Path

DRAFTS = Path(__file__).resolve().parent
ROW_RE = re.compile(r"^\s*\[((?:true|false)(?:, (?:true|false))*)],?$", re.M)
fails = []


def check(cond, msg):
    if not cond:
        fails.append(msg)
        print("FAIL", msg)


def rows_of(text):
    return [[t == "true" for t in m.group(1).split(", ")]
            for m in ROW_RE.finditer(text)]


def code(row):
    c = 1
    for b in reversed(row):
        c = (1 if b else 0) + 2 * c
    return c


man = json.loads((DRAFTS / "lane118_t18_manifest.json").read_text())
check([e["k"] for e in man["emitted"]] == list(range(8)), "emitted ks")
check([(e["theorem"], e["statement"]) for e in man["emitted"]] ==
      [(f"nodup_pi_chunk{k}", f"pi18_{k}.Nodup") for k in range(8)],
      "obligation bijection")
NODES = [((0, 1, 2, 3), (4, 5, 6, 7), 24), ((0, 1), (2, 3), 25),
         ((4, 5), (6, 7), 25), ((0,), (1,), 26), ((2,), (3,), 26),
         ((4,), (5,), 26), ((6,), (7,), 26)]
for k in range(8):
    src = (DRAFTS / f"lane116_t18_c{k}_nodup_pi.lean").read_text()
    out_path = DRAFTS / f"lane118_t18_c{k}_nodup_code.lean"
    out = out_path.read_text()
    rows, orows = rows_of(out), rows_of(src)
    check(rows == orows and len(rows) == 256, f"c{k} rows identical")
    codes = [code(r) for r in orows]
    segs = []
    for s in range(8):
        m = re.search(rf"def codes18_{k}_{s} : List Nat :=\n  \[([0-9,\s]+)\]",
                      out)
        check(m is not None, f"c{k} seg{s} present")
        lits = [int(x) for x in re.findall(r"\d+", m.group(1))] if m else []
        segs.append(lits)
        check(lits == codes[32 * s:32 * (s + 1)], f"c{k} seg{s} codes")
        check(len(set(lits)) == 32, f"c{k} seg{s} distinct")
    check([x for seg in segs for x in seg] == codes, f"c{k} union codes")
    for left, right, pos in NODES:
        check(all((segs[s][i] >> pos) & 1 == 0
                  for s in left for i in range(32)), f"c{k} bit{pos} left")
        check(all((segs[s][i] >> pos) & 1 == 1
                  for s in right for i in range(32)), f"c{k} bit{pos} right")
    check(out.count("decide +kernel") == 23, f"c{k} decide count 23")
    check(f"theorem nodup_pi_chunk{k} : pi18_{k}.Nodup" in out,
          f"c{k} theorem")
    code_only = re.sub(r"/-.*?-/", "", out, flags=re.S)
    for bad in ("sorry", "native_decide", "\nimport"):
        check(bad not in code_only, f"c{k} no {bad.strip()}")
    e = man["emitted"][k]
    check(e["bytes"] == len(out.encode()), f"c{k} manifest bytes")
    check(e["sha256"] == hashlib.sha256(out.encode()).hexdigest(),
          f"c{k} manifest sha")
pilot = (DRAFTS / "lane118_t18_code_pilot.lean").read_text()
check(man["pilot"]["sha256"] ==
      hashlib.sha256(pilot.encode()).hexdigest(), "pilot sha")
for bad in ("sorry", "native_decide", "\nimport"):
    check(bad not in re.sub(r"/-.*?-/", "", pilot, flags=re.S), f"pilot no {bad.strip()}")
print(f"RESULT lane118_t18_verify checks_failed={len(fails)} "
      f"EXIT:{1 if fails else 0}")
sys.exit(1 if fails else 0)
