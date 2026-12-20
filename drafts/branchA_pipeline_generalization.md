# Branch A pipeline generalization — Selmer + Coleman p=3, t=6,8..21

Date: 2026-12-19. FOCUS H2 swarm, disjoint scope: this file only.
No Lean, no git, no heavy CAS. Uncommitted until walls finished.
Inputs: drafts/branchA_t*_field_data.md (t=6,8-15,18-21; t=16,17
discriminants computed light sympy this session, §2 note),
drafts/wall1_c7/c13/c19_selmer_pipeline.md,
drafts/coleman_p3_redesign.md. Estimates labelled estimate;
exact values cited to field drafts.

## 0. Headline

- Curve depends only on t: C_t closes both branches at that t.
  Shared t=7,13,19 already in Branch B pipeline; distinct new
  Branch A curves: t=6,8,9,10,11,12,14,15,16,17,18,20,21 (13).
- Selmer pipeline generalizes verbatim with
  S = {2,3} ∪ {prime divisors of disc(g_{2t})}
  (model-bad primes included, 269 lesson: disc(f_t)=disc(g_{2t}),
  index primes are model-bad even if unramified in K).
  dim U_S = t + |S_K| (signature (1,t-1) all t computed),
  stacked matrix square dim U_S, threshold dim Sel ≤ t-3.
  Unlike Branch B (fake 1/3/6, slack 3/7/10), Branch A ambient
  unit dim = t sits 3 above threshold and repo unit bound t-2
  sits 1 above: **zero-to-negative slack prior**. Every t needs
  fake dim ≤ t-3 from the matrix itself; Cl_S[2]≠0 or Sha[2]≠0
  at any t likely kills Exact-3/p3-Chabauty at that t and forces
  4-descent/sieve fallback. This is the main risk, not compute size.
- Coleman p=3 splits by 3|t:
  - 3∤t (t=7,8,10,11,13,14,16,17,19,20): good reduction at 3
    (3∤disc), Sage BBK applies. Branch A endgame y≡0 mod 12
    ⇒ y≡0 mod 3, x≡0 or 2 mod 3: two disks over rational points
    (0,0),(0,2), c0=0, lead condition c1 unit (like p=2, easier
    than Branch B p=3 c0-unit gate). Both disks need series data.
  - 3|t (t=6,9,12,15,18,21): 3|disc, bad reduction at 3,
    p=3 Coleman dead. Use p=2 Exact-3 (3 disks, #C(F2)=3 all t)
    with formal-group/Magma data problem, or another good odd
    prime p with few disks (search per t, §5).
- Order easiest first (§6): shared 7,13,19 → 8 → 10 → 11 → 14 →
  16/17 (pending field drafts) → 20 → 6 → 9 → 12 → 15 → 18 → 21.

## 1. Per-t S sets, thresholds, matrix size estimates

|S_K| exact only after idealprimedec; estimate: 1 prime above 2
(total ramification, Newton slope -2/(2t-1) all t) + per odd
p∈S roughly 3-6 primes above p (observed C7: 3,3,4; C13:
9,6,5,4,6 incl. p=3; C19 total 33). dim U_S = t+|S_K| estimate
range below; matrix is dim×dim, kernel target ≤ t-3.

| t | genus | thr t-3 | S \ {2,3} (disc prime divisors) | 3|t | dim U_S est |
|---|---|---|---|---|---|
| 6 | 5 | 3 | 47, 8995391 | yes | 6+~8=~14 |
| 8 | 7 | 5 | 107, 6357811, 7446626992967 | no | ~19 |
| 9 | 8 | 6 | 71,131,9311,32939,548201 (3 ram) | yes | ~29 |
| 10 | 9 | 7 | 3253,346501,17594986063,58665747109 | no | ~27 |
| 11 | 10 | 8 | 1933, P29 | no | ~20 |
| 12 | 11 | 9 | 131,1093,1677323,P17 (3 ram) | yes | ~32 |
| 14 | 13 | 11 | 487,48779677,172948729,125247914016097,1659235422904441 | no | ~42 |
| 15 | 14 | 12 | 3559559,338336653,43188611737,3606249139079 (3 ram) | yes | ~38 |
| 16 | 15 | 13 | 7,101,107,8651143, cofactor46* | no | ~40 |
| 17 | 16 | 14 | cofactor60* only | no | ~25 |
| 18 | 17 | 15 | 179,891571,P18,P26 (3 ram) | yes | ~40 |
| 20 | 19 | 17 | 11135027, C70 unfactored | no | ~35+ |
| 21 | 20 | 18 | 167,197,31195559,P51 (3 ram) | yes | ~42 |

Shared: t7 dim18 exact, t13 dim45 exact, t19 dim52 exact.
* t16/17: light sympy discriminant this session, factorint
limit=1e6: t16 disc 2^60·7·101·107·8651143·C46, t17 disc
2^64·C60, t20 disc 2^76·11135027·C70, t21 disc
2^80·3^41·167·197·31195559·P51 (t20/21 per field draft).
Cofactor primality UNVERIFIED (limit trap); S sets provisional
until full factorisation / PARI factor(disc). t17 if C60 prime:
only 2 ramified + 3 anchor, smallest S of all — potentially
easiest large t, verify first.

Indices: pure 2-power t=8,9,10,11,14 (2^(t-1)); 3-part t=6
(96),15 (2^14·3); t12 pure 2^11 despite 3 ramified; t18,20,21
index not computed (nfinit owed); t13 index 2^12·269.

## 2. Selmer pipeline per t (generalized C7 steps)

1. nfinit confirm disc/index/sign/basis. bnfinit GRH-labelled;
   bnfcertify only after C13 calibration (running). h_K=1 prior:
   trivial at 7/13/19 conditional; assume nothing at new t.
2. idealprimedec all p∈S; |S_K| exact; ambient basis pinned:
   -1, t-1 fundamental units, π2=z^t/2 (N=-2 pattern, verify),
   π3=-1-z if degree-1 prime above 3 exists (check per t;
   3|t decomposition wild, may be no f=1 prime — then
   bnfisprincipal generators for all S-primes), rest
   bnfisprincipal e=0 assertion (e≠0 diagnoses h_K≠1).
3. D0=-z/a^2 coordinates via bnfisunit, d0≠0, d0∈ker M
   pre-registered; rank≥1 witness prime search per t
   (pattern 29/19/11 for 7/13/19).
4. Norm rows |S|+1, local pairing rows dim U_S-|S|-1 target,
   stacked square M, rank ≥ dim-(t-3) required. Export
   F2KernelCert + verifier (generalize c7 verifier dims/S).
5. Acceptance: ker dim ≤ t-3 AND (h_K certified or ker ψ
   bound) AND rank ≤ ker dim. Failure modes pre-registered
   as C7 §9 plus: ker = t-2 (one over: try enlarged S audit,
   4-descent, MW sieve with Coleman disks; do not re-run
   hoping), h_K>1 with Cl_S[2]≠0 (quotient-certify bound
   2-rank ≤ slack, slack here ~0 so likely fatal to route).

Compute cost: matrices ≤~52×52 trivial; cost is bnfinit/
bnfisprincipal/nfhilbert at large ramified primes (P51-scale
at t21, C70 at t20) and bnfcertify. Serialize CAS, one t at
a time, checkpoint bnf to disk per t.

## 3. Coleman p=3, 3∤t (primary for t=8,10,11,14,16,17,20)

- Disks (0,0),(0,2) mod 3, centres rational, parameter y
  (f'(0)=1) resp. conjugate; series coeffs [0,±a0] shape,
  lead gate: some annihilator row a0 not divisible by 3.
  Compute gate at low precision first, per t, before full data.
- Sage BBK genus up to 19 (t20): Frobenius matrix 38×38,
  precision loss risk; probe t8 genus7 first, measure time/RSS,
  extrapolate before promising t≥14.
- Rank input: rank ≤ t-3 from Selmer; annihilator rows
  g-rank ≥2. Generator import: MW basis not needed if
  annihilator from log matrix kernel + D0 log vector only
  when rank=1; rank>1 needs independent points — none known
  generally. **Open design gap**: annihilator construction
  without MW generators (use Selmer-side log of D0 + dimension
  count only proves existence, not rows). Resolve at t8 pilot
  or Coleman data is blocked even with Sage. Same gap Branch B
  C13/C19 (fake 3/6).
- Lean: p3 bridge variant, two endgame disks, lead_spec
  ¬3∣c1, tail 3K form per coleman_p3_redesign mapping.

## 4. Coleman 3|t (t=6,9,12,15,18,21)

- p=2 Exact-3: disks identical all t, bridge checked, data
  problem identical to Branch B p2 (no Sage, Magma/formal-group).
- Alternative odd good prime search: per t find p∤disc,
  #C_t(Fp) small, endgame y≡0 mod12 lands in few disks,
  lead gate unit. p=5,7,11,13 sieve counts in field drafts
  are starting data. Sage BBK then applies. Budget one swarm
  slot per t for prime search before committing p2 route.
- t6 genus5 smallest: pilot whichever route; threshold 3
  zero slack makes t6 Selmer the gate — run Selmer first,
  Coleman only if ker≤3.

## 5. Order of attack (easiest first, gates)

1. Shared 7 (Selmer compute now), 13, 19 — pipeline calibration.
2. t8: smallest 3∤t, 4 ramified, index 2^7, thr5. Pilot for
   Branch A Selmer + Sage p3 + annihilator-gap resolution.
3. t10, t11 (11: only 3 disc primes), t14.
4. t17 cofactor primality check; if prime, jump queue.
   t16, t20 (C70 factorisation gate).
5. 3|t by size: t6,9,12,15,18,21, each Selmer-gated before
   Coleman spend; prime-search alternative in parallel swarm.
Kill criterion per t: ker dim > t-3 after S audit ⇒ park t,
record obstruction, move on; revisit with 4-descent/sieve
only after all t attempted once.

## Friction footer
- Slowed: t16/17 field drafts absent, computed discriminants
  light sympy (~70s) with unverified cofactors; |S_K| only
  estimable without idealprimedec. Guessed: dim U_S ranges,
  π2/π3 patterns at new t, h_K=1 prior. Rule that would help:
  pipeline briefs state which t field drafts exist vs pending,
  and matrix-size formula dim=t+|S_K| in brief so agents do
  not re-derive.
