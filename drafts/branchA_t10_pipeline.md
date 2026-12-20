# Branch A t=10 pipeline — Selmer + Coleman p=3

Date: 2026-12-19. Swarm agent 1/10, disjoint scope (this file
only). No Lean, no git, no heavy CAS. Light exact Python/SymPy
computations this session are marked computed; everything else
is design with pre-registered targets. Uncommitted (Jason:
leave uncommitted until the two walls finish; focus = closing
H2). Templates: `drafts/branchA_t8_selmer_pipeline.md` (Branch A
pilot, same conventions), `drafts/selmer_export_general.gp`
(general exporter), field data
`drafts/branchA_t10_t11_field_data.md`.

## 0. Position and headline numbers

- Branch A slice: `y % 12 = 0`, `y > 2000`, `6 <= t <= 21`
  (t=22 eliminated, y<=4096 extension checked). Queue order
  per `branchA_pipeline_generalization.md`: shared 7/13/19,
  then t=8 pilot, then **t=10** (this file), t=11, t=14, ...
  t=10 runs only after the t=8 pilot validates the template;
  if t=8 lands marginal (ker = unit bound), re-plan before
  spending CAS here.
- t=10: n=20, genus `g = 9`, Exact-3 / Chabauty threshold
  `dim Sel^(2) <= t-3 = 7`, equivalently rank `<= 7 = g-2`.
- Field (field draft §§1-6, computed there): `K = Q[z]/(g20)`,
  `g20 = z^19 + 4(z^18+...+1)`, degree 19 (prime, no
  subfields), irreducible (mod 31 irreducible; Newton polygon
  at 2 single segment slope -2/19), signature (1,9), unit
  rank 9, index `512 = 2^9`, integral basis
  `1..z^9, z^10/2..z^18/2`,
  `d_K = -2^18 * 3253 * 346501 * 17594986063 * 58665747109`,
  `log10|d_K| = 35.48`, ramified
  `{2, 3253, 346501, 17594986063, 58665747109}`, all odd disc
  exponents 1, **3 unramified** (3 does not divide disc),
  2 totally ramified (e=19, f=1). No class/Selmer/rank data
  exists yet; nothing below claims any.
- Slack prior: ambient unit dim `r1+r2 = 10`, repo unit bound
  `t-2 = 8`, threshold 7. Local cuts must remove >= 3 from
  the unit part alone before any `Cl_S[2]` slack (field draft
  §7). Pre-registered outcomes (§5): ker <= 7 pass, ker = 8
  marginal (unit bound sharp), ker >= 9 stop/diagnose.

## 1. Normalisation declaration (pinned, same as C7/t=8)

Model `X^2 = 1 + 4y + ... + 4y^19`, desk `X = 2x+1`,
`x^2+x = y+...+y^19`. Descent field `K = Q[z]/(g20)`,
`theta = 1/z` root of f, `delta([P-inf]) = y0 - theta`,
D0 = point `(y,x) = (0,0)`, `delta(D0) = -z mod squares`,
`N(-z) = 4`, `N(-1-z) = 3`, `N(-3-z) = 1` (field draft §6).
Ambient: S-unit, D0 counted, torsion not subtracted
(fake-Selmer reconstruction N0-N6, as C7). `J(Q)[2] = 0`
expected from f irreducible (theory bridge, labelled).
Odd model-bad primes = odd disc(g20) primes =
`{3253, 346501, 17594986063, 58665747109}` (all ramified,
all in S below, so `omittedModelBadPrimes` must export
empty — 269 rule; a nonempty export is a stop). 3 is not
bad; included in S as safety/anchor prime exactly as
C7/t=8 (enlarging S leaves Sel unchanged if local condition
exact; minimal-S cross-check in §5).

## 2. The S set and dimensions

Decomposition types (e,f) from field draft §5 (Dedekind
valid at odd p: p does not divide index `2^9`); above 3 from
mod-3 factor type `[1,2,4,4,4,4]` (field draft §1):

    S_fin = {2, 3, 3253, 346501, 17594986063, 58665747109}
    above 2:             1 prime   (19,1)
    above 3:             6 primes  (1,1),(1,2),(1,4)x4
    above 3253:          4 primes  (2,1),(1,1),(1,1),(1,15)
    above 346501:        9 primes  (2,1),5x(1,1),(1,2),(1,3),(1,7)
    above 17594986063:   4 primes  (2,1),(1,1),(1,5),(1,11)
    above 58665747109:   5 primes  (2,1),(1,1),(1,1),(1,2),(1,13)
    |S_K| = 29        minimal S (drop 3): |S_K| = 23

    dim U   = r1+r2 = 10
    dim U_S = 10 + 29 = 39   primary
            = 10 + 23 = 33   minimal
    dim K(S,2) = dim U_S + dim Cl_S(K)[2]

`Cl_S(K)[2]` is **unknown**: h_K not computed. Degree 19,
`|d_K| ~ 3e35`, Bach bound ~80,110 (field draft §3
estimate) — bnfinit plausibly fast by C13 calibration
(degree 25, larger disc, 1.1s), labelled assessment only.
If bnfinit+bnfcertify give h_K=1 (or Cl[2]=0), ker psi = 0
and fake=true as C7. If Cl[2] != 0, the matrix in §5
computes fake dim only, true dim = fake + dim ker psi with
ker budget `7 - fake`. Do not assume h_K=1 in the export;
note the general exporter currently *asserts* trivial class
group and fails loudly otherwise — that failure is itself
the fake-dim measurement gate, and the fallback is a
bnfsunit ambient with Cl_S presentation recorded (t=8 §3).

## 3. Ambient basis (39 generators, pinned order)

As C7/t=8 (principal generators, triangular valuations),
existence conditional on h_K=1:

    a0       = -1
    a1..a9   = fundamental units (bnf.fu, expect 9)
    a10      = pi_{P2} := z^10/2  (pinned; v_{P2} = 20-19 = 1)
    a11      = pi_{3,1} := -1-z   (pinned; N=3, f=1 prime /3)
    a12..a38 = bnfisprincipal generators of remaining 27
               S-primes, idealprimedec order per prime,
               primes in S_fin order

Assertions: each `bnfisprincipal` exponent vector e = 0
(nonzero e = h_K != 1 or matching bug — stop, §2 fallback);
valuation matrix of a10..a38 is identity on S_K;
`bnfsunit` cross-check agrees (printed, not parsed, in the
general exporter). Export coefficient rows in power basis
`1,z,...,z^18` (19 rationals), as C7.

D0 coordinates: `(z) = P2^2` (N(z)=-4, supported above 2),
`-z/a10^2 = -z/(z^10/2)^2 = -4/z^19
= 1/(1+z+...+z^18) =: u_D0` (using `z^19 = -4(1+...+z^18)`),
decompose via `bnfisunit`, reduce mod 2:
`d0 = (torsion bit, 9 unit bits, 0,...,0) in F2^39`.
Assertions: `d0 != 0`, `d0 in ker M`. Failure = pipeline bug.

## 4. Norm matrix (7 x 39) and local rows (32)

Norm rows: sign, v2, v3, v3253, v346501, v17594986063,
v58665747109 mod 2, from exact `norm(a_j)`. Expected rank 7
(f=1 generators above each odd prime give each valuation
row; a10 gives v2; a0 sign). Sign row = inf condition, do
not double-count. Norm kernel dim 32 expected.

Local dimension table (general formulas from the exporter
header: beta target t-1 = 9 at v=2, #primes-above-v - 1 at
odd v; odd-v `dim ker N_v = 2c-2`, `dim Im delta_v = c-1`
as t=8 §4):

    v             components  dim ker N_v  dim Im delta_v  rows
    2             1           18           9               9
    3             6           10           5               5
    3253          4           6            3               3
    346501        9           16           8               8
    17594986063   4           6            3               3
    58665747109   5           8            4               4
    inf           1           0            0               0 (in norm)
    total local rows = 32

Pairing functionals and beta generation exactly as C7
§5.1-5.2 (`nfhilbert` product over primes above v, isotropy
incl. self-pairing + span-dim targets 9/5/3/8/3/4,
witnesses exported). Beta search specifics t=10: v=2 even
integer y0 with `f(y0)` a Q2-square (unit part 1 mod 8);
odd v: Legendre `f(y0)` square, avoid double root mod v
(y0 = inverse of double-root z mod v). Largest spans are
v=2 (target 9) and v=346501 (target 8, most components of
any Branch A prime so far) — likeliest search failures;
fallback rational y0 = a/p^k widening `SELMER_CAND_MAX`
(default 2000) first, then conjugate-pair divisors flagged
as extra theory (C7 §5.2). `bnfisprincipal`/`nfhilbert`
cost at 58665747109 unknown; stage timing will show it.

**Stoll addition, before the exporter runs** (per
`stoll_bypass_design.md` §export): add `sigmaPairingMatrix`
to `selmer_export_general.gp` — ambient x ambient (39x39)
`nfhilbert` pairing at the prime above 2, rank gate
`= 2t+1 = 21`, plus the `4 - 1/z` vs `-z` pairing-vector
cross-check. It is not in the script yet (grep: 0 hits);
running t=10 without it forfeits the Stoll bypass test on
this curve and forces a rerun. Same applies to the t=8 run
— patch once, both benefit.

## 5. Stacked matrix and pre-registered outcomes

    M = [ norm 7x39; local 32x39 ]  : 39 x 39 over F2
    rank(M) = 39 - dim Sel_fake   (in pinned normalisation)

    ker dim <= 7  PASS: threshold met (rank >= 32). If also
                  Cl[2]=0 certified, dim Sel <= 7 unconditional
                  on computation; Coleman step needs rank<=7
                  generators (§6 gate). Parity (CT, labelled):
                  r = s - rho, rho even, so s=7 gives
                  r in {1,3,5,7} — generator search target
                  is s-1 independent classes to force r=s.
    ker dim = 8   MARGINAL: unit bound t-2 sharp. Selmer does
                  not bound rank <= 7. Options as t=8 §5:
                  sharper rank bound (4-descent / Sha[2]),
                  Coleman at rank exactly 8 = g-1
                  (annihilator dim 1, lead gate possible, no
                  slack), MW-sieve hybrid, Stoll bypass
                  (consumes fake Selmer directly, robust to
                  ker psi != 0). Decide with data.
    ker dim >= 9  STOP: contradicts unit bound t-2=8 if
                  normalisations match; diagnose beta span /
                  pairing / S omission before any conclusion.
    d0 not in ker STOP: pipeline bug (C7 §3 logic).

Minimal-S cross-check: delete the 6 columns for primes
above 3, the v3 norm row, and the v=3 local rows: 33x33,
same ker dim, d0 restricted. Both must agree.

Export: general exporter JSON schema v2 with t=10,
branch=A, ambientDim=39, fakeDim=ker dim as computed,
kerPsiDim/selmerDim/rankBound only under the certify flag
that justifies them (CERTIFIED / CERTIFIED-QUOTIENT /
GRH-CONDITIONAL; rank never a value). F2KernelCert
projection identities (M*B=0, L*B=I, B*L+C*M=I) verified in
GP before export and recomputed by a Python verifier
(generic verifier still owed — C7 verifier is hardcoded;
spec in `zone3_t4_t5_export_design.md`).

Run pattern (exploratory-then-canonical, from zone3 design:
the exporter asserts threshold before export, so a marginal
ker=8 would otherwise leave no matrix):

    # exploratory: always exports, PASS label meaningless
    SELMER_T=10 SELMER_BRANCH=A SELMER_THRESHOLD=99 \
      SELMER_S=2,3,3253,346501,17594986063,58665747109 \
      timeout 3600 gp -q drafts/selmer_export_general.gp \
      > drafts/pari_20261219_t10_selmer_exploratory.log 2>&1
    # canonical strict rerun only on ker<=7, certify in-script
    SELMER_T=10 SELMER_BRANCH=A SELMER_CERTIFY_MODE=1 \
      SELMER_S=2,3,3253,346501,17594986063,58665747109 \
      timeout 3600 gp -q drafts/selmer_export_general.gp \
      > drafts/pari_20261219_t10_selmer.log 2>&1

`SELMER_S` pinned explicitly (not default) so any disc/index
surprise surfaces as a mismatch, not a silent S change.
Certify mode 1 (quotient) suffices for h_K=1 given trivial
computed group; mode 2 (full, units certified) only if unit
certification is needed downstream and mode 1 was cheap.
Exploratory run with mode 0 keeps the first pass GRH-labelled
and fast; do not quote its flags as canonical.

## 6. Coleman p=3 disks for Branch A t=10

Computed this session (exact enumeration, desk eq):
points mod 3 `(y,x) in {(0,0),(0,2),(2,1)}`, +inf:
`#C(F_3) = 4` (matches field draft §7 count). Good
reduction at 3: `deg gcd(g20, g20') mod 3 = 0` computed
this session (3 unramified, consistent). Same count as
Branch B t=7/13/19 but different disk geometry:

Branch A endgame: `y % 12 = 0` => `y = 0 mod 3`, curve eq
forces `x = 0 or 2 mod 3`. Two endgame disks, both with
**known rational centres**: `(0,0)` = D0 point and `(0,-1)`
(conjugate). The third affine disk `(2,1)` is not in the
Branch A slice and needs no gate. As t=8 §6: c0 = 0 on both
endgame disks for any true annihilator, local parameter
`y`, series `F_alpha = c1*y + c2*y^2 + ...`,
`c1 = a0/(2x0+1) = ±a0` for `alpha = sum a_i omega_i`,
`omega_i = y^i dy/(2x+1)`, i=0..8 (genus 9). Endgame
`3 | y`, `y != 0`: **lead gate: some annihilator row with
`3 ∤ a0`**. No Hensel centre, no c0 integral, no subdisk
refinement. Lean shape: p=3 bridge Layer-B with known-disk
gate (a0-unit), as in the checked p=5 bridge's known-disk
case with prime 3; C3 disk membership by mod-3 enumeration.
Sage data: log matrix of MW generators (basis factor 2 vs
Sage, p3 redesign §1), annihilator rows mod 3^prec
(prec=12 export / guard higher), ortho_mod, minor prime to
3, lead gate computed first at low precision. Genus-9
Frobenius scaling in Sage BBK is unmeasured — probe after
t=8 genus-7 timing, before promising t=10 Coleman data.

**Critical gate (as t=8 §6, stated plainly):** annihilator
rows require explicit MW generators spanning `J(Q) ⊗ Q`
(rank r <= 7), not just the Selmer bound. Known points give
only D0; small search `|y| <= 200` this session found no
other rational point (computed, desk eq; only (0, X=±1)).
If rank > 1, generators come from descent/Selmer kernel
representatives lifted to points (Mumford divisor search,
`mw_generators_rank_gt1.md` / `c13_generator_search_design.md`
pattern), Cassels-Tate parity to set the target count, or
the Stoll bypass (§4 sigma matrix) which needs only the D0
log. Selmer kernel basis vectors are the input to all
three; export them even if ker dim > 1. Saturation status
at p=3 (CERTIFIED-1/BOUNDED/UNKNOWN) recorded in provenance;
primitivising logs without recording scaling corrupts
ortho_mod.

## 7. Order of operations (main agent, serialized CAS)

Gate 0: t=8 pilot outcome known and not STOP; sigma matrix
patched into the general exporter (§4). Then:

1. `nfinit(g20)`: confirm d_K, index 512, sign [1,9], basis.
   `idealprimedec` at S_fin: confirm §2 types incl. above 3.
2. `bnfinit(g20)`: clgp, fu count 9, tu, reg. GRH-labelled.
   Gate: clgp trivial? If not, record Cl[2] rank; exporter
   assertion failure is expected — switch to §2 fallback.
3. Exploratory exporter run (§5, threshold 99, mode 0):
   ambient/D0/norm assertions, beta spans + isotropy,
   stack M, ker dim vs pre-registered outcomes, minimal-S
   agreement, sigma rank gate 21, JSON + verifier.
4. Canonical rerun on ker<=7 with `SELMER_CERTIFY_MODE=1`
   (quotient certify in-script; elapsed logged). If certify
   stalls >24h, export stays GRH-CONDITIONAL and ker-psi
   budget argument (§2) is the fallback — do not block the
   queue on it.
5. Sage (once installed, after t=8 probe): genus-9 p=3
   probe, D0 log, lead gate `3 ∤ a0` on annihilator of
   known span — labelled partial until MW span certified
   or Stoll cond1/cond2 verified from the sigma export.
6. Only then Lean instantiation (F2KernelCert 39x39 decide
   cost: measure kernel-toy first; C13 45x45 already
   flagged, 39x39 is the same risk class).

Every PARI script: header tool/version/flags, `quit;`,
timeout, tee log, RESULT line (agents.md). One heavy CAS at
a time; steps 1-2 expected light by C7/C13 calibration
(assessment), certify is the unknown cost. STATUS/plan/
OBLIGATIONS updated same turn each log lands.

## 8. What t=10 proves for Branch A generally

Second data point on the zero-slack prior: t=8 and t=10 are
both 3-unramified with threshold = unit bound - 1. If both
pass ker <= t-3, the template plausibly transfers to
t=11,14,16,17,20 (3∤t) with only S/matrix sizes changing,
and the binding constraint becomes MW generators / Coleman
scaling, not Selmer. If t=8 passes and t=10 is marginal,
slack erodes with t and larger 3∤t curves need the marginal
machinery — learn that at t=10, not t=20. 3|t curves
(6,9,12,15,18,21) remain untested by either pilot
(ramified-3 local rows, p=5 Coleman); do not claim transfer
there.

## Friction footer

- Slowed by: nothing material — t=8 template + field draft
  decomposition types made every dimension a lookup; the
  one gap was Stoll's sigma matrix not yet in the general
  exporter, caught by grep before specifying the run.
- Guessed: nothing numeric (S_K counts, matrix sizes, mod-3
  disks, small search computed or transcribed from field
  draft); bnfcertify cost, h_K, beta span at v=346501
  (target 8), and Sage genus-9 scaling are unknown, gated
  in §7. Local-row dimension formula and maximal isotropy
  are theory bridges (B2a) as at C7.
- Rule that would help: exporter-patch requirements from
  design docs (sigma matrix) should land in the script in
  the same swarm that designs them, or be listed as a named
  pre-run gate in every per-t pipeline — otherwise the first
  serialized run silently forfeits the bypass test.
