# R1.H2 — Goormaghtigh, three digits against an even number of digits

Branch `Goormaghtigh.goormaghtigh_conjecture.R1.H2` of
[JasonSandoz/goormaghtigh-lean](https://github.com/JasonSandoz/goormaghtigh-lean).
This branch contains **only** material relevant to step **H2** of reduction
**R1** of the Goormaghtigh conjecture on
[Left to Solve](https://lefttosolve.com/p/Goormaghtigh.goormaghtigh_conjecture#reductions)
(open, 22 points). The `main` branch keeps everything; sibling branches
cover H1 (odd length, Yuan 2005) and H3 (both lengths ≥ 4). The previous
1655-line zone README is preserved as `h2_zones_readme.md`.

Credit convention: theorem guidance by **Gemini (Google) Neon High** is
credited in every submission derived from this work. The spectral-tail
material additionally credits **OpenAI** (formalized cyclic spectral
inequality, `openai/math` @ `d8a83e95f278`) and **Tariolle**
(arXiv:2612.26449).

## Status delta 2026-12-22 (lane129+130 fold, head `58a1236`)

H2 remains **OPEN**, closes=0, nothing solved/uploadable;
estimate ~86% unconditional / ~60% LTS (judgement, unchanged);
$\delta_{\mathrm{class}}$ paid at t9 only, promotions=0,
C19 span 5/6. Real progress: `closed_small_assembly`
discharged (GHA 51200947078 EXIT:0, standard axioms,
sorryAx=0) and applied, BridgeInputs 6->5 in tree (hg,
pronic_large_t, closed_small_t, curve_A, curve_B);
bridge recheck 51204205704 PASS EXIT:0 sorryAx=0 (lane131_1), fields=5 checked-quotable, so
fields=5 is not yet checked-quotable. Moonshot265 (C19
fake-Selmer, p=7 excluding all 32 missing-coset classes
c5+c6=1, verified lane130-1) is **LIVE narrow,
GRH-presupposed**, span still 5/6, not a sixth generator.
Lane128 delta/arch shards failed EXIT:1 with real Lean
errors (gamma type mismatch, C13 parse, arch mu synthesis);
lane130-3 fixes in tree unchecked pending dispatch,
delta_paid unmoved. See STATUS.md lane129+130 headline.

## Status delta 2026-12-22 (lane123-1 fold, solve121+moonshot244, head `88b7b30`)

H2 remains **OPEN**, closes=0, nothing solved/uploadable;
estimate ~86% unconditional / ~60% LTS (judgement, unchanged);
$\delta_{\mathrm{class}}$ paid at t9 only. Real progress:
C19 iso DISCHARGED (`drafts/solve121_c19iso.md`, runs
51167788804+51168049992 RESULT+EXIT:0, isoUsed 1->0,
kerDimUpper 7->6=kerDim, exactTests105<cap120 so cap400 is
moot, GRH=1; span still 5/6, gap c5+c6=1); t18 nodup_pi
8/8 EXIT:0 (axioms propext+Quot.sound, bridge integration
owed); curve_B_small discharged (51168232789 EXIT:0) and
applied (c95ce64), BridgeInputs 7->6 in tree, post-apply
bridge recheck owed; moonshot244 saturation LIVE 4/5
verified (`drafts/lane122_moonshot244_verify.md` EXIT:0)
and missing t18 $\ell=5$ discharged by solve121_sat
(EXIT:0, rank 11/11): all five full-span slices
C13/t12/t15/t17/t18 Coleman-$\ell$ saturated; C19 known-5
sat3=1, full-$\Gamma$ still NA (span 5/6). Poitou hC slot 51170042640 EXIT:1, 2 direction
bugs corrected in-tree (7b34ab4), not redispatched; delta
monolith 51168011512 cancelled, superseded by chunked route.
C19 deg17 72/72 exhausted, (16,8) $c_0>0$ half and
solve121_c19/solve121_moon unions killed (EXIT:0). See
STATUS.md lane123-1 headline.

## Status delta 2026-12-22 (lane122 fold, regenerated from lane121 facts at head `0153376`; `drafts/lane121_status.patch` stale, not applied)

H2 remains **OPEN**, closes=0, nothing solved/uploadable;
estimate ~86% unconditional / ~60% LTS-submittable
(judgement only, unchanged); $\delta_{\mathrm{class}}$ paid
at t9 only. Real progress: C19 deg17 producer box exhausted
72/72 (cell35 hits=0; span 5/6, gap c5+c6=1, new producer
needed); assembly venue+step4 landed (bridge GHA
51164128146 EXIT:0, closed_mod4 discharged, BridgeInputs
8->7); Coleman axioms clean (51161531698 EXIT:0,
promotions=0); C19 iso toy PASS (51161922372 EXIT:0,
isoUsed=1 unchanged). Prep, not progress: t18/Poitou/delta
slot fixes ready but undispatched (EXIT:1 runs 51161778531,
51161778678, 51161626870/51161646300); cond2consume patch
undispatched. Moonshot247 KILLED, 248 audit PASS;
moonshot244 saturation LIVE 4/5 is a claim (af96c94) under
lane122-7 verification. C19 iso cap400 is a Jason decision
owed, not authorised. See `STATUS.md` lane122 headline.

## Status delta 2026-12-22 (lane114+lane115+lane116+lane117 fold, head `40163f3`)

H2 remains **OPEN**, closes=0, nothing solved/uploadable;
estimate ~86% unconditional / ~60% LTS-submittable (judgement
only, unchanged; supersedes the 2026-12-21 delta below where
they conflict). Since then: t17 iso discharged (GHA
51136831968 RESULT+EXIT:0; kerDim=kerDimUpper=5, isoUsed=0,
GRH=1, cap400 not load-bearing) and enlarged-$\Gamma$ cond2
shown vacuous ($\pi_2(\Gamma)=\mathrm{im}(\sigma)$, 32=32,
$q$=0, mutations 111/111; bridge slots SIGTERMed, no verdict,
Lean row owed, never bare "cond2=1", t17 not closed). Orbit
spans t17 5/5, t18 11/11, C19 5/6 (gap 1; crack102 56/72
half-lanes banked, next 26+33), t12 7/7 (moonshot239 v-first,
40 raising factors, exact-verified, GRH-conditional kernel;
banking/saturation/cond2 row owed); span closes nothing.
$\delta_{\mathrm{class}}$ paid at t9 only: t14 margin +2.144
incl-S, t15 full-16 +2.4883 and t16 full-32/32 +2.2167 are
numeric margins, not payments -- Poitou formalisation/Lean
consumption and shard-log banking owed, delta_paid=0 there.
Poitou import-fix copy and adapter Lean PASSED (EXIT:0,
standard axioms; wiring only); t10 cert literal emitted but
frozen ceiling defect found (corrected margin +8.887, checker
fix owed, Lean-unchecked). Coleman t8 labels 11/11 present
(presence only; true_ann=0, promotions=0, rows 87-97 OPEN;
fused emission scope-copy, Lean-unchecked). t18 bridge wave 1
19/19 EXIT:0, nodup_pi wave 2 0/8 SIGTERM no verdict.
Assembly fields still 8 (patches apply-ready, unapplied).
Phi checked in pieces only. Moonshots 228-238 killed, 239
live at t12. See `STATUS.md` for the full fold.

## Status delta 2026-12-21 ~09:05 PST

H2 remains **OPEN**; estimate ~81% unconditional / ~55% LTS-submittable
(judgement, unchanged). Order: R1.H2.R1.H1 (Branch A, $y\equiv0\pmod6$)
first, then Branch B, R2, R3 held last. Nothing solved/uploadable to
Left to Solve yet; a leaf uploads only when checked EXIT:0, standard
axioms only, LTS lint clean, zero labelled debt.

Landed since 2026-12-20 fold: assembly $y\%4=2$ kill CHECKED EXIT:0
(GHA 50852376977, `Nat.prime_three` fix; wiring fields 6→7→4 + axioms
scratch owed); t9 paircheck PASS (cond1=0 genuine, enlarged-$\Gamma$
live); t15 cond2 diag EXIT:4 at authorised $N=6200$ ceiling (loss 6306
censored, export DISCARD, no rerun/higher $N$ authorised — structural
loss vs ceiling vs defer is Jason's decision); $\delta$ Slot V
identifications C7/C13/C19/t16/t15/t10 (pay nothing toward
$\delta_{\mathrm{class}}\le$ slack, tightest $B=2$ at t9/t12);
Sage kind + parallel per-target heavy slots on GitHub Actions (local VM
memory balloon); agents.md Heavy-slot rule; pronic BHV $Q\ne0$ repair +
`hensel_split.lean` rename applied, topo check owed. Remaining debts:
Coleman true-annihilator (Stage-1 exports 4, promotions 0), cond2
t15/t16-iso/t17/t18 + t9 enlarged-$\Gamma$, $\delta_{\mathrm{class}}$,
assembly/pronic/small-$t$ wiring, LTS packaging. See `STATUS.md`.

## The problem

A Goormaghtigh number is an integer that is a repunit (all digits 1) in
two distinct bases, with at least three digits in each. The only known
examples are

$$31 = R_3(5) = R_5(2), \qquad 8191 = R_3(90) = R_{13}(2),$$

where $R_n(b) = 1 + b + \dots + b^{n-1} = (b^n-1)/(b-1)$. The conjecture
says there are no others. Reduction R1 (@tatashbar) splits according to
the digit lengths: H1 = 3 against odd $n$ (Yuan's theorem), **H2 = 3
against even $n$ (this branch, open)**, H3 = both lengths $\ge 4$ (open).

Note both known solutions have odd $n$, so H2 in fact asserts there is
**no** solution at all with $n$ even; the `31 ∨ 8191` disjunction is kept
for uniformity with H1/H3.

## Exact statement to prove (or disprove)

From `lab/tree/R1.lean` (namespace
`OMA.R_Goormaghtigh_goormaghtigh_conjecture_R1`), the exact Lean target:

```lean
/-- Three digits against an even number of digits (open). -/
def H2 : Prop :=
  ∀ x y n : ℕ, 2 ≤ x → 2 ≤ y → x ≠ y → 3 ≤ n → Even n →
    Goormaghtigh.repunit x 3 = Goormaghtigh.repunit y n →
      Goormaghtigh.repunit x 3 = 31 ∨ Goormaghtigh.repunit x 3 = 8191
```

A Left-to-Solve solution is a single file
`proofs/Goormaghtigh.goormaghtigh_conjecture.R1.H2.lean` proving
`OMA.solution : type_of% @…H2`, kernel-accepted, no `sorry`, axioms
⊆ {`propext`, `Classical.choice`, `Quot.sound`}; a disproof proves its
negation as `OMA.disproof`. Alternatively the step may be reduced into
2–4 genuine hypotheses, each becoming its own step. Sub-reductions
already on the site: R1.H2.R1 (@rickmanelius; leaves $y \equiv 0 \pmod 6$
and $y \equiv 2 \pmod{18}$, both open) and R1.H2.R2 (@danwahl; $t=2$
leaf proved, $t \ge 3$ leaf open) — see `lab/tree/R1.H2.R1.lean`,
`lab/tree/R1.H2.R2.lean`.

## Theory and formulas

Desk notation: write $n = 2t$, $y$ = small base, $x$ = large base. The
equation is

$$x^2 + x + 1 = R_{2t}(y) = \frac{y^{2t}-1}{y-1}, \qquad (y-1)(x^2+x+1) = y^{2t}-1.$$

Basic structure (all formalized in the R1.H2.R1 reduction):

- $y$ is even: for odd $y$, $R_{2t}(y)$ is a sum of $2t$ odd terms,
  hence even, but $x^2+x+1$ is odd.
- Factorization: $x^2+x+1 = (y+1)\,R_t(y^2) = R_t(y)\,(y^t+1)$.
- Every prime $p \mid x^2+x+1$ is $3$ or $\equiv 1 \pmod 3$, and
  $9 \nmid x^2+x+1$; hence $y \not\equiv 1 \pmod 3$.
- $(x-y)(x+y+1) = y^3 R_{2t-3}(y)$, with $\gcd$ of the factors dividing
  $2y+1$; so $y = ab$ coprime with $a^3 \mid x-y$, $b^3 \mid x+y+1$.
- $n = 4$ ($t = 2$) is impossible: it reduces to $x^2+x = y^3+y^2+y$,
  a 3-descent on the conductor-19 elliptic curve (closed in-repo,
  `h2_r2_h1.lean`; also the proved R1.H2.R2.H1 leaf).
- Jacobi-symbol obstructions: modulo cyclotomic values $\Phi_k(y)$,
  $4y+1$ (or $8y-7$) must be a square, and quadratic reciprocity moves
  the condition to a fixed modulus (17, 13, 7, 19, 241, …).
- If $y \equiv 2 \pmod 3$ then $y \equiv 2 \pmod 9$, $t$ is odd, and
  every divisor of $t$ is $\equiv 1 \pmod 6$ (so $n \equiv 2 \pmod{12}$,
  $n \ge 14$). This is leaf H2 of R1.H2.R1; leaf H1 is $y \equiv 0
  \pmod 6$, $t \ge 3$.

Norm form used by the spectral tail: with $D = y-1$, $N = 3y+1$,
$X = 2x+1$,

$$(2y^t)^2 - D X^2 = N,$$

so in $K = \mathbb{Q}(\sqrt D)$, $a_1 = X\sqrt D + 2y^t$ and
$b_1 = X\sqrt D - 2y^t$ satisfy $a_1 b_1 = -N$, $a_1 - b_1 = 4y^t$,
and $z_1 = a_1/b_1$ is fed to the cyclic spectral inequality at
$q = 7/4$ (local classes: $p \mid y$ Active, $p \mid N$ Inactive with
jet loss, $p \mid D$ Light, $p \mid X$ and generic $p$ Inactive).

### What is closed, what is open

Current state: `STATUS.md` (single source of truth, folded in
2026-12-20 00:32 PST, plus the dated deltas ~00:40–00:44 PST
($t5$-v3/$\delta_{\mathrm{unit}}$), ~00:50–01:24 PST
($t4$-v3, $t6/t8$ cond2 production, cond2 bridge finite layer
Lean-checked), ~01:28–01:29 PST ($t5$ halving toy/calib
pass, diag ladder EXIT:4, no cond2 claim) and ~01:31–01:47 PST
(C19 toy/calib pass, diagnostic cond2 tree EXIT:0 labelled
GRH/iso, production cond2 row landed modulo GRH+iso) and
~01:59 PST ($t5$ production cond2 row $N=900$, GRH=unknown,
certify ambient, isoUsed=0, verifier ok=1) and ~02:05–02:09 PST
($t8$ $p=3$ Coleman Stage-1 export PASS, $t10$ full-basis v3
export verifier-PASS modulo GRH) and ~02:10 PST ($t9$
full-basis v3 export verifier-PASS modulo GRH, but
cond1=0 — see dated delta below) and ~02:13–02:15 PST
($t10$ halving toy/calib pass, diagnostic cond2 tree
EXIT:0 labelled GRH, no production row yet) and
~02:17–02:19 PST ($t10$ production cond2 row $N=1340/1350$,
GRH=1, isoUsed=0, verifier ok=1) and ~02:20–02:24 PST
($t9$ cond1=0 adjudicated genuine; $t11$ full-basis v3
export verifier-PASS modulo GRH, cond1=1, halving
toy/calib pass, diag $N=2100$ EXIT:4 guard refusal,
no cond2 claim) and ~02:30 PST ($t12$ full-basis v3
export verifier-PASS modulo GRH, cond1=1, no halving
row yet) and ~02:30–02:34 PST ($t11$ one-rung diag
escalation $N=4200$ second EXIT:4 guard refusal, no
RESULT/export, no cond2 claim, stop for main/Jason
decision) and ~02:34–02:40 PST ($t14$ full-basis v3
export verifier-PASS modulo GRH, cond1=1; halving
diag priced $N=8000$ but NO-GO under the $t11$ stop,
no halving row yet) and ~02:40–02:48 PST ($t15$
full-basis v3 export verifier-PASS modulo GRH,
cond1=1, isoUsed=0; halving diag priced $N=9000$ but
NO-GO under the $t11$ stop + rollout order, no
halving row yet) and ~02:48 PST (estimate re-judge 7,
`drafts/estimate_rejudge7_20261220.md`: ~79% / ~52%,
$t15$ counted, $t16$ then in flight and uncounted) and
~02:48–03:02 PST ($t16$ full-basis v3 export landed
modulo GRH+iso, cond1=1 at $s=3$, isoUsed=2,
kerDimUpper=5, verifier PASS 0/4; halving priced
$N=10000$ but NO-GO three ways, no halving row yet)
and ~03:08 PST (estimate re-judge 8: ~80% / ~53%)
and ~03:16–03:17 PST ($t17$ full-basis v3 export
landed modulo GRH+iso, cond1=1 at $s=5$, isoUsed=2,
kerDimUpper=7, verifier PASS 0/4; $t18$ v3 export
running, no RESULT yet) and ~03:41–03:42 PST
($t18$ full-basis v3 export landed modulo GRH,
cond1=1 at $s=11$, isoUsed=0, kerDimUpper=11,
verifier PASS 0/3; halving v7 gate-1 self-test
17/17 + $t6$ toy/calib PASS, but $t6$ v7 prod
$N=610$ regression EXIT:4 halve-cert unpack
failure, no v7 cond2 claim) and ~03:43–03:45 PST
(v7 halve-cert plumbing fixed, self-test 17/17
re-PASS; $t6$ v7 regression $N=610/620$ and $t8$
v7 regression $N=1280/1290$ both EXIT:0 cond2=1,
$Y$/σ identical to v6 exports — regression pass,
v6 rows still the quoted prod rows, independent
Q-verifier on v7 exports still owed) and
~03:47–03:55 PST ($t11$ v7 toy/calib PASS; the one
authorised v7 diagnostic tree $N=4200/4210$ landed
EXIT:0, RESULT cond2=1 depth=4 $|Y|=4$ stable=1
GRH=1 isoUsed=0 — **diag-labelled pricing data
only, not a production row or quotable cond2
claim**: independent Q-verifier then ok=0,
VERIFY_EXIT:1, 30 non-root nodes not
doubling-verified, the same v7 verifier gap as
$t6/t8$; $t11$ prod still unpriced/unauthorised,
GRH removal owed) and ~03:59 PST (Q-verifier
updated to accept the v7 HalfCert shape —
half flags + cert method + residual
$\ge T=52$ + trust floors, witnesses not
recomputed — and the **unchanged** $t11$ diag
export, sha256 `cf035121…d1541`, now verifies
**ok=1, consistent=1, VERIFY_EXIT:0**,
rankSigma=4 cond2=1 claimed=1 excluded=0;
still diag-labelled, GRH=1, not a production
row, prod repricing/authorisation still owed) and
~03:59–04:49 PST ($t12$ v7 toy/calib PASS; diag
$N=5700$ attempt 1/retry1/retry2 all died
no-RESULT/no-EXIT, then retry3 in-run/main-held
landed EXIT:0 RESULT cond2=1 depth=4 $|Y|=4$
$N=5700/5710$ stable=1 GRH=1 isoUsed=0, max
loss 1896, Q-verifier ok=1 — diag-labelled
pricing data only, not a production row,
dated delta below) and ~04:54–05:00 PST
($t12$ v7 prod $N=1970/1980$ run landed
EXIT:0 RESULT cond2=1 depth=4 $|Y|=4$
stable=1 GRH=1 isoUsed=0, $Y$ equal to diag,
Q-verifier ok=1, but per-depth losses shifted
below diag — exact-loss gate not met as
written, **prod cond2 claim held** pending
swarm41 loss-shift reconciliation, dated
delta below) and ~05:08–05:56 PST ($t14$ v7
toy/calib $N=180$ EXIT:0; diag $N=6680$
EXIT:124 cap1800, no RESULT/export, claim none;
diag retry1 $N=2800/2810$ landed EXIT:0
RESULT cond2=1 depth=4 $|Y|=4$ stable=1 GRH=1
isoUsed=0, Lmax=2426, Q-verifier ok=1 —
**diag-labelled pricing data only, not a
production row, GRH-conditional**; prod attempt1
$N=2510$ died no-EXIT/no-RESULT) and
~05:56–06:08 PST ($t14$ prod retry1 same
$N=2510/2520$ landed EXIT:0 RESULT cond2=1
depth=4 $|Y|=4$ stable=1 GRH=1 isoUsed=0,
Lmax=2425 vs diag 2426, minprec=95, $Y$ equal,
Q-verifier ok=1 — **$t14$ prod cond2 row landed,
GRH-conditional, Stage1-not-trueAnn**, dated
delta below) and ~06:12–06:23 PST ($t15$ v7
diag attempt1 $N=3460$ died no-RESULT/no-EXIT;
toy/calib retry1 $N=190$ EXIT:0; diag retry1
same $N=3460$ **guard-refused EXIT:4**, FAIL
halve rep=32 depth=1 path=root/D0,
min_abs_prec=743, loss 2717, deg_w=14 hidden
loss 4024 vs budget 3392, no RESULT/export,
**no $t15$ cond2 claim**, fork memo
`drafts/t15_exit4_fork.md` pricing options,
no auto-rerun authorised, dated delta below) and
~06:36 PST (L1 landed: cond2 bridge finite layer
extended to $t5$+C19, now C7/C13/$t6$/$t8$/$t5$/C19,
Lean-checked EXIT:0 23s, axioms 30 none / 10
propext-only — finite layer only, not wired,
closes no curve, dated delta below) and
~06:38–06:45 PST ($t11$ v7 prod $N=4030/4040$
landed EXIT:0 RESULT cond2=1 depth=4 $|Y|=4$
stable=1 GRH=1 isoUsed=0, Lmax=3957 vs diag
3958, cert_min=90, $Y$ equal, Q-verifier ok=1 —
**$t11$ prod cond2 row landed,
GRH-conditional, Stage1-not-trueAnn**, dated
delta below) and ~06:47 PST (bridge54 landed:
cond2 bridge finite layer extended to
$t12$+$t14$, now
C7/C13/$t6$/$t8$/$t5$/C19/$t12$/$t14$,
54 theorems, Lean-checked EXIT:0 36s,
axioms 40 none / 14 propext-only — finite
layer only, not wired, $t12/t14$
GRH-conditional, closes no curve, dated
delta below) and ~06:57 PST (bridge68 landed:
cond2 bridge finite layer extended to
$t10$+$t11$, now
C7/C13/$t6$/$t8$/$t5$/C19/$t12$/$t14$/$t10$/$t11$,
68 theorems, Lean-checked EXIT:0 35s,
axioms 50 none / 18 propext-only, both
pre-registered mutations fail as expected —
finite layer only, not wired, $t10/t11$
GRH-conditional, closes no curve, dated
delta below) and ~07:03–07:06 PST ($t8$
basis-factor code audit PASS: raw-dot
reading, $c\equiv19980\pmod{3^{10}}$,
shadows 49707/11880 rejected — promotion
still owed, not true-Ann; $\varphi$
$\delta_{\mathrm{unit}}$ Legendre runs landed
rank $=t$, dunit_hi=0 on every remaining
GRH-conditional field
$t9$–$t12$/$t14$–$t18$/C19, joining C13 —
$\delta_{\mathrm{class}}$ open everywhere,
GRH labels unchanged, dated delta below)
and ~07:10 PST (bridge C13 header-gate fold
landed via generator only: gate 1 C13 half
discharged / C7 half open, gate 2 adjudicated
PASS with [269] debt — header-only diff, 68
theorems, Lean EXIT:0, axioms 50 none / 18
propext-only; estimate re-judge 24 ~85%/~57%
judgement; $\delta_{\mathrm{class}}$ queue v3
written, GS shave C13/C19 $=1$ tightest,
tower-finiteness conditional — dated delta
below) and ~07:17–07:19 PST (C13 Slot V
landed as expected: rankV=32, kerVdim=13,
permBlock=1, unitValsZero=1 — S-unit
identification discharged, gated Slot GS
now open, no $\delta_{\mathrm{class}}$
bound yet; C7 verifier PASS ok=1 +
mutations M1–M4 fail as pre-registered,
bridge gate 1 both halves discharged,
header-only fold, Lean EXIT:0 — validation
corroboration only, vacuity remains the C7
proof, [269]/GRH ceilings stand;
finiteness-threshold and Route B $c\ge2$
literature routes both killed — dated
delta below) and ~07:20–07:24 PST (swarm56
design/audit sheets only, no landing; estimate
re-judge 25 ~85%/~57% judgement; C7 Slot V
rankV=11 kerVdim=7 EXIT:0 and GS negative
control retry2 shave=0 u0-not-in-span EXIT:0 —
pipeline validation only, no
$\delta_{\mathrm{class}}$ bound; C13 Slot GS
then died past cap600 with no RESULT/EXIT,
no shave claim, $\delta_{\mathrm{class}}$
open, GRH/finiteness ceilings stand — dated
delta below) and ~07:36 PST (swarm58:
C13 GS death `cause=unknown(parent-end|OOM)`,
not a shave result, $\delta_{\mathrm{class}}$
still unbounded, any eventual GS bound
conditional on unproved 2-tower finiteness;
rerun deferred, 2.5GiB mem gate failing
~0.47GiB avail, not launched; script-sha diff
provenance-pin-only, control covers old bytes
but heartbeat edit re-owes control; W1/pronic/
next-slots design/audit only; estimate
re-judge 26 unchanged ~85%/~57% judgement,
GRH labels unchanged — dated delta below) and
~07:44 PST (swarm59: no new RESULT; C13 GS
heartbeat edit landed, script sha256
`4fd8181d…`, prints only, so C7 control retry3
+ CONTROL_LOG_SHA re-pin owed before any
GS_MODE=c13; φ generator and C19 Slot V script
written, not run, nothing emitted; W1
do-not-launch, mem gate FAIL ~299MiB avail +
Check B.5 one-line fix owed;
$\delta_{\mathrm{class}}$ still unbounded,
any eventual GS bound conditional on unproved
2-tower finiteness, GRH labels unchanged,
estimate re-judge 26 unchanged ~85%/~57%
judgement — dated delta below) and
~07:51 PST (swarm60: audits/design only, no
new RESULT; virtio balloon makes the 2.5GiB
C13 GS gate unreachable repo-side, options
A–D priced, none taken, gate not lowered;
φ audit: `monicPoly` fix + `ker_trivial`
wrong-side correction owed, zero submittable
bytes; $\delta_{\mathrm{class}}$ unbounded,
any eventual GS bound conditional on
unproved 2-tower finiteness, GRH labels and
estimate ~85%/~57% judgement unchanged) and
~07:55 PST (φ generator run **REFUSE**d at
row 0: $p=5$ divides a coefficient
denominator, out file untouched, no bridge
emitted — guard refusal, no φ/Lean claim;
dated delta below) and ~07:58 PST (φ $t10$
emit/check landed: retry1 **REFUSE**d on
$h$-degrees, retry2 **EMITTED**
`drafts/h2_phi_t10_bridge.lean` 21247 bytes/
600 lines sha256 `9d857cb2…a17c4`, `--check`
**CHECK OK** byte-identical same sha —
$t10$ φ finite layer only, not Lean-checked,
zero submittable bytes until M6/Lean+axioms
acceptance; $\delta_{\mathrm{class}}$ open,
GRH label unmoved, σ/cond2 not
de-conditioned — dated delta below) and
~08:03–08:15 PST (C7 GS control retry3
EXIT:0 shave=0 u0-not-in-span, pipeline
validation only; C13 GS retry1 then
**EXIT:124 cap600**, no RESULT/shave,
$\delta_{\mathrm{class}}$ still unbounded,
any eventual GS bound conditional on
unproved 2-tower finiteness, GRH unmoved;
φ $t10$ Lean check **EXIT:-9 OOM-killed**
peak RSS ~6.0GB wall 73s, no acceptance,
zero submittable bytes — dated delta below) and
~08:17–08:23 PST (C19 Slot V retry1 landed
EXIT:0 rankV=33 kerVdim=19 permBlock=1
unitValsZero=1 decPinned=1 — S-unit ID
discharged GRH-conditional, no shave tested,
$\delta_{\mathrm{class}}$ still unbounded,
GS bound conditional on unproved 2-tower
finiteness, GRH unmoved; GS G1a + φ Lean-OOM
redesigns written, design only, no run
authorised — dated delta below) and
~08:28 PST (GS sign adjudication
`drafts/gs_sign_adjudication.md`: Route A
$u_0$-line candidate impossible at **every**
$t$, both branches — (i) square ideal +
(iii) coord $=u_0$ contradict reciprocity
pairings with $-1$ and $a_t$ since $P_2=(a_t)$
principal; narrow fallback vacuous
($\mathrm{Cl}^+=\mathrm{Cl}$ at $r_1=1$,
$\alpha<0$ branch unreachable), so any
"solvable"/sign$<0$ outcome is a defect-stop,
never a narrow datum; C7 control
$u_0\notin$span now theorem-predetermined,
validates mechanics only; $\delta_{\mathrm{class}}$
still unbounded everywhere, any eventual GS
bound conditional on unproved 2-tower
finiteness, GRH unmoved; estimate re-judge 28
`drafts/estimate_rejudge28_20261220.md`
**~83% unconditional (76–88%) / ~56%
LTS-submittable (50–61%)** judgement, scored
~83.25/~56.25, $-1.0/-0.5$ on re-judge 27 —
priced the forced-sign flag at $-0.75/-0.25$
before this adjudication, whose confirmation
meets its pre-registered further $-{\sim}0.5$
trigger pending main acceptance, so 83/56 is
a ceiling, not a floor — dated delta below) and
~08:43–08:54 PST (swarm66/67, no new RESULT:
R1 literature pack killed on all three prongs
— C13 Shafarevich $c\ge2$ (no theorem even
$c\ge1$), finiteness thresholds (uncond.
$\approx$23.0–23.7, GRH $\approx$46.7–49.1,
both $<rd_K$ 63.48–171.25 at all 11 GRH
fields), Hecke/KASH 2-part proof mode
(none documented; full mode Minkowski-priced,
do not install); immunity then scoped and
killed as a weakening: 4a audit gives
$\psi=0$, $q=\delta_{\mathrm{class}}$, so
(I1)+(I2) $\iff\delta_{\mathrm{class}}=0$
modulo B1/B2a (4a/4b dead as stated, C13
profile pass forced/no-information, [269]/iso
caveats named), 4c Cassels–Tate killed
(wrong quotient/countermodels/circularity);
$\delta_{\mathrm{class}}$ still unbounded
everywhere, any GS bound conditional on
unproved 2-tower finiteness, GRH unmoved;
estimate re-judge 29 $\sim$82%/~56% judgement,
pre-R1-kills/pre-immunity-kill, not rescored
— dated delta below) and
~08:59 PST (swarm68/69, no new RESULT: estimate
re-judge 30
`drafts/estimate_rejudge30_20261220.md`
**~81% unconditional (72–87%) / ~55%
LTS-submittable (46–60%)** judgement, scored
81.25/55.0, down from 82/56 — R1 kills
$-0.5/-0.25$, immunity $\iff\delta_{\mathrm{class}}=0$
$-0.75/-0.5$, prep $+0/0$; R5 re-derivation
candidates all six paper-killed, none staffed
(`drafts/r5_rederivation_kills.md`: enlarge/change/
shrink $S$ wash $e-k$, $S$-tower Def monotone worse,
small-prime $\varphi$-dual Bach/Minkowski caps,
ambient enumeration codim $=\delta_{\mathrm{class}}$,
subfield/norm odd-degree split, genus/Minkowski/
analytic wrong group/caps — revival only via the
sheet's one-page gate; live $\delta_{\mathrm{class}}$
routes now R2 coord-0 contingency + R4 Jason-gated
certify + R6 labelled fallback, R5 closed as
recorded kills); $\delta_{\mathrm{class}}$ still
unbounded everywhere, any GS bound conditional on
unproved 2-tower finiteness, GRH unmoved, closes
no curve/H2 — dated delta below) and
~09:05–09:10 PST (swarm70, design/audit only, no
new RESULT: STATUS top folded ~09:07 PST through
swarm69 + rejudge30, estimate ~81%/~55% judgement
unchanged; B2a field design
`drafts/b2a_field_design.md` (B2a-ker vs B2a-rows
strengths named, neither discharged), B2b/B3 field
design `drafts/b2b_b3_field_design.md`
($\mathrm{selmerDim}=\mathrm{fakeDim}+\mathrm{kerPsiDim}$;
B3 labelled, no Mathlib descent route), $t4$
bridge emit design `drafts/t4_bridge_emit_design.md`
(68→69 theorems, +1 vacuity theorem, generator-only,
not emitted), $t8$ promotion audit prep
`drafts/t8_promotion_audit_prep.md` (pins re-verified
no drift, Stage-1 exports 4 / promotions 0 / curves
closed 0, $P_0$ gate field specified, steps 3–5 not
started); Jason decisions brief still no pick,
nothing authorised, mem gate FAIL ~284MiB at STATUS
fold; $\delta_{\mathrm{class}}$ still unbounded
everywhere, any GS bound conditional on unproved
2-tower finiteness, GRH unmoved, closes no curve/H2
— dated delta below) and
post-09:20 PST (swarm73 fold: bridge69
Lean+axioms+mutations **PASS** — 69-theorem
cond2 finite layer now Lean-checked, finite
layer only, not wired, identification/Coleman
still owed, closes no curve; $t8$ finite layer
**PASS**, promotion/true-Ann still owed, not
$t8$ closure; $\varphi$ split emitted,
**unchecked** — emitted $\ne$ Lean-checked,
zero submittable bytes until serialized
Lean+axioms acceptance, $\delta_{\mathrm{class}}$
open, GRH unmoved; estimate ~81%/~55%
judgement unchanged, H2 OPEN — dated delta
below)
noted below; STATUS top folded through swarm70 7/10,
swarm73 items above postdate that fold); working
rules: `agents.md`;
labelled hypotheses: `OBLIGATIONS.md`. Head `14cc796`
(committed+pushed 2026-12-19 21:51 PST on Jason's instruction
for that commit) plus uncommitted post-head work; nothing
further committed/pushed/submitted without Jason approval.
Estimate 2026-12-20 ~02:48 PST (judgement, not measured;
re-judge 7, `drafts/estimate_rejudge7_20261220.md`): **~79%
unconditional (73–85%) / ~52% LTS-submittable (46–58%)**,
up +0.5/+0.5 from re-judge 6 for the $t15$ full-basis
cond1=1 landing at $s=5$ (GRH-conditional, isoUsed=0,
slack=7 — dated delta below; a gate pass, not a $t15$
closure, cond2 row, or GRH removal). The $t16$ v3 export
was in flight at that sheet and is uncounted in it; it
has since landed modulo GRH+iso (dated delta below),
still uncounted in the estimate. Re-judge 8 (~03:08 PST,
dated delta below) supersedes these numbers at
~80% / ~53%; the $t17$ and $t18$ landings below
postdate it and are uncounted in it.
Binding caps, in order: $t9$ rescue execution; cond2
rollout completion/conditioning ($t11$ prod row
has since landed GRH-conditional, verifier ok=1
— dated delta below) and $t15$ EXIT:4 fork
decision ($t15$ diag retry1 $N=3460$ EXIT:4,
no cond2 claim — dated delta below;
$t12/t14$ v7 diags have since landed
diag-labelled, GRH-conditional; $t14$ prod retry1
has since landed GRH-conditional, verifier ok=1
— dated delta below)
(the one authorised $t11$ v7 diag landed EXIT:0
diag-labelled and now Q-verifier ok=1 on the
HalfCert shape — dated delta below; that
acceptance is shape/residual-floor only,
witnesses not recomputed, and does not promote
the diag to a prod row)
($t18$ cond1 hazard now discharged at $s=11$,
isoUsed=0, GRH-conditional — dated delta below);
iso-epistemic $t16$ (isoUsed=2, kerDimUpper=5,
cond1 now measured on the with-iso kernel)/$t17$
(isoUsed=2, kerDimUpper=7, cond1=1 now measured at
$s=5$ on the with-iso kernel, dated delta below);
GRH removal past $t8$ via
$\delta\le$slack; theory identification (B1/B2/C1/C2,
S1a/S1b/S1c) + Coleman promotion/assembly + LTS packaging
volume. H2 remains open. Lean v4.34.1,
Mathlib `d13f23b7`, openai/math `d8a83e95f278`, standard axioms
only where a check log is named.

Closed/checked in this repo (per named logs in STATUS.md):

- **All $y \equiv 2 \pmod 4$, all $t$** (`h2_y_mod4_eq2_kill.lean`).
- $y \le 2000$ frontier pieces (`h2_frontier_62_to_2000_rq.lean` +
  Track B/pronic/square files; assembly coverage verified
  970/970, wiring patch designed not applied — the old
  `closed_small` bridge field cannot discharge as stated and is
  to be replaced by `closed_small_assembly` + labelled
  `pronic_large_t`).
- Spectral tail $t\le22$, $t\le21$ once $\log y\ge8.2$, unconditional
  on $4\mid y$, $y>2000$, $y\bmod12\in\{0,8\}$, $t\ge6$
  (`h2_spectral_hg_full.lean`, `hg_proved`, `h2_spectral_hg_check.log`).
- Branch-A $t=22$ finite range, now checked to $y\le4096$
  (`h2_t22_finite.lean`, `h2_t22_y4096_ext.lean`; not yet wired
  into bridge dispatch).
- `closed_small_52`: 33 bases killed, 19 pronic bases reduced to
  $t\equiv1\pmod{2520}$, not yet closed against $t\le22$.
- Odd $y$, $y \equiv 4 \pmod 6$, prime powers, square $y$,
  Richaud–Degert and small-unit families, most of $3y+1 = m^2$.
- Coleman/Selmer certificate bridges checked EXIT:0 ($p=2,3,5$
  + Branch A two-disk $p=3$; labelled C1–C3 fields). All Selmer
  matrices computed, kerDim at/under threshold on every curve
  (Branch B C7=1, C13=2, C19=6 with kerDimUpper=7, isoUsed=1;
  Branch A $t6{=}3$, $t8{=}3$, $t9{=}4$, $t10{=}2$, $t11{=}4$,
  $t12{=}7$, $t14{=}6$, $t15{=}5$, $t16{=}3$ with
  kerDimUpper=5, isoUsed=2, $t17{=}5$ with
  kerDimUpper=7, isoUsed=2, $t18{=}11$; $t19$ reuses C19 — table in STATUS.md).
  Unconditional curves exactly $t4$ (ker1), $t5$ (ker2), C7
  (ker1), $t6$ (ker3), $t8$ (ker3) — bnfcertify=1 each,
  verifier-PASS ker bounds; C13/C19/$t9$–$t18$ GRH-conditional
  (C13 full+quotient certify EXIT:124 @3600s, expiry not
  success; caps not silently extended). Full-basis
  ($s=\mathrm{kerDim}$) σ/cond1 quotable only where exported so:
  C19 ($s=6$, export2 verifier-PASS, 4 warnings carried,
  GRH-conditional; production cond2 row landed modulo
  GRH+iso — dated delta below), $t6/t8$ v3
  ($s=3$, verifier-PASS, certified), and now $t4/t5$ v3 (dated
  deltas below; $t4$ $s=1=\mathrm{kerDim}$, so full-basis);
  $t4/t5/t6/t8$ v2 σ was $\langle d_0\rangle$-only $s=1$, its
  cond1 void where $\mathrm{kerDim}>1$ — never quote it.
  $t10$ v3 has since landed at full basis $s=2=\mathrm{kerDim}$
  modulo GRH (dated delta below). $t9$ v3 has also landed at
  full basis $s=4=\mathrm{kerDim}$ modulo GRH, but with
  **cond1=0** (kerSigmaDim=1, ker σ not
  $\subseteq\langle d_0\rangle$ — dated delta below): the
  first full-basis cond1 failure, since adjudicated
  genuine (dated delta below), so no $t9$ cond2 spend
  off this export; $t11$ v3 has since landed at full
  basis $s=4=\mathrm{kerDim}$ modulo GRH with cond1=1
  (dated delta below); $t12$ v3 has since landed at full
  basis $s=7=\mathrm{kerDim}$ modulo GRH with cond1=1
  (dated delta below); $t14$ v3 has since landed at full
  basis $s=6=\mathrm{kerDim}$ modulo GRH with cond1=1
  (dated delta below); $t15$ v3 has since landed at full
  basis $s=5=\mathrm{kerDim}$ modulo GRH with cond1=1
  (dated delta below); $t16$ v3 has since landed at
  $s=3=\mathrm{kerDim}$ modulo GRH+iso with cond1=1
  but isoUsed=2 / kerDimUpper=5 — quote the upper
  bound, never bare kerDim=3 at exactness strength
  (dated delta below); $t17$ v3 has since landed at
  $s=5=\mathrm{kerDim}$ modulo GRH+iso with cond1=1
  but isoUsed=2 / kerDimUpper=7 — quote the upper
  bound, never bare kerDim=5 at exactness strength
  (dated delta below); $t18$ v3 has since landed at
  $s=11=\mathrm{kerDim}$ modulo GRH with cond1=1,
  isoUsed=0 / kerDimUpper=11 (dated delta below).
  Cond2: C13 PASS $N=170$, GRH=1; C7 vacuous; Branch A
  $t6/t8$ halving was guard-exhausted EXIT:4 at the old
  pricing ($t6$ $N=100/140/180$, $t8$ $N=120/160/200$) —
  repriced, see dated delta below ($t6$ and $t8$ production
  rows both landed, verifier ok=1 each); cond2 bridge
  (`drafts/h2_stoll_cond2_bridge.lean`, C7/C13/$t6$/$t8$)
  Lean-checked EXIT:0, 10s
  (`drafts/check_20261220_cond2_bridge_t6t8.log`), axioms
  clean (20/26 no axioms, cond2/excluded pairs at
  C13/$t6$/$t8$ propext-only;
  `drafts/check_20261220_cond2_t6t8_axioms.log`) — **finite
  Bool-data layer only**: standalone finite checks, not wired
  into `curve_B`/assembly, S1a/S1b/S1c identification +
  Coleman shape/vanishes still labelled obligations, closes
  no curve. Coleman validators self-test PASS
  ($t8$ $p3$, $t6$ $p5$); a real $t8$ $p=3$ Coleman Stage-1
  row has since landed (dated delta below), $t6$ $p=5$ still
  exporter-spec only, no row.
  **Dated delta 2026-12-20 ~00:40–00:44 PST** (after the
  00:32 PST STATUS fold-in; STATUS update owed, not yet folded):
  $t5$ full-basis v3 export landed — RESULT rank=13 kerDim=2
  threshold=2 slack=0 kerDimUpper=2 sigma_rank=11/11 cond1=1
  isoUsed=0, EXIT:0 (`drafts/pari_20261220_t5_selmer_v3.log`),
  sigmaMatrix $11\times2$ ($s=2=\mathrm{kerDim}$,
  d0Coords=[0,1]), certify mode=2 result=1, verifier PASS
  (0 errors, 1 quadpair warning), VERIFY_EXIT:0
  (`drafts/t5_v3_verify.log`) — so $t5$ cond1 is now quotable
  at full basis and the $t5$ re-export debt is discharged
  ($t5$ second kernel vector identification still owed;
  $t4$ uniformity re-export has since landed, next delta).
  C13 $\delta_{\mathrm{unit}}$
  Legendre run landed — RESULT rank=13 $t=13$ dunit_hi=0
  rows=13 pmax_used=19 GRH_class=open slack=8, EXIT:0
  (`drafts/delta_unit_legendre_c13_20261220.log`): unit half
  bounded ($\delta_{\mathrm{unit}}$ hi $=0$), $\delta_{\mathrm{class}}$
  still open, C13 stays GRH-conditional — no GRH-label change,
  σ untouched. **Dated delta 2026-12-20 ~00:50–01:24 PST**
  (STATUS fold-in owed): $t4$ full-basis v3 export landed —
  RESULT rank=13 kerDim=1 threshold=1 slack=0 kerDimUpper=1
  gate=PASS_threshold Md0ok=1 kerEqD0=1 certOk=1
  certifyMode=2 certifyResult=1 sigma_rank=9/9 cond1=1
  isoUsed=0, EXIT:0 (`drafts/pari_20261220_t4_selmer_v3.log`),
  $s=1=\mathrm{kerDim}$, verifier PASS (0 errors, 1 quadpair
  warning), VERIFY_EXIT:0 (`drafts/t4_v3_verify.log`) — $t4$
  cond1 quotable at full basis, uniformity re-export debt
  discharged. $t6$ cond2 production (halving v6) landed —
  RESULT stoll_q $t=6$ $s=3$ cond2=1 tag=q_computed depth=4
  $|Y|=4$ $N=610/620$ stable=1 constancy=mod4 calib=1
  isoUsed=0, EXIT:0
  (`drafts/halving_t6_prod_v6_n610_20261220.log`), verifier
  rankSigma=3 cond2=1 claimed=1 excluded=0 consistent=1 ok=1,
  VERIFY_EXIT:0 (`drafts/stoll_q_t6_verify.log`,
  `drafts/stoll_q_t6_export.json`) — first Branch A cond2 row;
  log GRH field reads `unknown`, curve itself certified
  (bnfcertify=1, above), finite-layer identification/wiring
  still owed, not H2 closure. $t8$ cond2 production (halving
  v6) landed — RESULT stoll_q $t=8$ $s=3$ cond2=1
  tag=q_computed depth=4 $|Y|=4$ $N=1280/1290$ stable=1
  constancy=mod4 calib=1 GRH=unknown isoUsed=0, EXIT:0
  (`drafts/halving_t8_prod_v6_n1280_20261220.log`), verifier
  rankSigma=3 cond2=1 claimed=1 excluded=0 consistent=1 ok=1,
  VERIFY_EXIT:0 (`drafts/stoll_q_t8_verify.log`,
  `drafts/stoll_q_t8_export.json`) — second Branch A cond2
  production row (diag $N=1400/1410$ PASS was diagnostic
  only, not this row); log GRH field reads `unknown`, curve
  itself certified (bnfcertify=1, above). Cond2 bridge
  finite layer (C7/C13/$t6$/$t8$) Lean-checked EXIT:0, 10s,
  axioms clean/propext-only (logs above) — finite layer
  only, not wired into `curve_B`/assembly, identification/
  Coleman gates still owed, not H2 closure.
  **Dated delta 2026-12-20 ~01:28–01:29 PST** (STATUS
  fold-in owed): $t5$ halving v6 toy/calib passed —
  RESULT stoll_q_toy $t=5$ $s=2$ mu1_zero=1
  mu_minus_z_sigmaD0=1 newton_e=9 newton_f=1 pass=1,
  EXIT:0 (`drafts/halving_t5_toy_v6_20261220.log`);
  RESULT stoll_q_calibration $t=5$ $s=2$ y0=4 calib=1
  $N=100$, EXIT:0 (`drafts/halving_t5_calib_v6_20261220.log`)
  — preflight $s=2=\mathrm{kerDim}$, rankSigma=2,
  kerSigmaDim=0, reps $4,8,\dots,32$ ($y\equiv0\pmod4$
  disk-pin, zone3). Diagnostic tree then guard-exhausted
  at every priced $N$, all EXIT:4, **no $t5$ cond2 claim
  and no production row**: $N=460$ FAIL halve rep=16
  depth=1 path=root/D0 (`drafts/halving_t5_diag_v6_n460_20261220.log`);
  rerun 1/2 $N=500$ FAIL same node
  (`drafts/halving_t5_diag_v6_n500_20261220.log`);
  rerun 2/2 $N=590$ got past rep=16 but FAIL halve
  rep=32 depth=1 path=root/D0
  (`drafts/halving_t5_diag_v6_n590_20261220.log`) —
  precision/trust-floor exhaustion in the halve step
  ($T=28$), ladder as priced exhausted; next $t5$ step
  needs repricing/investigation, not a cond2 quote.
  **Dated delta 2026-12-20 ~01:31–01:47 PST** (STATUS
  fold-in owed): C19 halving v6 toy/calib passed —
  RESULT stoll_q_toy $t=19$ $s=6$ mu1_zero=1
  mu_minus_z_sigmaD0=1 newton_e=37 newton_f=1 pass=1,
  EXIT:0 (`drafts/stoll_q_c19_toy_20261220.log`); RESULT
  stoll_q_calibration $t=19$ $s=6$ y0=4 calib=1 $N=500$,
  EXIT:0 (`drafts/stoll_q_c19_calib_20261220.log`).
  Diagnostic tree then landed — RESULT stoll_q $t=19$
  $s=6$ cond2=1 tag=q_computed depth=1 $|Y|=4$
  $N=500/510$ stable=1 constancy=mod8 calib=1 GRH=1
  isoUsed=1, EXIT:0, Lmax=93
  (`drafts/halving_c19_diag_v6_n500_20261220.log`,
  `drafts/stoll_q_c19_diag_v6_n500_export.json`) —
  **diagnostic only, labelled GRH/iso**: quote at most as
  cond2=1 modulo GRH ambient + ALGEBRAIC-B2a iso row at
  $v=2$ (true span 17/18, kerDimUpper=7) + B2a/S1a pairing
  identification, never bare cond2=1 and never at C13
  isoUsed=0 strength. Production rerun at the repriced
  $N=200$ has since landed — RESULT stoll_q $t=19$ $s=6$
  cond2=1 tag=q_computed depth=1 $|Y|=4$ $N=200/210$
  stable=1 constancy=mod8 calib=1 GRH=1 isoUsed=1, EXIT:0
  (`drafts/halving_c19_prod_v6_n200_20261220.log`,
  `drafts/stoll_q_c19_export.json`), verifier rankSigma=6
  cond2=1 claimed=1 excluded=0 consistent=1 ok=1,
  VERIFY_EXIT:0 (`drafts/stoll_q_c19_verify.log`) —
  quotable only whole: **C19 prod cond2=1, $N=200$,
  GRH-conditional ambient, isoUsed=1, kerDim=6 /
  kerDimUpper=7, Q-verifier ok=1** (modulo GRH ambient +
  ALGEBRAIC-B2a iso row at $v=2$, true span 17/18, +
  B2a/S1a pairing identification); never bare cond2=1,
  never at C13 isoUsed=0 strength, never unconditional,
  and this closes neither C19 nor H2 — bridge extension/
  wiring, iso-row replacement, GRH removal, Coleman
  assembly still owed. **Dated delta 2026-12-20 ~01:59 PST**
  (STATUS fold-in owed): $t5$ cond2 production (halving v6)
  landed, superseding the ~01:28–01:29 PST no-claim state
  above — RESULT stoll_q $t=5$ $s=2$ cond2=1
  tag=q_computed depth=4 $|Y|=4$ $N=900/910$ stable=1
  constancy=mod4 calib=1 GRH=unknown isoUsed=0, EXIT:0
  (`drafts/halving_t5_prod_v6_n900_20261220.log`,
  `drafts/stoll_q_t5_export.json`; priced from the
  $N=1400/1410$ diagnostic tree, Lmax=854, diag kept
  diag-labelled provenance, not a second prod row),
  verifier rankSigma=2 cond2=1 claimed=1 excluded=0
  consistent=1 ok=1, VERIFY_EXIT:0
  (`drafts/stoll_q_t5_verify.log`) — quotable only whole:
  **$t5$ prod cond2=1, $N=900/910$, GRH=unknown (driver tag
  quoted exactly), certify ambient (certifyMode=2
  certifyResult=1, unconditional curve), isoUsed=0,
  Q-verifier ok=1**, $s=2=\mathrm{kerDim}$, disk
  $y\equiv0\pmod4$ / `closed_small_t` slice only, second
  kernel vector still UNIDENTIFIED; finite-layer
  identification/wiring still owed, closes neither $t5$
  nor H2. **Dated delta 2026-12-20 ~02:05–02:09 PST**
  (STATUS fold-in owed): $t8$ $p=3$ Coleman real row landed
  at Stage-1 — RESULT exit=0 schema=coleman_d0/v2 $t=8$
  $p=3$ gate=alpha0_hol_mod3=1 kernel_dim=13
  alpha0_pass_rows=1 prec=10 guard_prec=15 stable=1 ortho=1,
  EXIT:0 (`drafts/coleman_t8_p3_export_20261220.log`,
  `drafts/coleman_t8_p3_logD0_export_v2.json`), validator
  PASS_ALPHA0_UNIT / FULL_STAGE1_EXPORT, EXIT:0
  (`drafts/coleman_t8_p3_validate_20261220.log`; self-test
  PASS, `drafts/coleman_t8_p3_selftest_20261220.log`).
  Quotable only whole: **$t8$ Stage-1 D0 row, $\alpha_0$-unit
  gate PASS on the named row, prec 10/guard 15 stable**
  (kernel_dim=13 is the D0-kernel hol-row count, explicitly
  not assumed $=\mathrm{kerDim}=3$; gate disks are the known
  $y\equiv0\pmod3$ pair, $y=1$ pair and $y=2$ ramified disk
  slice-disjoint) — Stage-1 necessary-not-sufficient, **not
  true-Ann, closes neither $t8$ nor H2**; membership
  promotion/identification + Lean Coleman instantiation
  still owed. (A first launch attempt died EXIT:1 on a
  Sage/GAP PATH error with no RESULT line,
  `drafts/coleman_t8_p3_export_20261220_gap_path_fail.log` —
  launch-environment failure, not a gate verdict, superseded
  by the PASS above; $t6$ $p=5$ remains exporter-spec only,
  `drafts/coleman_t6_exporter_spec.md`, no row.)
  $t10$ full-basis v3 Selmer export landed modulo GRH —
  RESULT rank=37 kerDim=2 threshold=7 slack=5
  kerDimUpper=2 gate=PASS_threshold Md0ok=1 kerEqD0=0
  certOk=1 certifyMode=0 certifyResult=0 sigma_rank=21/21
  cond1=1 g0ok=1 isoUsed=0 depUsed=0 clgp=[1, [], []],
  EXIT:0 (`drafts/pari_20261220_t10_selmer_v3.log`,
  `drafts/t10_selmer_fast_v3.json`), verifier PASS
  (0 errors, 3 warnings: GRH-conditional class/units,
  fieldDisc cofactor, quadpair/divpoly square-in-extension
  exporter-asserted), VERIFY_EXIT:0
  (`drafts/t10_v3_verify.log`) — so $t10$ σ/cond1 is now
  quotable at full basis $s=2=\mathrm{kerDim}$, **GRH-
  conditional only** (certifyMode=0, certify skipped/owed),
  never unconditional; cond2/identification/wiring and GRH
  removal still owed, closes neither $t10$ nor H2.
  **Dated delta 2026-12-20 ~02:10 PST** (STATUS fold-in
  owed): $t9$ full-basis v3 Selmer export landed modulo
  GRH — RESULT rank=28 kerDim=4 threshold=6 slack=2
  kerDimUpper=4 gate=PASS_threshold Md0ok=1 kerEqD0=0
  certOk=1 certifyMode=0 certifyResult=0 sigma_rank=19/19
  **cond1=0** g0ok=1 isoUsed=0 depUsed=0, clgp order 2
  (cyc [2]), EXIT:0 (`drafts/pari_20261220_t9_selmer_v3.log`,
  `drafts/t9_selmer_fast_v3.json`), verifier PASS
  (0 errors, 2 warnings: GRH-conditional class/units,
  4 quadpair + 2 divpoly exporter-asserted),
  VERIFY_EXIT:0 (`drafts/t9_v3_verify.log`; verifier notes
  sigmaCols=4=kerDim, ambientDim=32 rank(M)=28).
  Quotable only whole: **$t9$ v3 $s=4=\mathrm{kerDim}$,
  kerDim=4 ≤ threshold 6 (slack 2), GRH-conditional only
  (certifyMode=0, certify skipped/owed), isoUsed=0,
  verifier PASS — but cond1=0**: σ is $19\times4$ with
  kerSigmaDim=1 (rank σ=3), kerSigmaBasis $[1,0,1,1]$
  against d0Coords $[1,0,0,1]$, so ker σ
  $\not\subseteq\langle d_0\rangle$ even though
  sigmaD0 $\ne0$ and sigma_rank=19/19 (that field is the
  augmented rank, not cond1 — never quote it as such).
  This supersedes any earlier $t9$ cond1=1 shorthand in
  drafts, which predates the full-basis export. The
  standard Stoll cond1 gate therefore fails at $t9$ as
  exported: diagnosis (exporter/basis artefact vs genuine
  ker σ) and/or an alternative route are owed before any
  $t9$ cond2 spend; GRH removal and wiring likewise still
  owed. Closes neither $t9$ nor H2.
  **Dated delta 2026-12-20 ~02:13–02:15 PST** (STATUS
  fold-in owed): $t10$ halving v6 toy/calib passed —
  RESULT stoll_q_toy $t=10$ $s=2$ mu1_zero=1
  mu_minus_z_sigmaD0=1 newton_e=19 newton_f=1 pass=1,
  EXIT:0 (`drafts/halving_t10_toy_v6_20261220.log`);
  RESULT stoll_q_calibration $t=10$ $s=2$ y0=4 calib=1
  $N=140$, EXIT:0 (`drafts/halving_t10_calib_v6_20261220.log`)
  — preflight $s=2=\mathrm{kerDim}$, rankSigma=2,
  kerSigmaDim=0, reps $4,8,\dots,32$ ($y\equiv0\pmod4$
  disk-pin). Diagnostic tree then landed — RESULT
  stoll_q $t=10$ $s=2$ cond2=1 tag=q_computed depth=4
  $|Y|=4$ $N=2000/2010$ stable=1 constancy=mod4 calib=1
  GRH=1 isoUsed=0, EXIT:0, Lmax=1271
  (`drafts/halving_t10_diag_v6_n2000_20261220.log`,
  `drafts/stoll_q_t10_diag_v6_n2000_export.json`) —
  **diagnostic only, labelled GRH**: quote at most as
  diag cond2=1 modulo GRH ambient (full-basis v3
  $s=2=\mathrm{kerDim}$, certifyMode=0 above), never bare
  cond2=1, never unconditional, and not a production row
  (no Q-verifier ok=1 claimed for the diag export).
  Production is priced from it at
  $N_p=\lceil48+1271+15\rceil_{10}=1340$; until a fresh
  production tree + verifier land, $t10$ cond2 production,
  identification/wiring and GRH removal remain owed.
  Closes neither $t10$ nor H2.
  **Dated delta 2026-12-20 ~02:17–02:19 PST** (STATUS
  fold-in owed): $t10$ cond2 production (halving v6)
  landed at the priced $N=1340$, superseding the
  diag-only/no-production-row state above — RESULT
  stoll_q $t=10$ $s=2$ cond2=1 tag=q_computed depth=4
  $|Y|=4$ $N=1340/1350$ stable=1 constancy=mod4 calib=1
  GRH=1 isoUsed=0, EXIT:0
  (`drafts/halving_t10_prod_v6_n1340_20261220.log`,
  `drafts/stoll_q_t10_export.json`; diag $N=2000/2010$,
  Lmax=1271 kept diag-labelled provenance, not a second
  prod row), verifier rankSigma=2 cond2=1 claimed=1
  excluded=0 consistent=1 ok=1, VERIFY_EXIT:0
  (`drafts/stoll_q_t10_verify.log`) — quotable only
  whole: **$t10$ prod cond2=1, $N=1340/1350$, GRH=1
  (GRH-conditional ambient, full-basis v3
  $s=2=\mathrm{kerDim}$, certifyMode=0), isoUsed=0,
  Q-verifier ok=1**, disk $y\equiv0\pmod4$; never bare
  cond2=1, never unconditional. Finite-layer
  identification/wiring (incl. bridge extension) and
  GRH removal still owed; closes neither $t10$ nor H2.
  **Dated delta 2026-12-20 ~02:20–02:22 PST** (STATUS
  fold-in owed): $t9$ cond1 adjudication landed
  (`drafts/t9_cond1_adjudication.md`) — **genuine**: the
  v3 cond1=0 stands and the 2026-12-19 cond1=1 was void,
  not contradicted, because that fast run restricted σ
  to $\langle d_0\rangle$ ($s=1$, kerDim=4), so its cond1
  tested only $\sigma(d_0)\ne0$; v3 at $s=4=\mathrm{kerDim}$
  finds ker σ $=\langle(1,0,1,1)\rangle$ against
  d0Coords $[1,0,0,1]$, with identical $M$/ker/$d_0$ and
  byte-identical σ body upstream (caller $Bmat$ the sole
  σ-relevant change), basis/test-row/exporter artefacts
  ruled out. Standing caveats unchanged: GRH-conditional
  ambient (certifyMode=0, clgp order 2) and B2a/S1a
  pairing identification. Quote $t9$ only whole as in
  the ~02:10 delta; kerDim $4\le$ threshold 6 unaffected;
  halving/cond2 stays blocked off this export — routes
  are enlarge $\Gamma$ by a class with δ-image
  $(1,0,1,1)$, or Coleman true-Ann for $t9$. Closes
  neither $t9$ nor H2. $t11$ full-basis v3 Selmer export
  landed modulo GRH — RESULT rank=22 kerDim=4
  threshold=8 slack=4 kerDimUpper=4 gate=PASS_threshold
  Md0ok=1 kerEqD0=0 certOk=1 certifyMode=0
  certifyResult=0 sigma_rank=23/23 cond1=1 g0ok=1
  isoUsed=0 depUsed=0 clgp=[1, [], []], EXIT:0
  (`drafts/pari_20261220_t11_selmer_v3.log`,
  `drafts/t11_selmer_fast_v3.json`), verifier PASS
  (0 errors, 2 warnings: GRH-conditional class/units,
  6 quadpair + 2 divpoly exporter-asserted),
  VERIFY_EXIT:0 (`drafts/t11_v3_verify.log`; sigmaCols=4
  =kerDim, ambientDim=26 rank(M)=22) — so $t11$ σ/cond1
  is quotable at full basis $s=4=\mathrm{kerDim}$,
  **GRH-conditional only** (certifyMode=0, certify
  skipped/owed), never unconditional. Halving v6
  toy/calib then passed — RESULT stoll_q_toy $t=11$
  $s=4$ mu1_zero=1 mu_minus_z_sigmaD0=1 newton_e=21
  newton_f=1 pass=1, EXIT:0
  (`drafts/halving_t11_toy_v6_20261220.log`); RESULT
  stoll_q_calibration $t=11$ $s=4$ y0=4 calib=1 $N=150$,
  EXIT:0 (`drafts/halving_t11_calib_v6_20261220.log`) —
  preflight kerSigmaDim=0, rankSigma=4, reps
  $4,8,\dots,32$ ($y\equiv0\pmod4$ disk-pin).
  Diagnostic tree at $N=2100$ then **guard-refused
  EXIT:4, no RESULT and no $t11$ cond2 claim**
  (`drafts/halving_t11_diag_v6_n2100_20261220.log`,
  GRH-conditional, no-PASS-claim): FAIL halve rep=16
  depth=1 path=root/D0, deg_a=10, min_abs_prec=1104,
  loss_from_N=996; no minimal monic $w$ in deg 0..10
  produced a verified half — deg_w=0..8 inconsistent
  rows, deg_w=9/10 PrecisionExhausted (deg_w=10
  leading-coefficient abs_prec=27 $<T=52$, implied
  hidden loss $2100-27=2073$ vs budget 2048; NODE max
  loss 1464 at rep=32 depth=1). Per
  `drafts/t11_halving_diag_pricing.md` §4 this is
  precision exhaustion / guard working, **never a
  cond2 failure**: stop, reprice from per-depth
  increments + remaining tree, one escalation rung
  max before any second diag, no automatic rerun,
  +60 ladder, or widened tolerance/trust floor.
  Production pricing/row, identification/wiring and
  GRH removal still owed. Closes neither $t11$ nor H2.
  **Dated delta 2026-12-20 ~02:30 PST** (STATUS
  fold-in owed): $t12$ full-basis v3 Selmer export
  landed modulo GRH — RESULT rank=32 kerDim=7
  threshold=9 slack=2 kerDimUpper=7
  gate=PASS_threshold Md0ok=1 kerEqD0=0 certOk=1
  certifyMode=0 certifyResult=0 sigma_rank=25/25
  cond1=1 g0ok=1 isoUsed=0 depUsed=0 clgp=[1, [], []],
  EXIT:0 (`drafts/pari_20261220_t12_selmer_v3.log`,
  `drafts/t12_selmer_fast_v3.json`), verifier PASS
  (0 errors, 3 warnings: GRH-conditional class/units,
  fieldDisc cofactor, 6 quadpair + 5 divpoly
  exporter-asserted), VERIFY_EXIT:0
  (`drafts/t12_v3_verify.log`; sigmaCols=7=kerDim,
  ambientDim=39 rank(M)=32, kerSigmaDim=0) — so $t12$
  σ/cond1 is quotable at full basis
  $s=7=\mathrm{kerDim}$, **GRH-conditional only**
  (certifyMode=0, certify skipped/owed), never
  unconditional. (A first launch attempt was
  SIGTERM-truncated mid-run with no RESULT line,
  `drafts/pari_20261220_t12_selmer_v3_sigterm.log` —
  launch interruption, not a gate verdict, superseded
  by the PASS above.) No $t12$ halving toy/calib/diag/
  production row yet: cond2 pricing/row,
  identification/wiring and GRH removal still owed.
  Closes neither $t12$ nor H2.
  **Dated delta 2026-12-20 ~02:30–02:34 PST** (STATUS
  fold-in owed): the one-rung $t11$ diagnostic escalation
  priced in `drafts/t11_diag_reprice.md` ran at $N=4200$
  (cap 1800s, gp-timeout 600, GRH-conditional) and
  **guard-refused EXIT:4 a second time, no RESULT, no
  export, and no $t11$ cond2 claim**
  (`drafts/halving_t11_diag_v6_n4200_20261220.log`;
  `drafts/stoll_q_t11_diag_v6_n4200_export.json` absent).
  Progress is real but diagnostic-only: the $N=2100$
  failing node (rep=16, depth=1, path=root/D0) now
  halves and double-backs, at NODE loss 3570 (the tree
  NODE max), and failure moved to rep=32, depth=1,
  path=root/D0, deg_a=10, min_abs_prec=2735,
  loss_from_N=1465. No minimal monic $w$ in deg 0..10
  produced a verified half: deg_w=0..8 inconsistent
  rows, deg_w=9 PrecisionExhausted (embedded loss 1530,
  excluded as the deg_w$<g$ near-miss trap), deg_w=10
  PrecisionExhausted with leading-coefficient
  abs_prec=6 $<T=52$. Hidden loss by the reprice §2 rule
  is therefore $\max(3570,\,4200-6)=4194$, again
  **saturated** against budget $4200-52=4148$ — a lower
  bound, not a measured Lmax. This is precision
  exhaustion / guard working, **never a cond2 failure**
  (failing pairing vector 0, class divisible), and it
  falsifies the reprice forecast/headroom (censoring
  excess beyond the priced 718 bits, or worse remaining-
  tree conditioning). Per that sheet's stop rule: **no
  automatic ladder, +60 rung, second escalation, widened
  tolerance/trust floor, or production pricing off this
  diag** — next $t11$ halving step needs a new main/Jason
  decision. $t11$ σ/cond1 remains quotable only whole as
  full-basis v3, $s=4=\mathrm{kerDim}$, GRH-conditional;
  identification/wiring and GRH removal still owed.
  Closes neither $t11$ nor H2.
  **Dated delta 2026-12-20 ~02:34–02:40 PST** (STATUS
  fold-in owed): $t14$ full-basis v3 Selmer export
  landed modulo GRH — RESULT rank=41 kerDim=6
  threshold=11 slack=5 kerDimUpper=6
  gate=PASS_threshold Md0ok=1 kerEqD0=0 certOk=1
  certifyMode=0 certifyResult=0 sigma_rank=29/29
  cond1=1 g0ok=1 isoUsed=0 depUsed=0 clgp=[1, [], []],
  EXIT:0 (`drafts/pari_20261220_t14_selmer_v3.log`,
  `drafts/t14_selmer_fast_v3.json`), verifier PASS
  (0 errors, 3 warnings: GRH-conditional class/units,
  fieldDisc cofactor, 7 quadpair + 7 divpoly
  exporter-asserted), VERIFY_EXIT:0
  (`drafts/t14_v3_verify.log`; sigmaCols=6=kerDim,
  ambientDim=47 rank(M)=41, kerSigmaDim=0,
  minimalS size 41 rank 35) — so $t14$ σ/cond1 is
  quotable at full basis $s=6=\mathrm{kerDim}$,
  **GRH-conditional only** (certifyMode=0, certify
  skipped/owed), never unconditional. This clears
  Gate A of the halving pricing sheet
  (`drafts/t14_halving_diag_pricing.md`, written while
  the v3 run was in flight: toy/calib $N=180$, then
  one diagnostic tree $N=8000$, stability pair
  8000/8010, cap 1800s, gp-timeout 600), but Gate B
  still blocks any run: the $t11$ veto has fired
  ($N=4200$ second saturated EXIT:4, dated delta
  above), so **no $t14$ halving toy/calib/diag/
  production row may run at any $N$** until that stop
  is lifted by a documented main/Jason decision; a
  diag would in any case be pricing data only, never
  a cond2 PASS claim. Identification/wiring and GRH
  removal still owed. Closes neither $t14$ nor H2.
  **Dated delta 2026-12-20 ~02:40–02:48 PST** (STATUS
  fold-in owed): $t15$ full-basis v3 Selmer export
  landed modulo GRH — RESULT rank=33 kerDim=5
  threshold=12 slack=7 kerDimUpper=5
  gate=PASS_threshold Md0ok=1 kerEqD0=0 certOk=1
  certifyMode=0 certifyResult=0 sigma_rank=31/31
  cond1=1 g0ok=1 isoUsed=0 depUsed=0 clgp=[1, [], []],
  EXIT:0 (`drafts/pari_20261220_t15_selmer_v3.log`,
  `drafts/t15_selmer_fast_v3.json`), verifier PASS
  (0 errors, 3 warnings: GRH-conditional class/units,
  fieldDisc cofactor, 6 quadpair + 6 divpoly
  exporter-asserted), VERIFY_EXIT:0
  (`drafts/t15_v3_verify.log`; sigmaCols=5=kerDim,
  ambientDim=38 rank(M)=33, kerSigmaDim=0,
  minimalS=null) — so $t15$ σ/cond1 is quotable at
  full basis $s=5=\mathrm{kerDim}$, **GRH-conditional
  only** (certifyMode=0, certify skipped/owed), never
  unconditional. This clears the cond1 half of Gate A
  of the halving pricing sheet
  (`drafts/t15_halving_diag_pricing.md`, written while
  the v3 run was in flight: toy/calib $N=190$, then
  one diagnostic tree $N=9000$, stability pair
  9000/9010, cap 1800s, gp-timeout 600), with
  isoUsed=0 satisfying its norm-audit iso gate
  (landing-note discharge still to be recorded), but
  Gates B/C still block any run: the $t11$ veto has
  fired ($N=4200$ second saturated EXIT:4, dated
  delta above) and $t12/t14$ diag repricing precedes
  $t15$ in rollout order, so **no $t15$ halving
  toy/calib/diag/production row may run at any $N$**
  until that stop is lifted by a documented
  main/Jason decision; a diag would in any case be
  pricing data only, never a cond2 PASS claim.
  Identification/wiring and GRH removal still owed.
  Closes neither $t15$ nor H2.
  **Dated delta 2026-12-20 ~02:48–03:02 PST** (STATUS
  fold-in owed): $t16$ full-basis v3 Selmer export
  landed modulo GRH+iso — RESULT rank=53 kerDim=3
  threshold=13 slack=10 kerDimUpper=5
  gate=PASS_threshold_iso_upper Md0ok=1 kerEqD0=0
  certOk=1 certifyMode=0 certifyResult=0
  sigma_rank=33/33 cond1=1 g0ok=1 isoUsed=2 depUsed=0
  clgp=[1, [], []], EXIT:0
  (`drafts/pari_20261220_t16_selmer_v3.log`,
  `drafts/t16_selmer_fast_v3.json`), verifier PASS
  (0 errors, 4 warnings: GRH-conditional class/units,
  fieldDisc cofactor, 9 quadpair + 10 divpoly
  exporter-asserted, 2 iso witnesses ALGEBRAIC-B2a),
  VERIFY_EXIT:0 (`drafts/t16_v3_verify.log`;
  sigmaCols=3=kerDim, ambientDim=56 rank(M)=53,
  kerSigmaDim=0, minimalS size 48 rank 45) — quotable
  only whole: **$t16$ v3 cond1=1 at $s=3=\mathrm{kerDim}$,
  GRH-conditional ambient (certifyMode=0, certify
  skipped/owed) plus isoUsed=2 at $v=2$ (true span
  13/15), so kerDimUpper=5 and honest slack $13-5=8$**;
  never bare kerDim=3 at exactness strength, never
  unconditional, and cond1 here is measured on the
  with-iso kernel — it does not transfer if iso
  discharge (true-row replacement, Route A preferred,
  or written B2a acceptance, Route C) changes the ker
  basis ($s$ can land in $[3,5]$ on re-export), where
  cond1 must be re-earned. Halving is priced
  (`drafts/t16_halving_diag_pricing.md`: toy/calib
  $N=200$, then one diagnostic tree $N=10000$,
  stability pair 10000/10010, cap 1800s,
  gp-timeout 600) but **NO-GO three ways**: the iso
  star is undischarged, cond1 must be re-earned on
  the discharged export, and the $t11$ veto has fired
  ($N=4200$ second saturated EXIT:4, dated delta
  above) with $t12/t14/t15$ diag repricing ahead of
  $t16$ in rollout order, so **no $t16$ halving
  toy/calib/diag/production row may run at any $N$**
  until the iso star is discharged and that stop is
  lifted by a documented main/Jason decision; a diag
  would in any case be pricing data only, never a
  cond2 PASS claim. Identification/wiring and GRH
  removal still owed. Closes neither $t16$ nor H2.
  **Dated delta 2026-12-20 ~03:08 PST** (STATUS
  fold-in owed): estimate re-judge 8 supersedes
  re-judge 7 above — **~80% unconditional /
  ~53% LTS-submittable** (judgement, not measured).
  **Dated delta 2026-12-20 ~03:16–03:17 PST**
  (STATUS fold-in owed; supersedes the $t17$
  retry2-running/no-RESULT state): $t17$
  full-basis v3 Selmer export landed modulo
  GRH+iso — RESULT rank=26 kerDim=5 threshold=14
  slack=9 kerDimUpper=7
  gate=PASS_threshold_iso_upper Md0ok=1 kerEqD0=0
  certOk=1 certifyMode=0 certifyResult=0
  sigma_rank=35/35 cond1=1 g0ok=1 isoUsed=2 depUsed=0
  clgp=[1, [], []], EXIT:0
  (`drafts/pari_20261220_t17_selmer_v3_retry2.log`,
  `drafts/t17_selmer_fast_v3.json`), verifier PASS
  (0 errors, 4 warnings: GRH-conditional class/units,
  fieldDisc cofactor, 5 quadpair + 7 divpoly
  exporter-asserted, 2 iso witnesses ALGEBRAIC-B2a),
  VERIFY_EXIT:0 (`drafts/t17_v3_verify.log`;
  sigmaCols=5=kerDim, $s=5$, ambientDim=31
  rank(M)=26, kerSigmaDim=0, minimalS size 28
  rank 23) — quotable only whole: **$t17$ v3
  cond1=1 at $s=5=\mathrm{kerDim}$,
  GRH-conditional ambient (certifyMode=0, certify
  skipped/owed) plus isoUsed=2, so kerDimUpper=7
  and honest slack $14-7=7$**; never bare kerDim=5
  at exactness strength, never unconditional, and
  cond1 here is measured on the with-iso kernel —
  it does not transfer if iso discharge changes
  the ker basis ($s$ can land in $[5,7]$ on
  re-export), where cond1 must be re-earned. No
  $t17$ halving/cond2 row yet; identification/
  wiring and GRH removal still owed. $t18$ v3
  export is **running** (START 2026-12-20T11:17:09Z,
  cap1800, $s=11$, cond1 unmeasured,
  `drafts/pari_20261220_t18_selmer_v3.log`) with
  **no RESULT yet**: no $t18$ cond1, export,
  cond2, or closure claim may be quoted from it
  until a RESULT/verifier pair lands. Closes
  neither $t17$, $t18$, nor H2.
  **Dated delta 2026-12-20 ~03:41–03:42 PST**
  (STATUS fold-in owed; supersedes the $t18$
  running/no-RESULT state above): $t18$
  full-basis v3 Selmer export landed modulo GRH —
  RESULT rank=37 kerDim=11 threshold=15 slack=4
  kerDimUpper=11 gate=PASS_threshold Md0ok=1
  kerEqD0=0 certOk=1 certifyMode=0
  certifyResult=0 sigma_rank=37/37 cond1=1 g0ok=1
  isoUsed=0 depUsed=0 clgp=[1, [], []], EXIT:0
  (`drafts/pari_20261220_t18_selmer_v3.log`,
  `drafts/t18_selmer_fast_v3.json`), verifier PASS
  (0 errors, 3 warnings: GRH-conditional
  class/units, fieldDisc cofactor, 6 quadpair +
  9 divpoly exporter-asserted), VERIFY_EXIT:0
  (`drafts/t18_v3_verify.log`; sigmaCols=11=kerDim,
  $s=11$, ambientDim=48 rank(M)=37,
  kerSigmaDim=0) — quotable only whole: **$t18$ v3
  cond1=1 at $s=11=\mathrm{kerDim}$, isoUsed=0,
  kerDimUpper=11, slack 4, GRH-conditional ambient
  (certifyMode=0, certify skipped/owed), verifier
  PASS 0/3**; never unconditional. This discharges
  the residual $s=11$ cond1 hazard (cond1 now
  measured on every full-basis curve, $t9$ cond1=0
  the sole failure); no $t18$ halving/cond2 row yet,
  identification/wiring and GRH removal still owed.
  Halving v7 gates: gate-1 self-test PASS 17/17,
  EXIT:0 (`drafts/halving_v7_selftest_20261220.log`,
  RESULT self_test groups=17 pass=17
  halve=stoll-5.1-c4-cert-v7 gp=not-run
  synthetic_oracles=labelled); $t6$ v7 toy PASS
  ($s=3$, mu1_zero=1, newton_e=11, EXIT:0,
  `drafts/halving_t6_toy_v7_20261220.log`) and
  calib PASS (y0=4, calib=1, $N=100$, EXIT:0,
  `drafts/halving_t6_calib_v7_20261220.log`) — but
  the $t6$ v7 prod regression at the v6-priced
  $N=610$ **guard-refused EXIT:4, no RESULT, no
  export, and no v7 cond2 claim**
  (`drafts/halving_t6_prod_v7_n610_20261220.log`):
  FAIL stage=halve rep=4 depth=0 path=root
  deg_a=2 min_abs_prec=609 loss_from_N=1 —
  halve_fn must return (half, HalfCert), got an
  un-unpackable Mumford object; an uncertified
  half is never accepted. This is a v7
  halve-cert interface failure at the first tree
  halve (precision essentially intact, loss 1),
  **never a cond2 failure** and no evidence
  against the v6 $t6$ prod row ($N=610/620$,
  verifier ok=1, dated delta above), which
  remains the quoted row; v7 is not authorised
  for production until the halve return/cert
  plumbing is fixed and the gate sequence
  re-run — no automatic retry, $N$ bump, or
  tolerance widening off this log. Closes neither
  $t18$, $t6$ (again), nor H2.
  **Dated delta 2026-12-20 ~03:43–03:45 PST**
  (STATUS fold-in owed; supersedes the v7
  not-production-authorised state above): the
  halve-cert return plumbing was fixed and the
  gate sequence re-run — gate-1 self-test re-PASS
  17/17, EXIT:0
  (`drafts/halving_v7_selftest_fix_20261220.log`);
  $t6$ v7 prod-$N$ regression retry landed —
  RESULT stoll_q $t=6$ $s=3$ cond2=1
  tag=q_computed depth=4 $|Y|=4$ $N=610/620$
  stable=1 constancy=mod4 calib=1 GRH=unknown
  isoUsed=0, EXIT:0
  (`drafts/halving_t6_prod_v7_n610_retry_20261220.log`,
  `drafts/stoll_q_t6_v7_regression_export.json`);
  $t8$ v7 prod-$N$ regression landed — RESULT
  stoll_q $t=8$ $s=3$ cond2=1 tag=q_computed
  depth=4 $|Y|=4$ $N=1280/1290$ stable=1
  constancy=mod4 calib=1 GRH=unknown isoUsed=0,
  EXIT:0 (`drafts/halving_t8_prod_v7_n1280_20261220.log`,
  `drafts/stoll_q_t8_v7_regression_export.json`).
  Both regression exports carry acceptance
  overall=true and $Y$/σ **identical** to the
  quoted v6 prod exports at the same $N$ pairs
  (checked field-wise against
  `drafts/stoll_q_t6_export.json` /
  `drafts/stoll_q_t8_export.json`): v7 reproduces
  the v6 cond2=1 rows with certified halves
  (Stoll 5.1 hypothesis certificate, no Cantor
  double in acceptance). Quotable only whole:
  **v7 $t6/t8$ regression PASS, cond2=1 at
  $N=610/620$ / $1280/1290$, GRH=unknown driver
  tag (curves certified, bnfcertify=1 above),
  isoUsed=0** — but no independent Q-verifier
  ok=1 log for the v7 exports has landed yet, so
  the v6 rows remain the quoted production rows
  until that verifier pass is recorded; this is a
  regression reproduction, not a new cond2 row,
  and closes neither $t6$, $t8$, nor H2.
  Identification/wiring gates unchanged.
  **Dated delta 2026-12-20 ~03:47–03:55 PST**
  (STATUS fold-in owed; supersedes the $t11$
  no-RESULT/no-export/stop state above for this
  one authorised diag only): $t11$ v7 toy/calib
  passed — RESULT stoll_q_toy $t=11$ $s=4$
  mu1_zero=1 mu_minus_z_sigmaD0=1 newton_e=21
  pass=1, EXIT:0
  (`drafts/halving_t11_toy_v7_20261220.log`);
  RESULT stoll_q_calibration $t=11$ $s=4$ y0=4
  calib=1 $N=150$, EXIT:0
  (`drafts/halving_t11_calib_v7_20261220.log`) —
  then the single v7 diagnostic tree priced in
  `drafts/t11_v7_diag_decision.md` landed —
  RESULT stoll_q $t=11$ $s=4$ cond2=1
  tag=q_computed depth=4 $|Y|=4$ $N=4200/4210$
  stable=1 constancy=mod4 calib=1 GRH=1
  isoUsed=0, EXIT:0
  (`drafts/halving_t11_diag_v7_n4200_20261220.log`,
  `drafts/stoll_q_t11_diag_v7_n4200_export.json`;
  driver sha256 `5aacec3d…a7f9f9`, Selmer input
  `dc21cc7a…bc28` in START headers). Measured
  loss maxima (NODE lines): pairing 3958
  (rep=32, depth=4, root/D0/D0/D0/D0, coset D0),
  halve/half-cert 3919 (rep=32, depth=3); 30
  cert-verify nodes, residual_min_abs_prec
  $\ge259>T=52$, witness_min_abs_prec $\ge394$ —
  the v6 saturated hidden loss 4194 is thus
  replaced by a measured tree that fits the
  $N=4200$ budget 4148, with only
  $4148-3958=190$ bits of headroom at the deepest
  pairing node. Quotable only whole, and only as
  pricing data: **$t11$ v7 diag cond2=1 at
  $N=4200/4210$, depth=4, GRH-conditional
  (GRH=1), isoUsed=0, diag-labelled forever** —
  it is **not** a production row and not a
  quotable cond2 claim: the independent
  Q-verifier returned ok=0, VERIFY_EXIT:1
  (`drafts/stoll_q_t11_diag_v7_verify.log`;
  RESULT rankSigma=4 cond2=1 claimed=1
  excluded=0 consistent=0 ok=0; 30 FAILs, nodes
  16–45 non-root not doubling-verified), the
  same v7 cert-vs-doubling verifier gap already
  on record for the $t6/t8$ (and $t10$) v7
  exports — halve acceptance is in-driver
  Stoll 5.1 certificate only, cert witnesses not
  independently recomputed. No $t11$ prod row
  may be auto-queued off this diag: prod $N$
  must be repriced from the loss table above
  (gate-4 formula, decision sheet §2/§4) and
  authorised by a new main/Jason decision, and
  downstream $t12/t14/t15$ diag repricing now
  proceeds from measured $t11$ losses rather
  than the frozen veto — each still needs its
  own documented go. $t11$ σ/cond1 remains
  full-basis v3 $s=4=\mathrm{kerDim}$,
  GRH-conditional; identification/wiring and
  GRH removal still owed. Closes neither $t11$
  nor H2. **Verifier delta 2026-12-20 ~03:59
  PST** (supersedes the ok=0 sentence above,
  nothing else): `drafts/stoll_q_verifier.py`
  now accepts the v7 HalfCert shape on non-root
  nodes — doubling_verified=false,
  half_verified/halfVerified=true,
  half_verification in {stoll51-cert-v1,
  squarefree-only, identity}, integer
  cert_residual_min_abs_prec $\ge T=2e+10=52$
  ($e=2t-1=21$, $T$ recomputed from $t$, node
  and header trust floors must echo it;
  doubling+cert together and cert-on-root fail)
  — self-test PASS, failures=0
  (`drafts/stoll_q_verifier_selftest_v7_verify2.log`).
  Re-running it on the **unchanged** diag export
  (sha256 `cf035121…d1541`, identical in both
  verify logs) gives RESULT stoll_q_verifier
  $t=11$ $s=4$ rankSigma=4 cond2=1 claimed=1
  excluded=0 consistent=1 **ok=1**,
  VERIFY_EXIT:0
  (`drafts/stoll_q_t11_diag_v7_verify2.log`).
  Quotable only whole: **$t11$ v7 diag
  $N=4200/4210$ cond2=1, depth=4, GRH=1,
  isoUsed=0, diag-labelled, Q-verifier ok=1 on
  the HalfCert shape** — the verifier checks
  shape/provenance and recomputes
  $Y\cap\mathrm{colspace}(\sigma)$ and the
  residual floor, but full cert witnesses are
  not exported and residuals/halving arithmetic
  are not recomputed (S1b label stands). Still
  **not** a production row: prod $N$ repricing
  from the measured losses + a new main/Jason
  authorisation, identification/wiring, and
  GRH removal all still owed. Closes neither
  $t11$ nor H2. **Dated delta 2026-12-20
  ~03:59–04:08 PST** (STATUS fold-in owed;
  supersedes the $t12$ no-halving-row state
  above only as to attempt status): $t12$ v7
  toy/calib passed — RESULT stoll_q_toy $t=12$
  $s=7$ mu1_zero=1 mu_minus_z_sigmaD0=1
  newton_e=23 pass=1, EXIT:0
  (`drafts/halving_t12_toy_v7_20261220.log`);
  RESULT stoll_q_calibration $t=12$ $s=7$ y0=4
  calib=1 $N=160$, EXIT:0
  (`drafts/halving_t12_calib_v7_20261220.log`) —
  then the diag tree $N=5700$ (START
  2026-12-20T11:59:48Z, GRH-conditional,
  diag-not-prod) **died with no RESULT and no
  EXIT line**: last write 12:06:38Z, process
  absent at 12:07Z, cause parent-run-end or
  unknown, partial depth-1 loss max seen 674
  (`drafts/halving_t12_diag_v7_n5700_20261220.log`;
  death recorded in the retry header, not
  inferred from silence alone). **Retry1**
  launched 12:07:55Z (~04:07 PST,
  `drafts/halving_t12_diag_v7_n5700_retry1_20261220.log`,
  cap1800, gp-timeout600, memGate PASS at
  avail=339Mi) and was in flight, depth-0
  pairing/halving only, at that check — no
  RESULT/EXIT yet. **Dated delta 2026-12-20
  ~04:10–04:12 PST** (STATUS fold-in owed;
  supersedes the retry1-in-flight state above
  only as to attempt status): retry1 also
  **died with no RESULT and no EXIT line**
  (pid 858373, last write 12:10:29Z, death
  recorded in the retry2 header); detached
  runs have now died twice at parent run end
  (attempt 1 pid 857206, retry1 pid 858373).
  **Retry2** launched 12:11:32Z (~04:11 PST,
  `drafts/halving_t12_diag_v7_n5700_retry2_20261220.log`,
  IN-RUN main-held, GRH-conditional,
  diag-not-prod, cap1800, gp-timeout600) and
  was in flight, depth-0 pairing/halving
  only, at last check (~12:12Z) — no
  RESULT/EXIT yet. Quotable only whole:
  **$t12$ diag $N=5700$ attempts 1 and retry1
  void (no-RESULT deaths), retry2 in-run in
  flight, GRH-conditional, diag-labelled** —
  no $t12$ cond2 claim, no production row, and the
  partial loss 674 is not a measured tree
  maximum. $t12$ σ/cond1 remains full-basis v3
  $s=7=\mathrm{kerDim}$, GRH-conditional;
  identification/wiring and GRH removal still
  owed. Closes neither $t12$ nor H2. **Dated
  delta 2026-12-20 ~04:29–04:31 PST** (STATUS
  fold-in owed; supersedes the retry2-in-flight
  state above only as to attempt status):
  **retry2 also died with no RESULT and no EXIT
  line** — killed by a runtime restart ~12:29Z
  mid-stability-tree at depth 1, last write
  12:28:53Z, 250 lines / 241 NODE lines, tail
  `stage=halve rep=32 depth=1 path=root/D0
  role=input` (death and cause recorded in the
  retry3 header, not inferred from silence
  alone). Its first tree reached depth 4 with
  loss_max_seen 1896 — **partial/censored, not
  an Lmax**, never quotable as a measured tree
  maximum, and no $t12$ export exists
  (`drafts/stoll_q_t12*` absent at check).
  **Retry3** launched 12:29:53Z (~04:29 PST,
  `drafts/halving_t12_diag_v7_n5700_retry3_20261220.log`,
  IN-RUN main-held, GRH-conditional,
  diag-not-prod, cap1800, gp-timeout600, same
  driver/Hilbert/Selmer shas and preflight
  $s=7=\mathrm{kerDim}$, $T=56$,
  reps=[4,8,12,16,20,24,28,32],
  loss_budget=5644; launch avail 1.9Gi, swap
  0B/1.0Gi) and was in flight, depth-0
  pairing/halving only (31 lines), at last
  check 12:30:42Z — no RESULT/EXIT yet.
  Quotable only whole: **$t12$ diag $N=5700$
  attempt 1, retry1 and retry2 all void
  (no-RESULT deaths), retry3 in-run in flight,
  GRH-conditional, diag-labelled** — no $t12$
  cond2 claim, no production row. $t12$
  σ/cond1 remains full-basis v3
  $s=7=\mathrm{kerDim}$, GRH-conditional;
  identification/wiring and GRH removal still
  owed. Closes neither $t12$ nor H2. **Dated
  delta 2026-12-20 ~04:29–04:49 PST** (STATUS
  fold-in owed; supersedes the retry3-in-flight
  state above): retry3 landed — RESULT stoll_q
  $t=12$ $s=7$ cond2=1 tag=q_computed depth=4
  $|Y|=4$ $N=5700/5710$ stable=1 constancy=mod4
  calib=1 GRH=1 isoUsed=0, EXIT:0
  (`drafts/halving_t12_diag_v7_n5700_retry3_20261220.log`,
  `drafts/stoll_q_t12_diag_v7_n5700_retry3_export.json`
  sha256 `5c8cf91c…ef992`), max NODE loss 1896
  (rep=32, depth=4, root/D0/D0/D0/D0, coset D0)
  vs budget 5644; independent Q-verifier
  rankSigma=7 cond2=1 claimed=1 excluded=0
  consistent=1 ok=1, VERIFY_EXIT:0
  (`drafts/stoll_q_t12_diag_v7_n5700_retry3_verify.log`).
  Quotable only whole: **$t12$ v7 diag
  $N=5700/5710$ cond2=1, depth=4, GRH=1,
  isoUsed=0, diag-labelled, Q-verifier ok=1 on
  the HalfCert shape** (witnesses not
  recomputed, S1b stands) — pricing data only,
  **not** a production row or quotable prod
  cond2 claim; prod repricing/authorisation,
  identification/wiring and GRH removal still
  owed. Closes neither $t12$ nor H2. **Dated
  delta 2026-12-20 ~04:54–05:00 PST** (STATUS
  fold-in owed; supersedes the diag-only state
  above only as to run status, **claim held**):
  the $t12$ v7 prod run landed — RESULT stoll_q
  $t=12$ $s=7$ cond2=1 tag=q_computed depth=4
  $|Y|=4$ $N=1970/1980$ stable=1 constancy=mod4
  calib=1 GRH=1 isoUsed=0, EXIT:0
  (`drafts/halving_t12_prod_v7_n1970_20261220.log`,
  `drafts/stoll_q_t12_export.json` sha256
  `ea180a41…0f1`); LOSSCHECK per-depth
  {0:115, 1:873, 2:1460, 3:1869, 4:1889},
  Lmax=1889, cert_nodes=30, cert_min=100;
  REPRO depth=4/4 $Y$ equal to the diag export,
  acceptance overall=True, excluded=[];
  independent Q-verifier rankSigma=7 cond2=1
  claimed=1 excluded=0 consistent=1 ok=1,
  VERIFY_EXIT:0
  (`drafts/stoll_q_t12_prod_v7_verify_20261220.log`).
  **Held, not quotable as a prod cond2 claim
  yet**: prod per-depth losses sit uniformly
  below diag {0:116, 1:875, 2:1464, 3:1876,
  4:1896}, so the exact-loss gate in
  `drafts/t12_prod_queue_exact.md` §3.2 is NOT
  met as written; prod claim wording is held
  pending swarm41 reconciliation
  (benign-direction shift vs precision-story
  break), and no $t14$ launch until reconciled.
  GRH=1 throughout; identification/wiring and
  GRH removal still owed. Closes neither $t12$
  nor H2. **Dated delta 2026-12-20
  ~05:08–05:56 PST** (STATUS top fold swarm42
  2/10; supersedes the $t14$ NO-GO/no-halving-row
  state in the ~02:34–02:40 PST delta above only
  as to run status): $t14$ v7 toy $N=180$ EXIT:0
  (pass=1, `drafts/halving_t14_toy_v7_20261220.log`)
  and calib $N=180$ EXIT:0 (calib=1,
  `drafts/halving_t14_calib_v7_20261220.log`), both
  $s=6=\mathrm{kerDim}$, rankSigma=6,
  GRH-conditional, diag-not-prod. Diag attempt1
  $N=6680$ cap1800 EXIT:124
  (`drafts/halving_t14_diag_v7_n6680_20261220.log`):
  first tree complete to depth4 rep32, max
  loss_from_N=2432 seen, second stability tree
  died depth1 rep8, **no RESULT/export, loss
  censored formally, claim none** (main NOTE
  13:40Z; $N=6680$ overshot ~2.6x vs the
  first-tree 2432). Diag retry1 repriced
  $N=2800=\mathrm{ceil10}(64+2432+304\ \mathrm{headroom})$,
  cap1800 gp-timeout600, START 13:40:37Z, landed:
  RESULT stoll_q $t=14$ $s=6$ cond2=1
  tag=q_computed depth=4 $|Y|=4$ $N=2800/2810$
  stable=1 constancy=mod4 calib=1 GRH=1
  isoUsed=0, EXIT:0
  (`drafts/halving_t14_diag_v7_n2800_retry1_20261220.log`,
  export `drafts/stoll_q_t14_diag_v7_n2800_retry1_export.json`
  sha256 `5860c636…c98`); LOSSCHECK per-depth
  {0:134, 1:1118, 2:1892, 3:2421, 4:2426},
  Lmax=2426, prod $N_p=\mathrm{ceil10}(64+2426+15)=2510$;
  independent Q-verifier rankSigma=6 cond2=1
  claimed=1 excluded=0 consistent=1 ok=1,
  VERIFY_EXIT:0
  (`drafts/stoll_q_t14_diag_v7_n2800_retry1_verify.log`).
  Quotable only whole: **$t14$ diag-only
  GRH-conditional — verifier ok=1 does not mint
  a $t14$ prod cond2 row/PASS, never bare
  cond2=1, and closes neither $t14$, Branch A,
  nor H2**. Prod attempt1 $N=2510$ cap1800
  gp-timeout600, START 13:52:46Z, **died with no
  EXIT** (`drafts/halving_t14_prod_v7_n2510_20261220.log`:
  log stopped 13:53:20Z mid depth0 rep4 halve, no
  RESULT/export, no process at 13:54Z check;
  restart/parent-run death, main NOTE 13:56Z) —
  no RESULT/EXIT quotable, not evidence for or
  against cond2, prod claim none, caps not
  extended. Prod retry1 same $N=2510$/caps,
  main-held foreground, START 13:56:41Z
  (`drafts/halving_t14_prod_v7_n2510_retry1_20261220.log`;
  loss gate: benign tolerance
  Lmax_prod$\le$Lmax_diag$+15$, minprec$\ge64$,
  $Y$ equal; Stage1-not-trueAnn) was in-run at
  the STATUS fold — no prod RESULT/EXIT/verifier
  row yet, **no $t14$ prod claim until it lands**.
  Identification/wiring and GRH removal still
  owed. Closes neither $t14$ nor H2.
  **Dated delta 2026-12-20 ~05:56–06:08 PST**
  (STATUS fold-in owed; supersedes the prod
  retry1 in-run/no-claim state above): $t14$
  prod retry1 same $N=2510$/caps landed —
  RESULT stoll_q $t=14$ $s=6$ cond2=1
  tag=q_computed depth=4 $|Y|=4$ $N=2510/2520$
  stable=1 constancy=mod4 calib=1 GRH=1
  isoUsed=0, EXIT:0, wall ~681s
  (`drafts/halving_t14_prod_v7_n2510_retry1_20261220.log`,
  export `drafts/stoll_q_t14_export.json`
  sha256 `44ae5462…1362`; diag $N=2800/2810$,
  Lmax=2426 kept diag-labelled provenance, not
  a second prod row; prod attempt1 death above
  unchanged, no claim from it), verifier
  rankSigma=6 cond2=1 claimed=1 excluded=0
  consistent=1 ok=1, VERIFY_EXIT:0
  (`drafts/stoll_q_t14_prod_v7_verify_20261220.log`).
  Loss gate met as written (benign tolerance):
  per-depth {0:134, 1:1117, 2:1891, 3:2420,
  4:2425}, Lmax_prod=2425 $\le$ Lmax_diag$+15$
  (2426), minprec=95 $\ge64$, $Y$ equal to
  diag, acceptance overall true, excluded=[].
  Quotable only whole: **$t14$ prod cond2=1,
  $N=2510/2520$, depth=4, GRH=1
  (GRH-conditional ambient, full-basis v3
  $s=6=\mathrm{kerDim}$, certifyMode=0),
  isoUsed=0, Q-verifier ok=1,
  Stage1-not-trueAnn**; never bare cond2=1,
  never unconditional. Finite-layer
  identification/wiring (incl. bridge
  extension) and GRH removal still owed;
  closes neither $t14$ nor H2. Next slot per
  main NOTE: $t15$ diag repriced $N=3460$
  (`drafts/next_slots_after_t14diag.md`) — a
  queue note, not a $t15$ row or claim.
  **Dated delta 2026-12-20 ~06:12–06:23 PST**
  (STATUS fold-in owed; supersedes the $t15$
  NO-GO/no-halving-row state in the
  ~02:40–02:48 PST delta above only as to run
  status): $t15$ v7 diag attempt1 $N=3460$
  cap1800 gp-timeout600, START 14:12:55Z,
  **died with no RESULT/no EXIT**
  (`drafts/halving_t15_diag_v7_n3460_20261220.log`:
  log stops mid depth0 rep8 halve; runtime
  restart per retry1 START header) — no claim
  from it, not evidence for or against cond2.
  Toy/calib retry1 then passed — RESULT
  stoll_q_toy $t=15$ $s=5$ mu1_zero=1
  mu_minus_z_sigmaD0=1 newton_e=29 pass=1,
  EXIT:0
  (`drafts/halving_t15_toy_v7_retry1_20261220.log`);
  RESULT stoll_q_calibration $t=15$ $s=5$ y0=4
  calib=1 $N=190$, EXIT:0
  (`drafts/halving_t15_calib_v7_retry1_20261220.log`)
  — preflight $s=5=\mathrm{kerDim}$,
  rankSigma=5, kerSigmaDim=0, reps
  $4,8,\dots,32$ ($y\equiv0\pmod4$ disk-pin),
  GRH-conditional, isoUsed=0, diag-not-prod.
  Diag retry1 same $N=3460$
  ($=\mathrm{ceil10}(68+1.3\cdot29/27\cdot2426)$,
  anchor $t14$ diag Lmax=2426, budget
  $3460-68=3392$, cap1800 gp-timeout600,
  START 14:16:52Z) then **guard-refused
  EXIT:4, no RESULT, no export, and no $t15$
  cond2 claim**
  (`drafts/halving_t15_diag_v7_n3460_retry1_20261220.log`;
  no `drafts/stoll_q_t15*` export): FAIL
  stage=halve rep=32 depth=1 path=root/D0
  deg_a=14 min_abs_prec=743 loss_from_N=2717 —
  no minimal monic $w$ in deg 0..14 produced
  a certificate-verified half: deg_w=0..12
  inconsistent rows, deg_w=13
  PrecisionExhausted (min_abs_prec=639,
  loss 2821), deg_w=14 PrecisionExhausted
  trust-floor violation (min_abs_prec=-564
  $<T=68$, hidden loss 4024 $>$ budget 3392;
  failing pairing vector 0, class divisible).
  This is precision exhaustion / guard
  working, **never a cond2 failure**: the
  $t14$-anchored $1.3\times$ reprice
  underpriced $t15$ depth-1 conditioning
  (hidden loss $\ge4024$ is a saturated
  lower bound, not a measured Lmax).
  **No auto-rerun, $N$ bump, ladder, or
  widened tolerance/trust floor is
  authorised off this log**; the fork
  (higher-$N$ tree vs worst-reps-only vs
  structural diagnosis) is priced in
  `drafts/t15_exit4_fork.md` for a
  main/Jason decision. $t15$ σ/cond1 remains
  quotable only whole as full-basis v3
  $s=5=\mathrm{kerDim}$, GRH-conditional,
  isoUsed=0; identification/wiring and GRH
  removal still owed. Closes neither $t15$
  nor H2.
  **Dated delta 2026-12-20 ~06:36 PST** (STATUS
  fold-in owed): **L1 landed** — cond2 bridge
  finite layer extended to $t5$+C19, now
  C7/C13/$t6$/$t8$/$t5$/C19 in
  `drafts/h2_stoll_cond2_bridge.lean`
  (sha256 `bfa2782d…42f13`, generated by
  `drafts/gen_cond2_bridge.py` from the frozen
  q/Selmer exports; $t5$ $N=900/910$ $s=2$,
  C19 $N=200/210$ $s=6$), Lean-checked
  **EXIT:0, 23s**
  (`drafts/check_20261220_cond2_bridge_t5c19.log`),
  axioms EXIT:0, 19s — 40 theorems, 30 no
  axioms, 10 propext-only (cond2/excluded
  pairs at C13/$t6$/$t8$/$t5$/C19)
  (`drafts/check_20261220_cond2_t5c19_axioms.log`).
  Quotable only whole, same ceilings as the
  C7/C13/$t6$/$t8$ layer: **finite Bool-data
  layer only** — standalone finite checks, not
  wired into `curve_B`/assembly, S1a/S1b/S1c
  identification + Coleman shape/vanishes
  still labelled obligations; $t5$ zone3 /
  `closed_small_t` slice only ($y>2000$, $4\mid y$),
  second kernel vector still UNIDENTIFIED,
  GRH-free via certify ambient; C19 modulo
  GRH + isoUsed=1, kerDimUpper=7 (never bare
  kerDim=6, never unconditional). The $t5$/C19
  bridge-extension debt is discharged at the
  finite layer; identification/wiring, iso-row
  replacement, GRH removal and Coleman
  assembly still owed. Closes neither $t5$,
  C19, nor H2.
  **Dated delta 2026-12-20 ~06:38–06:45 PST**
  (STATUS fold-in owed; supersedes the $t11$
  diag-labelled/no-prod-row state in the
  ~03:47–03:55 and ~03:59 PST deltas above):
  $t11$ v7 prod $N=4030/4040$
  ($=\mathrm{ceil10}(52+3958+15)$ from the diag
  Lmax=3958; cap1800 gp-timeout600, START
  2026-12-20T14:38:24Z, queue
  `drafts/t11_prod_queue_v2.md`) landed —
  RESULT stoll_q $t=11$ $s=4$ cond2=1
  tag=q_computed depth=4 $|Y|=4$ $N=4030/4040$
  stable=1 constancy=mod4 calib=1 GRH=1
  isoUsed=0, EXIT:0
  (`drafts/halving_t11_prod_v7_n4030_20261220.log`,
  export `drafts/stoll_q_t11_export.json`
  sha256 `e0eef35b…14bde`; diag $N=4200/4210$
  kept diag-labelled provenance, not a second
  prod row), verifier rankSigma=4 cond2=1
  claimed=1 excluded=0 consistent=1 ok=1,
  VERIFY_EXIT:0
  (`drafts/stoll_q_t11_prod_v7_verify_20261220.log`;
  verifier checks claim shape, not halving
  arithmetic). Benign-tolerance loss gate met
  as written: per-depth {0:259, 1:2153,
  2:3377, 3:3918, 4:3957}, Lmax_prod=3957
  $\le$ Lmax_diag$+15$ (3958), worst-node
  minprec=73 $\ge T=52$, cert_nodes=30,
  cert_min=90, $Y$/depth equal to diag,
  acceptance overall true, excluded=[].
  Quotable only whole: **$t11$ prod cond2=1,
  $N=4030/4040$, depth=4, $|Y|=4$, GRH=1
  (GRH-conditional ambient, full-basis v3
  $s=4=\mathrm{kerDim}$), isoUsed=0,
  Q-verifier ok=1, Stage1-not-trueAnn,
  halve acceptance driver-trust (cert
  witnesses unexported)**; never bare
  cond2=1, never unconditional.
  Identification/wiring (incl. bridge
  extension), Coleman true-Ann promotion and
  GRH removal still owed; closes neither
  $t11$ nor H2.
  **Dated delta 2026-12-20 ~06:47 PST**
  (STATUS fold-in owed): **bridge54 landed**
  — cond2 bridge finite layer extended to
  $t12$+$t14$, now
  C7/C13/$t6$/$t8$/$t5$/C19/$t12$/$t14$ in
  `drafts/h2_stoll_cond2_bridge.lean`
  (sha256 `c4ce0180…bf65`, generated by
  `drafts/gen_cond2_bridge.py` from the frozen
  prod q/Selmer exports; $t12$ $s=7$, $t14$
  $s=6$, both isoUsed=0), Lean-checked
  **EXIT:0, 36s**
  (`drafts/check_20261220_cond2_bridge_t12t14.log`,
  2026-12-20T14:47:57Z), axioms EXIT:0, 30s
  — 54 theorems, 40 no axioms, 14
  propext-only (cond2/excluded pairs at
  C13/$t6$/$t8$/$t5$/C19/$t12$/$t14$)
  (`drafts/check_20261220_cond2_t12t14_axioms.log`).
  Quotable only whole, same ceilings as the
  L1 layer: **finite Bool-data layer only**
  — standalone finite checks, not wired into
  `curve_B`/assembly, S1a/S1b/S1c
  identification + Coleman shape/vanishes
  still labelled obligations; $t12/t14$
  **GRH-conditional** (certifyMode=0, never
  unconditional), Stage1-not-trueAnn. The
  $t12/t14$ bridge-extension debt is
  discharged at the finite layer;
  identification/wiring, Coleman assembly
  and GRH removal still owed; $t10/t11$
  finite rows still owed. Closes neither
  $t12$, $t14$, nor H2.
  **Dated delta 2026-12-20 ~06:57 PST**
  (STATUS fold-in owed): **bridge68 landed**
  — cond2 bridge finite layer extended to
  $t10$+$t11$, now
  C7/C13/$t6$/$t8$/$t5$/C19/$t12$/$t14$/$t10$/$t11$
  in `drafts/h2_stoll_cond2_bridge.lean`
  (sha256 `dd0514a3…cb4dd`, generated by
  `drafts/gen_cond2_bridge.py` from the frozen
  prod q/Selmer exports; $t10$ $s=2$, $t11$
  $s=4$, both isoUsed=0), Lean-checked
  **EXIT:0, 35s**
  (`drafts/check_20261220_cond2_bridge_t10t11.log`,
  2026-12-20T14:57:16Z), axioms EXIT:0, 29s
  — 68 theorems, 50 no axioms, 18
  propext-only (cond2/excluded pairs at
  C13/$t6$/$t8$/$t5$/C19/$t12$/$t14$/$t10$/$t11$)
  (`drafts/check_20261220_cond2_t10t11_axioms.log`);
  both pre-registered mutations fail as
  expected (MUT_EXIT 1 each: $t10$
  sigmaCols10 col1 flip breaks
  `sigmaD0_t10_eq`; $t11$ qSet11 append
  sigmaCols11 col1 breaks `cond2_t11`)
  (`drafts/check_20261220_cond2_t10t11_mutations.log`).
  Quotable only whole, same ceilings as the
  bridge54 layer: **finite Bool-data layer
  only** — standalone finite checks, not
  wired into `curve_B`/assembly, S1a/S1b/S1c
  identification + Coleman shape/vanishes
  still labelled obligations; $t10/t11$
  **GRH-conditional** (never unconditional),
  Stage1-not-trueAnn. The $t10/t11$
  bridge-extension debt is discharged at the
  finite layer — every CAS-landed prod cond2
  row now has a finite-Lean row;
  identification/wiring, Coleman assembly
  and GRH removal still owed. Closes neither
  $t10$, $t11$, nor H2.
  **Dated delta 2026-12-20 ~07:03–07:06 PST**
  (STATUS fold-in owed): $t8$ basis-factor
  code audit landed
  (`drafts/t8_basis_code_audit.md`) — the
  blocking L2 gate of `drafts/t8_exact_lift.md`
  §5: exporter code trace shows
  `basis_factor` folded into the D0 log row
  exactly once, kernel/`alpha_full`
  coordinates already $\omega$-basis, pairing
  the plain dot, so the **raw-dot reading
  holds, $c\equiv19980\pmod{3^{10}}$**
  ($v_3(c)=3$); shadows 49707/11880 are
  double-fold/inverse-fold artefacts, both
  rejected; no re-export, no hand-patch.
  Ceiling: both halves landed, **promotion
  still owed** (S1a/S1b/S1c + theory labels,
  fused cert, serialized Lean check) — not
  true-Ann, closes neither $t8$ nor H2.
  $\varphi$ $\delta_{\mathrm{unit}}$ Legendre
  runs (`drafts/delta_unit_legendre.py`,
  positive-only, $P_{\max}=2000$, cap 300s)
  landed EXIT:0 at full rank on every
  remaining GRH-conditional field:
  $t9$ 9/9, $t10$ 10/10, $t11$ 11/11,
  $t12$ 12/12, $t14$ 14/14, $t15$ 15/15,
  $t16$ 16/16, $t17$ 17/17, $t18$ 18/18,
  C19 19/19, each RESULT dunit_hi=0,
  GRH_class=open, pmax_used $\le31$
  (`drafts/delta_unit_legendre_{t9,t10,t11,t12,t14,t15,t16,t17,t18,c19}_20261220.log`),
  joining C13 (13/13, dated delta above).
  Quotable only whole: **$\delta_{\mathrm{unit}}$
  hi $=0$ on all GRH-conditional fields;
  $\delta_{\mathrm{class}}$ still open
  everywhere, GRH labels unchanged** — a
  rank-bound close still needs
  $\delta_{\mathrm{class}}$ hi $\le$ honest
  slack per field (provisional on B1/B2a
  injection), and $\sigma$/cond2 rows are
  not de-conditioned by slack absorption.
  Closes no curve and not H2.
  **Dated delta 2026-12-20 ~07:10 PST**
  (STATUS fold-in owed): bridge C13
  header-gate fold landed via generator only
  (`drafts/gen_cond2_bridge.py` →
  `drafts/h2_stoll_cond2_bridge.lean`, sha256
  `f2709ae3…84f4`): gate 1 C13 half
  **discharged** (independent
  stoll_q_verifier PASS on record, ok=1,
  `drafts/stoll_q_c13_verify_20261220.log` +
  self-test PASS; generator does not assert
  it), C7 half **open** (no independent
  verifier PASS on the C7 export yet,
  acceptance exporter-asserted); gate 2
  **adjudicated**: generic Selmer verifier
  default mode PASS, 0 errors / 4 warnings
  (`drafts/c13_selmer_verify_20261220.log`).
  Ceilings survive whole: GRH-ambient, [269]
  omitted-model-bad-prime completeness debt
  (do not gate on `--canonical`; canonical
  FAIL is that known debt), exporter-asserted
  quadpair/divpoly certs, Stage-1 not
  true-annihilator; C13 rows must not shrink
  `curve_B` on these logs alone. Header-only
  diff vs bridge68, theorem bodies
  byte-identical, 68 theorems, `--check` PASS,
  serialized Lean EXIT:0 34s
  (`drafts/check_20261220_cond2_bridge_c13gate.log`),
  axioms EXIT:0, 50 none / 18 propext-only /
  0 other; mutations not re-owed. Finite
  layer only, not wired; closes no curve/H2.
  Estimate re-judge 24
  (`drafts/estimate_rejudge24_20261220.md`,
  judgement, not measured): **~85%
  unconditional (79–88%, scored 84.75) /
  ~57% LTS-submittable (52–61%, scored
  57.0)**, +1.5/+0.75 on re-judge 23 for the
  $\delta_{\mathrm{unit}}$ sweep + $t8$ basis
  audit; $\delta_{\mathrm{class}}$ unbounded
  is now the top GRH cap.
  $\delta_{\mathrm{class}}$ queue v3
  (`drafts/delta_class_queue_v3.md`): GS
  shave needed $=d_{\mathrm{GS}}-B$ with
  $B=$ honest slack — C13 $=1$, C19 $=1$,
  $t16/t15=2$, $t10/t17=3$, $t11/t14=4$,
  $t18/t9=6$, $t12=7$; queue ordered by
  shave (C13 first, Slot V then gated Slot
  GS; C19 mirror sheet owed), GS-dead at
  $t18/t9/t12$. Quotable only whole: every
  GS bound is **conditional on unproved
  2-tower finiteness**, rank-bound close
  provisional on B1/B2a, $\sigma$ untouched
  (needs $\delta=0$ or immunity), quotient
  certify Jason-gated, no cap extended.
  $\delta_{\mathrm{class}}$ still open
  everywhere; no GRH label moves.
  **Dated delta 2026-12-20 ~07:17–07:19 PST**
  (STATUS fold-in owed): C13 Slot V landed
  as expected (`RESULT c13_valuations
  rankV=32 kerVdim=13 permBlock=1
  unitValsZero=1 decPinned=1`, EXIT:0,
  `drafts/pari_20261220_c13_sgen_valuations_retry4.log`;
  earlier attempts died on bare-`gp` PATH /
  GP string-function script bugs, logs
  preserved) — dec order pinned, C13 S-unit
  identification discharged, gated Slot GS
  now open. Ceiling: no
  $\delta_{\mathrm{class}}$ bound landed;
  any GS bound remains **conditional on
  unproved 2-tower finiteness**, rank-bound
  provisional on B1/B2a, $\sigma$ untouched,
  GRH label unmoved, [269] debt stands.
  C7 verifier landed: self-test PASS,
  `RESULT stoll_q_verifier t=7 s=1
  rankSigma=1 cond2=1 claimed=1 excluded=0
  consistent=1 ok=1`, VERIFY_EXIT:0
  (`drafts/stoll_q_c7_verify_20261220.log`),
  mutations M1–M4 EXIT:1 each,
  binding=sigmaMatrix / sigmaD0/pi2Gamma /
  testLabels / selmerSha256
  (`drafts/stoll_q_c7_mutations_20261220.log`;
  Y-flip non-binding at $s=1$, not counted).
  Bridge gate 1 both halves now discharged,
  folded via generator only, header-only
  diff, 68 theorems, bridge sha256
  `f9bfe6b5…0d38`, `--check` PASS, Lean
  EXIT:0, axioms 50 none / 18 propext-only /
  0 other. Ceiling: validation-only
  corroboration — vacuity remains the C7
  proof route, S1b n/a; finite layer only,
  closes no curve/H2.
  Literature kills (`drafts/finiteness_threshold_lit.md`,
  `drafts/route_b_literature.md`):
  root-discriminant finiteness thresholds
  (~23) sit ~3× below our root discs
  (63–171) at every field, GRH version also
  insufficient — finiteness stays a named
  unproved hypothesis in every GS sentence;
  Route B $c\ge2$ has no literature
  correction to harvest ($c$ is a
  $\lambda\ge c$ tower property, heuristics
  predict $\lambda=0$) — C13
  $\delta_{\mathrm{class}}$ rests on Route A
  Slot GS or Jason-gated certify.
  **Dated delta 2026-12-20 ~07:20–07:24 PST**
  (STATUS fold-in owed): swarm56 sheets are
  design/audit only — pronic/small-$t$ next
  steps, $t20/21$ wiring already landed inside
  `no_rawSol` conditional on `BridgeInputs`
  (not standalone-unconditional), B1 field-type
  design, $t9$ repair consolidation (paircheck
  gate log still absent, no new layer), C19
  ortho adjudicated one-digit precision
  shortfall (34/35 dots $0\bmod 3^{10}$, row 34
  $=3^9$; gate row untouched), $\varphi$-bridge
  design check (8 gaps, 3 blocking past $t10$
  prototype), next-slots order
  (`drafts/pronic_smallt_next.md`,
  `drafts/t19_t21_assembly_audit.md`,
  `drafts/theory_fields_b1_design.md`,
  `drafts/t9_cond1_repair_design.md`,
  `drafts/c19_ortho_adjudication.md`,
  `drafts/gen_phi_bridge_design_check.md`,
  `drafts/next_slots_after_slotv.md`) — closes
  nothing. Estimate re-judge 25
  (`drafts/estimate_rejudge25_20261220.md`,
  judgement): **~85% unconditional (79–88%,
  scored 84.5) / ~57% LTS-submittable
  (52–61%, scored 57.0)**; no GRH label moves.
  C7 Slot V landed as expected — `RESULT
  c7_valuations rankV=11 kerVdim=7 permBlock=1
  unitValsZero=1 decPinned=1`, EXIT:0
  (`drafts/pari_20261220_c7_sgen_valuations.log`):
  control spec pinned only, no
  $\delta_{\mathrm{class}}$ bound, not evidence
  for/against the C13 shave. C7 GS negative
  control retry2 landed — G1a calib_calls=24
  gram_hilbert_ok=1, $\alpha_0=-3$
  three_property_ok=1, rankA=7 rankAug=8
  solvable=0, `RESULT c7_gs_shaving_control
  shave=0 reason=u0-not-in-span dclass_hi=na
  finiteness=open`, EXIT:0
  (`drafts/pari_20261220_c7_gs_control_retry2.log`;
  attempt1/retry1 are embedded-braces/Matrix
  syntax-garbage logs with spurious EXIT:0 —
  never quote them): pipeline validated at the
  certified-$\delta{=}0$ control only, no C13
  bound. C13 Slot GS then **died**: started
  07:24:11 PST cap600, Gminus1 rankV=32 and
  G0 clgpOrder=1 fu=12 logged, then no
  RESULT and no EXIT past cap
  (`drafts/pari_20261220_c13_gs_shaving.log`)
  — **no shave/$\delta_{\mathrm{class}}$ claim**
  (not EXIT:124 on record, not shave=0/1),
  $\delta_{\mathrm{class}}$ open everywhere,
  any future GS bound conditional on unproved
  2-tower finiteness, GRH labels unmoved,
  [269]/B1/B2a ceilings stand; retry/reprice
  is a main/Jason slot decision, no auto-rerun
  quoted here.
  **Dated delta 2026-12-20 ~07:36 PST**
  (swarm58, STATUS fold-in owed): diagnosis
  (`drafts/c13_gs_death_diagnosis.md`)
  `cause=unknown(parent-end|OOM)` — formally
  unknown, parent-end ranked likeliest, OOM
  second; not shave=0/1 or any
  $\delta_{\mathrm{class}}$ value, GRH labels
  unmoved, any eventual GS bound conditional
  on unproved 2-tower finiteness in the same
  sentence. Rerun deferred behind hard
  `MemAvailable ≥ 2.5GiB` gate (~0.47GiB avail
  07:36 PST), not launched, gate not to be
  lowered. Script-sha adjudication
  (`drafts/gs_script_sha_diff_adjudication.md`):
  control `a9318c66…` vs C13 `ab0a6975…` diff
  is provenance-pin literals only, so retry2
  covers the old bytes (pipeline-validation
  ceiling); prescribed heartbeat edit still
  re-owes control retry3 before C13 retry.
  W1 preflight (`drafts/w1_preflight_audit.md`:
  pins exact, not landed, do-not-launch —
  mem gate + one-line Check B.5 fix), pronic
  checklist and next-slots order are
  design/audit only, close nothing. Estimate
  re-judge 26 (`drafts/estimate_rejudge26_20261220.md`,
  judgement): **~85% unconditional (79–88%,
  scored 84.5) / ~57% LTS-submittable
  (52–61%, scored 57.0)**, unchanged
  (control +0.25, GS death −0.25).
  **Dated delta 2026-12-20 ~07:44 PST**
  (swarm59): no new RESULT — script/design/
  audit only, $\delta_{\mathrm{class}}$ still
  unbounded everywhere, GRH labels unchanged,
  any eventual GS bound conditional on
  unproved 2-tower finiteness in the same
  sentence. C13 GS heartbeat edit landed
  (`drafts/c13_slot_gs.gp` sha256
  `4fd8181d…`, per-call G1a/G1b/G3 prints
  only, no logic/RESULT change), so C7 control
  retry3 (shave=0 required) + CONTROL_LOG_SHA
  re-pin are owed before any GS_MODE=c13;
  retry2 covers only the old bytes. φ
  generator (`drafts/gen_phi_bridge.py`)
  written, not run — no
  `h2_phi_t10_bridge.lean` emitted,
  `ker_trivial` not emitted/owed, zero
  submittable bytes. C19 Slot V script
  (`drafts/c19_sgen_valuations.gp`) written,
  not run (expected rankV=33 kerVdim=19 is
  expectation, not result). W1 preflight:
  pins exact, do-not-launch — mem gate FAIL
  (~299MiB avail at fold, below W1 300Mi and
  far below C13 GS 2.5GiB) + exec Check B.5
  one-line fix owed; GS rerun and W1 Lean
  both deferred, not launched, gates not to
  be lowered. Estimate re-judge 26 unchanged
  ~85%/~57% judgement (scored 84.5/57.0).
  **Dated delta 2026-12-20 ~07:51–07:55 PST**
  (swarm60 + φ refuse): swarm60 audits/design
  only, no new RESULT — mem balloon audit:
  virtio balloon 6.44GiB of 8.19GiB, effective
  RAM ~1.75GB, 2.5GiB C13 GS gate unreachable
  repo-side/never observed (max 1957MiB),
  options A keep gate (indefinite deferral) /
  B ≥1024MiB + SwapFree≥512MiB (recommended,
  Jason/main approval) / C ≥450MiB (not
  recommended) / D platform fix — none taken,
  gate **not** lowered, GS rerun + control
  retry3 still deferred; φ generator audit:
  Lean `gcdFuel`/`modFuel` non-monic-divisor
  defect likely fatal to `rows_ok` on the
  deg-17 row (false-negative/fuel, not
  false-pass), one-line `monicPoly` fix owed
  before the serialized Lean slot, and
  `ker_trivial` needs the N·M combo form
  (emitted M·N=I is the wrong side), design
  only; $\delta_{\mathrm{class}}$ still
  unbounded everywhere, any eventual GS bound
  conditional on unproved 2-tower finiteness
  in the same sentence, GRH labels and
  estimate re-judge 26 ~85%/~57% judgement
  unchanged. φ generator then run and
  **REFUSE**d (`drafts/gen_phi_t10_20261220.log`:
  `REFUSE row 0: p=5 divides a coefficient
  denominator`, out file untouched
  sha256 before=None after=None) — no
  `h2_phi_t10_bridge.lean` emitted, zero
  submittable bytes, no φ/Lean/RESULT claim;
  denominator handling owed before any rerun.
  **Dated delta 2026-12-20 ~07:58 PST**
  (φ emit/check, superseding the no-bridge
  state above): retry1 **REFUSE**d
  (`drafts/gen_phi_t10_retry1_20261220.log`:
  $h$ degrees $[2,2,1,1,17,3,1,2,2,1]\ne$
  expected $[2,2,1,1,17,3,2,2,2,1]$, out
  untouched); retry2 then **EMITTED**
  `drafts/h2_phi_t10_bridge.lean`
  bytes=21247 lines=600 sha256
  `9d857cb22edbcbb4e6add5da439bc43e426e8e7de8f88d082250c62c230a17c4`
  (`drafts/gen_phi_t10_retry2_20261220.log`),
  and `--check` **CHECK OK** byte-identical,
  same sha (`drafts/gen_phi_t10_check_20261220.log`).
  Ceiling whole: $t10$ φ finite layer only;
  $\delta_{\mathrm{unit}}^{\mathrm{hi}}=0$
  conditional on labelled inputs absent from
  the emitted file, $\delta_{\mathrm{class}}$
  open at $t10$ (honest slack $B=5$, shave 3
  owed conditional on unproved 2-tower
  finiteness if GS-routed), rank-bound use
  provisional, σ/cond2 at $t10$ not
  de-conditioned, GRH label unmoved; emitted
  $\ne$ Lean-checked — zero submittable bytes
  until M6/Lean+axioms acceptance passes
  whole. Closes neither $t10$ nor H2.
  **Dated delta 2026-12-20 ~08:03–08:15 PST**
  (control/C13 timeout/φ OOM): C7 GS control
  retry3 landed EXIT:0, RESULT shave=0
  reason=u0-not-in-span, script sha256
  `4fd8181d…` (`drafts/pari_20261220_c7_gs_control_retry3.log`)
  — pipeline validation only, no C13
  $\delta_{\mathrm{class}}$ result. C13 GS
  retry1 then ran (script sha256 `dd825554…`,
  control pinned) and **timed out EXIT:124
  cap600** after G0, no RESULT/shave
  (`drafts/pari_20261220_c13_gs_shaving_retry1.log`):
  $\delta_{\mathrm{class}}$ still unbounded,
  any eventual GS bound conditional on
  unproved 2-tower finiteness, GRH labels
  unmoved, no auto-rerun/cap extension.
  φ $t10$ Lean check OOM-killed **EXIT:-9**,
  wall 73.04s, peak RSS 6014260KB, avail
  349824KB at start, sha256 `9d857cb2…a17c4`
  (`drafts/check_20261220_phi_t10_bridge.log`)
  — not Lean-checked/accepted, zero
  submittable bytes, $\delta_{\mathrm{class}}$
  open, GRH unmoved. Closes no curve/H2.
  **Dated delta 2026-12-20 ~08:17–08:23 PST**
  (C19 Slot V + redesigns): C19 Slot V retry1
  landed — RESULT rankV=33 kerVdim=19
  permBlock=1 unitValsZero=1 decPinned=1,
  EXIT:0 (`drafts/pari_20261220_c19_sgen_valuations_retry1.log`;
  first attempt died EXIT:0/no-RESULT on
  single-`\` comment syntax, defect evidence
  kept, fix sha256 `80bddddf…`) — dec/V pinned,
  S-unit identification discharged
  (GRH-conditional ambient), GS-mirror
  precondition met behind C13 chain + G5
  disposition; **no shave tested,
  $\delta_{\mathrm{class}}$ still unbounded**
  (GS $d\le10$ conditional on unproved
  2-tower finiteness, one over honest slack
  $B=9$, kerDimUpper=7 isoUsed=1),
  $\delta_{\mathrm{unit}}$ hi $=0$, GRH
  labels unchanged, σ untouched. Redesigns
  written, **design only, no run authorised**:
  GS G1a (`drafts/gs_g1a_redesign.md`) replaces
  all 70 `nfhilbert`-at-P2 calls (banned
  e≥13; first C13 call ate ~598s) with fresh
  norm-image gram + coords + reciprocity leg,
  ~32s expected, and flags sign gate
  reciprocity-forced shave=0 for main
  adjudication before spending the slot;
  φ Lean-OOM (`drafts/phi_lean_oom_redesign.md`)
  splits `rows_ok` per row, isolates deg-17
  row, target peak RSS <2GiB measured, no
  gate/cap raise, no `native_decide`; queue
  `drafts/next_slots_after_c13timeout.md`:
  GS redesign → control → C13 → φ split →
  C19 → $t8$ → W1 → $t15$. Closes no curve/H2.
  **Dated delta 2026-12-20 ~08:28 PST**
  (GS sign adjudication + estimate 28):
  `drafts/gs_sign_adjudication.md` adjudicates
  the redesign §6 flag **stronger**: conditions
  (i) $(\alpha)$ square ideal + (iii)
  coord$_{P_2}(\alpha)=u_0$ are inconsistent
  for any $\alpha$ at every $t$ (pairing with
  $-1$ forces $\alpha>0$; pairing with $a_t$,
  $(a_t)=P_2$, $N(a_t)=(-1)^t2$, forces the
  opposite/incompatible sign) — Route A as
  designed (candidate on the $u_0$ line from
  computed units) is dead a priori at all
  fields, both branches, $s=0$; the paying
  line would be coord $=0$, which is the
  $\delta$ problem itself. Narrow fallback
  vacuous twice over: $\mathrm{Cl}^+=\mathrm{Cl}$
  at $r_1=1$, and $\alpha<0$ unreachable under
  (i)+(iii); "solvable" at G2 or sign$<0$ at G3
  = defect-stop (coord/gram/unit drift), never
  a narrow datum or near-miss. C7 control
  $u_0\notin$span is now theorem, not evidence;
  control validates pipeline mechanics only,
  never a shave-positive path. Slot V keeps
  its S-unit-identification purpose, with only
  a coord-$0$ ker-$V$ contingency to
  pre-register. Ceilings unchanged otherwise:
  (★) itself not disproved,
  $\delta_{\mathrm{class}}$ still unbounded
  everywhere, GS $d\le9$/$d\le10$ (C13/C19)
  conditional on unproved 2-tower finiteness
  and one over budget, GRH labels unmoved;
  remaining $\delta$ routes Route B / certify
  (Jason-gated) / immunity / new method.
  Estimate re-judge 28
  (`drafts/estimate_rejudge28_20261220.md`,
  judgement not measured): **~83%
  unconditional (76–88%) / ~56%
  LTS-submittable (50–61%)**, scored
  ~83.25/~56.25, $-1.0/-0.5$ on re-judge 27
  (~84%/~57%) — control PASS + C19 Slot V
  $+0.25$ each, C13 GS EXIT:124 redesign
  $-0.25$, φ OOM $-0.5/-0.25$, forced-sign flag
  $-0.75/-0.25$; it pre-registered a further
  $-{\sim}0.5$ if adjudication confirms Route A
  dead with no replacement line, which the
  adjudication above does pending main
  acceptance — quote 83/56 as a ceiling until
  re-judged. Closes no curve/H2.
  **Dated delta 2026-12-20 ~08:43–08:54 PST**
  (swarm66/67; STATUS fold-in owed; no new
  RESULT): R1 literature pack killed on all
  three prongs (`drafts/c13_shafarevich_c2_lit.md`,
  `drafts/finiteness_thresholds_odlyzko.md`,
  `drafts/hecke_kash_proofmode.md`) — no
  literature theorem proves Shafarevich
  $c\ge2$ or even $c\ge1$ at C13 ($c=1$ is a
  pre-registered kill, not half a shave);
  Odlyzko/Martinet thresholds (unconditional
  $\approx$23.0–23.7, GRH $\approx$46.7–49.1)
  lie below $rd_K$ 63.48–171.25 at all 11 GRH
  fields, so no root-discriminant citation
  de-conditions GS; Hecke/KASH has no
  documented 2-part-only proof mode (full mode
  Minkowski-priced vs PARI certify — do not
  install). Immunity (`drafts/immunity_scoping.md`,
  consumers C13/C19/$t10$/$t11$/$t12$/$t14$,
  $t9$ immunity-impossible, $t15$–$t18$
  premature) is dead as a weakening of
  $\delta=0$: 4a audit
  (`drafts/immunity_4a_audit.md`) — Poitou–Tate/
  reciprocity + square-matrix identity force
  $\psi=0$, $q=\delta_{\mathrm{class}}$, hence
  immunity (I1)+(I2) $\iff$
  $\delta_{\mathrm{class}}=0$ modulo B1/B2a
  identifications ([269]/iso caveats at the
  defective places); 4a/4b dead as stated, the
  C13 profile pass (`drafts/immunity_4b_c13_profile.md`,
  dim $P=2=s$, proj $=$ im $\sigma_c$, [269]
  $h$ undecided) is forced/no-information and
  gives no (I1); 4c Cassels–Tate killed
  (`drafts/immunity_4c_cassels_tate.md`: wrong
  quotient, countermodels, circularity —
  CT/$\rho$/parity never $\sigma$ evidence).
  Quote immunity only as
  $\delta_{\mathrm{class}}=0$-strength, never
  an available weakening; remaining
  $\sigma$ de-conditioning is
  $\delta_{\mathrm{class}}=0$ (Jason-gated
  certify/new method) or GRH-conditional ship.
  $\delta_{\mathrm{class}}$ still unbounded
  everywhere, any GS bound conditional on
  unproved 2-tower finiteness, GRH labels
  unmoved. Estimate re-judge 29
  (`drafts/estimate_rejudge29_20261220.md`)
  $\sim$82%/~56% judgement (scored
  82.5/55.75) predates these kills, not
  rescored. Closes no curve/H2.
  **Dated delta 2026-12-20 ~08:59 PST**
  (swarm68/69; STATUS fold-in owed): estimate
  re-judge 30
  (`drafts/estimate_rejudge30_20261220.md`)
  **~81% unconditional (72–87%) / ~55%
  LTS-submittable (46–60%)** judgement, scored
  81.25/55.0, superseding 82/56 (R1 kills
  $-0.5/-0.25$, immunity
  $\iff\delta_{\mathrm{class}}=0$ $-0.75/-0.5$).
  R5 re-derivation candidates
  (`drafts/r5_rederivation_kills.md`) all six
  paper-killed, none staffed, no slot/install/
  Jason ask: $S$-move wash (margin gain $e-k$,
  $e\ge1$ is (★) itself), $S$-tower/splitting GS
  (Def $\le t+|T|$, monotone worse), small-prime
  $\varphi$-dual (GRH Bach circular, unconditional
  Minkowski infeasible), ambient unramified-
  quadratic enumeration (missing codim exactly
  $\delta_{\mathrm{class}}$), subfield/norm
  (odd degree, 2-part splits uncontrolled),
  genus/Minkowski/analytic (wrong group, caps
  $\gg$ budget); revival only via that sheet's
  §8 one-page gate naming the exact group,
  arithmetic vs $B/s/c$, and every hypothesis.
  Live $\delta_{\mathrm{class}}$ routes: R2
  coord-0 contingency + R4 Jason-gated certify +
  R6 labelled fallback (R1/R5 recorded kills).
  $\delta_{\mathrm{class}}$ still unbounded
  everywhere, any GS bound conditional on
  unproved 2-tower finiteness, GRH labels
  unmoved. Closes no curve/H2.
  **Dated delta 2026-12-20 ~09:05–09:10 PST**
  (swarm70; design/audit only, no new RESULT):
  STATUS top fold ~09:07 PST (swarm70 7/10) folds
  swarm69 sheets + rejudge30 — estimate
  ~81% unconditional / ~55% LTS-submittable
  judgement unchanged, 82/56 superseded ceiling
  only; Jason four-pick decisions brief landed
  with **no decision taken, nothing authorised**
  (defaults are recommendations, never picks);
  MemAvailable ~284MiB at that fold, all mem gates
  FAIL, no launch licence. New design sheets, none
  discharging anything: B2a
  (`drafts/b2a_field_design.md`, exported rows =
  true local conditions; B2a-ker does not imply
  B2a-rows, name the strength a leaf consumes),
  B2b/B3 (`drafts/b2b_b3_field_design.md`;
  B2b selmerDim = fakeDim + kerPsiDim, $\psi$
  undefined in repo/Mathlib; B3 rank≤selmer
  labelled, no descent route at pin), $t4$ bridge
  emit (`drafts/t4_bridge_emit_design.md`; 68→69
  theorems, exactly +1 vacuity theorem via
  generator only, never hand-added, not yet
  emitted/Lean-checked), $t8$ promotion audit prep
  (`drafts/t8_promotion_audit_prep.md`; pins
  re-verified no drift, bridge sha `f9bfe6b5…`,
  Coleman Stage-1 exports 4 / promotions 0 /
  curves closed 0, $P_0$ gate field specified,
  steps 3–5 not started, promotion still owed,
  not true-Ann). $\delta_{\mathrm{class}}$ still
  unbounded everywhere, any GS bound conditional
  on unproved 2-tower finiteness, GRH labels
  unmoved. Closes no curve/H2.
  **Dated delta 2026-12-20 ~09:18 PST** ($t4$ emit,
  superseding "not yet emitted" above): cond2 bridge
  regenerated 68→69 theorems (+1
  `cond2_t4_im_eq_pi2Gamma`, $s=1$ vacuity route);
  generator check PASS, byte-identical sha256
  `0bc6d5d3…279a`
  (`drafts/gen_cond2_t4_check_20261220.log`) —
  **emitted, not Lean-checked** (no EXIT/axioms claim;
  finite layer only, identification/wiring owed).
  $\delta_{\mathrm{class}}$ unbounded, GRH unmoved.
  Closes no curve/H2.
  **Dated delta 2026-12-20 post-09:20 PST**
  (swarm73 fold, superseding "emitted, not
  Lean-checked" above): cond2 bridge69
  Lean+axioms+mutations **PASS** — the
  69-theorem bytes (incl. $t4$ vacuity row) are
  now Lean-checked at finite-layer strength
  only: not wired into assembly, S1a/S1c +
  Coleman identification still labelled/owed,
  GRH-conditional rows stay GRH-conditional,
  closes no curve/H2. $t8$ finite layer
  **PASS** — finite layer only, promotion to
  true-Ann still owed, not $t8$ closure.
  $\varphi$ split emitted, **unchecked** —
  per-row split emission only, no serialized
  Lean/axioms acceptance yet, zero submittable
  bytes, $\sigma$/cond2 not de-conditioned.
  $\delta_{\mathrm{class}}$ still unbounded
  everywhere, any GS bound conditional on
  unproved 2-tower finiteness, GRH labels
  unmoved. Estimate ~81% unconditional / ~55%
  LTS-submittable, judgement unchanged.
  **H2 OPEN.** Closes no curve/H2.
- Branch A $t=20,21$: height bounds (constant 202/100,
  $y<1.8\times10^6$ / $y<12800$) + finite sweep certificate
  EXIT:0 (`h2_t20_t21_finite.lean`) + bridge wiring checked
  EXIT:0, 84s, axioms clean
  (`drafts/check_20261219_bridge_wiring.log`); still not H2
  closure — curve theory fields/assembly dispatch remain.
  Valuation-kill ($x\equiv4\pmod9$ filter) EXIT:0.
- Pronic $y = k(k+1)$: the BHV hypothesis as quantified is
  **false** ($Q=0$ counterexample) and is not relied on;
  pronic19 has an unconditional non-Wieferich sequence-level
  kill, with the orientation bridge to the assembly still open.

Open remainder, in critical-path order (STATUS.md governs):
cond2 rollout first — $t=5$, $t=6$ and $t=8$ production
rows all landed + verifier ok=1 each (dated deltas above;
$t5$ prod $N=900/910$, GRH=unknown, certify ambient,
isoUsed=0), bridge finite
layer Lean-checked incl. L1 $t5$+C19 extension
~06:36 PST, bridge54 $t12$+$t14$ extension
~06:47 PST and bridge68 $t10$+$t11$ extension
~06:57 PST, all EXIT:0 (finite layer only, not
wired; identification/wiring owed; every
CAS-landed prod cond2 row now has a
finite-Lean row), C19
production cond2 row landed modulo GRH+iso ($N=200/210$,
verifier ok=1, kerDimUpper=7; finite-layer bridge
extension landed, identification/wiring owed),
then $t=14$–$18$ as GRH
allows ($t=4/t=5$ full-basis v3 re-exports both landed;
$t14$ full-basis v3 landed modulo GRH, cond1=1;
v7 toy/calib EXIT:0, diag $N=6680$ EXIT:124
claim none, diag retry1 $N=2800/2810$ EXIT:0
cond2=1 Lmax=2426 Q-verifier ok=1 —
diag-labelled only, GRH-conditional, not a prod
row; prod attempt1 $N=2510$ died no-EXIT,
prod retry1 $N=2510/2520$ has since landed
EXIT:0 cond2=1 GRH=1 isoUsed=0, Lmax=2425,
Q-verifier ok=1, Stage1-not-trueAnn —
$t14$ prod row landed GRH-conditional,
identification/wiring + GRH removal owed,
dated delta above;
$t15$ full-basis v3 landed modulo GRH, cond1=1,
isoUsed=0; v7 toy/calib retry1 $N=190$ EXIT:0,
diag attempt1 $N=3460$ died no-RESULT/no-EXIT,
diag retry1 same $N=3460$ guard-refused EXIT:4
(rep32 depth1, hidden loss $\ge4024$ vs budget
3392, no RESULT/export, no cond2 claim, fork
memo `drafts/t15_exit4_fork.md`, no auto-rerun
authorised) — dated delta above;
$t16$ full-basis v3 landed modulo GRH+iso, cond1=1
at $s=3$, isoUsed=2 / kerDimUpper=5 (honest slack 8),
halving diag priced $N=10000$ but NO-GO three ways
(iso star undischarged, cond1 re-earn on discharged
export, $t11$ stop + rollout order), no halving
row yet — dated delta above;
$t17$ full-basis v3 landed modulo GRH+iso, cond1=1
at $s=5$, isoUsed=2 / kerDimUpper=7 (honest slack 7),
no halving/cond2 row yet — dated delta above;
$t18$ full-basis v3 landed modulo GRH, cond1=1
at $s=11$, isoUsed=0 / kerDimUpper=11 (slack 4),
no halving/cond2 row yet; v7 halve-cert EXIT:4
fixed, self-test 17/17 re-PASS, $t6$ $N=610/620$
+ $t8$ $N=1280/1290$ v7 regressions EXIT:0
cond2=1 with $Y$/σ identical to v6, independent
Q-verifier on v7 exports owed, v6 rows still
quoted — dated delta above;
$t12$ full-basis v3 landed modulo GRH, cond1=1;
v7 toy/calib PASS, diag $N=5700$ attempt 1/
retry1/retry2 all died no-RESULT/no-EXIT, then
retry3 landed EXIT:0 cond2=1 $N=5700/5710$
GRH=1 isoUsed=0, max loss 1896, Q-verifier
ok=1 — diag-labelled pricing data only, no
production row yet, prod repricing/
authorisation owed — dated delta above;
$t11$ full-basis v3 landed modulo GRH, cond1=1;
v6 diag $N=2100$/$4200$ both EXIT:4 saturated, but
the one authorised v7 diag $N=4200/4210$ has since
landed EXIT:0 RESULT cond2=1 depth=4 $|Y|=4$
stable=1 GRH=1 isoUsed=0, measured max loss 3958
vs budget 4148 — diag-labelled pricing data only,
now Q-verifier ok=1/consistent=1 on the v7
HalfCert shape (unchanged export, witnesses not
recomputed, S1b stands); prod $N=4030/4040$ has
since landed EXIT:0 cond2=1 GRH=1 isoUsed=0,
Lmax=3957 vs diag 3958, cert_min=90, $Y$ equal,
Q-verifier ok=1, Stage1-not-trueAnn —
$t11$ prod row landed GRH-conditional,
bridge68 finite row landed ~06:57 PST,
identification/wiring + GRH removal owed,
dated delta above;
$t10$ full-basis v3 landed modulo GRH, production
cond2 row landed modulo GRH ($N=1340/1350$, GRH=1,
isoUsed=0, verifier ok=1, dated delta above;
bridge68 finite row landed ~06:57 PST,
identification/wiring + GRH removal owed);
$t9$ full-basis v3 landed modulo GRH, cond1=0 since
adjudicated genuine — dated deltas above, no cond2
spend off that export; routes enlarge $\Gamma$ /
Coleman true-Ann);
cond2 identification/wiring gates beyond the finite layer
(incl. $t6/t8$ S1a/S1b/S1c);
Coleman membership promotion/Lean instantiation for the
landed $t8$ $p=3$ Stage-1 row plus a real $t=6$ $p=5$ row
(exporter spec only, no row yet);
small-$t$ $t=3$; GateCert3 shape/vanishes; pronic BHV $Q\ne0$
repair + assembly wiring; GRH removal $t=9$–$18$/C13/C19 via
$\delta\le$slack ($\delta_{\mathrm{unit}}$ hi $=0$ now on
every GRH-conditional field, $\delta_{\mathrm{class}}$ open
everywhere, GRH labels unchanged — dated deltas above;
$\delta_{\mathrm{class}}$ queue v3: GS shave C13/C19 $=1$
tightest, all GS bounds conditional on unproved 2-tower
finiteness (threshold + Route B literature routes
killed), C13 Slot V landed as expected ~07:17 PST,
C7 Slot V + GS negative control shave=0 landed
~07:22–07:24 PST (pipeline validation only), C13
Slot GS first died no-RESULT/no-EXIT past
cap600; C7 control retry3 then EXIT:0
shave=0 (validation only) and C13 retry1
**EXIT:124 cap600**, no RESULT/shave, no
$\delta_{\mathrm{class}}$ bound yet, any
eventual GS bound conditional on unproved
2-tower finiteness, GRH unmoved — dated
delta above, no auto-rerun/cap extension;
φ $t10$ monolith emit/check landed ~07:58 PST but
Lean check **EXIT:-9 OOM** (~08:03 PST,
peak RSS ~6.0GB); φ split has since been
emitted (swarm73 fold) but is **unchecked** —
finite layer only, not Lean-checked/accepted,
zero submittable bytes until serialized
Lean+axioms acceptance;
$\delta_{\mathrm{class}}$ open, GRH unmoved,
σ/cond2 not de-conditioned), C19 Slot V
retry1 landed EXIT:0 rankV=33 kerVdim=19
~08:17 PST (S-unit ID discharged
GRH-conditional, no shave,
$\delta_{\mathrm{class}}$ unbounded, GS
conditional on unproved 2-tower finiteness,
GRH unmoved — dated delta above); GS G1a +
φ OOM redesigns written design-only, queue
GS redesign → control → C13 → φ split →
C19 → $t8$ → W1 → $t15$, no run authorised;
swarm56/58/59/60
design/audit/scripts only,
no new RESULT (W1 not landed/do-not-launch,
mem gate FAIL + Check B.5 fix owed); bridge
gate 1 both halves discharged ~07:19 PST
(C7 verifier PASS + mutations, validation-only,
vacuity proof route), [269] debt stands; R1
literature pack killed all three prongs and
immunity dead as a weakening ((I1)+(I2)
$\iff\delta_{\mathrm{class}}=0$ modulo
B1/B2a; 4a/4b/4c dead, $\delta_{\mathrm{class}}$
unbounded, GS conditional on unproved
2-tower finiteness, GRH unmoved — dated delta
above); estimate re-judge 30 ~81%/~55%
judgement supersedes 29 (R1 + immunity kills
priced); R5 re-derivation all six paper-killed,
none staffed, live $\delta_{\mathrm{class}}$
routes R2+R4+R6 only (dated delta above);
$t8$ basis audit PASS raw-dot $c\equiv19980\pmod{3^{10}}$,
promotion owed, not true-Ann); swarm70
design/audit only, no new RESULT (B2a + B2b/B3
field designs, $t4$ emit 68→69 since emitted
~09:18 PST, generator check PASS sha
`0bc6d5d3…279a`, bridge69 since
Lean+axioms+mutations PASS (swarm73 fold),
$t8$ promotion pins no drift / steps 3–5 not
started, Jason decisions no pick, mem gate FAIL
~284MiB, estimate ~81%/~55% judgement unchanged,
$\delta_{\mathrm{class}}$ unbounded, GS bound
conditional on unproved 2-tower finiteness, GRH
unmoved — dated delta above); swarm73 fold:
bridge69 Lean+axioms+mutations PASS (finite
layer only, not wired, closes no curve),
$t8$ finite layer PASS (promotion/true-Ann
still owed), φ split emitted unchecked (zero
submittable bytes), estimate ~81%/~55%
judgement, H2 OPEN — dated delta above; LTS
packaging (theory fields B1/B2/C1/C2; R3 keep H1–H4). Nothing
committed/pushed/submitted without Jason approval.
**R1.H2 is not closed.**

### Spectral tail (hg discharged at 1c3418e)

`h2_spectral_adapter.lean` (plus copies `h2_spectral_adapter_v2.lean`,
`h2_spectral_bridge_full.lean`, `h2_spectral_hg_full.lean` — four
near-copies, drift risk) adapts the equation to OpenAI formalized
cyclic spectral inequality at $q=7/4$, all ten `AdapterInputs`
discharged. `hg : Global Shape.Local` is proved in
`h2_spectral_hg_full.lean` (`hg_proved`, 798-module openai/math
closure @ `d8a83e95f278`), giving unconditional $t\le22$ on the slice
above and $t\le21$ once $\log y\ge8.2$ (log
`h2_spectral_hg_check.log`, standard axioms; one unused-`ring`
linter warning in adapter logs). At $t=19$ the same constants give
$\log y<36$ (corollary checked EXIT:0 in adapter/v2/bridge_full
2026-12-19; hg_full copy unchecked; see STATUS.md). The tail still cannot be embedded
in a single-file Left-to-Solve submission as-is (submission pin
Lean v4.33.1 vs v4.34.1 here, plus the 798-module closure), and
`h2_check.sh` runs serialized single-file checks.

Remaining finite landscape: branch A $t\in\{6,\dots,19\}$ theory/
cond2/GRH work ($t=20,21$ height+sweep+bridge wiring checked;
$t=22$ eliminated standalone to $y\le4096$, not yet wired into
bridge dispatch — no Selmer matrices are missing); branch B
$t\in\{7,13,19\}$; small-$t$ $t=3$ only ($t=4,5$ finite ker
bounds unconditional, below). Composite $t$ does not pull back
to lower curves. See `plan.md`, `STATUS.md`.

## Layout of this branch

- `h2_*.lean` (+ `*_check*.lean` assembled checks and `.log` evidence):
  the H2 proof files — zone carve, frontier, Track B, Eisenstein locks,
  Nagell ladders, pronic/BHV, conductor descent, Chabauty $t=6,8$, …
- `lab/tree/R1.lean`, `lab/tree/R1.H2.R1.lean`, `lab/tree/R1.H2.R2.lean`,
  `lab/tree/proofs-R1.H2.R2.H1.lean`: reduction statements/leaves.
- Shared infrastructure used by H2: `assemble_check.py`, `bgk*.lean`,
  `ct_*.lean`, `quad_ideal_bridge*.lean`, `hensel_split.lean`,
  `qadic_aligned*.lean`, `jacobi*.lean`, `c{3,4,5}_mod*_sieve.lean`,
  `composite_*.lean`, `runge*.lean`, `pell1.lean`, `abc*.lean`, …
- `STATUS.md`, `plan.md`, `agents.md`, `OBLIGATIONS.md`, `REFERENCES.md`,
  `dead_end.md`:
  state, plan, working rules, labelled hypotheses, dead ends.
- `drafts/`: swarm drafts and audits (unchecked unless STATUS says
  otherwise), incl. `drafts/check_logs_overnight/`.
  `drafts/status_2217.md` was folded into STATUS.md
  2026-12-20 00:32 PST (per `drafts/docs_foldin_exec.md` as amended
  by `drafts/docs_foldin_exec2.md`) and marked superseded;
  `drafts/` holds the Selmer/cond2 exports + verifier logs
  STATUS.md cites.
- `submission/MANIFEST.md`, `submission/build_package.py`: Round-9
  H1/H3 submission packaging, not submitted, no H2 leaf file yet;
  see scope banner in the manifest.
- `h2_plan.md` is **stale** (pre-spectral-tail, banner in file);
  `plan.md` is current.

## Conventions

- Lean files import only the libraries they need — never
  `import Mathlib` wholesale when specific modules suffice.
- Lean checks are strictly serialized: one at a time, main agent
  only; swarm agents run no Lean. Swarm coding/research uses
  10 agents with disjoint scopes. See `agents.md`.
- Conditional results are labelled hypotheses in structures, never
  `sorry`/`axiom`/`native_decide`.
- GRH-conditional computations and verifier PASSes are labelled as
  such and never absorbed into unconditional claims. σ/cond1 is
  quoted only with its basis width $s$, and only when
  $s=\mathrm{kerDim}$ (full kerBasis); an $s=1$ $\langle d_0\rangle$-only
  σ is never cond1, however green its RESULT/verifier lines look.

<!-- Friction footer (swarm73 5/10, 2026-12-20):
- Trouble: bridge69 PASS + t8 finite PASS +
  phi split emitted in one brief invite
  collapsing three different verbs into
  "checked/closed", and stale emitted-not-
  Lean-checked / phi-OOM ceilings survive
  in remainder if only the delta is folded.
- Rule: quote each with its own ceiling
  same sentence (bridge69 finite-layer/not-
  wired, t8 finite/promotion-owed, phi
  emitted/unchecked/zero-bytes); fold chain,
  delta, and remainder same edit; estimate
  labelled judgement, H2 OPEN stated.
- Expected effect: no PASS drifts into a
  curve/H2 closure; no stale ceiling survives.
-->
<!-- Friction footer (swarm72 8/10, 2026-12-20):
- Trouble: t4 generator "check PASS byte-identical"
  invites "bridge69 Lean-checked/accepted", and the
  swarm70 "not yet emitted" line goes stale in place.
- Rule: quote t4 emit only with sha + emitted-not-
  Lean-checked ceiling; supersede stale not-emitted
  wording in delta and remainder same edit.
- Expected effect: emission never drifts into
  acceptance; no stale ceiling survives the emit.
-->
<!-- Friction footer (swarm71 9/10, 2026-12-20):
- Trouble: swarm70 design sheets (B2a/B2b/B3/t4-emit/
  t8-prep) + STATUS 09:07 fold postdated README's
  08:59 chain, which still said STATUS folded only
  through swarm60; "field design landed" invites
  reading B2a/B2b/B3 as discharged, t4 68→69 as
  emitted, t8 pins-clean as promotion progress.
- Rule: fold design batches in chain, dated delta,
  and remainder same edit; every design quoted with
  not-discharged/not-emitted/steps-not-started
  ceiling; defaults quoted only with no-pick;
  delta_class unbounded + finiteness/GRH ceilings
  same sentence; estimate labelled judgement.
- Expected effect: no stale STATUS-fold line; no
  design sheet quoted as a landing or label change.
-->
<!-- Friction footer (swarm70 9/10, 2026-12-20):
- Trouble: rejudge30/R5 landed swarm68/69 while
  README still quoted rejudge29 82/56 pre-kills/
  not-rescored in three places; "R5" also names
  halving residual + risk register, inviting
  merged scopes, and killed candidates reappear
  under new names.
- Rule: fold estimate/R5 in chain, dated delta,
  and remainder same edit; disambiguate R5
  (re-derivation) at first use; revival only via
  r5 sheet section-8 one-page gate; delta_class
  unbounded + finiteness/GRH ceilings same sentence.
- Expected effect: no stale 82/56 ceiling quoted
  as current; no slot spent re-deriving a wash.
-->
<!-- Friction footer (swarm68 6/10, 2026-12-20):
- Trouble: 4b C13 profile "kill test passes /
  alive re-scoped" invites quoting immunity
  alive, contradicting 4a's forced-pass/
  immunity iff delta_class=0 verdict; R1
  literature kills invite "finiteness settled"
  or a KASH install as cheap 2-part proof.
- Rule: immunity quoted only as
  delta_class=0-strength modulo B1/B2a
  (4a/4b/4c dead, [269]/iso named); R1 prongs
  quoted as kills, finiteness hypothesis and
  GRH labels named in same sentence; estimate
  labelled judgement, pre-kills/not rescored.
- Expected effect: no dead route revived by
  a forced pass; ceilings agree across chain,
  delta, and remainder.
-->
<!-- Friction footer (swarm64 9/10, 2026-12-20):
- Trouble: C19 Slot V EXIT:0 invites
  "delta_class bound/GRH removal imminent";
  redesign sheets invite "GS/phi fixed,
  rerun authorised"; first-attempt EXIT:0/
  no-RESULT invites quoting it as a landing.
- Rule: Slot V quoted whole (rankV/kerVdim,
  no shave, delta_class unbounded, finiteness
  + GRH ceilings same sentence); redesigns =
  design only, no run authorised, sign-gate
  adjudication owed; EXIT:0 without RESULT
  = failure, never a landing.
- Expected effect: ceilings agree across
  chain, delta, and remainder.
-->
<!-- Friction footer (swarm63 8/10, 2026-12-20):
- Trouble: control EXIT:0 invites "GS works,
  C13 bound imminent"; C13 EXIT:124 and phi
  EXIT:-9 invite silent cap-raise/rerun or
  reading OOM as a math/Lean verdict.
- Rule: control = validation only; timeout/
  OOM quoted whole with no RESULT/shave/
  acceptance, finiteness + GRH ceilings in
  same sentence; no auto-rerun/cap change.
- Expected effect: ceilings agree across
  chain, delta, and remainder.
-->
<!-- Friction footer (swarm62 7/10, 2026-12-20):
- Trouble: EMITTED + CHECK OK one-line logs
  (no EXIT lines) invite "phi bridge landed/
  Lean-checked/submittable"; retry1 REFUSE
  invites quoting only the green retry2.
- Rule: quote emit/check only with sha +
  finite-layer/not-Lean-checked/zero-bytes
  ceiling and retry1 REFUSE; delta_class
  open + GRH unmoved in same sentence.
- Expected effect: emission cannot drift
  into acceptance; ceilings agree across
  chain, delta, and remainder.
-->
<!-- Friction footer (swarm61 9/10, 2026-12-20):
- Trouble: phi REFUSE log is one line with no
  RESULT/EXIT, inviting "generator ran, bridge
  imminent" or reading the p=5 denominator
  refusal as a math/phi failure; swarm60
  balloon options invite quoting option B as
  the new gate.
- Rule: REFUSE quoted whole (row 0, p=5
  denominator, out untouched, no bridge, zero
  bytes); mem options quoted only as priced/
  none taken/gate not lowered; finiteness +
  GRH ceilings with any GS/delta_class claim.
- Expected effect: refusal cannot drift into
  a landing or a verdict; no gate lowered by
  wording between chain, delta, and remainder.
-->
<!-- Friction footer (swarm60 10/10, 2026-12-20):
- Trouble: swarm59's three written-not-run
  artifacts (heartbeat script, phi generator,
  C19 Slot V script) + copy-paste-ready W1 audit
  invite "landed/ready/imminent" quotes while
  every launch is mem-gated and control retry3
  + re-pin + Check B.5 fix are still owed.
- Rule: written != run != RESULT; quote only
  RESULT+EXIT logs, missing RESULT =
  failure/undecided; retry2 covers old bytes
  only; every GS number carries "conditional
  on unproved 2-tower finiteness" in the same
  sentence; gates quoted only as deferred.
- Expected effect: no script-on-disk read as a
  landing, no gate lowered by wording,
  ceilings cannot drift between chain, delta,
  and remainder.
-->
<!-- Friction footer (swarm59 5/10, 2026-12-20):
- Trouble: ranked-likely cause + priced rerun
  invites "parent-end killed it, rerun imminent";
  pin-only sha verdict invites skipping the
  heartbeat-owed control retry3.
- Rule: cause quoted only as
  unknown(parent-end|OOM), rerun only as
  deferred behind failing 2.5GiB mem gate;
  control covers old bytes only, retry3 owed
  after heartbeat edit; finiteness + GRH
  ceilings in the same sentence as any GS claim.
- Expected effect: no cause/verdict manufactured,
  no gate lowered by wording, ceilings cannot
  drift between chain, delta, and remainder.
-->
<!-- Friction footer (swarm57 6/10, 2026-12-20):
- Trouble: C7 control attempt1 log carries spurious
  RESULT strings + EXIT:0 amid syntax garbage, and
  C13 GS death has no EXIT line at all — both invite
  quoting a shave verdict (or EXIT:124) the logs do
  not contain; control shave=0 invites reading as a
  C13 delta_class result.
- Rule: quote control only from retry2 RESULT/EXIT
  with pipeline-validation ceiling; C13 GS quoted
  only as died no-RESULT/no-EXIT past cap, no
  shave/dclass claim, finiteness + GRH ceilings in
  the same sentence.
- Expected effect: no verdict manufactured from
  garbage/absent log lines; ceilings cannot drift
  between chain, delta, and remainder.
-->
<!-- Friction footer (swarm55 3/10, 2026-12-20):
- Trouble: Slot V "landed as expected" invites reading
  as a delta_class bound; gate 1 fully discharged invites
  reading C7/C13 as certificate-grade/closed; literature
  kills invite dropping the finiteness hypothesis as
  "settled" rather than unproved.
- Rule: Slot V quoted only with "no delta_class bound
  yet, Slot GS gated, finiteness unproved"; gate claims
  travel with validation-only/[269]/GRH ceilings;
  killed routes recorded as kills, hypothesis stays named.
- Expected effect: ceilings cannot drift between chain,
  delta, and remainder; no GRH label moves on recording
  landings.
-->
<!-- Friction footer (swarm53 3/10, 2026-12-20):
- Trouble: three-touch fold burden persists (top chain,
  dated delta, open remainder); bridge header-gate fold
  invites reading "gate discharged" as C13 certificate-grade,
  and GS shave table invites quoting delta_class bounds
  without the tower-finiteness hypothesis.
- Rule: fold all three places same edit; C13 gate claims
  travel with C7-open + [269] + GRH ceilings; every GS
  number travels with "conditional on unproved 2-tower
  finiteness" in the same sentence; estimate always
  labelled judgement.
- Expected effect: no stale gate/estimate wording; ceilings
  cannot drift between chain, delta, and remainder.
-->
<!-- Friction footer (swarm52 3/10, 2026-12-20):
- Trouble: README dated-delta chain is now the de facto
  status log (STATUS fold-in owed since 00:32 PST), so each
  landing needs three touches (top chain, dated delta, open
  remainder) and any missed touch leaves a stale ceiling;
  full-rank phi results invite reading dunit_hi=0 as GRH
  removal.
- Rule: fold every landing in all three places in the same
  edit; every delta_unit claim travels with delta_class
  status and unchanged GRH label in the same sentence;
  t8 audit PASS quoted only with promotion-owed ceiling.
- Expected effect: no stale "phi owed / basis ambiguous"
  wording survives a landing; ceilings cannot drift apart
  between summary chain and dated delta.
-->
