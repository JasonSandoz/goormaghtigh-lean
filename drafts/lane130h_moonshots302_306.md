# lane130h — novel ideas 302–306: 302/303/306 KILLED, 304 LIVE (structural), 305 LIVE (distinct curve, square-y only)

**Verdict first: closes=0, delta_paid=t9 only, Coleman
promotions=0, judgement ~86%/~60% unchanged. H2 OPEN.**
No span/saturation/delta movement. Two LIVE items are
structural territory facts, not progress toward closure:
304 (all branch points in annulus 1/4<|α|<1, Mahler
measure exactly 4 for every t) and 305 (reciprocal curve
h_t is genuinely non-isogenous to C_t, giving a second
Chabauty venue for the square-y subcase only). Scope:
only `drafts/lane130h*`, no commit/Lean/heavy CAS.
Exact test `drafts/lane130h_moonshots302_306.py`
(stdlib only), log `drafts/lane130h_moonshots302_306.log`,
EXIT:0, ~22s. Model: X²=f_t(y)=1+4(y+…+y^{2t−1})=4R_{2t}(y)−3,
X=2x+1, y even; identity (y−1)f_t(y)=4y^{2t}−3y−1
(coefficient-checked in-script). Distinct from
267 local-depth, 268 norm census, 269 Gal(f₁₉),
251 reciprocal v-first, B15 Zsigmondy squeeze (306 is
the all-t value census, see adjacency note there).

## 302 — cross-slice shared Weierstrass root gcd(f_t,f_s): KILLED

Mechanism: a common root α of f_t,f_s (t≠s) would be a
shared branch point/stem factor, feeding a cross-slice
correspondence/isogeny producer. Pre-registered LIVE:
any gcd degree >0. Exact gcd over ℚ for all 190 pairs
3≤t<s≤22: **all degree 0**, independently recomputed
mod p=1000003 (match). Mutation gcd(f₇,f₇) degree 13
(discriminates). In fact 304 kills it for all t≠s
analytically: common root ⇒ 4α^{2t}=4α^{2s}=3α+1,
α≠0 ⇒ α^{2(t−s)}=1 ⇒ |α|=1, contradicting |α|<1.
Shared-branch-point correspondence family is dead.

## 303 — 2-adic Chabauty disk census (p=2 vs p=3 Coleman): KILLED

Mechanism: Chabauty at p=2 on the even-y disk might
eliminate residue disks cheaply. Pre-registered LIVE:
occupied even-y disks mod 256 ≤ genus+3 (≤21).
Result: **every even residue lifts at every level** —
32/32 mod 64, 128/128 mod 256, all t=3..19; independent
brute check on 4R_{2t}(y)−3=X² mod 64 PASS. Proof:
y even ⇒ f_t(y)≡1 (mod 8), and every 2-adic unit
≡1 mod 8 is a square, so no disk elimination is
possible at any 2-power. Mutation f_t+2≡3 mod 8:
0 lifts (discriminates). p=2 disk census buys nothing;
do not staff p=2 Chabauty on disk-count grounds.

## 304 — branch-point annulus / Mahler measure = 4: LIVE (structural)

Claim (proved, floats only corroborate): every root α
of f_t satisfies 1/4<|α|<1, for every t. Proof:
α≠1 (f_t(1)=8t−3≠0) and 4α^{2t}=3α+1. If |α|≥1 then
4|α|^{2t}≤3|α|+1≤4|α|, so |α|^{2t−1}≤1, |α|=1, and
equality in the triangle inequality forces α=1,
contradiction. Product of roots = −1/4 exactly
(constant/leading, odd degree), each factor <1, hence
each |α|>1/4. Corollary: Mahler measure
M(f_t)=4·∏max(1,|α|)=**4 exactly, independent of t**
(genus grows, branch height does not). Numeric
Durand–Kerner t=3..19: max|α|∈(0.973881,0.999928),
residuals <1e-6; mutation coefficient 4→1 puts roots
on |α|=1 (max modulus 1.000000), discriminating.
Ceiling: this produces no divisor and bounds no
Mordell–Weil height; it only kills producer variants
needing branch-point height/Mahler measure growing
with t, and it is the engine behind 302. Not progress.

## 305 — reciprocal curve h_t for square y: LIVE (distinct curve)

h_t(y)=y^{2t−1}f_t(1/y)=4+4y+…+4y^{2t−2}+y^{2t−1}
(named h_t to avoid the in-tree g_t=4R_{2t}−3).
If y=z² and X²=f_t(y) then (X/z^{2t−1})²=h_t(1/z²)
(identity checked exactly, rational samples + coefficient
reversal), and conversely. So the square-y subcase
(y divisible by 4) also lives on h_t, genus t−1,
known points (0,±2), ∞. Question: is h_t's Jacobian
isogenous to C_t's (then no new information)?
Point counts mod p≤199, t=3..19: **662 good-reduction
(squarefree-mod-p both models) pairs with
#C_t(F_p)≠#h_t(F_p)**, first (t,p,diff)=(3,7,6),
(3,11,−6), (3,13,−6). Frobenius traces differ ⇒
Jacobians not isogenous over ℚ. Mutation h_t+1 moves
727 counts (discriminates). LIVE as a second Chabauty
venue **for the square-y leaf only**: if rank J(h_t)<t−1
at some slice where C_t Chabauty is blocked, h_t(Q)
determination + coordinate check (coord=1/z²) closes
that leaf. Next step if staffed: rank/Selmer bound for
h_t at t=12/19 vs genus; not run here (heavy CAS).
Ceiling: square y is a thin subcase already inside the
main route; this closes nothing by itself.

## 306 — primitive part of Φ_{2t}(y) census: KILLED

Mechanism: an exception to primitive-divisor existence
for R_{2t}(y) beyond the classical one would give a
finite exceptional list to kill slices against.
Census: even y≤1000, t=3..22 (10000 values), primitive
part = Φ_{2t}(y) with primes dividing 2t removed.
**Primitive part =1 only at (t,y)=(3,2)** (Φ₆(2)=3),
the classical Zsigmondy exception; no extra
exceptions. Primitive part ≡1 mod 2t in 10000/10000
cases — explained, not new: its prime factors are
primitive primes, ord_p(y)=2t ⇒ 2t∣p−1. Independent
check ∏_{d∣n}Φ_d(y)=y^n−1 on samples PASS; mutation
y=1 gives primitive part 1 at every t (discriminates).
Adjacency: B15 already had Zsigmondy at t17/C19; this
all-t census adds no filter. KILLED.

```
302 pairs=190 gcd_deg_positive=[] identity_ym1_f=4y2t-3y-1:PASS modp_recheck=PASS mutation_gcd_ft_ft_deg=13 verdict=KILLED
303 occupied_even_y_disks_mod64=[32] mod256=[128] genus_max=18 mutation_fplus2_lifts=0 brute_4Rminus3=PASS:True verdict=KILLED
304 max_root_modulus_range=(0.973881,0.999928) all_lt_1=True prod_roots=-1/4_exact=True mutation_coeff1_maxmod=1.000000 verdict=LIVE_STRUCTURAL
305 identity_reversal=PASS square_y_mapping=PASS count_diff_pairs=673 good_reduction_diff_pairs=662 first_good_diffs=[(3, 7, 6), (3, 11, -6), (3, 13, -6), (3, 17, 2), (3, 19, -2)] mutation_hplus1_moved=727 verdict=LIVE_DISTINCT_CURVE
306 tested=10000 prim_part_eq_1=[(3, 2)] extra_exceptions=[] prim_not_1_mod_2t_count=0 prod_identity=PASS mutation_y1_prim1_t=[3..22] verdict=KILLED
RESULT lane130h m302=KILLED m303=KILLED m304=LIVE_STRUCTURAL m305=LIVE_DISTINCT_CURVE m306=KILLED closes=0 delta_paid=t9_only promotions=0 EXIT:0
```

## Friction

- First run EXIT:1: 306 mutation evaluated Φ_n(1) via
  the Möbius product, which is 0/0 at y=1
  (ZeroDivisionError). Rule: cyclotomic-value code
  needs the y=1 prime-power formula as a special case;
  never route y=1 through ∏(y^d−1)^{μ}.
- Naming trap: reciprocal polynomial nearly called
  g_t, already pinned in-tree to 4R_{2t}−3; renamed
  h_t before writing. Rule: grep model letters
  (f_t/g_t) before naming a new model polynomial.
- 304's float roots approach |α|=1 as t grows
  (0.999928 at the top end): numeric root modulus
  alone would be unconvincing there — the analytic
  proof is the evidence, floats are corroboration.
  Rule: label float corroboration as such in-script.
