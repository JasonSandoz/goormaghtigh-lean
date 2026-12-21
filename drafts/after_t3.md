# after_t3 — execute-or-STOP trigger (swarm13 4/10)

Scope: ONLY this file. No Lean/git/heavy CAS run by author.

## State, quoted whole

t3 genus 2, Exact-3 threshold 0 fails by design; certify toy2
unconditional (`cert=1 clgp=1 fu=2`); probe GHA 50848709075
`RESULT t3_field_probe disc=89424 disc_ok=0 clgp_order=1 fu_count=2
n2=1 n3=2 n23=2 gp=[2, 17, 3]`, EXIT:0. Disc adjudicated:
d_K=89424=2⁴·3⁵·23 measured, pre-registered 1430784 was disc(g),
ratio 16=index² (index 4); ramified {2,3,23} unchanged, kill
conditions not triggered. Frozen params: amb=8, targets=[2,1,1],
S=[2,3,23], norm tests [[-1,2,5],[-1,3],[5,23]]. H2 open,
~81% unconditional / ~55% LTS (judgement); leaf R1.H2.R1.H1
Branch A first; nothing solved/uploadable; δ_class unbounded,
tightest t9/t12 B=2; caps frozen.

## Pre-state re-verified at writing

Head `df1dbdf`. `drafts/make_exporter.py` present;
`drafts/t3_selmer_fast_v3.gp` absent — generation is still the next
artefact. Workflow artefact glob `drafts/*.json` at
`.github/workflows/heavy-slot.yml:99`, so exporter JSON rides the
artefact.

## Execute order (main, same turn) or dated STOP

- Gate A: schema-v2 generation via make_exporter, frozen params
  above, fieldDisc 89424 (not disc(g) 1430784), certify merged from
  toy2 log; pass = EXIT:0, nfhilbert count 0, sha256 recorded, no
  hand-patching.
- Gate B: definitions-load toy RESULT; missing RESULT = failure
  (GP can exit 0 on syntax error; per-row assignments, `quit;`).
- Gate C: push within Jason's approval scope, GHA dispatch kind=gp,
  inner cap900 frozen, job timeout headroom only.
- Gate D: conjunctive artefact acceptance — slot.log EXIT + exact
  RESULT + exporter JSON in artefact + verifier same slot;
  pre-registered routing: kerDim=1 PASS shape with
  FAIL_ker_above_threshold expected (threshold 0 by design),
  kerDim=0 bug STOP, kerDim≥2 Chabauty-dead, EXIT:124 expiry
  finding, missing RESULT failure. No cap raise.
- Same-turn fold: STATUS/plan/OBLIGATIONS/status sheet, labels
  whole, replacement work launched before reporting.

Ceiling: closes no leaf/curve, δ_class untouched, no LTS upload;
t3 PASS is a pipeline/Exact-3-failure-by-design datum, not closure.

## Friction footer

t3 prep-sheet stacking (≥11 prep sheets, zero gate logs; this
sheet breaches prior expiry and logs it) + disc-kind slip +
artefact-glob gap. Rules: generation cards execute same-turn or
expire; disc constants name field-vs-polynomial kind + index;
dispatch cards grep workflow artefact globs against acceptance
bundle pre-dispatch. Next t3 artefact must be generated .gp sha +
toy RESULT + dispatch slot.log, or dated STOP; further prep sheet
returned unstaffed. Measure next swarm by artefact kind
(≥1 gate log, 0 new t3 prep sheets).
