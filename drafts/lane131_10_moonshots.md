# lane131_10 — genuine moonshots A–E: 1 LIVE-structural, 4 KILLED

**Verdict first: closes=0, delta_paid=0 new, Coleman promotions=0,
H2 OPEN, judgement unchanged.** Head `58a1236`. Only
`drafts/lane131_10_moonshots.{md,py,log}` written; no git/Lean/GHA.
Exact test `python3 drafts/lane131_10_moonshots.py`, EXIT:0 in log
(~18s). Equation `X²=f_t(y)=1+4(y+…+y^{2t−1})`, `y` even,
`(y−1)f_t(y)=4y^{2t}−3y−1`. Distinctness: titles checked against
B1–B50/theories, moonshots ≤269 (incl. swarm117 series), and
lane130 d/e/f/h/j (282–316: ramified Coleman minor, biquadratic
norm sieve, odd-ℓ fake Selmer, conductor scan, Coleman disk scan,
covering sieve, Cartier/Hasse–Witt, Nagao, bad primes, ℓ=2 descent
splitting) — none of A–E duplicates those, 265 fake-Selmer, 267
prime-power depth, 268 Baker census, or 269 Gal=S₃₇. Lettered
A–E to avoid number collision with parallel lanes.

## A — Eneström–Kakeya / Mahler measure M(f_t)=4: LIVE (structural)

Claim: every root α of f_t satisfies |α|<1, all t≥3; hence
Mahler measure M(f_t)=4·∏max(1,|α|)=4 exactly, and the stem-field
generator θ is contracting at every archimedean place
(log|σ(θ)|<0 ∀σ, Σlog|σ(θ)|=−log 4 since ∏α=−1/4).
Proof/test (exact, t=3..22): coefficients 1,4,…,4 give
Eneström–Kakeya ratios {1/4,1,…,1}, so |α|≤1; |α|=1 would give
|3α+1|=4 from `(α−1)f_t(α)=4α^{2t}−3α−1=0`, forcing α=1 by
triangle-equality, but f_t(1)=8t−3≠0. Identity verified as exact
polynomial equality; mutation (coeffs 1,½,…) gives EK ratio 2,
so the test discriminates.
Buys if exploited: kills any producer needing a conjugate
|θ|>1 / house(θ)>1, and pins M(f_t)=4 (Lehmer-type minimality
input for regulator/ambient-unit index arguments; β=1/θ is an
algebraic integer all of whose conjugates exceed 1 in modulus,
N(β)=−4). It does **not** by itself close a slice, pay
delta_class, or promote Coleman: closes=0. Labelled
LIVE_STRUCTURAL, not progress toward closure.

## B — Coleman/Chabauty at p=2: KILLED

Claim tested: the 2-adic residue disk(s) for even y are thin
enough for a p=2 Coleman/Strassmann kill of hard slices.
Kill: y even ⇒ f_t(y)=1+4y+16(…)≡1 (mod 8), and units ≡1 mod 8
are squares in ℤ₂. So **every** even 2-adic y lifts to a point:
the disk is everything. Exact count t∈{12,17,18,19}, k=3..14:
even residues mod 2^k lifting = 2^{k−1} (all of them),
counts [4,8,…,8192]. Mutation: odd y mod 8 lift 0/4 at t=19.
Buys if it had lived: a uniform p=2 disk kill at all slices.
Dead permanently — do not staff p=2 Coleman (distinct from 267
prime-power existence and 286 good-prime disk scan).

## C — Scaled cyclotomic constant-v orbit divisors: KILLED in box

Claim tested: Mumford divisor with u=a^φΦ_d(y/a) (roots aζ_d,
a∈ℚ, a≠±1), v=c constant, i.e. f_t(aζ_d)=c² for all primitive
ζ_d — a scaled orbit divisor beyond the known a=±1 orbit family,
potentially the missing C19/t12 generator. Exact test: remainder
of f_t(az) mod Φ_d(z) must be a constant rational square;
screened mod 1000003, hits exact-verified over ℚ. Box:
t∈{12,17,18,19}, d≤42, φ(d)≤36, a=p/q, |p|,q≤12.
Hits are exactly the known a=±1 orbit divisors
(t12: d23; t17: d3,6,11,22,33; t18: d5,7,10,14,35; t19: d37,
all c²=1); **new a≠±1 hits = []** at every t.
Buys if it had lived: a candidate extra Γ generator (span
+1 at C19/t12 if independent). Killed in the stated box only;
larger-height a not excluded.

## D — Iterated-exponentiation dynamical sieve: KILLED (false iteration)

Claim tested: p|X, p∤6(y−1) gives y^{2t}−1=(3/4)(y−1) mod p;
iterating, y^{(2t)^n}−1=(3/4)^n(y−1) mod p, forcing
ord_p(3/4)|n whenever (2t)^n≡1 mod ord_p(y) — a t-only
constraint on prime divisors of X. Kill: iteration is false for
n≥2, since y^{(2t)²}=((3y+1)/4)^{2t} and z=y^{2t} is not a root
of f_t mod p. Exact census p≤2000, roots y≠1 of f_t mod p:
n=1 identity holds 272/272 (t12), 293/293 (t17), 273/273 (t18),
321/321 (t19); n=2 fails 272/272, 292/293, 272/273, 320/321.
First counterexamples: (t,p,y)=(12,23,17): 7≠9; (19,7,5): 1≠4.
Buys if it had lived: a new prime-divisor sieve on X. Dead;
the n=1 identity alone is just f_t(y)≡0 restated.

## E — Frey curve / Ribet level lowering: KILLED

Claim tested: Frey curve on (2y^t)²=(3y+1)+(y−1)X², i.e.
A=B+C with A=(2y^t)², B=(y−1)X², C=3y+1, E:Y²=X(X−B)(X+C),
Δ=16A²B²C²; level lowering at odd ℓ|2t or ℓ=5 might leave a
t-only finite list of modular forms. Kill: p|X, p∤AC(y−1) has
v_p(Δ)=4v_p(X); Ribet removes p‖N only if ℓ|v_p(Δ), and generic
v_p(X)=1 gives ℓ∤4 for odd ℓ, so p **stays** in the lowered
level — level divisible by rad(X) up to ℓ-power factors,
unbounded in y, not t-only. Exact model family A=u^{2t},
B=v², C=A−B>0 (u<30, v<500): of 18664 prime divisors p of v
with p∤AC, retained after lowering = 18343 (ℓ=3, t=12/18) and
18626 (ℓ=5, t=17/19); e.g. (u,v,p,v_p(Δ))=(2,3,3,4).
Buys if it had lived: modularity finite-list closure per slice.
Dead unless rad(X) is bounded independently — equivalent
difficulty. (A being a square already removes the usual
Frey exponent leverage.)

```
RESULT lane131_10 A=LIVE_STRUCTURAL_Mahler4 B=KILLED C=KILLED_box D=KILLED_iteration_false E=KILLED closes=0 delta_paid=0 promotions=0 EXIT:0
```

## Friction footer

- Trouble: first D draft asserted the iterated identity and
  crashed EXIT:1 at (t,p,y,n)=(12,23,17,2) — the assertion was
  the bug, and the counterexample became the kill. Rule: state
  the hoped identity as a counted claim (holds/fails census),
  never as an assert, when the mechanism itself is the identity.
- Trouble: scaled-orbit search recomputing Φ_d per (t,a) took
  ~59s in scratch; caching Φ_d + mod-prime screening with exact
  verification of hits brought the full 5-idea script to ~18s.
  Rule: screen cyclotomic remainder searches mod a prime first,
  exact-verify only constant-remainder hits.
- Status: A LIVE-structural only; B/D/E killed outright, C
  killed in box. closes=0, delta_paid=0, promotions=0.
