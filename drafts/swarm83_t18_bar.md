# swarm83 6/10 — t18 probe bar, typed (disc_pol/disc_field/index)

Date: 2026-12-21. Scope ONLY this file. NO Lean/git/heavy
CAS/dispatch. Evidence from sheets/logs/JSON only; the one
check run here is integer arithmetic on sheet constants
(no CAS). Per `drafts/swarm82_disc_sweep.md` §B: the t18
probe bar must be typed before any dispatch, because
`drafts/t17_t18_probe_plan.md:50-65` §0 pins t18 by
disc_pol only ("index unknown") yet §1 asserts "disc/index
vs §0" — read as `nf.disc == disc(g36)` that false-kills,
exactly the t3 shape (swarm82 §A).

## 0. Superseding fact: index/disc_field are now known

swarm82's premise (index unknown) is stale. Later sheets
settle all three quantities, so the bar below asserts all
three exactly — stronger than swarm82 §B's fallback
(disc_pol_ok + index_ok with index merely reported):

- disc_pol = disc(g36) = -2^68·3^34·179·891571
  ·246392311046971547·12692574480911494768673177
  = -2456677803956502257341255384512529380479488769540602749327918758517005496015837613522944
  (88 digits; `drafts/branchA_t18_t19_field_data.md:53-58`,
  restated `drafts/t17_t18_probe_plan.md:53-55`,
  `drafts/branchA_t17_t18_export.md:55-56`,
  `drafts/branchA_t18_pipeline.md:33`).
- disc_field = d_K = nf.disc
  = -142997468586341842155743820156932888813287064522772721790703872598067711574016
  = -2^34·3^34·179·891571·246392311046971547
    ·12692574480911494768673177
  (`drafts/t18_export_queue.md:149-154` pinned constants;
  JSON `"fieldDisc"` in `drafts/t18_selmer_fast_v3.json`;
  log print `drafts/pari_20261220_t18_selmer_v3.log:8`,
  earlier `drafts/pari_20261219_t18_selmer_fast1.log:3`).
- index = 131072 = 2^17 (`drafts/t18_export_queue.md:154,265`;
  JSON `"index":131072`; logs above, same lines).
- sign = [1,17] (same sources).

Consistency (integer arithmetic on the constants above,
verified this session): disc_pol = index²·disc_field
exactly, ratio 17179869184 = 2^34; disc_field's stated
factorisation multiplies out to the stated value. Note
v2 drops 68→34 and v3 stays 34: v3(index)=0. The older
expectation "3|index" (`branchA_t18_t19_field_data.md:107`,
`branchA_t18_pipeline.md:91-109`) is thereby FALSE and
must not enter any bar; likewise "index unknown / NOT
computed" (`branchA_t18_t19_field_data.md:68-77`,
`t17_t18_probe_plan.md:55`) is superseded, not a licence
to leave the bar untyped. (Polynomial is degree 35,
g = x^35+4·Σ_{i=0}^{34}x^i per `t18_export_queue.md`
§1; "g36" is the sheets' label for it — keep the label
only with that gloss, never as a degree claim.)

## 1. The bar (paste into any t18 probe/export dispatch)

```
disc_pol_ok   = (poldisc(g) == -2^68*3^34*179*891571
                   *246392311046971547
                   *12692574480911494768673177)
disc_field_ok = (nf.disc ==
  -142997468586341842155743820156932888813287064522772721790703872598067711574016)
index_ok      = (nf.index == 131072)
ratio_ok      = (poldisc(g) == nf.index^2 * nf.disc)
sign_ok       = (nf.sign == [1,17])
accept iff disc_pol_ok && disc_field_ok && index_ok
           && ratio_ok && sign_ok   (all printed, typed)
```

- Print labels typed: `disc_pol=`, `disc_field=`,
  `index=`, never bare `disc=` (the v3 exporter still
  prints bare `disc=` for nf.disc at
  `drafts/t18_selmer_fast_v3.gp:889` with an unasserted
  "disc ok" at :890 — swarm82 §B class; harmless there
  because index prints beside it, do not copy the label
  or the unasserted ok into a probe).
- RESULT line carries the five booleans by name plus
  EXIT, on every exit path (cf. t17_t18_probe_plan.md:153
  RESULT requirement, now typed).
- Kill routing: any boolean 0 = stop, report which one,
  do not proceed to bnfinit/export on a mismatched field
  (probe_plan §1 intent, preserved). A lone ratio_ok=1
  with disc_field_ok=0 is still a kill (wrong field with
  self-consistent index), not a pass.
- FORBIDDEN bar: `nf.disc == disc(g36)` in any form
  (including "disc vs §0" shorthand inherited from
  t17_t18_probe_plan.md:62-65, and any acceptance text
  quoting the 88-digit disc_pol beside nf.disc). With
  index 2^17 it fails on the correct field by a factor
  2^34 — a guaranteed false-kill, t3 shape at scale.
- modelBad/S primes are disc_pol primes
  {2,3,179,891571,246392311046971547,
  12692574480911494768673177} = S_fin exactly
  (`t18_export_queue.md` §1); here disc_field has the
  same prime support (index is a 2-power, 2 already
  ramified), so S needs no 269-style index-prime audit
  addition for t18 — state that explicitly in dispatch
  rather than re-deriving it (probe_plan:84-85 audit
  discharges to "none" for t18).

## 2. What this does not settle

- Typing the bar is not running the probe: no dispatch
  in this scope. Whether a fresh nfinit probe is even
  needed given v3 JSON/log provenance is main's call;
  if dispatched (e.g. Gate-0 nfsubfields,
  `t18_export_queue.md:104-115`), it carries §1 verbatim.
- GRH/certify status untouched: field data exact
  (nfinit), class/units GRH-conditional per v3 JSON
  provenance flags. disc/index asserts say nothing
  about certify.
- t17 bar is the sibling case (d_K=2^32·P25·P38,
  index 2^16, probe_plan:50-52) — already field-typed;
  not re-derived here.

FOLD: t18 bar is now fully typed and dispatch-ready —
disc_pol_ok vs -2^68·3^34·179·891571·246392311046971547·12692574480911494768673177, disc_field_ok vs -142997468586341842155743820156932888813287064522772721790703872598067711574016 (=-2^34·3^34·same odd part), index_ok vs 131072=2^17, ratio_ok disc_pol=index²·disc_field (arithmetically verified on sheet constants), sign_ok [1,17]; swarm82 §B's "index unknown" premise is superseded by t18_export_queue.md:149-154 + v3 JSON/logs, the old "3|index" expectation is false (v3(index)=0), and `nf.disc==disc(g36)` / bare `disc=` labels (t17_t18_probe_plan.md:62-65, t18_selmer_fast_v3.gp:889-890) are forbidden in any t18 dispatch.

## Friction footer

- Trouble: swarm82 §B was correct on its evidence but
  its premise expired — index/disc_field were settled
  in sheets (export_queue, v3 JSON/logs) that the sweep
  classified only for label risk. Rule: before typing a
  bar from a sweep's fallback, grep the curve's pinned-
  constants/JSON/log for the "unknown" quantity; a
  settled value upgrades report-only to assert-exact.
  Measure: this sheet asserts 3 exact values where the
  fallback asserted 1 + reported 1.
- Trouble: grep for t18 disc/index hits the one-line v3
  JSON (118KB line) and drowns context. Rule: grep
  sheets/logs first, JSON only for the named key with
  head-capped output. Measure: first grep returned
  138KB truncated; sheet-first grep was clean.
- Guessed: nothing computational beyond integer
  multiplication/division of sheet constants; disc_pol,
  disc_field, index values taken from sheets as cited,
  not recomputed from g (no CAS in scope).
