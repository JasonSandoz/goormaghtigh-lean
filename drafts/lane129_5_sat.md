# Lane129-5 — saturation next slice: t15 basis-Γ ℓ=5 witness cert emitted (UNCHECKED)

Verdict: **t15 saturation now in maximal-order witness form,
finite cert recomputed exact, Lean shard emitted
mirror-verified (UNCHECKED).** H2 OPEN, `closes=0`,
`promotions=0`, `delta_paid` t9 only (0 from this lane).
Scope only `drafts/lane129_5_sat.{py,md,log,lean}`; no
commit/push/dispatch, no local Lean, no Magma, caps frozen.
Head at start `b456dad` on
`Goormaghtigh.goormaghtigh_conjecture.R1.H2` (shared, may move).
Script: `PYTHONDONTWRITEBYTECODE=1
~/miniforge3/envs/sage/bin/python -u drafts/lane129_5_sat.py`,
log banked, EXIT:0.

```
RESULT lane129_5_sat t15:s5,Gamma_D0_D3_D6_D9_D15,coleman_ell5,sat5_witness_form=1(rank5/5,det_mod5=4,lines781of781,primes[19, 29, 37, 47, 71],all_k1,Wbitlen58_66_71_76_84,shared_b_coeff_matrix,25_big_smuls),lean_cert_emitted_unchecked=1,sage_crosscheck=25of25,mutations=4/4_detected delta_paid=0 promotions=0 closes=0
EXIT:0
```

## Slice choice

t15 over t12: t15 is s=5, Coleman ℓ=5, genus 14, basis
Γ=⟨D0,D3,D6,D9,D15⟩ all orbit generators (D0: u=y, v=1;
D3: u=Φ₃, v=2y+1; D6: u=Φ₆, v=2y²+1; D9: u=Φ₉, v=2y+1
since 9∣2t−3; D15: u=Φ₁₅, v=2y⁵+1), 781 lines. t12 is s=7
(19531 lines, 49 generator bindings, two non-orbit hit
generators). Per lane128_9's table t15 saturation was
CAS-only (moonshot244 coord form) with s=5 basis logs
missing; lane128_6 (t8) and lane128_9 (C13) witness certs
do not cover it. This lane does not supply the missing
basis logs — saturation form only, no Coleman label flips.

## Cert form (shared-b + coefficient matrix)

Per prime p: N=#J(F_p)=5^k·m, 5∤m, W=5^(k−1)m, banked
b_i=W·D̄_i. All five primes have **k=1**, so W=m=N/5 and
b_i is 5-torsion; h_p:=b₀≠0, 5h_p=0, and b_i=c_{p,i}·h_p
for a coefficient row c_p∈F₅⁵. The 5×5 matrix C=(c_{p,i})
is invertible mod 5 (det 4, explicit inverse checked both
ways), so every nonzero e∈F₅⁵ has a prime with
dot(c_p,e)≠0, and there Σe_i b_i=dot(c_p,e)·h_p≠0 (h_p
order exactly 5): **all 781 lines covered with no line
enumeration in Lean** (Python enumerates lines/dots;
assigned first-cover counts 625/125/25/5/1 for
p=19/29/37/47/71, each prime alone covers 625/781).
Since W·(Σe_iD̄_i)=Σe_i b_i and 5W=N, covered lines give
Γ∩5J(Q)=5Γ basis-only, modulo the labelled transfer
(Cantor=group law + Mumford uniqueness, reduction hom
sending the five generators to the named pairs, N
annihilates J(F_p); fields of `SaturationT15`, no instance
claimed). Quote whole, never bare "saturation proved in
Lean"; even on slot PASS, promotions=0.

| p | N | k | W bitlen | coeff row c_p | b_i=0 at |
|---:|---:|---:|---:|---|---|
| 19 | 1353189024076392720 | 1 | 58 | [1,4,3,1,4] | — |
| 29 | 304049189447949450160 | 1 | 66 | [1,4,1,1,3] | — |
| 37 | 10218079373954278245120 | 1 | 71 | [1,1,4,1,4] | — |
| 47 | 195485623749740754906330 | 1 | 76 | [1,2,3,1,0] | D15 |
| 71 | 70306263598920329232991680 | 1 | 84 | [1,1,0,4,2] | D6 |

Inverse of C mod 5 (banked in Lean, `checkMatrix`):
`[[1,1,3,3,3],[3,3,1,3,0],[3,4,4,4,0],[4,1,3,0,2],[0,1,2,2,0]]`.

Lean shard `drafts/lane129_5_sat.lean` (327 lines, sha256
`d24a6fd9…c5fe0`, deterministic rerun byte-identical log+Lean;
**UNCHECKED**,
prelude-only, `decide +kernel`): 31 theorems = 25
per-generator `checkGen` (one big smul each — the
memory bound; cf. t5 monolithic certCheck maxRSS 12.5 GB,
run 51192351753) + 5 per-prime `checkCoeffs` (small smuls
only) + `checkMatrix_true`; 4 `#print axioms` samples.
Fuel: div/xgcd 64, reduction 32, mul 96 (W bitlen 84 at
p=71), all asserted non-exhausted in the Python mirror.
Design catch banked in-file: **banked b at p=71 has
non-separable u**, so `validPair` is Mumford validity only
(u monic, deg≤14, deg v<deg u, u∣v²−f₁₅); the t8
template's extra u-separability clause is over-strong for
banked witnesses and is retained only for generators in
`checkGen`, where reduction identification needs it.

## Verification (script EXIT:0, log banked)

Own Cantor mirroring the emitted Lean definitions/fuel
(poly ops iterative, identical values); `check_gen` /
`check_coeffs` / `check_matrix` mirror the Lean checks.
Per prime: gp `hyperellcharpoly` N (labelled engine) +
direct #X(F_p) vs L coefficient + N·R=0 (1 random divisor)
+ orbit relations D0+D29=0, 3D0+D3+D9+D27=0 mod p; exact
u∣v²−f₁₅ over ℤ for D0/D3/D6/D9/D15 and calibration
D27/D29; h_p multiples 0..4 distinct, every b_i among
them; 781/781 lines by dots; 25 seeded direct combos
exact-checked `combo = dot·h ≠ 0` at a covering prime;
**Sage Jacobian b_i verbatim 25/25** (targeted imports,
no zeta/N claim from Sage). Mutations 4/4 detected:
M1 W+1 breaks binding (smul recomputed, not just row
arithmetic); M2 coefficient flip breaks `checkCoeffs` and
matrix entry flip breaks inverse check; M3 generator v
flip breaks exact division + validity; M4 banked-b
coefficient flip breaks `checkGen` at p=37 and wrong k
breaks row arithmetic.

Real vs prep: real = t15 saturation finite cert in
witness/coefficient-matrix form, recomputed and
Sage-cross-checked (flips t15 saturation from CAS-coord
only to Lean-consumable form, same sense as C13 in
lane128_9). Prep = Lean shard (UNCHECKED) + dispatch
card. No basis log, no label discharged, no promotion,
no close; t15 Coleman export/lift/labels still missing
per lane128_9 table.

## Next dispatch (coordinator; file untracked, needs commit first)

Dedupe recent heavy-slot runs for this target at pushed
head first. Then:

```sh
gh workflow run heavy-slot.yml --ref Goormaghtigh.goormaghtigh_conjecture.R1.H2 -f kind=lean -f target=drafts/lane129_5_sat.lean -f inner_timeout_seconds=1800 -f timeout_minutes=60
```

Accept: slot.log target+head + `EXIT:0` (lean kind, no
RESULT — never quote one), 4 axiom lines ⊆ {propext},
sorryAx=fail. Cost is judgement only: 25 genus-14 big
smuls (W bitlen 58–84) split per theorem vs t8's 9
genus-7 (W bitlen ≤35, itself still UNCHECKED) — per-
theorem RSS/time is the unknown the slot measures, p=71
theorems are the risk; if one OOMs/times out, split that
prime's theorems into their own file (do not merge back
to one certCheck, do not drop the prime: first four rows
cover only 780/781 lines). After t15: t12 (s=7, ℓ=5) in
the same coefficient-matrix form is the natural next
slice, or t17 (s=5, ℓ=3).

Parent fold candidates: saturation ledger t15 row →
"witness/coeff-matrix cert emitted lane129_5_sat, rank
5/5 det4, lines 781/781, Lean UNCHECKED, slot owed";
rule: banked-witness `validPair` must not require
u-separability (p=71 t15 counterexample), generator
separability only; rule: s≥5/ℓ=5 saturation Lean rows
use coefficient-matrix+inverse form, never line
enumeration (781 combos) in Lean.

## Friction footer
- Trouble: first run EXIT:1 at p=71 `check_gen` — banked
  b₀ u is non-separable, inherited t8 `validPair`
  separability clause rejected a genuine Mumford pair.
  Rule: witness validity = Mumford conditions only;
  separability is a generator/reduction condition.
- Trouble: brief's "s-basis logs t12/t15/t17/t18 missing"
  could be read as the task; saturation cert does not
  supply logs and flips no Coleman criterion. Rule:
  saturation briefs state "logs still missing after this
  lane" explicitly (done above).
- Guessed: Lean slot time/RSS (judgement from t5 harvest
  + smul count/genus/W bitlen); everything mathematical
  is exact-checked in-script. Not verified: transfer
  labels, t15 basis logs, pushed-ref currency.
