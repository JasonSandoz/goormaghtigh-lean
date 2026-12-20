#!/usr/bin/env python3
"""Generate and audit the closed_small assembly dispatch for H2.

Friction header (agents.md self-improving loop):
  Slowed: frontier header says 863/970 while only 538 per-base
    theorems exist; the other 325 are generic-family coverage
    (mod-4 kill, mod-3 exclusion, prime powers), and only the
    residue pre-filter makes the literal dispatch 323 cases.
    Each source file also has its own local `repunit`, so the
    generated Lean is a draft shape with defeq conversions owed,
    not a checked file.
  Guessed: generated 323-case rcases elaboration cost; import
    closure (hensel_split missing module, audit section 0.3)
    must be fixed by main agent before any serialized check.
  Rule that would help: generated-file headers state named-theorem
    count and generic-family count separately, so coverage
    arithmetic never needs re-derivation by parsing.

What this does (no Lean, no git, no heavy CAS):
  * parses frontier per-base theorem names AND the base literal in
    each theorem statement, requiring name == statement base;
  * parses the closed_small_52 membership list and pronic
    conclusion list from h2_closed_small_52.lean;
  * verifies the even bases 62..2000 (970 of them) partition
    disjointly as frontier 538 + closed52 52 + mod4-kill 216
    + mod12=4 exclusion 162 + prime powers {128, 512};
  * verifies the post-prefilter literal dispatch is
    frontier(y%12 in {0,8}) 269 + closed52 52 + prime-power 2
    = 323 cases, covering every even base not killed generically;
  * emits an audit report, JSON, and/or a Lean draft shape for
    `closed_small_assembly : y <= 2000 -> t % 2520 = 1 /\\ y in pronic19`
    (conclusion is NOT False: pronic bases survive at t%2520=1;
    pronic_large_t stays a labelled BHV field in the bridge).

Usage:
  python3 drafts/closed_small_assembly_script.py            # audit
  python3 drafts/closed_small_assembly_script.py --json
  python3 drafts/closed_small_assembly_script.py --lean     # draft to stdout
  python3 drafts/closed_small_assembly_script.py --check    # audit, exit!=0 on failure
"""
from __future__ import annotations

import argparse
import json
import re
import sys
from pathlib import Path

REPO = Path(__file__).resolve().parent.parent
FRONTIER = REPO / "h2_frontier_62_to_2000_rq.lean"
CLOSED52 = REPO / "h2_closed_small_52.lean"

EXPECTED = {
    "even_62_2000": 970,
    "frontier": 538,
    "closed52": 52,
    "mod4_kill": 216,
    "mod12_eq4": 162,
    "prime_power": 2,
    "frontier_dispatch": 269,
    "literal_dispatch": 323,
    "pronic": 19,
}
PRIME_POWERS = {128: (2, 7), 512: (2, 9)}


def parse_frontier(text: str) -> list[int]:
    """Per-base theorems: name base must equal statement base."""
    pat = re.compile(
        r"theorem h2_y(\d+) \{x t : ℕ\} \(ht : 2 ≤ t\) "
        r"\(h : x \^ 2 \+ x \+ 1 = repunit (\d+) \(2 \* t\)\) : False"
    )
    pairs = [(int(a), int(b)) for a, b in pat.findall(text)]
    bad = [(a, b) for a, b in pairs if a != b]
    if bad:
        raise ValueError(f"frontier name/statement base mismatch: {bad[:5]}")
    bases = [a for a, _ in pairs]
    if len(bases) != len(set(bases)):
        dup = sorted({b for b in bases if bases.count(b) > 1})
        raise ValueError(f"frontier duplicate bases: {dup}")
    return sorted(bases)


def parse_closed52(text: str) -> tuple[list[int], list[int]]:
    m = re.search(
        r"theorem closed_small_52 \{x y t : ℕ\} \(_ht : 3 ≤ t\)\s*"
        r"\(hy : y ∈ \[(.*?)\]\)\s*"
        r"\(h : x \^ 2 \+ x \+ 1 = repunit y \(2 \* t\)\) :\s*"
        r"t % 2520 = 1 ∧ y ∈ \[(.*?)\] :=",
        text,
        re.S,
    )
    if not m:
        raise ValueError("closed_small_52 statement not found / shape changed")
    bases = [int(n) for n in re.findall(r"\d+", m.group(1))]
    pronic = [int(n) for n in re.findall(r"\d+", m.group(2))]
    if len(bases) != len(set(bases)):
        raise ValueError("closed52 duplicate bases")
    if not set(pronic) <= set(bases):
        raise ValueError(f"pronic not subset of closed52: {sorted(set(pronic)-set(bases))}")
    # Pronic bases are exactly n(n+1); the other 33 die outright.
    for y in pronic:
        n = int(y ** 0.5)
        if n * (n + 1) != y:
            raise ValueError(f"pronic list entry {y} is not n(n+1)")
    return sorted(bases), sorted(pronic)


def classify() -> dict:
    frontier = parse_frontier(FRONTIER.read_text())
    closed52, pronic = parse_closed52(CLOSED52.read_text())
    even = list(range(62, 2001, 2))
    fset, cset, eset = set(frontier), set(closed52), set(even)
    if not fset <= eset:
        raise ValueError(f"frontier bases outside even 62..2000: {sorted(fset-eset)[:5]}")
    if not cset <= eset:
        raise ValueError(f"closed52 bases outside even 62..2000: {sorted(cset-eset)[:5]}")
    if fset & cset:
        raise ValueError(f"frontier/closed52 overlap: {sorted(fset & cset)}")
    rest = eset - fset - cset
    mod4 = sorted(y for y in rest if y % 4 == 2)
    mod12_4 = sorted(y for y in rest if y % 12 == 4)
    prime_power = sorted(rest - set(mod4) - set(mod12_4))
    if set(mod4) & set(mod12_4):
        raise ValueError("mod4/mod12=4 overlap (impossible: residues differ)")
    if prime_power != sorted(PRIME_POWERS):
        raise ValueError(f"prime-power remainder {prime_power}, expected {sorted(PRIME_POWERS)}")
    for y, (p, e) in PRIME_POWERS.items():
        if p ** e != y:
            raise ValueError(f"{y} != {p}^{e}")
    # Post-prefilter dispatch: generic kills run first in Lean, so
    # frontier bases with y%4=2 or y%12=4 never reach literal cases.
    frontier_dispatch = sorted(y for y in frontier if y % 12 in (0, 8))
    # Generic kills apply to every even base, including frontier
    # bases with y%12 in {2,6}; partition counts above are for the
    # remainder after named theorems, coverage uses all generic.
    generic = {y for y in eset if y % 4 == 2 or y % 12 == 4}
    literal = sorted(set(frontier_dispatch) | cset | set(prime_power))
    # Every even base is generic-killed or literally dispatched,
    # and no literal case is generic-killed (else it is dead code
    # that would still elaborate -- flag, do not silently keep).
    dead = [y for y in literal if y % 4 == 2 or y % 12 == 4]
    if dead:
        raise ValueError(f"literal cases already generic-killed: {dead[:5]}")
    if set(literal) | generic != eset:
        missing = sorted(eset - set(literal) - generic)
        raise ValueError(f"uncovered even bases: {missing[:10]}")
    counts = {
        "even_62_2000": len(even),
        "frontier": len(frontier),
        "closed52": len(closed52),
        "mod4_kill": len(mod4),
        "mod12_eq4": len(mod12_4),
        "prime_power": len(prime_power),
        "frontier_dispatch": len(frontier_dispatch),
        "literal_dispatch": len(literal),
        "pronic": len(pronic),
    }
    if counts != EXPECTED:
        raise ValueError(f"counts {counts} != expected {EXPECTED}")
    return {
        "counts": counts,
        "frontier": frontier,
        "closed52": closed52,
        "pronic19": pronic,
        "mod4_kill": mod4,
        "mod12_eq4": mod12_4,
        "prime_power": prime_power,
        "frontier_dispatch": frontier_dispatch,
        "literal_dispatch": literal,
        "partition": "970 = 538 frontier + 52 closed52 + 216 mod4 + 162 mod12=4 + 2 prime-power",
        "dispatch": "323 = 269 frontier(y%12 in {0,8}) + 52 closed52 + 2 prime-power",
    }


def audit_text(d: dict) -> str:
    c = d["counts"]
    lines = [
        "closed_small assembly audit (even bases 62..2000)",
        f"  partition: {d['partition']}",
        f"  dispatch:  {d['dispatch']}",
        f"  frontier named theorems: {c['frontier']} "
        f"(file header 863/970 does not reconcile with named+generic "
        f"union; partition above, parsed from statements, is "
        f"authoritative)",
        f"  pronic19: {d['pronic19']}",
        "  y<=60: h2_trackB_closed (all y, t>=2); odd y: parity kill",
        "  conclusion: t % 2520 = 1 /\\ y in pronic19 (NOT False)",
        "  blockers: hensel_split module missing; local repunit defeq",
        "  RESULT coverage=970/970 literal_dispatch=323 status=PASS",
    ]
    return "\n".join(lines)


def lean_draft(d: dict) -> str:
    """Lean draft shape. UNCHECKED: main agent checks serially
    after hensel module fix + dep oleans (audit section 6)."""
    pronic = ", ".join(str(y) for y in d["pronic19"])
    cases = d["literal_dispatch"]
    fset, cset = set(d["frontier_dispatch"]), set(d["closed52"])
    disj = " ∨\n      ".join(f"y = {y}" for y in cases)
    rcases = " | ".join(["rfl"] * len(cases))
    body = []
    for y in cases:
        if y in fset:
            body.append(
                f"  · exact (GoormaghtighH2Frontier2000.h2_y{y} "
                f"(by omega) h).elim"
            )
        elif y in cset:
            body.append(
                f"  · exact GoormaghtighH2ClosedSmall52.closed_small_52 "
                f"ht (by decide) h"
            )
        else:
            p, e = PRIME_POWERS[y]
            body.append(
                f"  · exact (GoormaghtighH2TrackB.h2_prime_power_impossible "
                f"(p := {p}) (e := {e}) (by norm_num) (by omega) "
                f"(by norm_num) (by norm_num) (by norm_num) "
                f"(GoormaghtighH2Free.h2_quad_eq (by norm_num) h)).elim"
            )
    return f"""-- DRAFT SHAPE, UNCHECKED. Generated by
-- drafts/closed_small_assembly_script.py; do not hand-edit cases.
-- Intended name: h2_closed_small_assembly.lean. Main agent only:
-- fix hensel_split module + build dep oleans serially, then
-- ./h2_check.sh h2_closed_small_assembly.lean <log> (one check).
-- Coverage: even 62..2000 partition 970 = 538 frontier + 52
-- closed52 + 216 mod4-kill + 162 mod12=4 + 2 prime-power;
-- literal dispatch below {len(cases)} cases after generic pre-filter.
-- Conclusion is NOT False: pronic bases survive at t % 2520 = 1;
-- pronic_large_t (BHV-labelled) stays a bridge field.
-- Owed at integration: local `repunit` defs differ per source
-- file (all Finset.range sums, defeq); `show` conversions may be
-- needed where exact fails. Credit: Gemini (Google) Neon High.
import h2_free_kills
import h2_frontier_62_to_2000_rq
import h2_closed_small_52
import h2_y_mod4_eq2_kill
import h2_trackB_closed
import h2_trackB_engine

namespace GoormaghtighH2ClosedSmallAssembly

/-- The 19 pronic bases surviving closed_small_52, verbatim. -/
def pronic19 : List ℕ := [{pronic}]

/-- Assembly: small base forces pronic survivor at t % 2520 = 1.
Bridge adapts RawSol multiplied form to repunit form first
(glue lemma, audit section 0.4). -/
theorem closed_small_assembly {{x y t : ℕ}} (hy2 : 2 ≤ y)
    (hy2000 : y ≤ 2000) (ht : 3 ≤ t)
    (h : x ^ 2 + x + 1 = GoormaghtighH2Free.repunit y (2 * t)) :
    t % 2520 = 1 ∧ y ∈ pronic19 := by
  by_cases hy60 : y ≤ 60
  · exact (GoormaghtighH2TrackBClosed.h2_trackB_closed
      hy2 hy60 (by omega) h).elim
  have heven : Even y := GoormaghtighH2Free.h2_even_y hy2 h
  by_cases hmod4 : y % 4 = 2
  · exact (GoormaghtighH2YMod4Eq2.h2_y_mod4_eq2_impossible
      hy2 hmod4 (by omega) h).elim
  by_cases hmod12 : y % 12 = 4
  · have h3 := GoormaghtighH2Free.h2_not_mod_three_eq_one hy2 h
    omega
  have hy_cases : {disj} := by
    obtain ⟨k, rfl⟩ := heven
    omega
  rcases hy_cases with {rcases}
{chr(10).join(body)}

end GoormaghtighH2ClosedSmallAssembly
"""


def main() -> int:
    ap = argparse.ArgumentParser(description=__doc__.splitlines()[0])
    ap.add_argument("--json", action="store_true", help="emit JSON audit")
    ap.add_argument("--lean", action="store_true", help="emit Lean draft shape")
    ap.add_argument("--check", action="store_true",
                    help="audit only; nonzero exit on any mismatch")
    args = ap.parse_args()
    try:
        d = classify()
    except (OSError, ValueError) as exc:
        print(f"RESULT coverage=FAIL error={exc}", file=sys.stderr)
        return 1
    if args.lean:
        print(lean_draft(d))
    elif args.json:
        print(json.dumps(d, indent=2))
    else:
        print(audit_text(d))
    return 0


if __name__ == "__main__":
    raise SystemExit(main())
