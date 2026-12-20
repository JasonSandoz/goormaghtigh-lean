# Branch A t=11 pipeline — Selmer + Coleman p=3

Date: 2026-12-19. Swarm agent 1/10, disjoint scope (this file
only). No Lean, no git, no heavy CAS. Light SymPy computations
this session are marked computed; everything else is design
with pre-registered targets. Uncommitted; focus = closing H2
(agents.md focus rule). Templates: `drafts/branchA_t8_selmer_pipeline.md`
(Branch A pilot), `drafts/wall1_c7_selmer_pipeline.md` (C7
calibration), `drafts/selmer_export_general.gp` (general-t
exporter), field data `drafts/branchA_t10_t11_field_data.md`.

## 0. Where t=11 sits

- Branch A slice: `y % 12 = 0`, `y > 2000`, `6 <= t <= 21`
  (t=22 eliminated). t=11: n=22, genus `g = 10`, Exact-3 /
  Chabauty threshold `dim Sel^(2) <= t-3 = 8`, equivalently
  rank `<= 8 = g-2` for the Coleman step.
- Field is Branch-B-shaped despite `3 | y`:
  `K = Q[z]/(g22)`, `g22 = z^21 + 4(z^20+...+1)`, degree 21,
  irreducible (mod 13/23 factor types; Newton at 2),
  signature (1,10), unit rank 10, index `1024 = 2^10`,
  integral basis `1..z^10, z^11/2..z^20/2`,
  `d_K = 2^20 * 1933 * P29`,
  `P29 = 13128136722805800971319222468217` (29-digit, prime
  per factorint), `log10|d_K| = 40.43`, ramified
  `{2, 1933, P29}` only — fewest odd disc primes of any
  distinct Branch A curve — **3 unramified**, 2 totally
  ramified (e=21) (field draft §§1-5). No class/Selmer/rank
  data exists yet; nothing below claims any.
- Slack prior (assessment, field draft §7): ambient unit
  dim 11, repo unit bound `t-2 = 9`, threshold 8. Same
  one-above-threshold shape as t=8: local cuts must remove
  >= 3 from the unit part alone before any `Cl_S[2]` slack.
  Pre-registered outcomes in §5.
- Queue position (generalization draft): after t=8 pilot,
  t=10, then t=11. t=11 is not the pilot (degree 21,
  `|d_K| ~ 10^40` vs t=8's `10^26`), but its S set is the
  smallest, so once the template is validated it should be
  the cheapest large-t Selmer matrix. Do not run before the
  t=8 ker outcome is known: ker=6 there predicts ker=9
  (marginal) here and changes what this run is for.

## 1. Normalisation declaration (pinned, same as C7/t=8)

Model `X^2 = 4f(y)+1`, `f(y) = y+...+y^21`, desk `X = 2x+1`,
`x^2+x = f(y)`. Descent field `K = Q[z]/(g22)`, `theta = 1/z`
root of f, `delta([P-inf]) = y0 - theta`, D0 = point
`(y,x) = (0,0)`, `delta(D0) = -z mod squares`, `N(-z) = 4`,
`N(-1-z) = 3`, `N(-3-z) = 1` (field draft §6).
Ambient: S-unit, D0 counted, torsion not subtracted
(fake-Selmer reconstruction N0-N6, as C7). `J(Q)[2] = 0`
expected from f irreducible (theory bridge, labelled).
Odd model-bad primes = odd disc(g22) primes = `{1933, P29}`
(index is a pure 2-power, so disc(f) odd part = d_K odd
part; verify in-script, 269 rule: any model-bad prime
omitted from S must be printed and justified). 3 is not
bad; included in S as safety/anchor prime exactly as
C7/t=8, with minimal-S cross-check (§5).

## 2. The S set and dimensions

Decomposition types (e,f), field draft §5 (Dedekind valid
at odd p, p ∤ index=2^10); above 3 from mod-3 factor type
`[1,5,5,5,5]` (field draft §1):

    S_fin = {2, 3, 1933, P29}, S = S_fin + {inf}
    above 2:    1 prime   (21,1)
    above 3:    5 primes  (1,1),(1,5)x4
    above 1933: 5 primes  (2,1),(1,1),(1,2),(1,4),(1,12)
    above P29:  4 primes  (2,1),(1,1),(1,5),(1,13)
    |S_K| = 15        minimal S (drop 3): |S_K| = 10

    dim U   = r1+r2 = 11
    dim U_S = 11 + 15 = 26   primary
            = 11 + 10 = 21   minimal
    dim K(S,2) = dim U_S + dim Cl_S(K)[2]

(This replaces the generalization draft's `~20` estimate
for t=11, which predates the exact decomposition types.)
Unlike C7, `Cl_S(K)[2]` is **unknown**: h_K not computed,
Bach bound ~104k (field draft §3, estimate) suggests
bnfinit is routine-sized but unit rank 10 / regulator are
the unknowns. If bnfinit+bnfcertify give h_K=1 (or
Cl[2]=0), ker psi = 0 and fake=true as C7. If Cl[2] != 0,
the matrix below computes fake dim only, true dim =
fake + dim ker psi, ker budget `8 - fake`. Do not assume
h_K=1 in the export; flags per bnfcertify semantics draft
(GRH-conditional until certify; quotient certify suffices
for h_K=1 given trivial computed group).

## 3. Ambient basis (26 generators, pinned order)

As C7 §2 / general exporter (principal generators,
triangular valuations), existence conditional on h_K=1:

    a0       = -1
    a1..a10  = fundamental units (bnf.fu, expect 10)
    a11      = pi_{P2} := z^11/2  (pinned; v_{P2}=22-21=1)
    a12      = pi_{3,1} := -1-z   (pinned; N=3, f=1 prime /3)
    a13..a25 = bnfisprincipal generators of remaining 13
               S-primes, idealprimedec order per prime,
               primes in S_fin order

Assertions: each `bnfisprincipal` exponent vector e = 0
(nonzero e = h_K != 1 or matching bug — stop, switch to
bnfsunit ambient and record Cl_S presentation instead);
valuation matrix of a11..a25 is identity on S_K;
`bnfsunit` cross-check agrees. Export coefficient rows in
power basis `1,z,...,z^20` (21 rationals), as C7.
Cost risk concentrated in `bnfisprincipal`/`nfhilbert`
at P29 — stage timing in the exporter will show it;
no estimate claimed.

D0 coordinates: `(z) = P2^2` (N(z)=-4, supported above 2),
`-z/a11^2 = -4/z^22 = 1/(1+z+...+z^20) =: u_D0`, decompose
via `bnfisunit`, reduce mod 2:
`d0 = (torsion bit, 10 unit bits, 0,...,0) in F2^26`.
Assertions: `d0 != 0`, `d0 in ker M`. Failure = pipeline bug.

**Pre-run exporter amendment (Stoll):** per
`drafts/stoll_bypass_design.md`, add `sigmaPairingMatrix`
(ambient x ambient `nfhilbert` at the prime above 2,
rank gate `2t+1 = 23`) to the exporter **before** this
run, so condition (1) `ker sigma subseteq <d0>` is
computable from the export. Retrofitting means rerunning
the whole pipeline; the matrix is cheap relative to
ambient construction. Same amendment owed for t=8/C13.

## 4. Norm matrix (5 x 26) and local rows (21)

Norm rows: sign, v2, v3, v1933, vP29 mod 2, from exact
`norm(a_j)`. Expected rank 5 (f=1 generators above each
odd prime give each valuation row; a11 gives v2; a0 sign).
Sign row = inf condition, do not double-count. Norm
kernel dim 21 expected.

Local dimension table (same derivation as C7 §5: odd v,
c components, norm surjective via f=1 component, rows =
c-1; v=2 totally ramified degree 21, beta target t-1=10):

    v      components  rows
    2      1           10
    3      5           4
    1933   5           4
    P29    4           3
    inf    1           0 (in norm)
    total local rows = 21

Pairing functionals and beta generation exactly as C7
§5.1-5.2 (`nfhilbert` product over primes above v,
isotropy + span-dim targets 10/4/4/3, witnesses exported).
Beta search specifics t=11: v=2 even integer y0
(`f(y0) = 1 mod 8` square test); odd v: Legendre `f(y0)`
square, avoid double root mod v (y0 = inverse of
double-root z mod v). Span short at v=2 (target 10,
largest of any Branch A t <= 11) is the likeliest search
failure — fallback rational y0 = a/2^k (extend
`SELMER_CAND_MAX` first), then conjugate-pair divisors
flagged as extra theory (C7 §5.2). Assertions fail loudly
with v named; do not widen S to compensate.

## 5. Stacked matrix and pre-registered outcomes

    M = [ norm 5x26; local 21x26 ]  : 26 x 26 over F2
    rank(M) = 26 - dim Sel_fake   (in pinned normalisation)

    ker dim <= 8  PASS: threshold met (rank >= 18). If also
                  Cl[2]=0 certified, dim Sel <= 8
                  unconditional on computation; Coleman
                  step needs rank<=8 generators (§6 gate),
                  annihilator dim >= 2.
    ker dim = 9   MARGINAL: unit bound t-2 sharp. Selmer
                  does not bound rank <= 8. Options as t=8:
                  sharper rank bound (4-descent/Sha[2]),
                  Coleman at rank exactly 9 = g-1
                  (annihilator dim 1, lead gate possible,
                  no slack), MW-sieve hybrid, Stoll bypass
                  (consumes fake Selmer directly, §3 sigma
                  matrix). Decide with data, not now.
    ker dim >= 10 STOP: contradicts unit bound t-2=9 if
                  normalisations match; diagnose beta span /
                  pairing / S omission before any conclusion.
    d0 not in ker STOP: pipeline bug (C7 §3 logic).

Minimal-S cross-check: delete a12..a16 columns (primes
above 3), v3 norm row, v=3 local rows: 21x21, same ker
dim, d0 restricted. Both must agree.

Export: general exporter JSON schema v2 with t=11,
branch=A, ambientDim=26, fakeDim=ker dim as computed,
kerPsiDim/selmerDim/rankBound only as certified (GRH
flags per artefact). **Two-phase run** (zone3 design
pattern): the exporter asserts `kerDim <= threshold`
before exporting, and ker=9 marginal is a plausible,
information-bearing outcome that must not leave no
matrix behind — exploratory run first with
`SELMER_THRESHOLD=99`, canonical strict rerun
(`SELMER_THRESHOLD=8`, `SELMER_EXPECTED_KER=<computed>`)
only on pass. F2KernelCert projection identities
verified in Python before Lean (C7 verifier pattern;
generic verifier still owed).

Run commands (main agent, serialized, one heavy CAS):
```
SELMER_T=11 SELMER_BRANCH=A SELMER_THRESHOLD=99 \
  SELMER_S=2,3,1933,13128136722805800971319222468217 \
  timeout 3600 gp -q drafts/selmer_export_general.gp \
  > drafts/pari_20261219_t11_selmer_explore.log 2>&1; echo EXIT:$?
```
S pinned explicitly so a decomposition-type surprise
surfaces as a mismatch, not a silent ambient change;
`omittedModelBadPrimes` must come back empty.

## 6. Coleman p=3 disks for Branch A t=11

Computed this session (exact enumeration): desk points
mod 3 `(y,x) in {(0,0),(0,2),(1,0),(1,2),(2,1)}`, +inf:
`#C(F_3) = 6` (agrees field draft §7). Good reduction at
3: `resultant(4f+1,(4f+1)') = 1 mod 3` (computed).
Same disk shape as t=8, easier than Branch B p=3.

Branch A endgame: `y % 12 = 0` => `y = 0 mod 3`, curve
eq forces `x = 0 or 2 mod 3`. Two endgame disks, both
known rational centres: `(0,0)` = D0 point and `(0,-1)`
(conjugate). c0 = 0 on both disks for any true
annihilator, local parameter `y` (`f'(0)=1`, `2x+1 = ±1`
unit at centres), series `F_alpha = c1*y + c2*y^2 + ...`,
`c1 = a0/(2x0+1) = ±a0` for `alpha = sum a_i omega_i`,
`omega_i = y^i dy/(2x+1)`, i=0..9. Endgame `3 | y`,
`y != 0`: **lead gate: some annihilator row with
`3 ∤ a0`** gives `v3(F_alpha) = v3(y)`, finite,
contradicting `F_alpha(P)=0`. Checked p=3 bridge shape
(`h2_coleman_p3_bridge.lean`, EXIT:0) is Branch B
single-disk; Branch A two-disk rational-centre variant
is a Layer-B adaptation (gate `3 ∤ a0`, tail `y*K`),
not yet drafted — owed before instantiation, small.
Sage data: log matrix of MW generators (basis factor 2
vs Sage, p3 redesign §1), annihilator rows mod 3^prec
(prec=12 export / guard higher), ortho_mod, minor det
prime to 3, lead gate computed first at low precision.
Genus 10 Frobenius scaling in Sage BBK is unmeasured —
probe at t=8 (genus 7) first, extrapolate before
promising t=11 timings.

**Critical gate (all curves):** annihilator rows require
explicit MW generators spanning `J(Q) ⊗ Q` (rank r <= 8),
not just the Selmer bound. Known points give only D0.
Parity (cassels_tate_target.md): r and s=dim Sel have
same parity mod CT2, so finding s-1 independent classes
forces r=s; at s=8 that is still 6 extra classes beyond
D0 — generator search is the Coleman bottleneck, not
the lead gate. Alternatives in order: Stoll bypass
(§3 sigma matrix; needs only log D0 + finite checks),
descent/Mumford search against Selmer kernel basis
(export kernel basis vectors even if ker > 1 — they are
the lift input), MW-sieve hybrid. Selmer before Coleman
spend; lead-gate probe on known span labelled partial
until MW span certified.

## 7. Order of operations (main agent, serialized CAS)

1. Gate: t=8 pilot ker outcome known (§0); sigma-matrix
   exporter amendment landed (§3).
2. `nfinit(g22)`: confirm d_K, index 1024, sign [1,10],
   basis. `idealprimedec` at S_fin: confirm §2 types
   incl. P29 and above-3 count 5.
3. `bnfinit(g22)`: clgp, fu count 10, tu, reg.
   GRH-labelled. Gate: clgp trivial? If not, record
   Cl[2] rank; pipeline continues as fake-dim
   measurement (§2). Cost unknown (degree 21, unit
   rank 10); C13 bnfinit was 1.1s at degree 25, so
   plausibly fast — assessment, not a promise.
4. `bnfcertify` / quotient variant: elapsed + result
   logged; quotient suffices for h_K=1 if clgp trivial.
   Unknown cost; queue behind C13/C19 certify.
5. Ambient + D0 + norm matrix (§§3-4) with assertions,
   via general exporter exploratory run (§5).
6. Beta spans + pairing rows (§4), isotropy checks,
   sigma matrix (§3).
7. Stack M, rank/ker, minimal-S cross-check, export
   JSON + Python verifier (projection identities);
   canonical strict rerun on pass.
8. Sage (once installed): genus-10 p=3 probe after t=8
   scaling measured; lead gate on annihilator of known
   span, labelled partial.
9. Only then Lean instantiation (F2KernelCert 26x26;
   measure decide cost in Python/kernel-toy first, per
   C13 45x45 warning) + Branch A p=3 bridge variant (§6).

Every PARI script: header tool/version/flags, `quit;`,
timeout, tee log, RESULT line (agents.md). One heavy CAS
at a time. STATUS/OBLIGATIONS updated same turn a log
lands; nothing committed (Jason: leave uncommitted until
the two walls finish).

## 8. What t=11 proves for Branch A generally

t=11 is the cheapest test of whether the t=8 template
scales in degree/genus when S stays small: if ker <= 8
and h_K certifies, t=14/16/17 (3 unramified, larger S)
are matrix-size problems only. If ker = 9 with t=8 at 6,
the whole 3∤t Branch A family likely sits at unit bound
= threshold+1 and needs the marginal machinery (§5)
everywhere — learn that at t=11, not after t=14's
42-dim matrix. 3|t curves (6,9,12,15,18,21) are a
separate family (ramified 3, p=5 Coleman); nothing here
transfers there beyond the exporter.

## Friction footer

- Slowed by: generalization draft's dim estimate (~20)
  was stale against exact decomposition types (26);
  had to recompute |S_K| from field draft §5 + mod-3
  type before any matrix size could be stated.
- Guessed: nothing numeric; local-row formula, maximal
  isotropy (B2a), J(Q)[2]=0, and parity/CT2 are labelled
  theory bridges; h_K, bnfcertify cost, P29
  bnfisprincipal/nfhilbert cost, and Sage genus-10
  scaling are unknown and gated in §7.
- Rule that would help: pipeline briefs state whether a
  Stoll sigma matrix is required in the export, since
  retrofitting it reruns the whole Selmer pipeline;
  and generalization-draft estimates should be marked
  superseded once exact decomposition types land.
