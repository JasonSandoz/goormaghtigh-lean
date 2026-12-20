# Sweep certificate generator spec (t = 20 / t = 21, Branch A)

Date: 2026-12-19. Status: specification only. No Lean run, no git,
no heavy CAS by this agent. Light Python enumeration only (one
recomputation, §2). This spec turns
`drafts/t20_t21_sweep_certificate.md` (design) into an exact,
implementable generator contract. The generator itself and the
generated Lean file are main-agent work; Lean checking is serialized,
main agent only.

## 0. Headline

One deterministic Python script, `drafts/gen_t20_t21_finite.py`
(proposed name), reads a hard-coded config (§1), recomputes allowed
residues / survivors / witnesses from first principles (§2), asserts
the expected counts and bounds (§3), and emits
`h2_t20_t21_finite.lean` (§4) plus a machine-readable manifest (§5).
Nothing numeric is hand-copied from any design doc into the Lean
file: every residue list, survivor, `k` value, and witness prime in
the output is computed by the script in the same run that emits it.
The range-`decide` theorems in the emitted file are the safety net:
if the survivor list were wrong, Lean checking fails loudly rather
than silently closing a curve.

Two corrections to the design doc, found by the §2 recomputation and
baked into this spec:

1. **Bounds are strict and exact.** The height-corollary patch plan
   (`drafts/branchA_const202_corollary.md`) proves
   `t=20 ⇒ y < 1800000` and `t=21 ⇒ y < 12800`, not the design doc's
   `y ≤ 1800000` / `y ≤ 13000`. The generator config uses the strict
   bounds; survivor sets are unchanged (largest survivors 1758900
   and 12792), and `k` caps become `k ≤ 731` (t20, `y = 2460k`) and
   `k ≤ 1066` (t21, `y = 12k`; design doc said 1083 from the looser
   13000 bound — do not reuse 1083).
2. **The design doc's t21 survivor table is wrong as printed:** it
   lists 23 rows under a "24 survivors" heading, omits `y = 11088`
   (`k = 924`, witness `p = 5`), and is not sorted (11832 before
   11496). The recomputed sorted list in §2 is authoritative. This
   is exactly the failure mode the generator + range-decide design
   exists to make impossible; see friction footer.

Closure remains conditional on the `202/100` Branch A height
corollary landing in checked Lean. The generator does not prove,
assume, or quote the height bound; it emits interface theorems with
the bound as a hypothesis (§4.5).

## 1. Config (single source of truth inside the script)

```python
CONFIG = [
  dict(t=20, n=40, bound=1800000, bound_strict=True,
       sieve_primes=[5, 11, 41, 17, 23],
       step=2460,            # lcm(12, 5, 41); derived, then asserted
       forcing_primes=[5, 41],   # allowed residues == [0]
       expected_survivors=19, expected_k_max=731),
  dict(t=21, n=42, bound=12800, bound_strict=True,
       sieve_primes=[29, 17, 59, 47],
       step=12,
       forcing_primes=[],
       expected_survivors=24, expected_k_max=1066),
]
WITNESS_PRIMES = [2,3,5,7,11,13,17,19,23,29,31,37,41,43,47,53]
```

Rules:

- `bound`/`bound_strict` must be copied from the height corollary's
  proved statement at generation time, not from this spec. If the
  corollary lands with different integers (e.g. the pre-registered
  `203/100` fallback, or `y < 2000000`), update config, rerun, and
  let the assertions in §3 re-derive `expected_*` — never edit the
  generated Lean by hand to match a new bound.
- `sieve_primes` order is fixed as above (mechanism primes first at
  t20; empirical order at t21). Order affects only emitted lemma
  order, not correctness.
- No other tunables. In particular no flag to skip assertions, no
  `--force`, no partial-curve mode. A run either emits both curves
  fully asserted or emits nothing (§3, fail-before-write).

## 2. Computation (exact definitions; recomputed 2026-12-19)

For curve `t`, `n = 2t`, prime `p`:

- `repunit_mod(r, n, p) = sum(pow(r, i, p) for i in range(n)) % p`.
  Use modular exponentiation per term; never form `y**n` for
  survivor-scale `y` in the generator (the exploratory sweep
  `drafts/t20_t21_sweep.py` does form it — that script is evidence,
  not the generator).
- `square_values(p) = {(a*a + a + 1) % p for a in range(p)}`.
- `allowed(t, p) = [r for r in range(p)
  if repunit_mod(r, 2t, p) in square_values(p)]`, ascending.
- Survivors: `y` with `12 ≤ y < bound`, `y % 12 == 0`, and
  `y % p in allowed(t, p)` for every sieve prime, ascending.
  Enumerate `y = step * k` is permitted only after asserting
  `step` is a multiple of 12 and of every forcing prime; the
  reference enumeration is over `range(12, bound, 12)` and the two
  must agree (assert).
- Witness for survivor `y`: smallest `p` in `WITNESS_PRIMES` with
  `repunit_mod(y, 2t, p) not in square_values(p)`. Assert a witness
  exists within the list (max needed: 43 at t20, 53 at t21); if
  none exists, abort — do not silently extend the prime list,
  because witness size is a decide-cost decision (§4.4).

Recomputed values the generator must reproduce (assert, §3):

t20 allowed: `5:[0]`, `11:[0,1]`, `41:[0]`,
`17:[0,1,6,10,12,14]`, `23:[0,5,7,8,11,16,17,18,21]`.
Survivors (`y`, witness): (127920,19) (209100,7) (344400,43)
(378840,13) (595320,7) (622380,7) (804420,7) (831480,29)
(920040,29) (1047960,19) (1055340,19) (1318560,7) (1488300,29)
(1507980,7) (1515360,13) (1542420,7) (1589160,31) (1697400,7)
(1758900,7). `k = y/2460`:
`[52,85,140,154,242,253,327,338,374,426,429,536,605,613,616,627,646,690,715]`.

t21 allowed: `29:[0,1,3,8,10,12,15,26]`, `17:[0,2,4,6,7,8,13]`,
`59:[0,2,3,4,8,12,13,14,15,18,19,21,23,32,34,35,36,37,42,45,46,48,50,52,53,55]`,
`47:[0,1,8,10,12,16,22,23,24,25,28,30,32,34,35,36,37,38,41,43,44]`.
Survivors (`y`, witness): (552,13) (1056,23) (2172,11) (2676,11)
(2796,53) (3408,5) (4728,5) (4824,5) (5580,11) (5844,5) (7044,5)
(7548,5) (8268,5) (8592,37) (9000,19) (9048,5) (10716,23)
(10740,11) (11088,5) (11496,19) (11760,13) (11832,11) (12384,5)
(12792,11). `k = y/12`:
`[46,88,181,223,233,284,394,402,465,487,587,629,689,716,750,754,893,895,924,958,980,986,1032,1066]`.

Performance note: precompute `allowed` once per `(t, p)` and
`square_values` once per `p`. The naive recomputation for this spec
(recomputing `allowed` inside the survivor loop) took ~21 s; the
generator as specified runs in well under a second. Any generator
run taking >10 s is a bug signal, not a reason to add caching
flags.

## 3. Assertions (all must pass before any file is written)

Fail-before-write: compute and assert everything in memory, then
write outputs. On any assertion failure: print
`RESULT gen_t20_t21 FAIL <curve> <check> <values>`, exit nonzero,
write nothing (no partial Lean file, no manifest update).

Per curve:

1. `n == 2*t`; every sieve/witness prime is prime (trial division
   in-script; do not trust the config literals).
2. `allowed(t, p)` equals the §2 list for each sieve prime
   (guards against silent config edits changing the mathematics).
3. Forcing primes: `allowed == [0]`; `step == lcm(12, *forcing)`
   at t20 (`2460`), `step == 12` at t21; `step % 12 == 0`.
4. Survivors: strictly ascending, unique, count ==
   `expected_survivors`, each `12 ≤ y < bound`, `y % 12 == 0`,
   `y % step == 0`, passes every sieve prime; and completeness by
   independent enumeration over `range(12, bound, 12)` (not just
   over `step` multiples).
5. `k` list: `k == y // step` exact for each survivor, ascending;
   `k_max == (bound - 1) // step == expected_k_max`
   (731 / 1066); smallest survivor `k ≥ 1`.
6. Witnesses: each survivor's witness is in `WITNESS_PRIMES`,
   actually kills (`repunit_mod` value outside `square_values`),
   and is the smallest such prime in the list (determinism).
7. Decide census: total bad-residue decides
   `sum(p - len(allowed))` == 78 (t20) / 90 (t21), 168 total;
   max modulus 59. Print census in manifest; abort if a config
   change pushes max modulus above 59 without a spec update
   (decide-cost gate, design doc §4 rejects p = 101).

Global: output Lean contains no `native_decide`, no `sorry`, no
`#` commands, no double-quote characters (LTS lint set); imports are
exactly the §4.1 list. The script checks these by scanning its own
emitted string before writing.

## 4. Emitted Lean file (`h2_t20_t21_finite.lean`)

### 4.1 Header and imports

Generated-file header (comment only): generator name, config
(bounds, sieve primes, survivor counts), date, "do not hand-edit;
regenerate", credit line `Gemini (Google) Neon High, theorem
guidance` (repo convention), and the conditional-status sentence:
closure of t20/t21 Branch A additionally requires the height
corollary supplying the bound hypothesis. No `#print axioms` or
other `#` command in the file; axiom verification is done in a
scratch file by the main agent.

Imports copied verbatim from the checked
`h2_t22_y4096_ext.lean:44-49`, first green before any minimisation
(agents.md rule):

```lean
import Mathlib.Algebra.BigOperators.Group.Finset.Basic
import Mathlib.Algebra.BigOperators.Ring.Finset
import Mathlib.Data.Finset.Range
import Mathlib.Data.ZMod.Basic
import Mathlib.Tactic.IntervalCases
import Mathlib.Tactic.NormNum
```

Namespace: `GoormaghtighH2T20T21Finite` (proposed; must not collide
with `GoormaghtighH2T22Ext`).

### 4.2 Layer 1 — primitives (generalised `n`)

`repunit (y n : ℕ) : ℕ := ∑ i ∈ Finset.range n, y ^ i` — argument
order `(base, length)`, matching `Goormaghtigh.repunit y n` usage in
`lab/tree/R1.lean` and the t22 file; no adapter lemma needed if
assembly consumes this `repunit`, otherwise assembly adds the
equality lemma (generator does not emit it).

`kill_mod_residue`, `kill_mod`, `cast_eq_of_mod` exactly as design
doc §2 Layer 1, with `n` explicit-implicit as there and proofs
copied in shape from t22 (`congrArg` cast + `simp only
[repunit, Nat.cast_add, Nat.cast_pow, Nat.cast_one, Nat.cast_sum,
hy]`). One copy serves both curves.

### 4.3 Layer 2 — residue restriction lemmas

One lemma per (curve, sieve prime), named e.g. `mod41_t20`,
`mod59_t21`:

```lean
theorem mod41_t20 {x y : ℕ} (h : x^2 + x + 1 = repunit y 40) :
    y % 41 ∈ [0] := by
  by_contra hcon
  have hlt : y % 41 < 41 := Nat.mod_lt _ (by norm_num)
  -- generator spells out one line per bad residue r:
  -- interval_cases / rcases disjunction, then per case:
  -- exact kill_mod_residue (p := 41) (r := r)
  --   (cast_eq_of_mod (by norm_num) hr) (by decide) h
  -- and discharges allowed residues against hcon by simp at hcon
```

Generator requirements: bad residues spelled out individually (no
`<;>`-only plumbing whose failure mode is opaque), allowed residues
discharged against `hcon` explicitly, list literal in the statement
is exactly `allowed(t, p)` ascending. For forcing primes the
statement `y % p ∈ [0]` is additionally wrapped by the interface
proof into `p ∣ y` via `Nat.dvd_of_mod_eq_zero` (after `simp` on
the singleton membership); generator emits that step inline in
§4.5, not as separate lemmas.

Pre-registered fallback if `interval_cases hr : y % p` shape fails:
emit the explicit disjunction `y % p = 0 ∨ … ∨ y % p = p-1` proved
by `omega` from `hlt`, `rcases` it (t22 `five_dvd_of_sol` shape).
Generator takes a `--layer2-shape=interval|disjunction` switch
only if the main agent's first check forces it; default `interval`,
and whichever shape lands green is recorded in the manifest.

### 4.4 Layer 3 — range decide + witness kills

Per curve, Bool check over the non-forcing sieve restrictions
(t20: mod 11/17/23 on `2460*k`; t21: mod 29/17/59/47 on `12*k`),
using `||`-chains of `=` comparisons from the start rather than
list `∈` (design doc lists `∈` first with `||` as fallback; this
spec inverts that — `||` chains have no instance-reduction risk and
the lists are short; if file size/elaboration surprises, revisit
with evidence):

```lean
def check20 (k : ℕ) : Bool :=
  ((2460*k) % 11 = 0 || (2460*k) % 11 = 1) &&
  ((2460*k) % 17 = 0 || … ) &&
  ((2460*k) % 23 = 0 || … )

theorem check20_survivors : ∀ k ≤ 731, check20 k = true →
    k ∈ [52, 85, …, 715] := by decide
```

`t21`: `∀ k ≤ 1066, check21 k = true → k ∈ [46, 88, …, 1066]`.
Note `k = 1066` is both cap and survivor at t21 — correct, not an
off-by-one; the assertion `k_max == (bound-1)//step` in §3 is what
guards this. If a single range `decide` is slow/stack-heavy,
chunk into blocks of 128 `k`-values with per-chunk survivor lists
(mechanical split, same generator code path with a chunk-size
constant); chunking is a main-agent decision after first check
timing, recorded in manifest.

Witness kills: after `rcases` on survivor membership and
substituting `y = step * k` (with `k` concrete), one line per
survivor: `exact kill_mod (p := <witness>) (by decide) h`, trailing
comment `-- y = <y>`. Sorted by `y` ascending, always.

### 4.5 Interface theorems

```lean
theorem no_t20_branchA {x y : ℕ} (hy1 : 12 ≤ y) (hy2 : y < 1800000)
    (h12 : y % 12 = 0) (h : x^2 + x + 1 = repunit y 40) : False
theorem no_t21_branchA {x y : ℕ} (hy1 : 12 ≤ y) (hy2 : y < 12800)
    (h12 : y % 12 = 0) (h : x^2 + x + 1 = repunit y 42) : False
```

Proof skeleton emitted by generator: `12 ∣ y` from `h12`; t20 also
`5 ∣ y`, `41 ∣ y` from Layer 2 forcing lemmas, combined to
`y = 2460 * k` via `Nat.Coprime.dvd_of_dvd_mul_left` steps (t22
shape, spelled out); `k ≤ k_max` and `1 ≤ k` by `omega` from
`hy1/hy2` after substitution; non-forcing restrictions from Layer 2
converted to `check<curve> k = true` by `simp [check<curve>]` +
`omega`-free rewriting of each membership (generator emits the
conversion explicitly per prime; if `simp` normal form fights,
fallback is `decide`-free `Bool` reflection via
`List.mem` lemmas — main agent adjudicates at first check);
range-decide gives `k ∈ […]`; `rcases` + witness kills close.

The bound hypothesis shape (`y < 1800000`, strict) must match the
height corollary's conclusion verbatim at wiring time; if the
corollary instead gives `y ≤ <smaller>`, assembly adapts with
`omega`, generator unchanged.

## 5. Manifest and dry-run protocol

Each run writes `drafts/gen_t20_t21_finite.manifest.json`:
config echo, allowed lists, survivors with `k`/witness/`R mod p`,
decide census, emitted-file line count and SHA-256, generator
SHA-256, timestamp. Manifest is the diff surface for regeneration:
any change in survivors/witnesses/census between runs must be
visible as a manifest diff and explained by a config change.

Dry-run mode `--dry-run`: full computation + assertions + manifest
to stdout, no files written. Required before first real run and
after any generator edit (agents.md: script changes ship a
dry-run). Expected dry-run tail:

```
RESULT gen_t20_t21 t20 survivors=19 k_max=731 decides=78 max_p=41
RESULT gen_t20_t21 t21 survivors=24 k_max=1066 decides=90 max_p=59
RESULT gen_t20_t21 PASS dry-run
```

Determinism: no dict-order, set-order, timestamp, or randomness in
the emitted Lean (timestamp lives only in manifest). Two runs from
the same config produce byte-identical Lean; assert by SHA-256 in
the dry-run protocol (run twice, compare).

## 6. Check protocol (main agent, serialized)

1. Land/confirm height corollary bound integers; set config.
2. `--dry-run` twice; identical manifest hashes; counts 19/24.
3. Real run; inspect generated header + interface statements only
   (not the 168 decide lines).
4. Quiesce swarm; `./h2_check.sh h2_t20_t21_finite.lean
   drafts/check_20261219_t20_t21_finite.log`. Accept EXIT:0.
   Estimate 1–4 min (design doc §2 census; unmeasured).
5. Axioms in scratch: standard three only. LTS lint scan.
6. Same turn: STATUS/OBLIGATIONS/plan update; t20/t21 Branch A
   closure conditional only on height corollary; C70 ECM and
   deg-41 bnfinit parked off critical path (not deleted).
7. Failure handling: Layer-2 shape → §4.3 fallback; range-decide
   cost → §4.4 chunking; p=59 decide cost → drop 59, accept 55
   survivors (sieve {29,17,47}, config change + spec note, counts
   re-asserted — never hand-prune the survivor list).

## Friction footer

- Trouble: design doc survivor table (§3 there) printed 23 rows
  for a claimed 24, omitted `y = 11088`, unsorted — hand-typed
  table drift, caught only by recomputation for this spec.
  Rule: survivor/witness tables in prose are never inputs to
  anything; generator recomputes and asserts count + sortedness +
  completeness by independent enumeration, and range-`decide`
  makes any residual list error fail loudly in Lean.
- Trouble: three bound forms in circulation for the same curves
  (`y ≤ 1.7e6` swept, `y ≤ 1800000`/`13000` design, `y < 1800000`/
  `y < 12800` corollary plan; `k ≤ 1083` vs correct `1066`).
  Rule: generator config copies bound + strictness verbatim from
  the proved corollary statement; `k_max` is always derived as
  `(bound-1)//step` and asserted, never quoted from prose.
- Trouble: naive allowed-residue recomputation inside the survivor
  loop took ~21 s and backgrounded, risking a second heavy job
  beside serialized work. Rule: generator specs state the
  precomputation shape (allowed/square-values once per prime) and
  an expected runtime ceiling; light-Python briefs still budget
  CPU on this 4-core box.
- Repeat-of-logged: q-sieve mechanism is t20-only (5/11/41);
  t21 primes are empirical — generator config keeps
  `forcing_primes` explicit per curve so the mechanism is never
  silently assumed at t21.
