# swarm98 delta t10 exact alpha verification — GHA 50874508993

DELTA ONLY. No git/Lean/heavy dispatch. Artefact `heavy-slot-log`
downloaded to `/tmp/swarm98_t10/`; `slot.log` sha256 verified before
any scoring, exact match (no mismatch, no STOP):

```
4b6fb508ee8cb9056e87e942292a077fe4927d6ca0d66787f1836a26cf06671a  slot.log
9513 lines / 3492546 bytes
```

## Slot

- Run https://github.com/JasonSandoz/goormaghtigh-lean/actions/runs/50874508993
  conclusion success, created 2026-12-21T18:55:15Z, head
  `34fc7b4dca45a3792305788402a57a936132eebf` (slot.log `head:` matches).
- `kind: gp`, `target: drafts/bddf_t10_pairing.gp`, GP `[2, 17, 3]`,
  elapsed_seconds 18, peak RSS 31232 kB, `EXIT:0`.
- `START bddf_t10_pairing_gp gp=[2, 17, 3] candidates=9442 B0=100000`
- `stage bnfinit_done clgp=1 cyc=[] fu=9` (computed, GRH; not trusted
  for scoring — exact alphas below are the certificate).
- Producer RESULT (not trusted):
  `RESULT bddf_t10_pairing_gp candidates=9442 paired0=9442 skipped=0 B0=100000 delta_paid=0 grh=1`
- Records: 9442 `PAIRED`, 0 `SKIP`, all e=0. Params: t10 n=19 B=5
  d=64 index=512, S=[2,3,3253,346501,17594986063,58665747109],
  plateau A=10.5 B_taper=27.5.

## Exact verification

1. Existing verifier run as instructed:
   `python3 drafts/bddf_t10_pairing.py --verify-log /tmp/swarm98_t10/slot.log`
   under a local 300s cap (memory tight): **EXIT:124 (cap), no RESULT
   line** — pure-Python Bareiss/Faddeev–LeVerrier verified a prefix of
   908 records through p=7369, 0 rejected, 0 unverified, then was
   killed by the cap. Same bottleneck as t11/C13 (~45min SIGTERM);
   not scored as a pass on its own.
2. Full exact verification by GP arithmetic (no bnf/class-group
   trust; the t11/C13-sheet rule), script in `/tmp` only: per deduped
   record (p,r,e=0,alpha=A(z)/den) Python-side p prime, p<=100000,
   p not in S, p∤index=512, g(r)=0 mod p, den not divisible by p,
   A(r)=0 mod p; GP-side exact `|polresultant(g,A)| = p*den^19`
   (i.e. |N(alpha)|=p, g monic) and for den>1
   `charpoly(Mod(A,g)/den)` all-integer coefficients (alpha integral).
   Then (alpha) ⊆ (p,z-r) with equal norm p, so (alpha)=(p,z-r),
   [p]=0 in Cl_true, a fortiori [p] in G_S+2Cl_S. Agrees with the
   pure-Python verifier on all 908 prefix records it reached.

```
GPRESULT checked=9442 bad=0   (gp_rc=0, gp_elapsed=12.8s)
RESULT fast_verify t=10 records=9442 dupes=0 python_bad=0 W_paired=32.859971 A=10.5 Bt=27.5 logD=81.705625 ceil=23.315356 margin_excl_S=+9.544615 d=64 delta_paid=0 grh=1
EXIT:0
```

Every candidate certified; rho=1 of candidate weight (degree-1,
non-S, p<=100000).

## Margin: certified (numeric gate), excl-S

Ceiling recomputed from export `fieldDisc`
(`drafts/t10_selmer_fast_v3.json`, log|D_K|=81.705625) via scorer
functions `h_integral`/`int_f_inf` (`bddf_plateau.py`):
`log|D_K| - n(gamma+log4pi) - 1 + h_integral + 4*int_f_inf/d`,
n=19, d=64, A=10.5, B_taper=27.5:

```
t10 n=19 B=5 d=64  A=10.5 B_taper=27.5 logD=81.705625
    W_paired=32.859971 ceil=23.315356 margin_excl_S=+9.544615
```

Numeric BDDF gate closes at t10 with large slack, excluding all free
S weight (W_S>=0 not computed, not needed), so it does not hinge on
G_S-contains-S / quotient accounting. Margin arithmetic is over the
exactly verified record list; certified scorer still has no PAIRED
extension, so this is not a scorer RESULT.

## Ceiling whole

`delta_paid=0 grh=1`. delta_class(t10)<=5 is NOT yet paid: numeric
margin only. Still owed: Poitou/BDDF explicit formula in Lean,
quotient/H_known accounting, certified-scorer PAIRED extension
reproducing W_paired/margin from the banked log. Closes no
curve/leaf, nothing uploadable. Next artefact: bank this slot.log
(parent, naming per t9/t11 pattern) + scorer PAIRED extension, then
Poitou package; t14+ pairing scores same shape.

Friction footer: (1) artefact bundle expands to hundreds of stale
sibling logs in /tmp — extract/hash `slot.log` only; sha pin worked
as the gate. (2) Pure-Python verifier again burned the full 300s cap
for 908/9442 records while GP exact resultant+charpoly did all 9442
in 12.8s — rule (reconfirmed from t11/C13): never gate a pairing
batch on Bareiss; run it only as a capped prefix cross-check and
quote its EXIT:124/no-RESULT honestly. Measure: next delta sheet
certifies margin from banked slot.log with 0 uncapped verifier runs.
