# Sweep certificate generator — apply sheet (t = 20 / t = 21)

Date: 2026-12-19. Status: generator code below is ready to run;
dry-run verified by this agent (light Python only, no Lean, no git,
no heavy CAS). Implements `drafts/sweep_cert_generator_spec.md`
with two shape choices made for first-check robustness, both
recorded here so they are not silent deviations:

1. **Layer 2 shape = explicit disjunction + `rcases`** (spec §4.3
   fallback, adopted as default): avoids `interval_cases hr : y % p`
   naming risk. Allowed residues discharge via
   `exact absurd (by decide) hcon` after `rw [hmod] at hcon`;
   bad residues via spelled-out `kill_mod_residue` lines.
2. **Layer 3 = Bool `check` + `List.filter` decide** instead of
   `∀ k ≤ kmax, … := by decide`: no dependence on a
   `Decidable (∀ k ≤ n, …)` instance. Theorem:
   `(List.range (kmax+1)).filter check20 = [survivor ks] := by decide`.
   Interface converts Layer-2 memberships to `check k = true` by
   `simp only [check20, decide_eq_true_eq, Bool.and_eq_true]` +
   explicit tuple. `check` is built from `decide (… ∈ […])`
   conjuncts (not `||` chains), so conversion is mechanical.

Bounds confirmed against landed height corollaries
(`drafts/check_20261219_bridge_full_const202_v3.log`, EXIT:0,
standard axioms): `y_lt_1800000_of_t_eq_20_branchA`,
`y_lt_12800_of_t_eq_21_branchA`. Strict bounds in config are
therefore proved integers, not audit rounding.

## Apply steps (main agent)

1. Extract the generator (code block in §Generator below, between
   the `GEN-BEGIN`/`GEN-END` markers) to
   `drafts/gen_t20_t21_finite.py`, e.g.:

   ```sh
   cd ~/workspace/goormaghtigh-lean
   python3 - <<'PY'
   import pathlib
   s = pathlib.Path('drafts/sweep_cert_gen_apply.md').read_text()
   code = s.split('# GEN-BEGIN\n',1)[1].split('# GEN-END',1)[0]
   pathlib.Path('drafts/gen_t20_t21_finite.py').write_text(code)
   PY
   ```

2. Dry-run twice, compare (determinism + counts):

   ```sh
   python3 drafts/gen_t20_t21_finite.py --dry-run
   python3 drafts/gen_t20_t21_finite.py --dry-run
   ```

   Expected tail both times:

   ```
   RESULT gen_t20_t21 t20 survivors=19 k_max=731 decides=78 max_p=41
   RESULT gen_t20_t21 t21 survivors=24 k_max=1066 decides=90 max_p=59
   RESULT gen_t20_t21 PASS dry-run
   ```

   (Dry-run prints manifest JSON to stdout before the RESULT
   lines; compare the `lean_sha256` field across the two runs —
   must be identical. This agent's dry-run: PASS, survivors
   19/24, k_max 731/1066, decides 78/90, generated Lean
   741 lines.)

3. Real run (writes `h2_t20_t21_finite.lean` +
   `drafts/gen_t20_t21_finite.manifest.json`, fail-before-write
   on any assertion):

   ```sh
   python3 drafts/gen_t20_t21_finite.py
   ```

4. Inspect generated header + the two interface theorem
   statements only. They must read:

   ```lean
   theorem no_t20_branchA {x y : ℕ} (hy1 : 12 ≤ y) (hy2 : y < 1800000)
       (h12 : y % 12 = 0) (h : x ^ 2 + x + 1 = repunit y 40) : False
   theorem no_t21_branchA {x y : ℕ} (hy1 : 12 ≤ y) (hy2 : y < 12800)
       (h12 : y % 12 = 0) (h : x ^ 2 + x + 1 = repunit y 42) : False
   ```

5. Serialized check (quiesce swarm first, main agent only):

   ```sh
   ./h2_check.sh h2_t20_t21_finite.lean \
     drafts/check_20261219_t20_t21_finite.log
   ```

   Accept EXIT:0. Estimate 1–4 min (168 decide certificates,
   max modulus 59; unmeasured). Axioms in scratch concatenation
   (standard three only); generated file contains no `#`
   commands, no double quotes, no `sorry`/`native_decide`
   (generator self-scans before writing).

6. Same turn as check result: STATUS/OBLIGATIONS/plan update;
   t20/t21 Branch A closure then conditional only on wiring the
   landed height corollaries; C70 ECM + deg-41 bnfinit parked
   off critical path (not deleted).

Pre-registered failure handling (spec §6.7): range/filter decide
cost → chunk `List.range` filter into blocks of 128 (generator
constant, regenerate, never hand-edit); p=59 decide cost → drop
59 from config, accept 55 survivors, counts re-asserted by
generator (update `expected_*` + allowed-list assertions in the
same edit, with spec note); `simp only` conversion fight in
interface → inspect goal, adjust tuple shape in generator
template, regenerate. Any generator edit ships a fresh dry-run.

## Generator

```python
# GEN-BEGIN
#!/usr/bin/env python3
"""Generate h2_t20_t21_finite.lean: Branch A finite sweep
certificates for t=20 (y<1800000) and t=21 (y<12800).
Spec: drafts/sweep_cert_generator_spec.md +
drafts/sweep_cert_gen_apply.md. Deterministic; fail-before-write;
--dry-run writes nothing. No numeric table is hand-copied into
the output: allowed residues, survivors, k values and witnesses
are recomputed and asserted in the run that emits them.
Credit: Gemini (Google) Neon High, theorem guidance."""
import argparse, hashlib, json, math, sys
from pathlib import Path

CONFIG = [
    dict(t=20, n=40, bound=1800000,
         sieve_primes=[5, 11, 41, 17, 23], step=2460,
         forcing_primes=[5, 41],
         expected_survivors=19, expected_k_max=731,
         expected_decides=78),
    dict(t=21, n=42, bound=12800,
         sieve_primes=[29, 17, 59, 47], step=12,
         forcing_primes=[],
         expected_survivors=24, expected_k_max=1066,
         expected_decides=90),
]
WITNESS_PRIMES = [2, 3, 5, 7, 11, 13, 17, 19, 23, 29, 31, 37,
                  41, 43, 47, 53]
EXPECTED_ALLOWED = {
    (20, 5): [0], (20, 11): [0, 1], (20, 41): [0],
    (20, 17): [0, 1, 6, 10, 12, 14],
    (20, 23): [0, 5, 7, 8, 11, 16, 17, 18, 21],
    (21, 29): [0, 1, 3, 8, 10, 12, 15, 26],
    (21, 17): [0, 2, 4, 6, 7, 8, 13],
    (21, 59): [0, 2, 3, 4, 8, 12, 13, 14, 15, 18, 19, 21, 23,
               32, 34, 35, 36, 37, 42, 45, 46, 48, 50, 52, 53, 55],
    (21, 47): [0, 1, 8, 10, 12, 16, 22, 23, 24, 25, 28, 30, 32,
               34, 35, 36, 37, 38, 41, 43, 44],
}

def fail(curve, check, values):
    print(f"RESULT gen_t20_t21 FAIL t={curve} {check} {values}")
    sys.exit(1)

def is_prime(p):
    return p >= 2 and all(p % d for d in range(2, int(p**0.5) + 1))

def repunit_mod(r, n, p):
    return sum(pow(r, i, p) for i in range(n)) % p

def square_values(p):
    return {(a * a + a + 1) % p for a in range(p)}

def allowed(t, p):
    sv = square_values(p)
    return [r for r in range(p) if repunit_mod(r, 2 * t, p) in sv]

def compute(cfg):
    t, n, bound, step = cfg["t"], cfg["n"], cfg["bound"], cfg["step"]
    if n != 2 * t:
        fail(t, "n_ne_2t", (n, t))
    for p in cfg["sieve_primes"] + WITNESS_PRIMES:
        if not is_prime(p):
            fail(t, "not_prime", p)
    allow = {}
    for p in cfg["sieve_primes"]:
        allow[p] = allowed(t, p)
        if allow[p] != EXPECTED_ALLOWED[(t, p)]:
            fail(t, "allowed_mismatch", (p, allow[p]))
    for p in cfg["forcing_primes"]:
        if allow[p] != [0]:
            fail(t, "forcing_not_singleton", (p, allow[p]))
    want_step = 12
    for p in cfg["forcing_primes"]:
        want_step = math.lcm(want_step, p)
    if step != want_step or step % 12:
        fail(t, "step_mismatch", (step, want_step))
    def passes(y):
        return all(y % p in allow[p] for p in cfg["sieve_primes"])
    survivors = [y for y in range(12, bound, 12) if passes(y)]
    by_step = [y for y in range(step, bound, step) if passes(y)]
    if survivors != by_step:
        fail(t, "step_enumeration_mismatch",
             (len(survivors), len(by_step)))
    if survivors != sorted(set(survivors)):
        fail(t, "survivors_not_sorted_unique", survivors)
    if len(survivors) != cfg["expected_survivors"]:
        fail(t, "survivor_count", len(survivors))
    ks = [y // step for y in survivors]
    if any(k * step != y for k, y in zip(ks, survivors)):
        fail(t, "k_not_exact", ks)
    k_max = (bound - 1) // step
    if k_max != cfg["expected_k_max"] or ks[0] < 1:
        fail(t, "k_max", k_max)
    witnesses = []
    for y in survivors:
        w = next((p for p in WITNESS_PRIMES
                  if repunit_mod(y, n, p) not in square_values(p)),
                 None)
        if w is None:
            fail(t, "no_witness", y)
        witnesses.append(w)
    decides = sum(p - len(allow[p]) for p in cfg["sieve_primes"])
    if decides != cfg["expected_decides"]:
        fail(t, "decide_census", decides)
    if max(cfg["sieve_primes"]) > 59:
        fail(t, "modulus_above_59", max(cfg["sieve_primes"]))
    return dict(cfg=cfg, allow=allow, survivors=survivors, ks=ks,
                witnesses=witnesses, k_max=k_max, decides=decides)

def lst(xs):
    return "[" + ", ".join(str(x) for x in xs) + "]"

def emit_layer2(c):
    cfg, t, n = c["cfg"], c["cfg"]["t"], c["cfg"]["n"]
    out = []
    for p in cfg["sieve_primes"]:
        allow = c["allow"][p]
        out.append(f"theorem mod{p}_t{t} {{x y : ℕ}}")
        out.append(f"    (h : x ^ 2 + x + 1 = repunit y {n}) :")
        out.append(f"    y % {p} ∈ {lst(allow)} := by")
        out.append("  by_contra hcon")
        out.append(f"  have hlt : y % {p} < {p} :=")
        out.append("    Nat.mod_lt y (by norm_num)")
        disj = " ∨ ".join(f"y % {p} = {r}" for r in range(p))
        out.append(f"  have hcases : {disj} := by omega")
        out.append("  rcases hcases with " +
                   " | ".join(["hmod"] * p))
        for r in range(p):
            if r in allow:
                out.append(f"  · rw [hmod] at hcon")
                out.append(f"    exact absurd (by decide) hcon"
                           f"  -- r = {r} allowed")
            else:
                out.append(f"  · exact kill_mod_residue"
                           f" (p := {p}) (r := {r})")
                out.append("      (cast_eq_of_mod (by norm_num)"
                           " hmod) (by decide) h")
        out.append("")
    return out

def emit_curve(c):
    cfg, t, n = c["cfg"], c["cfg"]["t"], c["cfg"]["n"]
    step, bound = cfg["step"], cfg["bound"]
    nonforcing = [p for p in cfg["sieve_primes"]
                  if p not in cfg["forcing_primes"]]
    out = emit_layer2(c)
    conds = [f"decide (({step} * k) % {p} ∈ {lst(c['allow'][p])})"
             for p in nonforcing]
    out.append(f"def check{t} (k : ℕ) : Bool :=")
    out.append("  " + " && ".join(conds))
    out.append("")
    out.append(f"theorem check{t}_filter :")
    out.append(f"    (List.range {c['k_max'] + 1}).filter check{t}")
    out.append(f"      = {lst(c['ks'])} := by decide")
    out.append("")
    out.append(f"theorem no_t{t}_branchA {{x y : ℕ}}"
               f" (hy1 : 12 ≤ y) (hy2 : y < {bound})")
    out.append(f"    (h12 : y % 12 = 0)"
               f" (h : x ^ 2 + x + 1 = repunit y {n}) : False := by")
    if t == 20:
        out += [
            "  obtain ⟨a, rfl⟩ : 12 ∣ y :=",
            "    Nat.dvd_of_mod_eq_zero h12",
            "  have h5dvd : 5 ∣ 12 * a :=",
            "    Nat.dvd_of_mod_eq_zero (by simpa using mod5_t20 h)",
            "  have h5 : 5 ∣ a :=",
            "    Nat.Coprime.dvd_of_dvd_mul_left",
            "      (by decide : Nat.Coprime 5 12) h5dvd",
            "  obtain ⟨b, rfl⟩ := h5",
            "  have h41dvd : 41 ∣ 12 * (5 * b) :=",
            "    Nat.dvd_of_mod_eq_zero (by simpa using mod41_t20 h)",
            "  rw [← mul_assoc] at h41dvd",
            "  have h41 : 41 ∣ b :=",
            "    Nat.Coprime.dvd_of_dvd_mul_left",
            "      (by decide : Nat.Coprime 41 (12 * 5)) h41dvd",
            "  obtain ⟨k, rfl⟩ := h41",
            "  have hyk : 12 * (5 * (41 * k)) = 2460 * k := by ring",
        ]
    else:
        out += [
            "  obtain ⟨k, rfl⟩ : 12 ∣ y :=",
            "    Nat.dvd_of_mod_eq_zero h12",
            "  have hyk : 12 * k = 12 * k := rfl",
        ]
    out.append(f"  have hklt : k < {c['k_max'] + 1} := by omega")
    for p in nonforcing:
        out.append(f"  have hr{p} : ({step} * k) % {p}"
                   f" ∈ {lst(c['allow'][p])} := by")
        out.append(f"    have := mod{p}_t{t} h")
        out.append("    rwa [hyk] at this")
    tuple_parts = [f"hr{p}" for p in nonforcing]
    tup = tuple_parts[0]
    for part in tuple_parts[1:]:
        tup = f"⟨{tup}, {part}⟩"
    out.append(f"  have hcheck : check{t} k = true := by")
    out.append(f"    simp only [check{t}, decide_eq_true_eq,"
               " Bool.and_eq_true]")
    out.append(f"    exact {tup}")
    out.append(f"  have hmem : k ∈ (List.range {c['k_max'] + 1})"
               f".filter check{t} :=")
    out.append("    List.mem_filter.mpr"
               " ⟨List.mem_range.mpr hklt, hcheck⟩")
    out.append(f"  rw [check{t}_filter] at hmem")
    out.append("  rcases hmem with " +
               " | ".join(["rfl"] * len(c["ks"])))
    for y, w in zip(c["survivors"], c["witnesses"]):
        out.append(f"  · exact kill_mod (p := {w}) (by decide) h"
                   f"  -- y = {y}")
    out.append("")
    return out

HEADER = """-- GENERATED FILE, do not hand-edit; regenerate with
-- drafts/gen_t20_t21_finite.py (see drafts/sweep_cert_gen_apply.md).
-- Branch A finite sweep certificates: t = 20, y < 1800000,
-- 19 survivors; t = 21, y < 12800, 24 survivors. Closure of
-- t = 20/21 Branch A additionally requires the landed height
-- corollaries supplying the bound hypotheses.
-- Credit: Gemini (Google) Neon High, theorem guidance.
import Mathlib.Algebra.BigOperators.Group.Finset.Basic
import Mathlib.Algebra.BigOperators.Ring.Finset
import Mathlib.Data.Finset.Range
import Mathlib.Data.ZMod.Basic
import Mathlib.Tactic.IntervalCases
import Mathlib.Tactic.NormNum

namespace GoormaghtighH2T20T21Finite

def repunit (y n : ℕ) : ℕ := ∑ i ∈ Finset.range n, y ^ i

theorem kill_mod_residue {n p x y r : ℕ} (hy : (y : ZMod p) = r)
    (hc : ∀ a : ZMod p, a ^ 2 + a + 1
      ≠ ∑ i ∈ Finset.range n, (r : ZMod p) ^ i)
    (h : x ^ 2 + x + 1 = repunit y n) : False := by
  apply hc (x : ZMod p)
  have h' := congrArg (fun m : ℕ => (m : ZMod p)) h
  simp only [repunit, Nat.cast_add, Nat.cast_pow, Nat.cast_one,
    Nat.cast_sum, hy] at h'
  exact h'

theorem kill_mod {n p x y : ℕ}
    (hc : ∀ a : ZMod p, a ^ 2 + a + 1
      ≠ ∑ i ∈ Finset.range n, (y : ZMod p) ^ i)
    (h : x ^ 2 + x + 1 = repunit y n) : False :=
  kill_mod_residue rfl hc h

theorem cast_eq_of_mod {p y r : ℕ} (hr : r < p) (h : y % p = r) :
    (y : ZMod p) = r := by
  rw [ZMod.natCast_eq_natCast_iff]
  show y % p = r % p
  rw [Nat.mod_eq_of_lt hr]
  exact h

"""

def main():
    ap = argparse.ArgumentParser()
    ap.add_argument("--dry-run", action="store_true")
    ap.add_argument("--out", default="h2_t20_t21_finite.lean")
    ap.add_argument("--manifest",
                    default="drafts/gen_t20_t21_finite.manifest.json")
    args = ap.parse_args()
    curves = [compute(cfg) for cfg in CONFIG]
    lines = [HEADER]
    for c in curves:
        lines += emit_curve(c)
    lines.append("end GoormaghtighH2T20T21Finite")
    lean = "\n".join(lines) + "\n"
    for bad in ["native_decide", "sorry", "#", chr(34)]:
        if bad in lean:
            fail("global", "lint_scan", bad)
    manifest = {
        "config": CONFIG,
        "curves": [
            dict(t=c["cfg"]["t"], bound=c["cfg"]["bound"],
                 allowed={str(p): c["allow"][p]
                          for p in c["cfg"]["sieve_primes"]},
                 survivors=c["survivors"], ks=c["ks"],
                 witnesses=c["witnesses"], k_max=c["k_max"],
                 decides=c["decides"],
                 max_p=max(c["cfg"]["sieve_primes"]))
            for c in curves],
        "lean_lines": lean.count("\n"),
        "lean_sha256": hashlib.sha256(lean.encode()).hexdigest(),
        "generator_sha256": hashlib.sha256(
            Path(__file__).read_bytes()).hexdigest()
        if Path(__file__).exists() else None,
    }
    if args.dry_run:
        print(json.dumps(manifest, indent=2, sort_keys=True))
    else:
        Path(args.out).write_text(lean)
        Path(args.manifest).write_text(
            json.dumps(manifest, indent=2, sort_keys=True) + "\n")
    for c in curves:
        print(f"RESULT gen_t20_t21 t{c['cfg']['t']}"
              f" survivors={len(c['survivors'])}"
              f" k_max={c['k_max']} decides={c['decides']}"
              f" max_p={max(c['cfg']['sieve_primes'])}")
    print("RESULT gen_t20_t21 PASS"
          + (" dry-run" if args.dry_run else ""))

if __name__ == "__main__":
    main()
# GEN-END
```

Known first-check risks, in order: (i) `by simpa using mod5_t20 h`
/ `mod41_t20 h` — inner goal is `(12*a) % 5 = 0` resp.
`(12*(5*b)) % 41 = 0`, hypothesis is singleton-list membership;
`simpa` must close via `List.mem_singleton` simp normal form.
Association for 41 is handled explicitly (`rw [← mul_assoc]`,
coprime factor `12 * 5` named in the `by decide` type), so a
failure here is the singleton-membership simp step only; fix in
generator template with `List.mem_singleton.mp` and regenerate.
(ii) `omega` closing the 59-way disjunction at p=59 and
`hklt` from `hy2` after substitution (constant-coefficient
multiplication, should be fine). (iii) filter `decide` kernel
cost at range 1067 (expected trivial). (iv) `rcases hmem with
rfl | …` — membership in a literal list reduces to a disjunction
of `k = <lit>`; `rfl` pattern substitutes `k`. If rcases shape
differs, `simp only [List.mem_cons, List.mem_singleton] at hmem`
first, in generator template.

## Friction footer

- Trouble: spec §4.4 Bool-check conversion and §4.3
  `interval_cases` shape were both untested Lean shapes; a
  generator emitting either verbatim risks burning the first
  serialized check on plumbing, not mathematics.
  Rule: generator apply sheets pick the lowest-risk shape per
  layer up front (explicit disjunction, filter-decide,
  `decide`-conjunct check), state the deviation from spec, and
  pre-register the exact template edit for each named risk —
  regeneration is cheap, serialized check slots are not.
- Trouble: `Nat.Coprime.dvd_of_dvd_mul_left` association
  (`12 * (5 * (41 * k))` vs `(12 * 5) * (41 * k)`) is invisible
  until elaboration; t22 precedent only covers one forcing
  prime. Rule: multi-forcing-prime interface proofs name the
  association/coprime factor per step in the apply sheet before
  first check.
- Repeat-of-logged: bound strictness (`y < 1800000` /
  `y < 12800`, k_max 731/1066 not 1083) — config copies proved
  corollary integers; generator derives and asserts k_max.
