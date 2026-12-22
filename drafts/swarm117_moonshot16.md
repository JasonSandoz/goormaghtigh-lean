# swarm117 lane68 moonshot16 — Model theory: ultraproduct / pseudofinite / nonstandard-model transfer

HEAD `acb792a`. One new moonshot, cheap test run, verdict below.
No Lean/GHA/git run; this note is the only repo write (test script
in `/tmp`). **A killed moonshot is not progress:** H2 OPEN,
delta_paid=0, closes=0, all GRH labels whole.

## Distinctness

Repo grep (2026-12-21): `ultraproduct|pseudofinite|nonstandard
model|model theor` = 0 hits in theories-h2.md, master-theory.md,
drafts/theories{,2}/, drafts/pdf_breakthroughs.md (B1–B25; B26–B50
= theories2 N01–N25), drafts/swarm117_moonshot{1..14}.md.
Nearest neighbour is theories2 N18 (function-field / Lefschetz
transfer: prove the analogue over F_q(s) where RH is a theorem,
specialise back). This lane is a different mechanism: arithmetic
model theory — ultraproducts of finite fields (Ax pseudofinite
fields), Łoś transfer, and nonstandard models of PA — with no
function-field analogue and no RH input. Not square/affine sieve
(moonshot1/6), not Weil point-count sieve (theories2 t21: that
uses counts as a sieve; here counts are used only to kill).

## The moonshot

H2 (desk letters): no a≥2, b, t≥3 with R_{2t}(a) = b²+b+1,
R_{2t}(a) = (a^{2t}−1)/(a−1). Suppose a solution existed, or
suppose we want a uniform-in-t proof avoiding the per-t curves
C_t, Selmer/delta_class, and saturation. Model-theoretic hope,
two variants:

(V1) Pseudofinite transfer. Reduce a putative solution mod
primes p, take an ultraproduct K = ∏F_p/U (pseudofinite,
char 0, Ax's theorem: K ⊨ Th(finite fields)). The image point
satisfies the equation in K. If some first-order property of
pseudofinite fields (e.g. Ax–Kochen–Ershov style transfer,
definable-set counting / Lang–Weil in definable families)
forbade such a point uniformly in t, H2 follows — and the
t≤22 spectral tail and all delta_class work are bypassed.

(V2) Nonstandard PA / compactness. The sentence
φ := ∃a≥2 ∃b ∃t≥3, R_{2t}(a)=b²+b+1 is arithmetical
(exponentiation is PA-definable via Gödel's β-function), in
fact Σ₁ over a decidable matrix. Show PA + φ is inconsistent
by model-theoretic means (e.g. every model of PA+φ has a
definable infinite descending chain / overspill contradiction),
hence PA ⊢ ¬φ, i.e. H2.

## Cheap test (run, python3, /tmp)

Kill criteria pre-registered: (i) if solutions mod p exist at
density ≍1/p for the hard t∈{17,18,19}, the ultraproduct in V1
contains solutions, so no pseudofinite property can forbid them;
(ii) if arbitrarily large finite approximations exist mod every
odd m, no compactness/finite-approximation obstruction exists
for V2 to amplify.

Test 1 — large approximations: for odd m, a ≡ 1 (mod m) gives
R_{2t}(a) ≡ 2t (mod m); choose b arbitrary and t with
2t ≡ b²+b+1 (mod m), t = t₀ + mK. Verified exactly:
m=7: a=7000001, b=10012345, t=7000025, both sides ≡1;
m=99991: a=99991000001, t=99991379497, both sides ≡59057;
m=1000003: a=1000003000001, t=1000006335553, ≡671088;
m=999999937: a=999999937000001, t=1000002971363277,
≡68726932. So finite approximations with a,b,t ~10¹⁵ exist
mod m ~10⁹. (Parity note: a odd is impossible over Z since
R_{2t}(a) is then even and b²+b+1 odd — the known free kill;
the construction needs m odd, which is exactly that parity
seen mod m.)

Test 2 — mod-p density: count (a,b)∈F_p² with
R_{2t}(a)=b²+b+1, t=3..22, primes 5≤p≤211. Per-t density
≍1/p throughout (min t-averaged density 0.0050 at p≈211,
i.e. density·p ≈ 1.05); hard slices: p=211, t=17: 207
solutions (density·p=0.981), t=18: 252 (1.194), t=19: 265
(1.256); p=101, t=17/18/19: 120/113/116 (1.188/1.119/1.149).
Solutions mod p are abundant, exactly at the random-model
rate. No local obstruction exists for transfer to amplify.

## Why this kills both variants (not just the test)

V1: Fix t=17. Choose a solution (a_p,b_p) mod p for each p
(exists, ~p of them, Test 2). By Łoś, the ultraproduct point
(a,b)∈K² satisfies R₃₄(a)=b²+b+1 in the pseudofinite field K.
So the pseudofinite limit *contains* solutions; no theorem
about pseudofinite fields can forbid them. Worse, for varying
t the exponent is the obstruction: a^{2T} for nonstandard
T∈∏Z/U is defined coordinatewise but is not given by any
first-order formula in the field language (t is not a field
element and exponentiation is not field-definable), so there
is no sentence for Łoś/Ax transfer to act on uniformly in t.
Fixed t is just C_t over a pseudofinite field — Faltings
territory, already the existing route, no uniform gain.

V2: Circular by Gödel/compactness. If φ is false in N, then
PA+φ is consistent iff PA ⊬ ¬φ. A nonstandard model of PA+φ
exists iff there is no PA proof of H2. So "derive a
contradiction from a nonstandard solution by pure model
theory" is *equivalent* to already having the proof; overspill
etc. cannot manufacture the arithmetic content (which is
exactly Selmer/Coleman/delta). Test 1 confirms the finite
approximations compactness would need to fail, don't fail.

Lean angle, for completeness: Mathlib has first-order model
theory (ultraproducts, Łoś), so V1/V2 would even be
formalizable — but there is no true statement to formalize.
Do not staff.

## Verdict

KILLED. Model-theoretic transfer (ultraproduct/pseudofinite/
nonstandard PA) cannot close or shrink H2: the pseudofinite
limit contains solutions at random-model density, exponentiation
by nonstandard t is not field-definable so no transfer sentence
exists, and the PA variant is Gödel-circular. This banks the
kill for the whole transfer-by-logic family, distinct from
N18's function-field variant (still only an audit item there).
Critical path unchanged: orbit span gap-1 slices
(t17 4/5, t18 10/11, C19 5/6, t12 6/7), saturation/Coleman
fusion, delta_class formalisation. delta_paid=0, closes=0.

```
RESULT swarm117_moonshot16 model_theory_transfer=KILLED
  modp_density_times_p~1.0 (t17/18/19, p=101,211)
  large_approx_mod_1e9=1 exponent_definable=0 pa_circular=1
  delta_paid=0 closes=0 grh=1
```

Friction footer: two test-script bugs before the run (t-parity
shift breaking the congruence; even modulus m=100 where the
a≡1 construction is parity-impossible — which turned into the
known a-odd free kill, noted above). Rule applied: pre-register
kill criteria and check the construction's parity/modulus
hypotheses before running; a killed moonshot is reported as a
kill, not progress.
