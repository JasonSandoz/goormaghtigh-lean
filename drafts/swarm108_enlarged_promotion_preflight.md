# swarm108 — enlarged-Gamma promotion preflight (light only)

Date: 2026-12-21. Scope honoured: no git, no Lean, no heavy CAS, no
GHA; timeouts ≤300s; only this file written. Source:
`drafts/swarm107_enlarged_generator_result.md`. H2 OPEN;
`delta_paid=0`, `closes=0`. Quotable form only:
`tag=im_eq_pi2Gamma_enlarged, GRH=1, Stage-1` (+ `[269]` at C13).
Nothing here closes C13 or t15.

## Verified this run (EXITs)

Memory at run time was tight: MemAvailable 331 MB before the
generator check, 273 MB after mutations (`free -m`, total 7997 MB).
Both Python gates are sub-second-to-~1s and ran fine; Lean must not
be started by anyone until main's serialized slot and memory gate.

1. Hashes (all match swarm107 pins), EXIT:0:
   - `drafts/swarm107_h2_stoll_cond2_bridge_enlarged.lean`
     sha256 `de60d0e1b47f36d5e0e2cf54e51209023de502da88dafd7fc3c71f03b06d6389`,
     1748 lines (landed bridge 1497 lines,
     sha256 `0bc6d5d3301e2249be89bfe5f67d83b640273588199d528ea82171f6b778279a`,
     unchanged before/after this preflight).
   - `drafts/gen_cond2_bridge.py`
     sha256 `6057d16258a1ebbf8db16f73f9c392b24f987c3c2760fd3ab498fa69b94351ff`.
   - `drafts/swarm105_orbit_cond2_verify.json`
     sha256 `fc476b7bc7dbe25ff08b2fbafa4d11556e35e016e1d72edfb20bb132fa2b87c9`.
   - `drafts/swarm107_enlarged_mutations.py`
     sha256 `0510e551730ca231065a5ea9474d30aceedc5d3be5a4e4ff35683bc6a23e4644`.
2. Generator `--check` vs staging (canonical inputs from swarm107
   promotion block, `--out` pointed at staging, `--check` appended;
   never writes), EXIT:0, 0.22s:
   `RESULT check PASS ... byte-identical sha256=de60d0e1...6389`,
   with `C13-enlarged(s=2,basis=D0,D5,|pi2|=|im|=4,q_computed=0)` and
   `t15-enlarged(s=5,basis=D0,D3,D6,D9,D15,|pi2|=|im|=32,q_computed=0)`.
   Same 12 stderr warnings as the landed emit (C7/C13 no Selmer file
   passed; t6/t8 header.grh=null sourced to Selmer certify; RREF
   imSigmaBasis notes) — no new warning from the enlarged rows.
   Exact command run:

   ```sh
   cd ~/workspace/goormaghtigh-lean
   timeout 300 python3 drafts/gen_cond2_bridge.py \
     --c7 drafts/stoll_q_c7_export.json \
     --c13 drafts/stoll_q_c13_export.json \
     --t6 drafts/stoll_q_t6_export.json --t6-selmer drafts/t6_selmer_fast_v3.json \
     --t8 drafts/stoll_q_t8_export.json --t8-selmer drafts/t8_selmer_fast_v3.json \
     --t5 drafts/stoll_q_t5_export.json --t5-selmer drafts/t5_selmer_fast_v3.json \
     --c19 drafts/stoll_q_c19_export.json --c19-selmer drafts/c19_selmer_export.json \
     --t12 drafts/stoll_q_t12_export.json --t12-selmer drafts/t12_selmer_fast_v3.json \
     --t14 drafts/stoll_q_t14_export.json --t14-selmer drafts/t14_selmer_fast_v3.json \
     --t10 drafts/stoll_q_t10_export.json --t10-selmer drafts/t10_selmer_fast_v3.json \
     --t11 drafts/stoll_q_t11_export.json --t11-selmer drafts/t11_selmer_fast_v3.json \
     --t4-selmer drafts/t4_selmer_fast_v3.json \
     --c13-enlarged-selmer drafts/c13_selmer_export.json \
     --c13-enlarged-orbit drafts/swarm105_orbit_cond2_verify.json \
     --t15-enlarged-selmer drafts/t15_selmer_fast_v3.json \
     --t15-enlarged-orbit drafts/swarm105_orbit_cond2_verify.json \
     --out drafts/swarm107_h2_stoll_cond2_bridge_enlarged.lean --check
   # EXIT:0, RESULT check PASS byte-identical
   ```

3. Mutations (in-process, tempfiles only, inspected before running),
   `timeout 300 python3 drafts/swarm107_enlarged_mutations.py`,
   EXIT:0, 1.1s:
   `RESULT swarm107_enlarged_mutations rejected=51/51
   cli_q_refused=1 unknown_slice_refused=1 reuse_gate=1 EXIT:0`.
   Unmutated C13 and t15 both ACCEPT.
4. Static scans, EXIT:0: staging has 77 `^theorem` vs landed 69
   (+8 enlarged: `shape/span_gamma/cond1/cond2` × C13/t15 at lines
   1528/1539/1544/1552 and 1663/1674/1679/1687); diff vs landed
   bridge = 252 added lines, 1 removed line (header title);
   `sorry|native_decide|axiom ` occurs only in 2 header comment
   lines (222, 273), never in code.

Verdict: staging is byte-stable under regeneration and the refusal
gate is live. Promotion is a main-agent serialized Lean decision,
not blocked on any light gate.

## Exact serialized promotion command for main (verbatim swarm107)

Promote by regenerating (not hand-copying staging), then check +
axioms. Preconditions: serialized Lean slot, memory gate satisfied
(MemAvailable was 273–331 MB at preflight — do not start Lean on
that), caps as written (600s; raising them is Jason's call).

```sh
cd ~/workspace/goormaghtigh-lean
python3 drafts/gen_cond2_bridge.py \
  --c7 drafts/stoll_q_c7_export.json \
  --c13 drafts/stoll_q_c13_export.json \
  --t6 drafts/stoll_q_t6_export.json --t6-selmer drafts/t6_selmer_fast_v3.json \
  --t8 drafts/stoll_q_t8_export.json --t8-selmer drafts/t8_selmer_fast_v3.json \
  --t5 drafts/stoll_q_t5_export.json --t5-selmer drafts/t5_selmer_fast_v3.json \
  --c19 drafts/stoll_q_c19_export.json --c19-selmer drafts/c19_selmer_export.json \
  --t12 drafts/stoll_q_t12_export.json --t12-selmer drafts/t12_selmer_fast_v3.json \
  --t14 drafts/stoll_q_t14_export.json --t14-selmer drafts/t14_selmer_fast_v3.json \
  --t10 drafts/stoll_q_t10_export.json --t10-selmer drafts/t10_selmer_fast_v3.json \
  --t11 drafts/stoll_q_t11_export.json --t11-selmer drafts/t11_selmer_fast_v3.json \
  --t4-selmer drafts/t4_selmer_fast_v3.json \
  --c13-enlarged-selmer drafts/c13_selmer_export.json \
  --c13-enlarged-orbit drafts/swarm105_orbit_cond2_verify.json \
  --t15-enlarged-selmer drafts/t15_selmer_fast_v3.json \
  --t15-enlarged-orbit drafts/swarm105_orbit_cond2_verify.json \
  --out drafts/h2_stoll_cond2_bridge.lean
# expect sha256 de60d0e1b47f36d5e0e2cf54e51209023de502da88dafd7fc3c71f03b06d6389
sha256sum drafts/h2_stoll_cond2_bridge.lean \
  | tee drafts/check_20261221_cond2_bridge_enlarged.log
timeout 600 lean drafts/h2_stoll_cond2_bridge.lean \
  >> drafts/check_20261221_cond2_bridge_enlarged.log 2>&1; echo EXIT:$?
cp drafts/h2_stoll_cond2_bridge.lean drafts/cond2_enlarged_axioms_scratch.lean
cat >> drafts/cond2_enlarged_axioms_scratch.lean <<'LEAN'
#print axioms GoormaghtighH2StollCond2.shape_c13_enlarged
#print axioms GoormaghtighH2StollCond2.span_gamma_c13_enlarged_eq_univ
#print axioms GoormaghtighH2StollCond2.cond1_c13_enlarged
#print axioms GoormaghtighH2StollCond2.cond2_c13_im_eq_pi2Gamma_enlarged
#print axioms GoormaghtighH2StollCond2.shape_t15_enlarged
#print axioms GoormaghtighH2StollCond2.span_gamma_t15_enlarged_eq_univ
#print axioms GoormaghtighH2StollCond2.cond1_t15_enlarged
#print axioms GoormaghtighH2StollCond2.cond2_t15_im_eq_pi2Gamma_enlarged
LEAN
timeout 600 lean drafts/cond2_enlarged_axioms_scratch.lean \
  > drafts/check_20261221_cond2_bridge_enlarged_axioms.log 2>&1; echo EXIT:$?
# expect 8x "does not depend on any axioms" (no native_decide, no sorryAx)
```

If the regenerated sha256 is not `de60d0e1...6389`, stop: inputs or
generator drifted since swarm107; re-run the `--check` above against
staging to localise before any Lean run. Keep the staging file until
both Lean EXIT:0 land (it is the byte-identical fallback/diff base).

## Risks / owed after promotion

- Lean cost unmeasured: +8 `decide +kernel` theorems, t15 enlarged
  enumerates |pi2|=|im|=32; kernel decide on the enlarged rows has
  never run. EXIT:124 (600s cap) or OOM under current memory
  pressure are the live failure modes; cap raise / shape change is
  Jason's decision, not a silent retry.
- Promotion overwrites the landed 69-theorem bridge in place
  (sha `0bc6d5d3...279a`); existing rows are byte-unchanged per
  diff, but the axioms gate above covers only the 8 new theorems —
  main may want the full-bridge axioms recount in the same slot.
- Semantics unchanged by promotion: GRH=1, Stage-1 (not
  true-annihilator), `q_computed=0`, C13 `[269]` omitted prime,
  C13 q row remains primary until main decides otherwise;
  Coleman logs of new basis generators, delta_class/GRH removal,
  and `[269]` discharge remain separate owed lanes.
- Status/queue/obligations sheets update only after both Lean
  EXIT:0 (t15 halving fork retired-for-cond2, C13 second route,
  vacuity-screen headline superseded dated, S1c basis-only wording);
  updating them on preflight alone would overclaim.

RESULT swarm108_enlarged_promotion_preflight check=PASS byte_identical=1 sha256=de60d0e1b47f36d5e0e2cf54e51209023de502da88dafd7fc3c71f03b06d6389 mutations=51/51 theorems=77_vs_69 lean_run=0 bridge_in_place_edited=0 mem_available_mb=273-331 delta_paid=0 closes=0 EXIT:0

Friction footer: swarm107's result file gives the promotion command
but the `--check`-vs-staging command only in prose ("`--check` same
inputs vs staging"), so this slot had to reconstruct it from the
promotion block and confirm `--check` semantics from `--help`
(regenerate in memory, diff vs `--out`, never writes). Smallest
fixing rule: a generator result that stages an artefact prints the
exact `--check` command for the staging path alongside the promotion
command, so preflight is copy-paste, not reconstruction. Measure:
next staging result contains a runnable `--check` block naming the
staging file (this file's §2 command is the template).
