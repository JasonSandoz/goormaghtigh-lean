# t = 20 / t = 21 Branch A finite sweep certificate design

Date: 2026-12-19. Status: design only. No Lean run, no git, no heavy
CAS by this agent. Light Python enumeration only. Equation in desk
coordinates throughout: `x^2 + x + 1 = R_{2t}(y)`,
`R_n(y) = sum_{i<n} y^i`, Branch A slice `y % 12 = 0`, `y >= 12`.

## 0. Headline

Both curves close by a finite modular-sieve certificate, conditional
only on the Branch A spectral height corollaries
(`drafts/spectral_branchA_p3_audit.md` §4–§5, constant `202/100`,
**not yet landed/checked in Lean**):

- t = 20: `y <= 1.8 * 10^6`. Sieve primes 5, 11, **41**, 17, 23 leave
  **19 survivors**, each killed by a named witness prime `<= 43`.
  No C70 factorisation, no ECM, no degree-39 field.
- t = 21: `y <= 13000`. Sieve primes 29, 17, 59, 47 leave
  **24 survivors**, each killed by a named witness prime `<= 53`.
  No degree-41 bnfinit.

The certificate reuses the already-checked t = 22 pattern
(`h2_t22_y4096_ext.lean`: `kill_mod_residue` / `kill_mod` /
`cast_eq_of_mod`, `decide` certificates in `ZMod p`), generalised
from `n = 44` to arbitrary `n`, plus one Bool range-`decide` per
curve instead of 731 / 1083 `interval_cases` goals.

**Bound-rounding warning (load-bearing).** The main-agent sweep ran
to `y <= 1.7 * 10^6` (141666 candidates, no hits;
`drafts/sweep_20261219_t20_t21.log`). The audit's t = 20 bound is
`L <= 14.37`, i.e. `y <= e^14.37 ≈ 1.74 * 10^6`, rounded in the
audit to `y <= 1.8 * 10^6`. **1.7e6 does not cover 1.74e6.** This
design therefore certifies to `y <= 1800000`; the gap range
`1.7e6 < y <= 1.8e6`, `y % 12 = 0` was re-swept in Python by this
agent: no hits. t = 21 is safe as swept: `e^9.42 ≈ 12333 < 13000`.
Whoever lands the height corollary must state the integer bound it
actually proves and check it against 1800000 / 13000 before wiring;
if it proves only `y <= 1740000`-shaped output, that is still
`<= 1800000`, so the certificate below applies unchanged.

Also note the certificate covers **all** `12 <= y <= bound`, not just
`y > 2000`: given the height corollary, t = 20 and t = 21 Branch A
close outright, with no dependence on the `y <= 2000` assembly for
these two `t`.

## 1. Verification of the q = 5, 11 sieve claims (t = 20)

Claims as received: q = 5 forces `y ≡ 0 (mod 60)` (with
`y ≡ 0 (mod 12)`); q = 11 leaves `y ≡ 0, 1 (mod 11)`; combined
`~5151` values `<= 1.7e6`. **Verified, with one count correction
and one strengthening.**

Allowed residues (residue `r` such that `x^2+x+1 = R_{40}(r)` is
solvable in `ZMod q`), recomputed exactly:

| q | allowed `y mod q`, t = 20 | allowed, t = 21 |
|---|---|---|
| 5 | {0} | {0,1,2} |
| 11 | {0,1} | {0,1,2,6,8,9} |
| 41 | **{0}** | (21 residues, useless) |
| 17 | {0,1,6,10,12,14} | {0,2,4,6,7,8,13} |
| 23 | {0,5,7,8,11,16,17,18,21} | {0,1,3,4,5,6,8,9,10,11,13,17,20} |
| 29 | (14 residues) | {0,1,3,8,10,12,15,26} |
| 47 | (26 residues) | {0,1,8,10,12,16,22,23,24,25,28,30,32,34,35,36,37,38,41,43,44} |
| 59 | (34 residues) | 26 residues, §3 |

Mechanism (why q ≡ 2 mod 3 works here, and exactly when): if prime
`q ≡ 2 (mod 3)` and `q - 1 ∣ 2t`, then for `y not ≡ 0, 1 (mod q)`,
`y^{2t} = 1` in `ZMod q`, so `(y-1) R_{2t}(y) = y^{2t} - 1 = 0`
gives `R_{2t}(y) = 0`, and `x^2 + x + 1 = 0` has discriminant `-3`,
a non-residue mod q since `q ≡ 2 (mod 3)`. The remaining residues
are checked directly: `y ≡ 0` gives `R = 1`, always survivable
(this is why **no pure modular sieve can kill every residue** — the
`y ≡ 0` class survives every prime; a finite survivor list plus
per-survivor witnesses is unavoidable). `y ≡ 1` gives `R_{2t} = 2t`:
t = 20: `40 ≡ 0 (mod 5)` (values of `x^2+x+1 mod 5` are {1,2,3},
dead), `40 ≡ 7 (mod 11)` (alive, `x = 2`), `40 ≡ 40 (mod 41)`
(dead).

- t = 20, `2t = 40`: primes with `q - 1 ∣ 40`, `q ≡ 2 (mod 3)` are
  exactly **5, 11, 41**. The received claim used 5 and 11; **41 is
  the strongest of the three** (allowed density 1/41) and was
  missing. With 5 + 11 only: 5150 candidates `12 <= y <= 1.7e6`
  (5151 including `y = 0`; the received "~5,151" is that count).
  Adding 41: `y ≡ 0 (mod lcm(12,5,41) = 2460)`, `y mod 11 ∈ {0,1}`
  gives **125** candidates `<= 1.7e6`, 132 `<= 1.8e6`.
- t = 21, `2t = 42`: primes with `q - 1 ∣ 42` are 2, 3, 7, 43, none
  `≡ 2 (mod 3)` except 2. **The q ≡ 2 (mod 3) sieve does not
  transfer to t = 21** (table above: q = 5, 11 allow 3 and 6
  residues). t = 21 sieve primes below are empirical (smallest
  allowed-density primes found by enumeration), not from this
  mechanism. Do not quote the mechanism for t = 21.

Survivor counts (exact enumeration, `y % 12 = 0`, `y >= 12`):

t = 20, bound 1800000 (141666+ candidates at 1.7e6, 150000 at 1.8e6):

| sieve primes | survivors |
|---|---|
| 5, 11 | 5454 |
| 5, 11, 41 | 132 |
| 5, 11, 41, 17 | 47 |
| 5, 11, 41, 17, 23 | **19** |
| + 101 | 10 (not adopted, §4) |

t = 21, bound 13000 (1083 candidates):

| sieve primes | survivors |
|---|---|
| 29 | 298 |
| 29, 17 | 124 |
| 29, 17, 59 | 57 |
| 29, 17, 59, 47 | **24** |
| 29, 17, 101, 59 | 23 (not adopted, §4) |

## 2. Certificate architecture (both curves)

Three layers, all `decide`-based, no `native_decide` (forbidden),
standard axioms only. Imports: copy verbatim from
`h2_t22_y4096_ext.lean:44-49` (BigOperators basic/ring, Finset.Range,
ZMod.Basic, IntervalCases, NormNum); minimise only after first green.

**Layer 1 — modular kill primitives.** Generalise the checked t22
lemmas from `44` to a variable `n`:

```lean
def repunit (y n : ℕ) : ℕ := ∑ i ∈ Finset.range n, y ^ i

theorem kill_mod_residue {n p x y r : ℕ} (hy : (y : ZMod p) = r)
    (hc : ∀ a : ZMod p, a ^ 2 + a + 1
      ≠ ∑ i ∈ Finset.range n, (r : ZMod p) ^ i)
    (h : x ^ 2 + x + 1 = repunit y n) : False
theorem kill_mod {n p x y : ℕ} (hc : ...) (h : ...) : False
theorem cast_eq_of_mod {p y r : ℕ} (hr : r < p) (h : y % p = r) :
    (y : ZMod p) = r
```

Proofs identical to t22 file (cast equation to `ZMod p`, simp casts).

**Layer 2 — residue restriction lemmas.** One per sieve prime,
statement in list-membership form to feed Layer 3 verbatim:

```lean
theorem mod41_t20 {x y : ℕ} (h : x^2+x+1 = repunit y 40) :
    y % 41 ∈ [0] := by
  by_contra hcon
  have hlt : y % 41 < 41 := Nat.mod_lt _ (by norm_num)
  interval_cases hr : y % 41 <;> simp_all
    -- 40 goals, each: exact kill_mod_residue (cast_eq_of_mod ...) (by decide) h
```

In generated code, spell the 40 case lines out (as t22 file spells
its 4) rather than relying on `<;>` plumbing: each bad residue `r`
gets `exact kill_mod_residue (p := 41) (r := r)
(cast_eq_of_mod (by norm_num) hr) (by decide) h`. The `decide`
certificate is `∀ a : ZMod p, a^2+a+1 ≠ ∑ i<40, (r : ZMod p)^i`:
kernel evaluates `p` values of `a`, each a 40-term sum in `ZMod p`.
Decide-certificate census:

| curve | prime | allowed | bad-residue decides | kernel ZMod ops ≈ bad × p × 2t |
|---|---|---|---|---|
| t20 | 5 | 1 | 4 | 800 |
| t20 | 11 | 2 | 9 | 3,960 |
| t20 | 41 | 1 | 40 | 65,600 |
| t20 | 17 | 6 | 11 | 7,480 |
| t20 | 23 | 9 | 14 | 12,880 |
| t21 | 29 | 8 | 21 | 25,578 |
| t21 | 17 | 7 | 10 | 7,140 |
| t21 | 59 | 26 | 33 | 81,774 |
| t21 | 47 | 21 | 26 | 51,324 |

Total 168 decide certificates, ≈ 257k small-modulus operations.
Largest single certificate: t21 p = 59 (59 values × 42 terms).
For scale, the checked t22 extension (35 goals, decides up to
p = 23, 44-term sums) checked in 14 s. This file is roughly an
order of magnitude more decide work; estimate **1–4 minutes**
serialized, dominated by elaboration of the 168 certificates, not
kernel arithmetic. (Estimate, not measured — no Lean run here.)

**Layer 3 — Bool range decide + witness kills.** After Layer 2:

- t = 20: `12 ∣ y`, `5 ∣ y`, `41 ∣ y` give `y = 2460 * k`
  (coprimality steps as in t22 file: `Nat.Coprime.dvd_of_dvd_mul_left`
  twice), `k <= 731` from `y <= 1800000`, `k >= 1` from `y >= 12`.
  Remaining restrictions: `(2460*k) % 11 ∈ [0,1]`,
  `(2460*k) % 17 ∈ [0,1,6,10,12,14]`,
  `(2460*k) % 23 ∈ [0,5,7,8,11,16,17,18,21]`.
- t = 21: `y = 12 * k`, `k <= 1083`, restrictions mod 29/17/59/47
  with allowed lists from §1/§3.

Encode as a Bool check and one range decide per curve:

```lean
def check20 (k : ℕ) : Bool :=
  ((2460*k) % 11 ∈ [0,1]) && ((2460*k) % 17 ∈ [0,1,6,10,12,14])
    && ((2460*k) % 23 ∈ [0,5,7,8,11,16,17,18,21])

theorem check20_survivors : ∀ k ≤ 731, check20 k = true →
    k ∈ [52,85,140,154,242,253,327,338,374,426,429,536,605,613,616,
         627,646,690,715] := by decide
```

Kernel cost: 732 iterations of three mod operations + list scans —
trivial. (List `∈` on `ℕ` literals: use `List.contains`/`decide`
instances that reduce in kernel; if `∈` on lists elaborates to a
non-reducing instance, switch to explicit `||` chains of `=`
comparisons — pre-registered fallback, same survivor list.)
If the single range decide is slow/stack-heavy in kernel, chunk
into blocks of 128 (`∀ k ∈ Finset.range ...` per chunk theorem);
survivor lists per chunk are mechanical splits of the list above.

Then `rcases` the survivor membership (19 / 24 cases), substitute
`y`, and close each with `kill_mod (p := witness) (by decide) h`
using §3 tables. Witness decide: `∀ a : ZMod p, a^2+a+1 ≠
∑ i<2t, (y : ZMod p)^i`, `p <= 53`, trivial.

**Why not chunked direct decide on the sweep itself?** A Bool
`isSquare`-style check per candidate needs `Nat.sqrt` of a
~244-digit number (t20) inside kernel `decide`; `Nat.sqrt` has no
kernel acceleration comparable to `Nat.add/mul/mod`, and 141666
candidates × big-int pow/sqrt in kernel is an unbounded risk
against the 30 min / ~7 GB LTS budget. Python does the sweep at
~8 µs/candidate, but that says nothing about kernel reduction.
The modular certificate above keeps every kernel computation at
modulus `<= 59` and range `<= 1083`. `interval_cases` on
`k <= 731` / `k <= 1083` (731/1083 goals, most closed by
`norm_num` at residue hypotheses) is the fallback if Bool decide
misbehaves; expected several minutes and a ~1800-line generated
file, vs ~400 lines for the Bool design. Bool first.

## 3. Survivor and witness tables (exact, recomputed)

Witness = smallest prime `p` with `R_{2t}(y) mod p` not in
`{a^2+a+1 mod p}`; `R mod p` column is the value the decide
certificate refutes. Any witness prime works; smallest is for
decide cost only.

t = 20, `y = 2460k`, `k <= 731`, sieve {5,11,41,17,23}, 19 survivors:

| y | k | witness p | R40(y) mod p |
|---|---|---|---|
| 127920 | 52 | 19 | 4 |
| 209100 | 85 | 7 | 5 |
| 344400 | 140 | 43 | 19 |
| 378840 | 154 | 13 | 10 |
| 595320 | 242 | 7 | 2 |
| 622380 | 253 | 7 | 5 |
| 804420 | 327 | 7 | 5 |
| 831480 | 338 | 29 | 20 |
| 920040 | 374 | 29 | 10 |
| 1047960 | 426 | 19 | 6 |
| 1055340 | 429 | 19 | 9 |
| 1318560 | 536 | 7 | 2 |
| 1488300 | 605 | 29 | 18 |
| 1507980 | 613 | 7 | 2 |
| 1515360 | 616 | 13 | 2 |
| 1542420 | 627 | 7 | 2 |
| 1589160 | 646 | 31 | 4 |
| 1697400 | 690 | 7 | 2 |
| 1758900 | 715 | 7 | 5 |

t = 21, `y = 12k`, `k <= 1083`, sieve {29,17,59,47}, 24 survivors.
Allowed lists: mod 29 `[0,1,3,8,10,12,15,26]`, mod 17
`[0,2,4,6,7,8,13]`, mod 59
`[0,2,3,4,8,12,13,14,15,18,19,21,23,32,34,35,36,37,42,45,46,48,50,52,53,55]`,
mod 47 `[0,1,8,10,12,16,22,23,24,25,28,30,32,34,35,36,37,38,41,43,44]`.

| y | k | witness p | R42(y) mod p |
|---|---|---|---|
| 552 | 46 | 13 | 10 |
| 1056 | 88 | 23 | 6 |
| 2172 | 181 | 11 | 6 |
| 2676 | 223 | 11 | 4 |
| 2796 | 233 | 53 | 40 |
| 3408 | 284 | 5 | 4 |
| 4728 | 394 | 5 | 4 |
| 4824 | 402 | 5 | 0 |
| 5580 | 465 | 11 | 4 |
| 5844 | 487 | 5 | 0 |
| 7044 | 587 | 5 | 0 |
| 7548 | 629 | 5 | 4 |
| 8268 | 689 | 5 | 4 |
| 8592 | 716 | 37 | 5 |
| 9000 | 750 | 19 | 4 |
| 9048 | 754 | 5 | 4 |
| 10104 | 842 | 5 | 0 |
| 10716 | 893 | 23 | 6 |
| 10740 | 895 | 11 | 5 |
| 11832 | 986 | 11 | 8 |
| 11496 | 958 | 19 | 4 |
| 11760 | 980 | 13 | 9 |
| 12384 | 1032 | 5 | 0 |
| 12792 | 1066 | 11 | 0 |

Do not hand-copy this table into Lean: generation is from the
generator script (§5), and the range-decide theorem (§2 Layer 3)
fails loudly if the survivor list is wrong — that is the safety
net, by design.

## 4. Choices not adopted

- **p = 101** (t20 survivors 19→10; t21 alternative set): residue
  lemma costs 61–58 bad-residue decides at p = 101
  (≈ 101 × 61 × 40 ≈ 246k kernel ops, more than the rest of the
  file combined) to save 9 witness kills. Bad trade.
- **Exact constants C ≈ 1.79** (bounds 3.3e5 / 4.2e3): unnecessary;
  certificate already trivial at C = 2.02 bounds. Do not spend the
  exact-constants work for this.
- **ECM on C70 / t21 bnfinit**: bypassed entirely for Branch A
  closure of t = 20/21, *provided* the height corollary lands.
  C70 still blocks t = 20 Selmer if that route is ever wanted for
  other reasons; it no longer blocks H2 closure at t = 20.
- **General q-lemma in Lean** (prove q ≡ 2 mod 3, q−1 ∣ 2t
  mechanism once): more Mathlib (Legendre symbol / Euler criterion
  for `-3`) than three spelled-out residue lemmas at p = 5, 11, 41
  (53 decides, largest p = 41). Spelled-out wins at this size;
  revisit only if more curves use the mechanism.

## 5. Generation and check protocol (main agent, serialized)

1. Generator script (Python, ~60 lines): enumerate survivors and
   witnesses from the definitions above; emit the Lean file
   (`h2_t20_t21_finite.lean`) with Layer 1–3 spelled out; print
   survivor counts and assert 19 / 24 and `k` bounds 731 / 1083.
   Ship script + generated file together; script changes ship a
   dry-run (agents.md rule).
2. Interface theorem per curve, bound as hypothesis (assembly
   supplies it from the height corollary):
   `no_t20_branchA {x y : ℕ} (hy1 : 12 ≤ y) (hy2 : y ≤ 1800000)
   (h12 : y % 12 = 0) (h : x^2+x+1 = repunit y 40) : False`, and
   t21 analogue with `13000`, `repunit y 42`. Note: if assembly's
   `repunit` is `Goormaghtigh.repunit x n` with argument order
   flipped, add the adapter equality lemma; check against
   `lab/tree/R1.lean` definition before generating.
3. Check: `./h2_check.sh h2_t20_t21_finite.lean
   drafts/check_20261219_t20_t21_finite.log`, quiesce swarm first.
   Accept EXIT:0; verify axioms in scratch (standard three only),
   no `#` commands in the file itself.
4. Likely failure points, pre-registered: (a) list-`∈` Bool
   reduction in range decide → `||`-chain fallback (§2);
   (b) `interval_cases hr : y % p` naming/shape in residue lemmas
   → spell disjunction + `rcases` as t22 file does;
   (c) `decide` at p = 59 elaboration time → split t21 residue
   lemmas into two files / drop p = 59 and accept 55 survivors
   with witness kills (sieve {29,17,47}); (d) repunit argument
   order adapter.
5. Update STATUS/OBLIGATIONS/plan same turn as the check result;
   record that t = 20/21 Branch A closure is then conditional
   *only* on the `202/100` height corollary landing, and remove
   ECM-C70 / deg-41 bnfinit from the H2 critical path (keep as
   parked notes).

## Friction footer

- Trouble: received sieve claim omitted q = 41 (strongest prime,
  same mechanism) and quoted candidate count 5151 including y = 0;
  sweep bound 1.7e6 silently below audit bound 1.74e6/1.8e6.
  Rule: finite-sweep briefs state (i) exact integer bound the
  height corollary will prove, (ii) candidate count with y-range
  endpoints explicit, (iii) all primes from any claimed mechanism
  (enumerate q−1 ∣ 2t, q ≡ 2 mod 3 fully) before quoting counts.
- Trouble: hand-typed survivor table in §3 initially dropped/
  mangled rows (caught on re-read and fixed; range-decide design
  makes such errors fail loudly in Lean rather than silently).
  Rule: survivor/witness
  tables in design docs are illustrative only; Lean generation is
  always from the generator script, never hand-copied, and the
  range-decide survivor list is the checked artefact.
- Repeat-of-logged: notation/mechanism scope (q-sieve mechanism is
  t = 20-only; t = 21 primes empirical) — briefs claiming a sieve
  mechanism state the t-range it covers.
