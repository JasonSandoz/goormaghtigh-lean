# later t3 — execute-or-STOP trigger (swarm14 4/10)

Scope: ONLY this file. No Lean/git/heavy CAS run by author.

## State quoted whole
t3 genus 2, Exact-3 threshold 0 fails by design; certify toy2
unconditional (`cert=1 clgp=1 fu=2`); probe GHA 50848709075
`RESULT t3_field_probe disc=89424 disc_ok=0 clgp_order=1 fu_count=2
n2=1 n3=2 n23=2 gp=[2, 17, 3]`, EXIT:0. Disc adjudicated:
d_K=89424=2^4·3^5·23 vs disc(g)=1430784=2^8·3^5·23, ratio
16=index^2 (index 4); ramified {2,3,23} unchanged. Frozen params
amb=8, targets=[2,1,1], S=[2,3,23], norm tests
[[-1,2,5],[-1,3],[5,23]]. H2 OPEN ~81%/55% judgement,
R1.H2.R1.H1 Branch A first, nothing solved/uploadable.

## Pre-state re-verified at writing (head 5d136d3)
- `drafts/t3_selmer_fast_v3.gp` absent — generation is next artefact.
- Workflow artefact glob `cp drafts/*.json slot-out/` at
  heavy-slot.yml:99 — exporter JSON rides artefact.

## Execute-or-STOP order (main, same turn)
Gate A: generate schema-v2 exporter via make_exporter.py with frozen
params above, certify merged from toy2 log; pass = EXIT:0,
nfhilbert count 0, sha256 recorded, no hand-patching.
Gate B: definitions-load toy RESULT (missing RESULT = failure;
GP exits 0 on syntax error).
Gate C: push + GHA dispatch kind=gp, inner cap900 frozen,
timeout_minutes headroom only, parallel per-target.
Gate D: conjunctive artefact acceptance parsed from slot.log
(EXIT + RESULT + JSON + verifier same slot); pre-registered routing:
kerDim=1 PASS shape with FAIL_ker_above_threshold expected,
kerDim=0 bug STOP, kerDim>=2 Chabauty-dead, EXIT:124 expiry
finding, missing RESULT failure. No cap raise.
Same-turn fold STATUS/status_2217/plan/OBLIGATIONS; ceiling:
closes no leaf, delta_class untouched, no LTS upload.

## Friction footer
Prep:gate failure: >=12 t3 prep sheets, zero gate logs, expiry
breached by staffing this sheet and logged. Rules: generation
cards execute same-turn or expire; disc constants name kind+index
(d_K vs disc(g)); dispatch cards grep workflow artefact globs
against acceptance bundle pre-dispatch. Next t3 artefact must be
generated .gp sha + toy RESULT + dispatch slot.log, or dated STOP;
further prep sheet returned unstaffed. Measure next swarm by
artefact kind (>=1 gate log, 0 new t3 prep sheets).
