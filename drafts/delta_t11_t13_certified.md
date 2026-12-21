# Delta t11 + C13 BDDF certified scores — GHA 50862580735 / 50863239138

DELTA ONLY. Scored 2026-12-21 from artefact `slot.log` alone
(439-entry bundles; stale siblings ignored), banked as
`drafts/banked_20261221_t11pairing_50862580735.log`
(sha256 `04ac83d3695e814aa5408e9258e6fe45abcac81f6657e208ba4a92469b5022e3`,
9394 lines / 3991481 bytes) and
`drafts/banked_20261221_t13pairing_50863239138.log`
(sha256 `6e5a5a191cd05852dfe778f20418d24d84bbaf1a71343c218859e3805a222058`,
9852 lines / 6172770 bytes). No git/Lean run by scorer.

## Slots

- t11: run 50862580735, head
  `adc74035896dfe29493670d7532075735791445c` (slot.log `head:`
  matches run headSha), conclusion success, `kind: gp`,
  `target: drafts/bddf_t11_pairing.gp`, GP `[2, 17, 3]`,
  elapsed_seconds 28, peak RSS 43240 kB, `EXIT:0`.
  Producer RESULT (not trusted for scoring):
  `RESULT bddf_t11_pairing_gp candidates=9322 paired0=9322 skipped=0 B0=100000 delta_paid=0 grh=1`
  `stage bnfinit_done clgp=1 cyc=[] fu=10` (computed, GRH).
  Records: 9322 `PAIRED`, 0 `SKIP`, all e=0.
- C13: run 50863239138, head
  `4daed3e2a455fcb1b0118792f5251c8ec1a03c59` (matches), success,
  `target: drafts/bddf_t13_pairing.gp`, GP `[2, 17, 3]`,
  elapsed_seconds 62, peak RSS 52332 kB, `EXIT:0`.
  Producer RESULT:
  `RESULT bddf_t13_pairing_gp candidates=9778 paired0=9778 skipped=0 B0=100000 delta_paid=0 grh=1`
  `stage bnfinit_done clgp=1 cyc=[] fu=12` (computed, GRH).
  Records: 9778 `PAIRED`, 0 `SKIP`, all e=0.

Computed clgp trivial at both fields, so pairing degenerates to
principal witnesses; computed coverage proves no true coverage —
the exact alpha witnesses below are the certificate.

## Exact verification

Pure-Python verifiers (`bddf_t11_pairing.py --verify-log`,
`bddf_t13_pairing.py --verify-log`, Bareiss determinant +
Faddeev–LeVerrier integrality, no PARI trust) were run first:
both verified a long prefix with 0 rejected/unverified
(t11 through p=53507, C13 through p=16831) before being
SIGTERM-killed at ~45 min wall under shared CPU — Bareiss on
n=21/25 with million-scale alpha coefficients is too slow at
~9.5k records. No RESULT from either; not scored as pass.

Full verification was then done by exact GP arithmetic
(Sage-env GP, no bnf/class-group trust): per deduped record
(p,r,e=0,alpha=A(z)/den), Python-side checks p prime,
p<=100000, p not in S_fin, p not | index (t11 index=1024;
C13 index=1101824=2^12*269), g(r)=0 mod p, den not divisible
by p, A(r)=0 mod p; GP-side exact checks
`|polresultant(g,A)| = p*den^n` (i.e. |N(alpha)|=p, g monic)
and, for den>1, `charpoly(Mod(A,g)/den)` has all-integer
coefficients (alpha integral). Then (alpha) subseteq (p,z-r)
with equal norm p, so (alpha)=(p,z-r), [p]=0 in Cl_true,
a fortiori [p] in G_S+2Cl_S. This agrees with the pure-Python
verifier on every prefix record it reached.

```
RESULT fast_verify t=11 records=9322 uniq=9322 dupes=0 verified=9322 bad=0 W_paired=33.708115 A=10.25 Bt=26.25 gp_elapsed=22.0
RESULT fast_verify t=13 records=9778 uniq=9778 dupes=0 verified=9778 bad=0 W_paired=35.557513 A=32.5 Bt=32.5 gp_elapsed=36.6
```

Every candidate certified at both fields; rho=1 of candidate
weight (degree-1, non-S, p<=100000).

## Margin arithmetic (excl-S; free W_S not needed)

f = autocorrelation of trapezoid G (rise B_taper, plateau A,
fall B_taper; valid, fhat>=0 — see `bddf_f_audit.py`).
Ceiling recomputed exactly from export fieldDisc,
`log|D_K| - n(gamma+log4pi) - 1 + h_integral + 4*int_f_inf/d`
(-r1=-1), matching the pairing scripts' rounded constants:

```
t11 n=21 B=4 d=32  A=10.25 B_taper=26.25 logD=93.082083
    W_paired=33.708115 ceil=29.930766 margin_excl_S=+3.777349
C13 n=25 B=8 d=512 A=32.5  B_taper=32.5  logD=105.251684
    W_paired=35.557513 ceil=26.910153 margin_excl_S=+8.647360
```

Numeric BDDF gate closes at t11 and C13 with slack, excluding
all free S weight, so neither result hinges on the
G_S-contains-S / L=Cl_S-quotient accounting. Incl-S margins
are larger still (W_S >= 0, not computed here).

## Ceiling whole

`delta_paid=0 grh=1` at both fields: delta_class(t11)<=4 and
delta_class(C13)<=8 are NOT yet paid. Poitou explicit formula
in Lean + quotient/H_known accounting + certified-scorer
PAIRED extension (scorer still t9/t12-only) remain owed before
either numeric margin is a proof. Closes no curve/leaf,
nothing uploadable. Next artefact: scorer PAIRED extension
reproducing W_paired/margin above from the banked logs, then
Poitou package; t10/t12/t14+ pairing scores same shape.

Friction footer: pure-Python Bareiss verifier is the bottleneck
(~45 min SIGTERM, no RESULT) while GP resultant+charpoly exact
verification of the same records takes 22s/37s and agrees on
the whole pure-Python prefix — rule: score pairing batches
with exact resultant/charpoly verification, keep pure-Python
Bareiss as prefix cross-check only, never wait on it for a
gate RESULT; measure next delta artefact by certified margin
from banked slot.log, 0 new verifier sheets.
