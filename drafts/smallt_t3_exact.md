# small-t t3 exact queue — probe / Selmer / p13 Coleman (swarm74 7/7, 2026-12-21)

Scope: this file only. No Lean/git/heavy CAS/commit run by author.
Live routing: `drafts/finish_smallt.md` §2 steps 1–4; exact commands
in `drafts/t3_next_exact.md` §1–§6 (not duplicated here — one source).
Design: `drafts/t3_small_curve_pipeline.md` G1–G6. H2 open; nothing
here closes t3 or H2.

## 0. Artefact existence at writing (2026-12-21, ls-verified)

- PRESENT: t3 certify DONE — `drafts/pari_20261219_t3_certify_toy2.log`:
  `RESULT t3_certify mode=full cert=1 clgp=1 fu=2 total_ms=24`
  (gp [2,17,4]). Cite toy2, never toy1 (no RESULT). Do not rerun.
- ABSENT: field-probe log, Selmer exporter/JSON/verifier log,
  Sage Coleman probe/production logs, `sage_coleman_t3_p13.py`.
  Next artefact must be the probe log (§1), not another sheet.
- Launch gate (Jason defaults 2026-12-21, B+D): heavy CAS main-held,
  one at a time, MemAvailable ≥1024 MiB + SwapFree ≥512 MiB logged at
  launch minute. Caps frozen; expiry = record, never extend in-slot.

## 1. Route (pre-registered, do not misread as failure)

Genus 2, rank 1 expected. NOT Exact-3: threshold t−3=0, expected
kerDim=1, slack=−1. Exporter `FAIL_ker_above_threshold` and verifier
non-canonical are the expected outcomes. No Stoll cond2/halving at t3.
Closure = rank=1 (G3) + p=13 Coleman/MW-sieve (G4) together; sieve
alone does not close. Model u=4y, v=16(2x+1),
v²=u⁵+4u⁴+16u³+64u²+256u+256; #C3(F13)=16; known disks (0,3),(0,10)
mod13 (+∞); orbit sieve already green.

## 2. Exact serial queue (main only)

1. **G1 field probe** — PARI cap 300s, seconds expected.
   Command: `t3_next_exact.md` §1 verbatim (top-level GP only,
   `quit;`, RESULT required; missing RESULT = failure even EXIT:0).
   Accept all: disc=2⁸·3⁵·23=1430784; zk={1,z,z²,z³/2,z⁴/2} up to
   basis change; clgp order 1; fu=2 matching u1=−3−z,
   u2=(−2−4z−4z²−z³)/2 up to *recorded* unit equivalence; n2=1
   prime above 2. Kill: hK>1 / disc or basis mismatch / n2≠1 →
   stop, re-examine ambient + rank-1 claim; do not run exporter
   on guessed amb/targets.
2. **G2 fast Selmer** — cap 900s. amb/targets ONLY from probe dec
   counts n2,n3,n23 (S={2,3,23}, no omitted model-bad prime):
   amb=3+n2+n3+n23 (must equal template 4+n3+n23 iff n2=1),
   targets=[2,n3−1,n23−1], norm tests `[[-1,2,5],[-1,3],[5,23]]`
   (least nonsquares 3→2 in pair shape, 23→5). Command §2.
   Accept: kerDim=1, kerEqD0=1, Md0ok=1, isoUsed=0 (else quote
   kerDimUpper=kerDim+isoUsed), gate FAIL_ker_above_threshold
   EXPECTED. kerDim=0 → bug (d0≠0 in ker). kerDim≥2 → rank could
   be 2=genus, Chabauty dies: stop, re-scope, do not staff Coleman.
   Expected kerDim is a report, never an assert; do not hand-patch
   generated `.gp`.
3. **Schema-v2 + verifier** (light; no CAS slot for verifier):
   v1 JSON is discovery only. Re-export v2, certify in-export
   (certifyMode=2, certifyResult=1 from toy2; threshold=0,
   expectedKerDim=1), then verifier `--allow-over-threshold
   --require-no-omitted --expect-t 3 --expect-primes 2,3,23`,
   exit 0 required, `--canonical` NOT passed (non-canonical by
   design). If exporter cannot emit t3 v2: wording ceiling is
   "kerDim=1 exporter-asserted, cert=1 separate log" — never
   "unconditional/verifier-backed" — and queue exporter fix.
4. **G3 rank exactly 1** (light python; may run while Coleman
   waits for CAS slot, nothing else parallelises): reconcile
   jac-order tables first (7,23,24,109 vs 7,35,120,133,208 —
   different primes, one recomputed table+script before either
   cited); D0 nontorsion via gcd=1 + labelled reduction bridge
   OR −z nonsquare witness (compute p,r for t=3); rank≤1 via
   labelled B3. Output rank=1, Sha[2]=0 in D0 normalisation,
   bridges labelled. Kill: tables irreconcilable / D0 torsion
   not excluded → annihilator count g−r=1 unfounded, stop
   before Sage.
5. **G4 Coleman probe** — Sage caps 300s/900s, commands §5
   (`--t 3 --prime 13 --disk zeroZero --probe` then
   `--probe-coleman`). RESULT required each; record exact Sage
   calls + basis factor (ω_i=u^i du/(2v) vs Sage basis) before
   trusting any number. Probe fail → fix names, rerun probe
   only; never jump to production precision. Cheapest Coleman
   test in project (genus 2, 1 annihilator) — failure here is
   early warning for Branch B p=3 plan.
6. **G4 production 16-disk** — script owed
   (`drafts/sage_coleman_t3_p13.py`, swarm-written, main-run),
   cap 1800s, spec frozen before running: prec≥6, guard recorded;
   log vector L from (0,3); annihilator a primitive, a·L=0
   mod13^prec; c0 all 16 disks; gate stated as α₀-unit or c_e
   Newton polygon (never j0 — Branch A audit), `gate=` field in
   brief+export; off known disks c0≠0 mod13 or first coeff unit;
   known disks c1 unit mod13 (simple zero) + tail bound.
   JSON + independent light verifier (parameterised, no
   hardcoded dims) before any Lean use. Kill: c1=0 mod13 →
   subdisk mod13² refinement, re-queue, do not force; a=0
   mod13 → precision/generator wrong, stop.
7. **G5/G6 wiring** (Lean serialized main-only, minimal Mathlib
   imports): structure v2 first (do NOT instantiate current
   ChabautyHypotheses — no membership field); per-field
   OBLIGATIONS rows at creation; then instance → no_repunit_six
   → h_zone3_t3 → `closed_small_t` t-split (t4/t5 fields remain)
   → R3 H4 still needs t=2 leaf scoped explicitly + t4/t5 wiring.
   Docs updated same turn as each EXIT:0; one live status sheet.

## 3. Acceptance / honesty (all steps)

RESULT + EXIT + tool/version/GRH flag in every log; acceptance =
RESULT + export + verifier bundle where applicable. kerDim quoted
with slack vs threshold 0 in same line; GRH/Stage-1 labels ride
every number. Certify covers class/unit side only, merged in-export
at step 3 before unconditional wording. Rename Zone3→C3 in new files.

## Friction footer

- Trouble: t3 queue already exact in `t3_next_exact.md` (2026-12-19)
  yet zero gate artefacts exist two days later, while finish sheets
  restate it — sheet-stacking over an unrun 300s probe, same pattern
  as t9 paircheck. Rule: exact-queue sheets open with dated artefact
  existence + launch gate (done §0); next t3 artefact must be the
  probe log, and any new t3 sheet before it must name why the probe
  did not launch (memory gate reading, not "queued").
- Trouble: certify log named "toy2" is the real full certify —
  miscite/rerun trap (toy1 has no RESULT). Rule: name certify logs
  by mode+RESULT, never "toy", when run is real; cite toy2 verbatim
  until renamed by a docs fold.
- Guessed: probe/Selmer seconds (extrapolated certify 24ms; caps
  300/900 kept); Coleman prec≥6/cap1800 (no t3 Sage timing on disk;
  step 5 probe measures first); n2=1 gated, not assumed.
