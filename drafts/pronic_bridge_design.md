# Pronic m=1 bridge design — H2 solution → `(Ψ·Φ^ℓ).y = ±1`

Date: 2026-12-19. Focus H2. Design only: no Lean run, no git, no
heavy CAS. Symbolic identities below verified with sympy (exact,
all `k`); pattern counts by `factorint` on the 19 bases.

## 0. Audit of `drafts/bhv_pronic_audit.md`

Confirmed, with three sharpenings:

1. **BHV hypothesis false as stated** (`Q=0` counterexample),
   repair `Q ≠ 0`, repaired form is honest BHV corollary, still
   unformalized. Agree; do the one-line repair regardless of
   bridge route, a false labelled hypothesis poisons claim
   discipline.
2. **Pronic19 needs no BHV**: non-Wieferich kill
   `h2_pronic_universal_non_wieferich` (`h2_pronic_universal.lean:391`)
   / QuadElt form `:474` applies at sequence level for every
   pronic19 base. Agree.
3. **The bridge is the missing piece** — but it is *not* a single
   `m=1` collapse instantiation. Sharpening the audit §4.4:
   `h2_ruleB_collapse_core` (`h2_trackB_ruleB.lean:371`) takes
   orientation inputs `hA : A^(2t) ∣ phi CA γ`,
   `hB : B^(2t) ∣ phi (conjRoot y CB) γ` as hypotheses. For
   `A=k`, `B=k+1` these are **not** automatic: prime-power
   dichotomy (`h2_gamma_split_at_prime`,
   `h2_trackB_engine.lean:82`) gives an orientation per prime
   power dividing `y`, and orientations can mix across primes
   within `k` or within `k+1` (locally consistent: `x(x+1) ≡ y
   (mod y²)` has CRT-mixed roots `x ≡ 0 / -1` per prime power).
   The `t=1` solution `x=k` has uniform orientation
   (pos on `k`-primes, neg on `k+1`-primes; verified numerically
   `k=2..19`), but nothing yet forces uniformity at `t ≥ 2521`.
   So the bridge = orientation dispatch over prime-power
   patterns + per-pattern kill, exactly the Track B pattern used
   for `y ∈ {6,12,20,30,42,56}` (`h2_trackB_closed.lean:766` ff.),
   scaled to 19 bases. This is finite certificate work, not new
   mathematics, but it is more than "wire the collapse".

Also stale: audit §3 calls `h2_assembly_restatement.lean`
draft/unchecked; it has since checked EXIT:0 (2026-12-19), and
its `pronic_large_t` field comment still says BHV-labelled —
relabel when bridge lands (see §5).

## 1. Explicit `Ψ, Φ, η0, ψ0` for general pronic `y = k(k+1)`

The good news: the `A=k, B=k+1, m=1` collapse data has closed
forms in `k` (fitted from `y=6`: `Ψ=⟨12,1⟩, Φ=⟨-24,-5⟩,
η0=⟨8,-1⟩, ψ0=⟨-8,3⟩` and `y=12`: `⟨38,1⟩, ⟨-122,-7⟩,
⟨23,-2⟩, ⟨-11,8⟩`, then verified symbolically for all `k`).
Ring `O_y`, `r=1` (`y` even), `s = y(3y-2)/4`,
`M = (4y+1)(y-1) = (2k+1)²(y-1)`, `alphaElt y = ⟨y/2, 1⟩`:

```
Ψ  = ⟨(2k³ + 3k² - k - 2)/2, 1⟩
Φ  = ⟨-(k+1)(2k³ + 2k² - 3k - 2)/2, -(2k+1)⟩
η0 = ⟨(k³ + 2k² + k - 2)/2, 1 - k⟩
ψ0 = ⟨(k⁴ - 3k³ - 3k² + k + 2)/2, k² - 1⟩
```

Numerators are even for all `k` (parity check per formula;
in Lean define via `k` parity cases or prove `2 ∣ num` and use
`Int.ediv` with a rewrite lemma — parity-case definitions like
`gammaElt_even/odd` in `quad_ideal_bridge.lean` are the house
style). Verified identities (sympy, exact):

- `N(Ψ) = (y-1)·y²`, `Ψ.y = 1`
- `N(Φ) = y⁴`, `trace Φ = 2Φ.x + Φ.y = 2y² - M`
- `(Ψ·Φ).y = y² - M` — i.e. `hΨ0, hΨ1, hTr, hN` of
  `h2_pronic_quadElt_non_wieferich` (`h2_pronic_universal.lean:474`)
  hold for **every** `k`, no per-base certificates.
- `N(η0) = (y-1)·k⁴`, `N(ψ0) = k⁸` — collapse norms at
  `A=k, m=1`: `(y-1)A^{4m}`, `A^{8m}` ✓
- `η0 · alphaElt y = k²·Ψ`, `ψ0 · (alphaElt y)² = k⁴·Φ` —
  i.e. `hΨ_eq, hΦ_eq` of collapse core at `m=1` ✓

Remaining collapse inputs at `A=k, B=k+1, m=1`, all general-`k`:

- `hCA0/hCB0` Hensel roots: `hensel_lift` (`hensel_split_full.lean:415`)
  with `k ∣ y`, `k+1 ∣ y`. ✓ exists
- `C4m, C8m` roots with `k⁴ ∣ polyA y C4m`, `k⁸ ∣ polyA y C8m`,
  `k ∣ C - root0 y`, and `k⁴ ∣ phi C4m η0`, `k⁸ ∣ phi C8m ψ0`:
  Hensel gives the root; phi-divisibility follows from
  `phi(C,α)·phi(conjRoot y C,α) = N(α) + polyA y C · α.y²`
  (`norm_eq_phi_mul`, `hensel_split_full.lean:210`) plus
  coprimality: any common prime divisor of the two phi values
  divides `polyDerivA y C · α.y`; `gcd(k, y+1)=1` handles the
  derivative (`polyDerivA_root0 :170`, `isCoprime_dvd_polyDerivA_root0`),
  `η0.y = 1-k`, `ψ0.y = k²-1` are coprime to `k`. So one phi
  value is `k⁴`- (resp. `k⁸`-) divisible; **which one** must be
  pinned mod `k` (compute `phi(root0 y, η0) mod k`,
  `phi(root0 y, ψ0) mod k` in closed form — small lemma, do not
  guess; note `root0 y = (y+2)/2 ≢ 1 (mod k)` for even `k`).
  If the divisible side is the conjugate, swap `η0 ↦ conj η0`
  (norm unchanged, but then `hΨ_eq` changes — recheck; instances
  `y=6,12` have the pos side, suggesting pos in general).
- `hη0_R : (y-1) ∣ phi (y/2) η0`: direct closed-form check.
- `hN, hR` for `γ = gammaElt y x`: `norm_gammaElt_h2`
  (`h2_trackB_engine.lean:36`), `dvd_phi_half_gammaElt`
  (private there — export or reprove, 15 lines).
- Solution shape conversion: RawSol
  `(y-1)(x²+x+1) = y^{2t}-1` ⇒ quad form
  `(y-1)(2x+1)² + (3y+1) = 4y^{2t}` (ring identity, one
  `linear_combination`).

**Conclusion of §1:** *given* the two orientation inputs
`hA, hB` at `A=k, B=k+1`, the bridge is a general-`k` theorem:
`γ = ζ·Ψ·Φ^ℓ`, `N(ζ)=1`, `ζ=±1` (`units`,
`quad_ideal_bridge.lean:349`), `γ.y=1` ⇒ `(Ψ·Φ^ℓ).y = ±1`,
contradicting `h2_pronic_quadElt_non_wieferich` for any
non-Wieferich prime `p ∣ 2k+1`, all `ℓ ≥ 1`. No BHV, no
per-base data. The conjugate orientation pattern
(`hA` neg, `hB` pos) is the same argument with `γ ↦ conj γ`
(pattern of `h2_split_6_2_neg`).

## 2. The real work: orientation dispatch

Per prime power `p^e ∥ y`, `h2_gamma_split_at_prime` gives
pos/neg orientation of `γ` at `p`. Patterns over the `r`
distinct prime factors of `y`: `2^r`. Two aligned patterns
(all pos / all neg) die by `h2_aligned_impossible_core`
(`h2_trackB_engine.lean:120`) via CRT-combined root
(`crt_combine_two`, `composite_helpers.lean:79`; needs
generalising to `r` prime powers or iterating pairwise).
Two patterns are the `k`-split and its conjugate — killed by
§1. **All other patterns** correspond to a nontrivial divisor
split `y = A'·B'`, `A'` = product of pos prime powers,
`A' ∉ {k, k+1}` (up to conjugation), and each needs a kill:

- collapse at `A', m=1` if generators `η0', ψ0'` exist
  (norm equations `N=(y-1)A'⁴`, `N=A'⁸` in `O_y`, disc `< 0`
  so finite search), then kill `(Ψ'·Φ'^ℓ).y = ±1` by
  gcd (`psi_y_dvd_pow_seq`), stride (`h2_pronic_y_ne_pm_one`),
  or Bézout core (`h2_bezout_kill_core`, used for even `t`
  in Track B instances); or
- Rule A kill (`h2_ruleA_kill_pos/neg`) if a `ψ0'` of norm
  `A'^d`, `8 ∤ d`, exists in the right mod-ideal; or
- non-existence of `η0'/ψ0'` itself contradicts the pattern
  (pattern forces the ideal power principal — this is the
  `nonprincipal_of_cert` route, `quad_ideal_bridge.lean:387`).

Which route fires per pattern is a finite computation per base.
Counts (factorint this design): pronic19 bases have `r = 2..4`
prime factors; total mixed patterns `Σ(2^r - 2) = 134`, halved
by conjugation to 67 pattern-kills, of which 19 are the §1
`k`-split (general-`k`, done once) — so **~48 genuinely
per-base pattern certificates** plus aligned-pattern CRT
dispatch. Comparable to existing Track B closed file scale
(6 bases there); generation script + `decide`-checked
certificates is the proven pattern. Bases with `r=2`
(72, 272, 992) have *only* aligned + `k`-split patterns —
those three close with §1 + aligned kill alone, no per-base
certificates. Do those first as pipeline test.

Alternative to per-pattern certificates: prove orientation
uniformity across `k`-primes from class-group relations
(`[𝔭]` for `p ∣ k` all equal up to the `η0/ψ0` principality)
plus `γ.y = 1`. Not obviously cheaper; the pattern route is
mechanical and bounded. Flag as optional shortcut only if a
pattern resists all three kills.

## 3. Lean shapes

New file `h2_pronic_bridge.lean`, imports only what is needed:
`quad_ideal_bridge`, `hensel_split` (note: module currently
missing/renamed — `hensel_split_full.lean` is the file;
integration rename is a known pending fix, do not paper over),
`h2_trackB_engine`, `h2_trackB_ruleB`, `h2_pronic_universal`,
minimal Mathlib tactics. Credit header: Gemini (Google) Neon
High theorem guidance.

```lean
-- general-k data (parity-case defs or ediv + evenness lemmas)
def pronicPsi (k : ℕ) : QuadElt
def pronicPhi (k : ℕ) : QuadElt
def pronicEta0 (k : ℕ) : QuadElt
def pronicPsi0 (k : ℕ) : QuadElt

theorem pronicPsi_y (k : ℕ) : (pronicPsi k).y = 1
theorem pronicPhi_trace_norm {k : ℕ} : ... -- hTr, hN shapes verbatim
theorem pronicPsi_mul_phi_y {k : ℕ} : ...   -- hΨ1 shape verbatim
theorem pronicEta0_norm / pronicPsi0_norm
theorem pronicEta0_mul_alpha / pronicPsi0_mul_alpha_sq

/-- Bridge, orientation-conditioned. t = 2ℓ+1, ℓ ≥ 1. -/
theorem pronic_bridge_of_orientation {k x ℓ : ℕ} (hk : 2 ≤ k)
    (hsol : ((k*(k+1) : ℕ) : ℤ) ...) -- quad form, y := k*(k+1)
    {CA CB : ℤ} (hCA : ...) (hCB : ...)
    (hA : (k:ℤ)^(2*(2*ℓ+1)) ∣ phi CA (gammaElt (k*(k+1)) x))
    (hB : ((k+1:ℕ):ℤ)^(2*(2*ℓ+1)) ∣
            phi (conjRoot (k*(k+1)) CB) (gammaElt (k*(k+1)) x)) :
    (QuadElt.mul 1 (sOf (k*(k+1))) (pronicPsi k)
      (powElt 1 (sOf (k*(k+1))) (pronicPhi k) ℓ)).y = 1 ∨
    ... = -1

/-- Unconditional pronic kill, general k with non-Wieferich p ∣ 2k+1,
    modulo orientation dispatch (pattern certificates). -/
theorem pronic_no_sol {k x t p : ℕ} (hk : 2 ≤ k) (hp : Nat.Prime p)
    (hp_dvd : p ∣ 2*k+1) (hnw : ¬ p^2 ∣ 2^(p-1) - 1)
    (ht : t = 2 * ((t-1)/2) + 1) (hℓ : 1 ≤ (t-1)/2)
    (hsol : quad form) : False
```

Watch: collapse core exponent bookkeeping `t = m*(2ℓ+1)` at
`m=1` is `t = 2ℓ+1`; RawSol gives `t % 2520 = 1`, so
`ℓ = (t-1)/2 ≥ 1260 ≥ 1` by omega. `sOf (k*(k+1))` must be
rewritten to `y(3y-2)/4` form (`sOf_even`-style lemma) before
`ring` closes the §1 identities; `rOf y = 1` since `y` even.

Per-base pattern certificates: generated file
`h2_pronic19_patterns.lean`, one theorem per base, shape
mirroring `h2_split_6_2_core` but dispatching all patterns;
generator script emits `η0', ψ0', Ψ', Φ', Δ`/stride data or
Rule A data per pattern, each certificate `decide`/`norm_num`
checked. Forbidden-token scan + axiom print in scratch only.

## 4. Consumers / discharge of `pronic_large_t`

`RestatedInputs.pronic_large_t` (`h2_assembly_restatement.lean:50`):
`∀ s : RawSol, s.y ∈ pronic19 → 2521 ≤ s.t → False`.
Discharge: `s.y ∈ pronic19` ⇒ 19-case `rcases`; each case
`y = k(k+1)` with `(k,p)` from audit §3 table
(`k=8,p=17; 11,23; 12,5; 15,31; 16,11; 19,13; 20,41; 23,47;
24,7; 27,11; 28,19; 31,7; 32,13; 35,71; 36,73; 39,13; 40,3;
43,29; 44,89` — re-verify `p ∣ 2k+1`, primality,
non-Wieferich by `decide` per case, do not trust the table);
`t ≥ 2521`, `t % 2520 = 1` from assembly (or just `t` odd,
`t ≥ 3` suffices for the bridge: `ℓ ≥ 1`) ⇒ `pronic_no_sol`.
Result: **assembly small-base region unconditional**; delete
BHV label from field comment, OBLIGATIONS row 24 becomes
"repaired, labelled, no consumer on critical path" (keep only
if pronic `y > 2000` beyond finite curves is ever needed).
plan.md/README "closed modulo BHV" → "pronic19 unconditional
via non-Wieferich + orientation dispatch; BHV labelled,
unused".

Note the bridge actually kills **every** pronic `y=k(k+1)`,
`k ≥ 2`, with a non-Wieferich prime factor of `2k+1`, at any
odd `t ≥ 3` — strictly stronger than pronic19 needs, and it
also covers pronic bases in Branch A/B finite-curve ranges at
odd `t` (curve proofs need not assume non-pronic). Even `t`
pronic is *not* covered here (Bézout core in Track B instances
handles even `t` per base; general even-`t` pronic kill is a
separate question — check whether assembly/curve leaves
already exclude it before investing).

## 5. Order of work / gates

1. BHV `Q ≠ 0` repair + serialized recheck (independent, cheap).
2. §1 general-`k` data + identities + orientation-conditioned
   bridge. Gate: EXIT:0, standard axioms.
3. Aligned-pattern dispatch general-`r` (CRT iterate) +
   `r=2` bases 72/272/992 end-to-end. Gate: three bases closed
   unconditional — pipeline proof.
4. Pattern-certificate generator; remaining 16 bases,
   ~48 pattern kills. Kill criterion per pattern: if none of
   collapse/gcd/stride/Bézout/Rule A/nonprincipal fires,
   escalate that base (orientation-uniformity argument) rather
   than forcing a certificate.
5. `pronic_large_t` discharge + relabel assembly/OBLIGATIONS/
   plan/README same turn.

## Friction footer

- Slowed by: audit §4.4 framed bridge as single `m=1` collapse;
  orientation inputs of collapse core are hypotheses, and
  mixing across prime powers is the actual obstruction — found
  only by reading collapse signature + prime dichotomy together.
  Also `hensel_split` module name vs `hensel_split_full.lean`
  file mismatch (known pending rename) blocks stating imports
  cleanly.
- Guessed: pos-side phi-divisibility for `η0/ψ0` at general `k`
  (instances `y=6,12` pos; closed-form mod-`k` check specified
  in §1, not yet done); per-pattern kill route availability
  (finite search specified, not run — heavy-CAS slot discipline).
- Rule that would help: bridge/design briefs state which
  hypotheses of the target theorem are *inputs to be supplied*
  vs *discharged inside*, per hypothesis; "instantiate X"
  briefs hide exactly the orientation-type obligations.
