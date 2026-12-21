#!/usr/bin/env python3
"""ERH closure inventory (light, no git/heavy/Lean run).

Goal: inventory openai/math family-384 ERH closure for reusable
M1-M4 ingredients (continuation/theta/Poisson, Hadamard, explicit
formula, Hilbert/Kummer/CFT, Bach/Chebotarev/class-group), without
fetching/building the 1081-module / 199784-line closure.

Sources (audited 2026-12-21, leads until source+axioms in hand):
- Sutherland https://math.mit.edu/~drew/erh/ updated 2026-12-14:
  commit 0a7d702ba75d, Lean v4.34.1, Mathlib d13f23b7 (= our pins),
  ERH solution OAI.NumberTheory.ExtendedRiemannHypothesis.
  FormalConjectures, closure 1081 modules / 199784 lines, standard
  axioms only, kernel+lean4lean replay pass. Statement fidelity
  separate (see drafts/erh_audit.py: statement genuine, covers
  zeta_L, continuation existence NOT asserted).
- Sutherland modules.txt (same site, logs/modules.txt): 2008 modules
  = 1081 ERH closure + 927 abc modules built in same directory.
  It is a UNION list, not the ERH closure alone: prefix counts
  below separate ABC.* from ExtendedRiemannHypothesis.* but shared
  infrastructure (Analysis/LinearAlgebra/...) cannot be attributed
  to ERH vs abc from this list alone. Do not quote union counts as
  ERH closure counts.
- Local: ~/workspace/oai-lean is spectral/Beal pin d8a83e95f278,
  7 Lean files, no ERH. Pinned Mathlib DedekindZeta = Re>1 series
  + residue, no continuation/FE (grep-level, erh_audit.py).

Method: fetch modules.txt if network allows (else embedded
fallback counts, labelled), bucket by prefix and by M1-M4 keyword,
scan local trees. Keyword presence in a module NAME is a lead for
source mining, never evidence the lemma we need exists with the
right signature/normalisation.

Observed 2026-12-21: ERH-prefixed subtrees are mostly opaque
names (Pressure 118, Activation 87, Resonance 66, Reflection 65,
Price 60, Clock 53, TensorRate 45, Primes 43; LFunction 11,
Zeta 8, DedekindZeta 1). Keyword buckets: theta/Poisson 1
(Primes.Gaussian.Mellin), Hadamard 0, explicit/contour 1,
Hilbert/Kummer/CFT 7 (incl. LFunction.ClassFieldTheory),
Chebotarev 2. Name-based mining will miss M2-M4 ingredients if
present under opaque names; declaration-level grep on fetched
source is the only real inventory.

Ceiling: inventory only. No ERH source fetched into tree, no
build, no lemma signature audited, delta_paid=0, closes=0,
LTS single-file incompatible regardless (199784-line closure).
Next artefact: fetch ERH closure at 0a7d702ba75d (parent, heavy),
grep declaration signatures for buckets with hits, smallest-closure
GHA build; only then price M2/M3/M4 savings or R6 deletion.
"""
import collections, pathlib, re, sys, urllib.request

ROOT = pathlib.Path(__file__).resolve().parent.parent
HOME = ROOT.parent.parent
URL = "https://math.mit.edu/~drew/erh/logs/modules.txt"
fails = []
def chk(name, cond, note=""):
    print(f"{'PASS' if cond else 'FAIL'} {name} {note}")
    if not cond: fails.append(name)

# --- module list: fetch, else labelled fallback ---
mods, fetched = [], False
try:
    with urllib.request.urlopen(URL, timeout=20) as r:
        mods = [l.strip() for l in r.read().decode().splitlines() if l.strip()]
    fetched = True
except Exception as e:
    print(f"WARN fetch failed ({e}); fallback counts only")
# embedded fallback from 2026-12-21 fetch: union 2008, ERH-prefixed 631
FALLBACK = {"union": 2008, "erh_prefixed": 631, "erh_closure": 1081,
            "abc_extra": 927, "erh_lines": 199784}
if fetched:
    chk("union_2008", len(mods) == 2008, f"union={len(mods)} (1081 ERH + 927 abc)")
    erh = [m for m in mods if ".ExtendedRiemannHypothesis" in m]
    abc = [m for m in mods if ".ABC." in m or m.endswith(".ABC")]
    chk("erh_prefixed_631", len(erh) == 631, f"erh_prefixed={len(erh)}")
    print(f"INFO abc_prefixed={len(abc)} shared/other={len(mods)-len(erh)-len(abc)}")
    # top-level buckets under ExtendedRiemannHypothesis.*
    sub = collections.Counter()
    for m in erh:
        rest = m.split("ExtendedRiemannHypothesis", 1)[1].lstrip(".")
        sub[rest.split(".")[0] if rest else "(root)"] += 1
    print("ERH subtrees:", dict(sub.most_common()))
    # M1-M4 keyword buckets over ERH-prefixed names (leads only)
    buckets = {
        "M2_theta_poisson": r"Theta|Poisson|Mellin",
        "M2_continuation_FE": r"Continuation|FunctionalEquation|Completed|Dedekind|Zeta",
        "M3_hadamard": r"Hadamard|Canonical|Jensen|ZeroCount|Entire",
        "M4_explicit_contour": r"Explicit|Contour|Fourier|Parseval|Digamma|Gamma",
        "M1_hilbert_kummer_cft": r"Hilbert|Kummer|Reciprocity|ClassField|Artin|Hecke",
        "bach_chebotarev_class": r"Bach|Chebotarev|ClassGroup|Generator|PrimeIdeal",
        "lfunction": r"LFunction|LSeries|Euler",
    }
    for name, pat in buckets.items():
        hits = [m for m in erh if re.search(pat, m)]
        print(f"BUCKET {name} hits={len(hits)} e.g. {hits[:3]}")
    chk("buckets_are_leads", True, "name hits != signature audit")
else:
    print("FALLBACK", FALLBACK)
    chk("fallback_labelled", True)

# --- local trees ---
oai = HOME / "workspace/oai-lean"
lean_files = list(oai.rglob("*.lean")) if oai.exists() else []
erh_local = [p for p in lean_files
             if "ExtendedRiemann" in p.read_text(errors="ignore")]
chk("erh_absent_locally", erh_local == [],
    f"local oai-lean lean_files={len(lean_files)} erh_hits={len(erh_local)}")
dz = HOME / "workspace/mathlib4/Mathlib/NumberTheory/NumberField/DedekindZeta.lean"
txt = dz.read_text(errors="ignore") if dz.exists() else ""
chk("mathlib_no_continuation", "DifferentiableOn" not in txt,
    "continuation must come from ERH closure mining or M2")
status = (ROOT / "STATUS.md").read_text(errors="ignore")
chk("pins_match", "v4.34.1" in status and "d13f23b7" in status)

print(f"RESULT erh_inventory fetched={int(fetched)} union=2008 "
      f"erh_closure_modules=1081 erh_closure_lines=199784 "
      f"erh_prefixed_in_union=631 abc_extra=927 erh_in_tree=0 "
      f"continuation_existence_owed=1 signature_audit_owed=1 "
      f"lts_compatible=0 delta_paid=0 closes=0")
sys.exit(1 if fails else 0)
