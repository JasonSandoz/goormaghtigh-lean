# Delta t10 pairing score — GHA 50874508993 (swarm97)

DELTA ONLY. Scored 2026-12-21 from artefact `slot.log` alone
(downloaded to `/tmp` only; 441-file bundle, stale siblings
ignored; no log banked into the repo by this score).
No git/Lean/heavy dispatch run by scorer.

Bank (slot.log identity):

```
sha256 4b6fb508ee8cb9056e87e942292a077fe4927d6ca0d66787f1836a26cf06671a
9513 lines / 3492546 bytes
```

## Slot

- Run 50874508993, workflow `heavy-slot`, conclusion success,
  head `34fc7b4dca45a3792305788402a57a936132eebf`
  (slot.log `head:` matches run headSha), `kind: gp`,
  `target: drafts/bddf_t10_pairing.gp`, GP `[2, 17, 3]`,
  elapsed_seconds 18, peak RSS 31232 kB.
- Verbatim slot.log lines:

```
START bddf_t10_pairing_gp gp=[2, 17, 3] candidates=9442 B0=100000
stage bnfinit_done clgp=1 cyc=[] fu=9 elapsed_ms=180
RESULT bddf_t10_pairing_gp candidates=9442 paired0=9442 skipped=0 B0=100000 delta_paid=0 grh=1
elapsed_seconds: 18
EXIT:0
```

Computed clgp trivial (fu=9) under GRH, so pairing degenerates
to principal witnesses; computed coverage proves no true
coverage — the alpha witnesses are the certificate, and they
are NOT exact-verified by this score (see ceiling below).

## PAIRED counts (independent recount of slot.log)

- 9442 `PAIRED`, 0 `SKIP`, 37 heartbeats; all e=0.
- 9442 unique (p,r), 0 dupes; 5934 distinct p,
  p_min=7, p_max=99991 (B0=100000).
- (p,r) list equals the candidate list in local
  `drafts/bddf_t10_pairing.gp` exactly, in order.
- Cheap checks on every record, 0 bad: p prime, p<=100000,
  p not in S_fin={2,3,3253,346501,17594986063,58665747109},
  0<=r<p, g(r)=0 mod p for g=x^19+4*(x^18+...+1), and every
  alpha is `Mod(<poly>, g)` with the expected modulus.
- NOT checked here: alpha integrality, alpha in (p,z-r)
  beyond g(r)=0, |N(alpha)|=p. That exact alpha verification
  (resultant+charpoly method of `drafts/delta_t11_t13_certified.md`,
  or `bddf_t10_pairing.py --verify-log`) is still owed; until
  it passes, W_paired below is producer-conditional, not
  certified weight.

## Margin arithmetic (excl-S; free W_S not needed)

Same method as `drafts/delta_t11_t13_certified.md`: f =
autocorrelation of trapezoid G (rise B_taper, plateau A,
fall B_taper); per-record weight
`sum_m 4*log(p)/(p^m+1) * f(m*log p)`; ceiling recomputed
from export `fieldDisc` (`drafts/t10_selmer_fast_v3.json`),
`log|D_K| - n(gamma+log4pi) - 1 + h_integral + 4*int_f_inf/d`
(-r1=-1). Formula sanity: reproduces the t11 ceiling
29.930766 from that sheet's inputs.

```
t10 n=19 B=5 d=64  A=10.5 B_taper=27.5 logD=81.705625
    D0=21.649067 h_integral=0.101261 pole=1.565029
    W_paired(producer)=32.859971 ceil=23.315356
    margin_excl_S=+9.544615
```

If every alpha verifies exactly, the numeric BDDF gate at
t10 closes with large slack excluding all free S weight
(W_S>=0, not computed here), so the result would not hinge
on G_S-contains-S / L=Cl_S-quotient accounting. Until then
the margin is conditional on the producer's PAIRED records.

## Ceiling whole

`delta_paid=0 grh=1`: delta_class(t10)<=5 is NOT paid by
this score. Owed before this margin is a proof: (1) exact
alpha verification of all 9442 records (norm/integrality/
inclusion, no bnf trust); (2) Poitou explicit formula in
Lean + quotient/H_known accounting + certified-scorer
PAIRED extension. Closes no curve/leaf, nothing uploadable.
Next artefact: exact alpha verification RESULT over the
slot.log identified by the sha256 above, reproducing
W_paired=32.859971 / margin_excl_S=+9.544615 as certified.

Friction footer: the heavy-slot artefact is the whole drafts
tree (441 files, 35M in /tmp) to retrieve one 3.4M slot.log,
and the producer RESULT alone would have hidden whether
counts/dupes/S-exclusion actually hold — rule: score from
slot.log recount + banked sha256 only, never producer counts,
and keep exact alpha verification as the named gate before
any certified-margin claim; measure next delta artefact by
certified (not producer) margin, 0 new verifier sheets.
