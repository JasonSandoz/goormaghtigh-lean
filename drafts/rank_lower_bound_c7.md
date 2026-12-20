# Rank lower bound / D0 non-torsion design — C7, C13, C19

Status: design note, uncommitted. No Lean run, no new proof claimed.
Context: `STATUS.md`, `agents.md`, `drafts/wall1_fake_selmer_reconstruction.md`
§1–2, `h2_c7_certs.lean:271-356`, `drafts/wall2_cert_general_draft.lean.txt`
(RankCert deliberately has no lower bound), OBLIGATIONS rows 31/37/47
(`rank_ge_one` OPEN per t).

## 0. What is actually needed, and what is not

Exact-3 assembly needs only `rank ≤ t-3`. A rank lower bound is
**not** needed to close C7/C13/C19. It is needed for exactly three
things:

1. `rank = 1` exactly at C7, if `selmerDim = 1` is imported
   (`h2_c7_certs.lean:346-356` already does this arithmetic from
   the bare bridge fields `rank_ge_one` + `rank_le_selmer`).
2. Normalisation calibration: `δ(D0) = -z` must be a **nonzero**
   element of any correctly normalised fake/true Selmer group, so
   a reported Selmer dim of 0, or a kernel basis with no `-z`
   vector, proves the pipeline is unit-only or D0-quotiented
   (reconstruction §7, N1/N2).
3. Coleman annihilator count sanity: `g - rank` annihilators;
   rank 0 vs 1 changes the expected matrix shape by one row.

So the deliverable is a cheap, uniform, finite-checkable
certificate that `D0` is non-torsion, replacing the bare
`rank_ge_one : 1 ≤ rank` bridge field with data + one labelled
theory bridge whose finite hypotheses are `decide`-checkable.

## 1. The known divisor

`C_t : X^2 = f_t(y)`, `f_t(y) = 1 + 4y + … + 4y^(2t-1)`, genus
`t-1`, one rational Weierstrass point `∞` (reconstruction §1).
Known rational points: `∞`, `P = (X,y) = (1,0)`, `P^- = (-1,0)`
(i.e. `(x,y) = (0,0), (-1,0)` in desk letters, `X = 2x+1`).
`y = 1` gives `f_t(1) = 8t-3 = 53, 101, 149` for `t = 7,13,19`
(non-squares); `y = -1` gives `f_t(-1) = -3`. No other small
point is claimed or needed.

```
D0 := [P - ∞] ∈ J(Q),    [P^- - ∞] = -D0
```

(the second because `P + P^- ~ 2∞`, the `y = 0` fibre).
`D0 ≠ 0` in `J(Q)`: Abel–Jacobi is injective on points for
genus `≥ 1`, and `P ≠ ∞`. That alone gives nothing about rank:
`D0` could a priori be torsion. The whole content is
non-torsion.

Descent anchor (reconstruction §1, Schaefer odd-degree):
`K = Q[z]/(g2t)`, `g2t = z^(2t-1) + 4(z^(2t-2)+…+1)`,

```
δ : J(Q)/2J(Q) → K*/K*2,     δ(D0) = -z,     N(-z) = 4.
```

## 2. Recommended route: `-z` is a non-square in `K*`

### 2.1 Logic chain (each step labelled)

```
(a) -z ∉ K*2                                   [finite witness, §2.2]
(b) δ(D0) = class of -z ≠ 0, so D0 ∉ 2J(Q)     [descent formula: bridge]
(c) J(Q)[2] = 0                                [f_t irreducible: import]
(d) D0 torsion ⇒ order odd (by (c)) ⇒ D0 ∈ 2J(Q)
    (multiplication by 2 is an automorphism of odd-order
    torsion) — contradicts (b). Hence D0 non-torsion.
(e) rank J(Q) ≥ 1.                             [Mordell–Weil: bridge]
```

Warnings, because each is a real failure mode:

- (a) alone does **not** prove rank ≥ 1. `δ(D0) ≠ 0` is
  compatible with `D0` torsion of even order (e.g. a rational
  2-torsion class has nonzero descent image in general).
  Step (c) is load-bearing. `J(Q)[2] = 0` follows from `f_t`
  irreducible of odd degree `2t-1 ≥ 13` (no Galois-stable
  even subset of Weierstrass points; reconstruction §2), so the
  irreducibility import item does double duty. If irreducibility
  is not imported, `dim J(Q)[2]` must be computed from the
  factorisation type and this route restated.
- Norm gives no obstruction: `N(-z) = 4` is a square, as it must
  be for a descent image. Valuation at 2 gives none either:
  2 is totally ramified (`e = 2t-1`, odd), `(z) = P_2^2` since
  `N(z) = -4`, so `v_{P_2}(-z) = 2` is even. The ideal `(-z)`
  is a square ideal; the obstruction is purely in the unit
  square class, which is why a residue-field witness is the
  right finite certificate.
- Sign gives no obstruction: signature is `(1, t-1)` and at the
  real embedding `z ≈ -3`, so `-z > 0`.

### 2.2 Finite witness: a degree-1 prime where `-z` is a non-square residue

If `-z = α^2` with `α ∈ K`, then `α` is integral over `Z`
(root of `X^2 + z`), so `α ∈ O_K`. At any prime ideal
`𝔭 ∤ 2z` of residue degree 1, `α` is a unit at `𝔭` (valuation
of `-z` there is 0), hence `-z mod 𝔭` is a square in
`O_K/𝔭 = F_p`. Contrapositive: one prime ideal `𝔭` above a
rational prime `p ∤ index [O_K : Z[z]]` (so prime ideals above
`p` correspond to roots of `g2t mod p`, Dedekind) with

```
g2t(r) ≡ 0 (mod p),   r ≠ 0,   -r non-square mod p
```

certifies `-z ∉ K*2`. All three conditions are finite checks
(`decide` over `ZMod p` / bounded `∀ a < p, a^2 % p ≠ (-r) % p`).

Computed witnesses (this session, sympy root search + Legendre;
cross-checked `nfeltissquare(nf, -x) = 0` in PARI/gp for all
three fields; index values from `drafts/pari_20261219_*_bnfinit.log`
and field-data drafts):

| t | p | r | g2t(r) mod p | g2t'(r) mod p | -r mod p | Legendre | index | p ∤ index |
|---|---|---|---|---|---|---|---|---|
| 7 | 29 | 11 | 0 | 6 | 18 | -1 | 64 = 2^6 | yes |
| 13 | 19 | 4 | 0 | 4 | 15 | -1 | 1101824 = 2^12·269 | yes |
| 19 | 11 | 9 | 0 | 5 | 2 | -1 | 262144 = 2^18 | yes |

Backups if a witness prime ever conflicts with another import:
C7 `(p,r) = (17,3)` (note 17 is ramified in `K` but the root is
simple, `g14'(3) ≡ 9 mod 17`, and `17 ∤ 64`; still valid, but
29 avoids bad-prime confusion), `(31,7)`, `(59,22)`;
C13 `(37,5)`, `(61,35)`; C19 `(17,11)`, `(29,15)`.
Witness primes are good primes for `C_t` in the table above
(bad primes divide `disc f_t = disc g2t`: C7 `2,17,P`;
C13 `2,269,538073,…`; C19 `2,433,467,…` — field-data drafts),
though goodness is not needed for the non-square argument,
only `p ∤ index` and `r ≠ 0` (i.e. `𝔭 ∤ z`; `p` odd also
gives `𝔭 ∤ 2` automatically since `N(z) = -4`).

Honesty note: the index values are PARI `nfinit` outputs
(unconditional as maximal-order computations, but imported
data, not Lean proofs). The bridge field in §4 must therefore
carry index correctness as part of its labelled content; the
finite checks only verify arithmetic relations among the
claimed data. This matches existing repo cert style
(`torsion_dvd_bridge` etc.) and must be said in the doc comment.

### 2.3 Why not the other routes

- **Canonical height / regulator.** `ĥ(D0) > 0` iff non-torsion,
  and a rigorous height interval `[lo,hi]`, `lo > 0`, would
  certify it. But: no height data in repo, height pairing in
  genus 6/12/18 needs Magma/Sage-class tooling not on this
  machine, error bounds are the hard part, and the Lean side
  would still be a labelled bridge over a rational interval —
  strictly more external trust than §2.2 for the same conclusion.
  Regulator is worse: it presupposes rank and a saturated
  basis. Rejected as primary; keep as cross-check if Magma
  data is ever imported.
- **Jacobian orders at good primes / torsion triviality**
  (skeleton route, OBLIGATIONS 47). If `gcd_p #J(F_p) = 1` over
  good primes `p`, then `J(Q)_tors = 0` (reduction injective on
  prime-to-`p` torsion), and `D0 ≠ 0` gives rank ≥ 1. This is
  sound but expensive: `#J(F_p)` for genus `g` needs point
  counts over `F_{p^k}`, `k ≤ g` (C7: `g=6`; C19: `g=18`), or
  Mumford-arithmetic order of `D0 mod p`. No such data in repo
  (`jacOrderData` is an empty-shaped field). Also note the
  current `torsion_dvd_bridge : torsionBound ∣ pair.2` states
  the wrong direction to be useful: what must be certified is
  `torsionOrder ∣ gcd of orders`, i.e. the bound is a common
  divisor bound from above, plus `D0 ≠ 0`. Flag for whoever
  instantiates RankCert. Keep as independent cross-check;
  §2.2 is uniform in `t` and needs one prime per curve.
- **Reduction order of `D0` alone.** If `D0` has order `m` in
  `J(Q)`, then `m` with its `p`-part removed divides the order
  of `D0 mod p` in `J(F_p)` for good `p`. Two primes with
  coprime `D0`-orders force `m = 1`, contradicting `D0 ≠ 0`.
  Cheaper than full `#J(F_p)` but still needs hyperelliptic
  divisor arithmetic (Mumford) externally and a bridge for
  reduction injectivity. Dominated by §2.2.

## 3. What certifies `rank = 1` exactly, if `selmerDim = 1`

Chain, with normalisation pinned (D0 counted, torsion not
subtracted, true Selmer — reconstruction §7 N0–N3):

```
1 ≤ rank            [§2: D0 non-torsion]
rank ≤ selmerDim    [descent: dim J(Q)/2J(Q) = rank + dim J(Q)[2]
                     = rank by J(Q)[2]=0, and J(Q)/2J(Q) ↪ Sel]
selmerDim = 1       [imported computation + fake=true identification]
⇒ rank = 1, and moreover Sha(J/Q)[2] = 0 and J(Q)/2J(Q) = <D0>.
```

Caveats:

- This is a **C7-only** expectation. Brief fake dims are 3 (C13)
  and 6 (C19); if they import in this normalisation, true
  Selmer dims are `≥ 3 / ≥ 6` and rank is only bounded
  `1 ≤ rank ≤ selmerDim ≤ t-3`. Do not state `rank = 1` for
  C13/C19 anywhere; Exact-3 does not need it.
- If `selmerDim = 1` arrives in D0-quotiented normalisation,
  the conclusion is only `rank ≤ 2`. The normalisation
  declaration is part of the certificate, not metadata.
- `rank_le_selmer` as currently fielded (`rank ≤ selmerDim`)
  silently uses `J(Q)[2] = 0`; with 2-torsion present the
  correct field is `rank + dim J(Q)[2] ≤ selmerDim`. Same
  irreducibility import as §2.1(c) discharges both. Doc
  comments should say so wherever the field is copied.
- Saturation (`D0` generates `J(Q)` mod torsion, not just
  `J(Q)/2J(Q)`) is **not** certified by this chain and is not
  needed for Chabauty annihilator count, which needs only
  `rank ≤ g-2`. Do not let a `rank = 1` theorem be quoted as
  a Mordell–Weil basis statement.

## 4. Lean interface design

Replace the bare `rank_ge_one` bridge (C7 cert) / add to the
general `RankCert` (which currently omits any lower bound) a
separate structure, so the lower bound can be instantiated
per `t` without touching the assembly that only needs
`rank ≤ selmerDim`:

```lean
/-- Non-torsion certificate for D0 = [(1,0) - ∞] on C_t, via a
degree-1 prime witness that -z is a non-square in K = Q[z]/(g2t).
Finite fields are decide-checkable; the single bridge field
carries: index correctness, Dedekind correspondence at p,
δ(D0) = -z, J(Q)[2] = 0 from irreducibility of f_t, and
Mordell-Weil rank ≥ 1 from a non-torsion point. External
obligation; Mathlib has no Jacobian/descent API to discharge it. -/
structure RankLowerBoundCert (t rank : ℕ) where
  /-- Witness rational prime. -/
  witnessPrime : ℕ
  /-- Root of g2t modulo witnessPrime. -/
  rootResidue : ℕ
  /-- Claimed index [O_K : Z[z]]. -/
  claimedIndex : ℕ
  /-- Finite: witness prime is prime. -/
  prime_witness : Nat.Prime witnessPrime
  /-- Finite: root residue is a root of g2t mod p.
  (State via the explicit polynomial sum, as in Layer 1.) -/
  root_mod : (∑ i ∈ Finset.range (2*t-1), ...) % witnessPrime = 0
  /-- Finite: -rootResidue is a non-square mod p. -/
  nonsquare_mod : ∀ a < witnessPrime,
    (a * a) % witnessPrime ≠ (witnessPrime - rootResidue) % witnessPrime
  /-- Finite: p does not divide the claimed index, root nonzero. -/
  prime_not_dvd_index : ¬ witnessPrime ∣ claimedIndex
  root_ne_zero : rootResidue % witnessPrime ≠ 0
  /-- Bridge: the finite data above, with claimedIndex the true
  index, imply D0 non-torsion, hence 1 ≤ rank. The hypotheses
  are arguments so that wrong arithmetic data makes the bridge
  inapplicable rather than silently true; index correctness and
  descent theory remain the labelled content. -/
  rank_ge_one_of_witness :
    Nat.Prime witnessPrime →
    (∀ a < witnessPrime,
      (a * a) % witnessPrime ≠ (witnessPrime - rootResidue) % witnessPrime) →
    ¬ witnessPrime ∣ claimedIndex →
    1 ≤ rank
```

Design notes:

- Bridge quantified over its finite hypotheses, per agents.md
  false-quantification rule: every variable in the conclusion
  (`rank`, via the structure parameter) and every data field
  used (`witnessPrime`, `rootResidue`, `claimedIndex`) is
  constrained. `t` is constrained by the structure parameter
  and, on instantiation, by `CurveSol t`'s `t ∈ {7,13,19}` in
  the general cert draft; a standalone instantiation must add
  `t = 7 ∨ t = 13 ∨ t = 19` as a field or hypothesis, since
  the witness table is only computed for those `t` (the
  argument is uniform in `t`, the data is not).
- `root_mod` exact statement shape (polynomial evaluation mod
  `p` without importing `Polynomial` machinery beyond what
  Layer 1 already uses) is for the integrating agent; the
  check command and likely failure points belong in that
  agent's report. Minimal imports only: this structure needs
  nothing beyond the general cert file's existing imports.
- Assembly: `rank_eq_one_of_certs` gains a
  `RankLowerBoundCert 7 rank` argument replacing
  `rankCert.rank_ge_one`; arithmetic unchanged. General
  assembly (`no_curve_sol_of_certs`) does **not** take this
  cert — lower bound is not on the Exact-3 critical path.
- OBLIGATIONS: one row per bridge field at creation
  (agents.md rule): `rank_ge_one_of_witness` per `t ∈ {7,13,19}`,
  discharge = imported index + irreducibility + descent
  normalisation declaration; finite fields are not obligations,
  they are `decide` checks on instantiation with the §2.2 table.
- Instantiation data (§2.2): C7 `(29, 11, 64)`,
  C13 `(19, 4, 1101824)`, C19 `(11, 9, 262144)`, in
  `(witnessPrime, rootResidue, claimedIndex)` order.
  Provenance: sympy root/Legendre search and PARI/gp
  `nfinit`/`nfeltissquare` this session; index logs in
  `drafts/pari_20261219_*_bnfinit.log`. GRH flag: none —
  `nfinit` maximal order and `nfeltissquare` are unconditional
  computations; the only conditionality anywhere nearby is
  `bnfinit` class-group output, which this certificate does
  not use.

## 5. Summary

- `D0 = [(1,0) - ∞]`, `δ(D0) = -z`, `N(-z) = 4`.
- `-z` non-square in `K*` is certified by one degree-1 prime
  witness per curve: C7 `(29,11)`, C13 `(19,4)`, C19 `(11,9)`,
  each with `p ∤ index`. PARI `nfeltissquare(-x) = 0` agrees.
- Non-square + `J(Q)[2] = 0` (irreducibility) ⇒ `D0`
  non-torsion ⇒ `rank ≥ 1`, uniformly for `t = 7,13,19`.
  Non-square alone, without `J(Q)[2] = 0`, proves only
  `D0 ∉ 2J(Q)`.
- `rank = 1` exactly iff additionally `selmerDim = 1` in
  D0-counted true-Selmer normalisation (C7 expectation only);
  then also `Sha[2] = 0`, `J(Q)/2J(Q) = <D0>`, but not
  saturation.
- Height/regulator and Jacobian-order routes are sound
  cross-checks, dominated by the witness route; current
  `torsion_dvd_bridge` direction is insufficient as stated.

## Friction footer

- Slowed down by: `rank_ge_one` exists in three shapes across
  repo files (skeleton field, C7 bare bridge, general draft
  omission) with no note saying which is canonical; had to
  reconcile before designing. Also index values for C13/C19
  live only in PARI log files, not in STATUS/field-data drafts
  in one table.
- Guessed: exact Lean statement shape for `root_mod` (flagged
  in §4 for integrating agent); that `nfinit` index output is
  unconditional (standard PARI semantics, not re-verified
  against docs this session).
- Rule that would help: when a structure field is deliberately
  omitted in a generalisation draft (as `rank_ge_one` was),
  the draft header should name the intended replacement
  structure, so the next agent designs into a named slot
  instead of reconciling three shapes.
