# t=3 small-curve pipeline — genus 2, rank 1, p=13 (2026-12-19)

Focus H2. No Lean/git/heavy CAS run for this draft. Status truth:
STATUS.md, drafts/zone3_audit.md. Nothing here closes C3/H2.

## 0. Target and why t=3 is special

C3: x^2+x = y+y^2+y^3+y^4+y^5, genus 2, claimed rank 1.
Exact-3 threshold selmerDim <= t-3 = 0 FAILS (rank 1), so p=2
Exact-3 cannot close C3 (zone3_audit §5). Route is odd-p:
p=13 MW-sieve/Coleman, orbit already green. Known affine points
(0,0),(0,-1); endgame y>=2 has none — that is the closure target
h_zone3_t3: forall x y, 2<=y -> x^2+x+1 = repunit y 6 -> False
(h2_zones1_to_4_master.lean:120).

Model for sieve/Coleman: u=4y, v=16(2x+1),
v^2 = F(u)=u^5+4u^4+16u^3+64u^2+256u+256
(c3_mod13_sieve.lean header; identity F(4y)=256(4y^5+...+4y+1)
recomputed light sympy this draft). Known points map to
(u,v)=(0,16)=(0,3) mod13 and (0,-16)=(0,10) mod13 — exactly the
two orbit curve points. #C3(F13)=16 (recomputed enumeration).

## 1. Already green (evidence, do not redo)

- c3_mod13_sieve.lean: ord_13(D0)=26, D0=[(0,3)-inf];
  orbit curve points exactly (0,3),(0,10) (+inf);
  padic13_tail_strict valuation inequality. Green, standard
  axioms (c3_mod13_sieve_check3.log).
- h2_n6_chabauty.lean Layer 1: disc 2^8*3^5*23=1430784,
  #C(Fp), #C(Fp^2) p=2,5,7,11, jac orders 7,23,24,109 gcd1,
  local-kill finite data. Layer 3 conditional closure.
  Green conditional (h2_n6_chabauty_check2.log).
- Field: g6=z^5+4(z^4+...+1), disc matches, sig (1,2),
  norms N(-z)=4, N(-1-z)=3, N(-3-z)=1 (zone3_audit §4).

## 2. Gaps, in closing order

### G1 Field certificate (PARI queue, seconds expected)
nfinit g6: integral basis claimed {1,z,z^2,z^3/2,z^4/2}, index,
dK; bnfinit + bnfcertify hK=1, units u1=-3-z,
u2=(-2-4z-4z^2-z^3)/2 (h2_n6_chabauty.lean selmer field comment).
Log with tool/version/flags/RESULT line. Kill: hK>1 or basis
differs -> Selmer ambient recomputed, rank claim re-examined.

### G2 Selmer matrix dim=1
S = bad primes {2,3,23} (+ anchor), ambient K(S,2)_1 claimed
4-dim, local kills at 23,3,2 (finite data Layer 1d). Export
explicit F2 matrix + kernel basis (expected <D0 image -z>) in
F2KernelCert shape (h2_selmer_kernel_cert.lean checked).
Acceptance: rank = ambient-1, d0 in ker, d0 != 0.
Kill: dim>=2 -> rank could be 2 = genus, Chabauty dies;
fallback MW sieve alone insufficient, re-scope.

### G3 Rank exactly 1
rank>=1: D0 nontorsion. Two routes: (a) torsion trivial via
jac orders gcd1 + reduction-injectivity bridge (labelled);
(b) -z nonsquare witness prime (rank_lower_bound_c7.md pattern,
compute p,r for t=3). Reconcile jac-order tables first:
7,23,24,109 (n6 file) vs 7,35,120,133,208 (zones readme
corrected, different primes) — one table, recomputed counts,
before either is cited. rank<=selmerDim labelled bridge B3.
Then rank=1, Sha[2]=0 in D0-counted normalisation.

### G4 Coleman/MW-sieve at p=13 (the analytic step)
g-r = 1 annihilator differential omega (1-dim over Q13).
Data to compute (Sage genus-2 Coleman at odd p is supported;
probe after Sage install, serialize CAS):
- log vector L = int_inf^(0,3) (omega0,omega1), basis
  omega_i = u^i du/(2v), i=0,1; annihilator row a=(a0,a1)
  primitive mod 13^prec, a.L = 0 mod 13^prec, prec>=6 export.
- Coleman integral c0(P) for each of 16 residue disks mod13;
  lead gate: for disks not containing known points, c0 != 0
  mod13 or first coeff unit; known disks (0,3),(0,10):
  series F(t)=c1 t+... with c1 unit mod13 (simple zero),
  tail bound via padic13_tail_strict shape.
- MW-sieve cross-check: J(Q)=<D0> + torsion(0) => reduction
  of any point in <D0 mod13> orbit; orbit points only known
  two (green). Sieve alone does NOT close: points reducing
  to (0,3)/(0,10) disks need Coleman simple-zero to exclude
  other points in disk. Both halves required, stated so.
Kill: c1 = 0 mod13 on known disk -> raise precision/subdisk
mod 13^2 refinement; annihilator row = 0 mod13 -> precision
or generator wrong, stop and diagnose (rank/generator).

### G5 Exhaustiveness fix (structure v2, before instantiation)
Current ChabautyHypotheses rational_points has no membership
field: no_repunit_six_solution needs hmem supplied
(h2_n6_chabauty.lean:313-322, zone3_audit §2). Do NOT
instantiate as-is. v2 fields, no bare Prop, tied to data:
- points_exhaustive: forall x y : Z, x^2+x = h y ->
  (x,y) in rational_points. (Or eliminate rational_points:
  chabauty field quantified directly over x y with equation.)
- chabauty13: annihilator row + disk coeffs (G4 data) ->
  forall x y, equation -> (x,y) in {(0,0),(0,-1)}, with
  C1/C2/C3-style labelled subfields (annihilator vanishes on
  J(Q), series=integral+tail, reduction disk assignment),
  finite coeffs decide-checkable.
- selmer/rank fields replaced by G1-G3 exported data +
  F2KernelCert, B1/B2a/B3 obligation rows.
Per-field OBLIGATIONS rows at creation (agents.md rule);
rows 30-35 superseded with mapping table.

### G6 Wiring
1. v2 instance -> no_repunit_six (all y>=2, repunit form;
   statement-match GoormaghtighH2Free.repunit vs local repunit
   via bridge glue eq_repunit_of_mul shape).
2. Discharge h_zone3_t3 (zones master :120) — removes one
   hypothesis from zones reduction.
3. closed_small_t slice: t=3 part of bridge field
   (h2_spectral_bridge_full.lean:2858, y>2000,4|y) discharged
   by all-y form; field remains for t=4,5 — split field by t
   or keep labelled with t=3 noted discharged-elsewhere.
4. R3 H4 t<=5 disjunct: t=3 done; needs t=2,4,5 too.
Serialized check + axiom scratch main-agent only.

## 3. Order / gates

G1 (PARI, cheapest) -> G2 matrix -> G3 rank -> G4 Sage probe
(genus2 p13, small) -> G5 v2 draft -> G6 wiring.
G4 probe can run parallel to G1-G3 once Sage exists (different
resource, serialize heavy CAS). t=3 is the Coleman calibration
case: genus2, rank1, 1 annihilator — if Sage Coleman fails
here, Branch B p=3 plan is in trouble early and cheaply.

## Friction footer
- Slowed: jac-order table discrepancy across files; model
  transform u=4y,v=16(2x+1) unstated in sieve header (derived).
- Guessed: Sage genus2 Coleman runtime (probe gate), prec>=6.
- Rule: sieve/Coleman files state model transform + known-point
  images in header; numeric tables carry recomputation script.
