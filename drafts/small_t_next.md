# Small-t next steps — t=3,4,5 (+t=2 leaf) (2026-12-19 21:50 PST)

H2 swarm 5/10. No Lean/git/heavy CAS run for this draft.
Base: drafts/t3_small_curve_pipeline.md (G1–G6),
drafts/zone3_t4_t5_export_design.md, drafts/status_2150.md.
Nothing here closes C3/C4/C5/H2. Uncommitted until both walls
finished. Rename Zone3 -> C3/C4/C5 in all new files (collision).

## 0. What changed since the base designs

- Fast Selmer exporter is now proven on 14 curves (Branch B
  ker1/2/6; Branch A t6=3,t8=3,t9=4,t10=2,t11=4,t12=7,t14=6,
  t15=5,t16=3,t17=5,t18=11; all sigma full rank cond1=1).
  drafts/make_exporter.py parametrises it. Small-t should use
  the fast template, NOT the legacy general exporter
  (nfhilbert rows) and NOT the two-phase exploratory dance:
  fast exporters report kerDim in RESULT, never assert it.
- Certify ladder: t6/t8 bnfcertify=1 (unconditional, seconds);
  t9-t12 EXIT:124 @900s. Deg 5/7/9 fields (t3/4/5) are below
  t6, so full certify is expected seconds — expectation, cap
  it anyway, record expiry, never extend silently.
- C7 Stoll cond2 vacuous (rank sigma=1, sigmaD0!=0); C13 is
  first genuine cond2 gate. Small-t cond2: apply the free
  vacuity screen first (rank sigma=1 + sigmaD0!=0 => vacuous;
  expected at t4 if ker=1, and t3 rank1). Do not staff halving
  before the screen.
- Iso rows (C19/t16/t17) are not critical-path: quote
  kerDimUpper=kerDim+isoUsed vs threshold. Same rule small-t.

## 1. Immediate queue (main agent, serial CAS, cheapest first)

### Step A — t4 fast export + certify (zero slack, threshold 1)
amb=14, S={2,3,23,282809}, targets [3,3,2,1]
(v2=t-1; odd = #primes above v minus 1: 3->4 primes,
23->3, 282809->2). Norm tests: v2{-1,2,5}, v3{-1,3},
v23{5,23}, v282809{3,282809} (least nonsquares recomputed
light python this draft: 23->5, 282809->3).

    python3 drafts/make_exporter.py 4 14 '[2,3,23,282809]' \
      '[3,3,2,1]' '[[-1,2,5],[-1,3],[5,23],[3,282809]]' \
      drafts/t4_selmer_fast.gp
    PATH=$HOME/miniforge3/envs/sage/bin:$PATH timeout 900 \
      gp -q drafts/t4_selmer_fast.gp \
      > drafts/pari_20261219_t4_selmer_fast1.log 2>&1; echo EXIT:$?
    # then certify deg7, cap 600s, RESULT line required:
    # g=x^7+4*sum(i=0,6,x^i); bnf=bnfinit(g,1); bnfcertify(bnf)

Gate: kerDim=1 => Exact-3 threshold met, ker=<d0> check,
cond2 vacuity screen, rank=1 pending D0 nontorsion.
kerDim>=2 => p=2 Exact-3 dead at t4 (not the curve): rank
bound stands, route p=5 sieve/Coleman (pipeline S5), do not
force p=2. kerDim=0 => bug (d0 in ker, d0!=0 asserted).

### Step B — t5 fast export + certify (zero slack, threshold 2)
amb=15, S={2,3,16739804569}, targets [4,2,5]
(3->3 primes, P->6 primes). Norm tests vP{7,P}
(least nonsquare 7 recomputed). t5 index 16 / d_K=2^8*P are
PREDICTED: exporter dec/disc print must confirm or stop and
recompute S/amb before quoting kerDim.

    python3 drafts/make_exporter.py 5 15 '[2,3,16739804569]' \
      '[4,2,5]' '[[-1,2,5],[-1,3],[7,16739804569]]' \
      drafts/t5_selmer_fast.gp   # timeout 900, log t5_..._fast1
    # certify deg9 g=x^9+4*sum(i=0,8,x^i), cap 600s

Gate: kerDim=2 => threshold met; second kernel vector is
UNIDENTIFIED — never label d3 until D3 descent coords derived
and matched (a-posteriori ID labelled as such). kerDim=1 =>
stop, contradicts claimed D3 class, diagnose before setting
annihilator count. kerDim>=3 => Exact-3 dead, p=3 sieve route,
index-72 flag still owed.

### Step C — t3 field probe + certify (G1, seconds expected)
nfinit/bnfinit/bnfcertify g6=z^5+4(z^4+...+1): confirm basis
{1,z,z^2,z^3/2,z^4/2}, index, d_K, h_K=1, units u1=-3-z,
u2=(-2-4z-4z^2-z^3)/2. Kill: h_K>1 or basis differs =>
Selmer ambient recomputed, rank-1 claim re-examined.
Then G2 Selmer matrix dim=1 via fast exporter once S/amb
pinned from probe output (S={2,3,23} expected; amb=t+|S_K|
from dec types — do not guess amb in the brief).
Exact-3 threshold 0 FAILS at t3 by design (rank 1): closure
is p=13 MW-sieve + Coleman simple-zero (G4), orbit green.
Reconcile jac-order tables (7,23,24,109 vs 7,35,120,133,208)
before citing either (G3).

### Step D — Coleman calibration at t3 p=13 (G4)
Genus2/rank1/1 annihilator: cheapest Sage Coleman test in the
project. Annihilator row a, a.L=0 mod 13^prec, prec>=6;
16 residue disks, lead gate off known disks, c1 unit on
(0,3)/(0,10) disks. Kill: c1=0 mod13 => subdisk mod13^2;
row=0 mod13 => precision/generator wrong, stop.
Sieve alone does not close; both halves stated together.
Corrected gate discipline applies: alpha0-unit / c_e polygon,
j0 sets insufficient (Branch A audit) — state gate shape.

### Step E — structure v2 + wiring (G5/G6, Lean serialized)
Do NOT instantiate current ChabautyHypotheses (no membership
field). v2: points_exhaustive or direct chabauty13 field,
C1/C2/C3 labelled subfields, F2KernelCert data, per-field
OBLIGATIONS rows at creation. Then h_zone3_t3/t4/t5,
closed_small_t split by t, R3 H4 t<=5 needs t=2 too:
t=2 is genus1, separate leaf — scope it explicitly, do not
let H4 silently absorb it. Minimal Mathlib imports only.

## 2. Acceptance / honesty rules

- RESULT line + EXIT + tool/version/GRH flag in every log;
  missing RESULT = failure (GP exits 0 on syntax error).
- kerDim quoted as computed, with kerDimUpper if isoUsed>0,
  slack vs threshold t-3 in same line. Expected ker is a
  report, never an assert (t9 clgp-order-2 lesson).
- Certify: full=1 => unconditional; quotient=1 => class half
  only, units uncertified; expiry => GRH-conditional, recorded.
- JSON/verifier owed per curve before Lean instantiation;
  verifier parameterised, no hardcoded dims (C7 lesson).
- STATUS.md updated same turn a log lands; one live status
  sheet max, supersede in place.

## Friction footer
- Slowed: base designs predate fast exporter + certify ladder;
  t4/t5 design still routes through legacy general exporter
  with threshold-assert-before-export trap. This note supersedes
  that routing; amb/targets/norm tests had to be re-derived
  from splitting tables in two files.
- Guessed: certify seconds at deg5/7/9 (extrapolated t6/t8);
  t5 index/d_K (inherited prediction, probe confirms or stops);
  t3 amb deliberately not guessed — probe first.
- Rule: when a template PASS lands, same-turn supersede queued
  curves' launch specs with base file + literal table + measured
  budgets (already in agents.md; small-t was missed). Briefs
  state amb=t+|S_K| derivation, targets, norm least-nonsquares
  recomputed, cond2 vacuity screen before halving staffed.
