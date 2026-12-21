# Final t3 — execute-or-STOP

Scope: this file only. No Lean/git/heavy CAS run by author.

## State, quoted whole

- Leaf in focus: R1.H2.R1.H1 (Branch A). H2 remains **OPEN**;
  ~81% unconditional / ~55% LTS-submittable are judgement estimates,
  not measurements. Nothing is solved or uploadable to Left to Solve.
- t3 is genus 2, small-t slice. Exact-3 threshold is 0 and fails by
  design; t3 therefore cannot close by the standard threshold route
  and needs its own Chabauty/small-t treatment. Do not quote t3 as
  threshold-passing.
- Certify toy2 landed: `cert=1 clgp=1 fu=2` (unconditional field
  data for the toy rung; labels travel with the numbers).
- Probe run 50848709075 landed:
  `RESULT t3_field_probe disc=89424 disc_ok=0 clgp_order=1 fu_count=2 n2=1 n3=2 n23=2 gp=[2, 17, 3]`,
  EXIT:0.
- Disc adjudication: measured 89424 = 2^4·3^5·23 is the **field**
  discriminant d_K; pre-registered 1430784 = 2^8·3^5·23 was the
  **polynomial** discriminant disc(g). Ratio 16 = index^2, index 4.
  Spec bug, not a field mismatch. Ramified set {2,3,23} unchanged;
  kill conditions not triggered.
- Frozen G2 parameters: amb=8, targets=[2,1,1], S=[2,3,23],
  norm tests `[[-1,2,5],[-1,3],[5,23]]`, fieldDisc 89424.
- Pre-state re-verified at writing: `drafts/t3_selmer_fast_v3.gp`
  is absent; `make_exporter.py` present; workflow artefact glob
  `cp drafts/*.json slot-out/` present at heavy-slot.yml:99, so the
  exporter JSON rides the artefact.

## Execute order (main only, same turn or dated STOP)

1. **Gate A — generation.** Generate schema-v2 exporter directly via
   `make_exporter.py` with the frozen parameters above; certify data
   merged from the toy2 log; skip v1 entirely. Pass = EXIT:0,
   nfhilbert count 0, sha256 recorded, no hand-patching of the
   generated `.gp`. Any parameter drift = STOP, re-derive, do not
   dispatch.
2. **Gate B — definitions-load toy.** Per-row GP assignments,
   `quit;` terminator, toy RESULT line required. Missing RESULT =
   failure even at EXIT:0 (GP exits 0 on syntax error).
3. **Gate C — dispatch.** Push generated exporter (within Jason's
   approval scope), then GitHub Actions heavy-slot, kind=gp,
   inner timeout cap900 frozen, job timeout = headroom only.
   Parallel per-target concurrency; do not dispatch a duplicate
   target while one is in flight.
4. **Gate D — acceptance.** Conjunctive, parsed from artefact
   `slot.log`, never from run conclusion alone: EXIT line +
   exact RESULT + exporter JSON in artefact + sha256 + head sha.
   Missing RESULT/EXIT = failure. Then verifier same slot;
   `--allow-over-threshold` is non-canonical and must be labelled
   as such wherever quoted.

## Pre-registered routing

- kerDim=1 with `FAIL_ker_above_threshold`: expected PASS shape
  (threshold 0 fails by design). Proceed to Chabauty/small-t card.
- kerDim=0: bug. STOP; do not quote as a stronger result.
- kerDim≥2: Chabauty-dead at this rank; record and reroute, no
  cap raise, no tolerance widening.
- EXIT:124: expiry is a finding. Record verbatim; longer cap is a
  Jason decision, never extended in-slot.
- Missing RESULT: failure regardless of EXIT.

## Ceiling

A t3 PASS closes no leaf and no reduction, pays nothing toward
δ_class (tightest slack B=2 at t9/t12, δ_class still unbounded),
and authorises no Left to Solve upload. Upload only when a leaf is
genuinely proved: checked EXIT:0, standard axioms only
{propext, Classical.choice, Quot.sound}, LTS lint clean, zero
labelled debt. R3 stays held; caps stay frozen.

## Do-not list

- No further t3 prep sheet. Next t3 artefact must be the generated
  `.gp` sha + toy RESULT log + dispatch artefact, or a dated STOP
  recorded in STATUS.
- No hand-edited survivor/kernel tables; generated certificates are
  recomputed and asserted, never copied into Lean by hand.
- No quoting disc constants without kind (field vs polynomial)
  and index.
- No bare "H1": fully-qualified leaf names only
  (R1.H2.R1.H1 vs R1.H1 vs R3.H1).

## Friction footer

Trouble: t3 lane stacked ≥12 prep sheets with zero gate logs;
generation cards were written repeatedly instead of executed, and
expiry clauses were breached by staffing each new sheet, including
this one. Earlier friction in-lane: disc(g)/d_K constant slip
(16×) and a workflow artefact-glob gap that would have burned a
green slot (now fixed, `drafts/*.json` at :99).

Rule (smallest fix): a generation/execute card is executed the
same turn it is written or it expires; an expired lane gets one
execute-or-STOP trigger, then is returned unstaffed until a gate
artefact or dated STOP lands. Disc constants always name kind +
index. Dispatch cards grep workflow artefact-copy globs against
their acceptance bundle before dispatch.

Apply/measure: next swarm is measured by artefact kind — target
≥1 t3 gate log (generated `.gp` sha, toy RESULT, or dispatch
slot.log), 0 new t3 prep sheets. Keep/revise/prune the rule by
that count.
