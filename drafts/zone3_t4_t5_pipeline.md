# Small-t C4/C5 closing pipeline — t=4,5 exact (2026-12-19)

FOCUS H2. Design only: no Lean run, no git, no heavy CAS by this
agent. STATUS.md truth; audit base `drafts/zone3_audit.md`.
Nothing here closes C4, C5, closed_small_t, or H2. All computation
below is main-agent serial CAS (one heavy job at a time), then
serialized Lean check. Uncommitted until walls finished.

Terminology: "small-t curves C4/C5", not Zone 3 (name collision,
zone3_audit §0). Targets, all-y form first:
`h_zone3_t4/t5` (`h2_zones1_to_4_master.lean:121-122`):
no x,y≥2 with x²+x+1 = repunit y 8 (resp. 10). Bridge slice
`closed_small_t` (`h2_spectral_bridge_full.lean:2858-2860`) and
R3 H4 t≤5 disjunct follow by wiring (§7), not vice versa.

Curve C_t: x²+x = h_t(y)=y+…+y^{2t-1}, genus g=t−1,
descent field K=Q[z]/(g_{2t}), g_{2t}=z^{2t-1}+4(z^{2t-2}+…+1),
D0=[(0,0)−∞], δ(D0)=−z, N(−z)=4. Known affine points (0,0),
(0,−1); closure = C_t(Q) ⊆ {(0,0),(0,−1)} + infinity, which
excludes y≥2. Normalisation pinned as C7 pipeline: odd-degree
model, S-unit ambient, D0 counted, torsion not subtracted
(N0–N6, `drafts/wall1_fake_selmer_reconstruction.md`).

## 0. Thresholds — zero slack, read first

| t | g | deg K | sig | unit rank | dim U | Exact-3 sel≤t−3 | claimed sel/rank | slack |
|---|---|-------|-----|-----------|-------|------------------|------------------|-------|
| 4 | 3 | 7 | (1,3) | 3 | 4 | **1** | 1 / 1 | **0** |
| 5 | 4 | 9 | (1,4) | 4 | 5 | **2** | 2 / 2 (unverified) | **0** |

Consequences, pre-registered:
- Any ker ψ>0, Sha[2]>0, or extra Selmer class kills p=2
  Exact-3 at both t. It does not kill the curve: fallback is
  odd-p Chabauty/MW sieve (§5), where rank<g (1<3, 2<4) is the
  only threshold. Do not spend CAS time forcing p=2.
- Rank lower bound is load-bearing: rank=selmerDim must be
  proved from below (D0 at t4; D0,D3 at t5), else
  rank≤selmerDim is compatible with rank<claimed and the
  annihilator count in Coleman step is wrong.
- J(Q)[2]=0 (g irreducible, both t) is load-bearing for
  rank≥1 from −z non-square and for dim Sel = rank+dim Sha[2].

Field data (zone3_audit §4, sympy; splitting types below
computed this session, sympy factor_list mod p, Dedekind valid
at odd p∤index):
- t4: disc(g8)=−2¹²·23·282809, index 8, d_K=−2⁶·23·282809,
  basis {1,z,z²,z³,z⁴/2,z⁵/2,z⁶/2} (n8 file :178-184).
  Mod types: 2:(1⁷) total ramification e=7; 3:(1,1)(2,1)³;
  23:(1,2)(1,1)(4,1); 282809:(1,2)(5,1).
- t5: disc(g10)=2¹⁶·16739804569, index 16 predicted
  (square-closure pattern, NOT verified), d_K=2⁸·P predicted,
  P=16739804569. Mod types: 2:(1⁹) e=9; 3:(1,1)(4,1)²;
  P:(1,2)(1,1)⁴(3,1).

## 1. Step A — field certificate (main, PARI, minutes)

Per t, script ends `quit;`, timeout, RESULT/EXIT line, log
`drafts/pari_20261219_c{4,5}_bnfcertify.log`, header tool/
version/command/flags (agents.md CAS-log rule):

```gp
default(parisize,2000000000);
g = x^7+4*sum(i=0,6,x^i);   \\ t5: x^9+4*sum(i=0,8,x^i)
nf=nfinit(g); print disc/index/sign/zk;
bnf=bnfinit(g,1); print clgp/reg/tu/#fu;  \\ flag 1: rigorous units
print bnfcertify(bnf);
quit;
```

Acceptance: disc/index/sign match §0 (t5 index=16 is a
prediction to confirm, mismatch = stop, recompute S);
clgp trivial; bnfcertify=1 ⇒ h_K=1 + full unit group
CERTIFIED unconditional. Expected seconds (deg 7/9 vs C7
deg 13 certified 3.8s). This replaces: t4 "pending bnfcertify"
(n8 :178-184, stale vs paper audit h=1 via 49 prime ideals,
zone3_audit §2) and t5 unverified h=1 claim. Export zk basis,
fundamental units (t4 cross-check u1=−3−z and u2,u3 in n8
file; mismatch = basis change, record transformation, do not
silently substitute), regulator, torsion ±1.
Gate A: bnfcertify≠1 or clgp nontrivial ⇒ Cl_S[2] enters
ambient, dim targets §2 shift by dim Cl_S[2], zero slack
gone; report before proceeding.

## 2. Step B — Selmer matrix (adapt C7 pipeline)

S sets (bad primes of model ∪ {2,3} anchor; model disc primes
= field disc primes at both t, no 269-style omission):
- t4: S={2,3,23,282809}, |S_K|=1+4+3+2=10, dim U_S=4+10=14.
- t5: S={2,3,P}, |S_K|=1+3+6=10, dim U_S=5+10=15.
Minimal-S cross-check (drop 3): t4 dim 10, t5 dim 12;
kernel dim must agree, else anchor-prime bug, stop.

Ambient basis pinned order: −1, fundamental units (3 resp. 4,
certified Step A), principal generator per S-prime via
bnfisprincipal with e=0 assertion (e≠0 diagnoses h_K≠1 or
matching bug — Gate A says former impossible, so bug).
Pinned explicit: π_{P2}=z^t/2 (N=−2 pattern, verify),
π_{3,1}=−1−z (N=3). Valuation matrix triangular by
construction ⇒ independence mod squares, no regulator argument.

D0 coordinates: −z/a_t² = −4/z^{2t-1} = 1/(1+z+…+z^{2t-2}),
decompose bnfisunit, reduce mod 2. Pre-registered: d0≠0,
d0 S-exponents zero, d0∈ker M. Failure = pipeline bug, stop.
t5 second generator: D3 descent coordinates owed — D3 is a
degree-2 divisor class (c5 sieve header), its δ-image is not
−z-shaped; derive from Mumford representation before matrix
assembly, expected second kernel vector d3, d3∉⟨d0⟩.
Guessing d3 is forbidden; if derivation stalls, kernel dim
computation still proceeds and d3 is read off ker M, then
identified a posteriori (labelled as such).

Norm matrix: (|S|+1)×dim U_S = 5×14 (t4), 4×15 (t5), sign row
= ∞ condition, not double-counted. Expected rank 5 resp. 4.
Local rows: Cassels pairing functionals
∏_{P|v} nfhilbert(nf,α,β,P) against β spanning Im δ_v from
local points β=y0−θ, f(y0) a Q_v-square; isotropy + span-dim
targets verify span=Im (bridge B2a, labelled, verification
tests: d0 self-pairing, reciprocity — as C7 pipeline).
Stacked M square with one reciprocity dependency:
- t4: M 14×14, expected rank 13, ker=⟨d0⟩, dim Sel=1.
- t5: M 15×15, expected rank 13, ker=⟨d0,d3⟩, dim Sel=2.
Acceptance split: d0∈ker (sanity); dim ker ≤1 resp. ≤2
(Exact-3 threshold, zero slack); dim ker = claimed (rank
calibration). dim ker above threshold ⇒ p=2 route dead,
§5 odd-p becomes primary, Selmer value still exported
(rank bound rank≤dim ker may still give rank<g).
Export JSON per C7 spec (descentPrimes, ambient coeffs
[num,den] strings, M + row labels, kernelBasis, basisLeftInv,
projComplement with Python projection-identity verification,
beta witnesses, provenance CERTIFIED/EXACT/THEORY-BRIDGE
B1/B2a/B2b/B3, verbatim normalisation). Verifier adapted from
`drafts/c7_selmer_export_verifier.py` dims; mutation tests
rerun. Lean side: F2KernelCert instance (checked
h2_selmer_kernel_cert.lean) — matrix identities decide+kernel,
14×14/15×15 cheap.

## 3. Step C — rank lower bound

t4: −z non-square witness (finite prime p∤index, root r of
g8 mod p, −r non-square mod p; search small p, PARI
nfeltissquare cross-check) + J(Q)[2]=0 ⇒ D0 non-torsion,
rank≥1; with dim Sel=1 ⇒ rank=1, Sha[2]=0, index
[J(Q):⟨D0⟩] odd. Jacobian orders 11,32,106,490 (n8 :171-172,
labelled input) give torsion triviality independently:
gcd=1. Reconcile orders by recomputation (Sage/PARI point
counts + zeta) before citing; do not import table on trust.
t5: D0 and D3 independent non-torsion: −z witness as above
plus D3 image independent in Selmer ker (d3∉⟨d0⟩ from §2)
⇒ rank≥2; dim Sel=2 ⇒ rank=2, Sha[2]=0. Index
[J(Q):⟨D0,D3⟩] parity is the §5 flag: |⟨D0,D3 mod3⟩|=72
index-2 issue (zone3_audit §2) — resolve by computing
saturation: is (D0+D3)/2 or D3/2 in J(Q)? Selmer dim 2 with
d3∉⟨d0⟩ bounds 2-part of index; odd part via Jacobian
orders at several p (compute #J(Fp), gcd with 72·odd).
Export index value/parity explicitly; MW sieve coset count
depends on it (§5).

## 4. Exhaustiveness fix (Lean structure, before instantiation)

Current defect (n8 :196-199, same n6): `rational_points`
supplied set, `chabauty` bounds that set, no field says a
putative solution lies in it; closure theorem needs external
hmem. Instantiating with small set proves nothing.
Fix, exactly one of:
(a) Preferred: delete `rational_points`/`rational_points_on_curve`,
restate chabauty over all putative solutions:
```lean
chabauty : rank < 3 → ∀ x y : ℤ, x^2 + x = h y →
  (x, y) = (0, 0) ∨ (x, y) = (0, -1)
```
(t5: rank<4, h10.) Field is then honestly the whole
Coleman/sieve theory bridge, labelled, tied to concrete
annihilator/sieve data fields added beside it (minor det,
ortho_mod, disk/lead data per Coleman bridge design), never
bare. Closure theorem drops hmem.
(b) Keep set, add exhaustiveness field:
```lean
rational_points_exhaustive :
  ∀ x y : ℤ, x^2 + x = h y → (x, y) ∈ rational_points
```
Only acceptable if instantiation sets rational_points to all
affine rational points — then (b) is defeq-trivial and
chabauty carries content; state that in header. (a) is
cleaner; (b) is minimal diff. Either way per-field
OBLIGATIONS rows updated, rows 36-42 (t4) and new t5 rows
created at structure creation (agents.md rule). t5 needs
`h2_n10_chabauty.lean` created mirroring n8 with fix (a),
Layer 1 counts #C5(Fp)=3,6,5,11,5 (p=2,3,5,7,11,
zone3_audit §4) as decide certs, Jacobian orders computed
Step C, no unverified rank-2 prose in header.

## 5. Step D — Coleman / sieve seal (two routes, gate order)

Route 1, p=2 Exact-3 (only if §2 dim at threshold):
#C_t(F2)=3 all t (ct_mod2_exact_three), disks (0,0),(0,1),∞
in (x,y) mod 2 shape per Coleman bridge; annihilator rows
g−rank = 2 (t4) / 2 (t5) over Q2, exported as mod-2^prec
reductions with ortho_mod + lead_spec c0=0-form
(h2_coleman_exact3_bridge.lean checked shape; tail-form
amendment from coleman_c7_data_spec applies: tail=y·K, 2∣K
or valuation form — do not instantiate false tail=y²K).
Data source problem identical to C7: p=2 outside Sage/BBK.
Formal-group log route (N=#J(F2) multiple + Mumford) is the
no-Magma path; genus 3/4 cheaper than C7 genus 6 — pilot
here first, reuse for Branch B. Gate D1: lead coefficient
unit at some row on each affine disk; fail ⇒ Route 2.

Route 2, odd-p MW sieve (primary if Route 1 data stalls):
- t4 p=5: orbit green (c4_mod5_sieve: ord5(D0)=53, orbit
  points ∞,(0,4),(0,1) in Cantor coords — coordinate change
  to (x,y) model must be stated in bridge, points are not
  (0,0)/(0,−1) until transformed). Coleman direction (2,2,3)
  mod 5 claimed (n8 :190-195) — certify: Sage Coleman at p=5
  (odd, good reduction? 5∤disc yes), log vector L, annihilator
  rows mod 5^prec, ortho_mod, lead gate on disks over known
  points. Index odd (Step C) ⇒ J(Q) reduction image =
  ⟨D0 mod5⟩, sieve orbit exhaustive. Cross-check claimed
  2L(53D0)=L(106D0) mod 5^14 independently or drop claim.
- t5 p=3: orbit green (c5_mod3_sieve: D3 order 36,
  32D3=D0, #J(F3)=144). Seal unverified: Coleman over Q9
  claimed, annihilator ω̄=(1+2u²+u³)du/2v — recompute in Sage
  p=3 (3∤disc(g10), good reduction), annihilator rows
  g−rank=2, lead gates per disk. Index-72 flag: if
  [J(Q):⟨D0,D3⟩] even, reduction image may exceed ⟨D3 mod3⟩;
  sieve must run over all cosets of ⟨D3⟩ in J(F3) hit by
  J(Q) — bound cosets via Step C saturation + auxiliary
  prime sieve (p=5: #C5(F5)=5, or p=7) MW-sieve intersection.
  Gate D2: coset list finite, explicit, each coset orbit
  contains no unknown curve point or Coleman lead kills disk.
Sage install (conda-forge, main background) gates Route 2
data; genus 3/4 p=3/5 is the probe before C7 genus 6 p=3.

## 6. Order, gates, kill criteria

1. A field certs t4,t5 (serial PARI, minutes). Gate A above.
2. B Selmer matrices t4 then t5. Kill p=2 if dim>threshold;
   curve not killed, Route 2 primary.
3. C rank/index. Kill Coleman annihilator count if rank
   lower bound fails; recheck D3 derivation.
4. Lean structure fix §4 + t5 file + obligations rows
   (swarm draft, main serialized check).
5. D Route 1 pilot formal-group log genus 3; Gate D1.
   In parallel Sage probe Route 2 t4 p=5; Gate D2 t5 cosets.
6. Instantiate certs, F2KernelCert + Coleman/sieve bridge
   fields, closure theorems all-y form.
7. Wiring §7. Serialized check + axiom scratch, standard
   axioms only, RESULT log line.

## 7. Wiring to H2 assembly

- h_zone3_t4/t5 discharged by closure theorems (repunit form
  statement-match: x²+x+1=repunit y 8/10, y≥2; bridge glue
  eq_repunit_of_mul checked h2_bridge_glue.lean for
  multiplied form).
- closed_small_t slice: t∈{3,4,5} all-y closure restricts to
  y>2000,4∣y; t=3 still owed separately (threshold fails p=2,
  p=13 sieve route) — C4/C5 alone do not discharge
  closed_small_t. State partial progress as such in STATUS.
- R3 H4 t≤5 disjunct additionally needs t=2 leaf + t=3.
- OBLIGATIONS rows 16/59 close only when t3+t4+t5 all land;
  t4 rows 36-42 close per-field with log evidence; t5 rows
  created §4. BHV untouched, not cited.

## Friction footer

- Slowed by: t5 having no structure/rows and unverified
  rank/index claims forcing derivation-before-design at D3;
  coordinate-model mismatch between sieve files (Cantor
  u,v) and n8 structure (x,y) unstated in either header.
- Guessed: t5 index 16/d_K (labelled prediction), π_{P2}=z^t/2
  norm pattern at t4/t5 (verify Step B), local-row distribution
  per v (totals derived, per-v from pairing span targets at
  compute time), Sage genus-3/4 Coleman feasibility.
- Rule that would help: sieve/structure files state model
  coordinates and transformation to desk (x,y) in header;
  pipeline briefs state expected dim/rank/index targets and
  which are claimed-unverified vs computed.
