# swarm5 4/10 — t3 exporter generation: exec/apply sheet

Scope ONLY this file. NO Lean/git/heavy CAS run by author; nothing
committed/pushed/submitted. Main agent executes. This sheet expires
after one swarm unapplied — next t3 artefact must be the generated
`.gp` sha + toy log + dispatch RESULT, not another sheet.

## State quotable whole

t=3 small curve, genus 2, Exact-3 threshold 0 fails by design
(expected kerDim=1). Probe GHA 50848709075:
`RESULT t3_field_probe disc=89424 disc_ok=0 clgp_order=1 fu_count=2
n2=1 n3=2 n23=2`. Adjudicated: d_K=89424=2^4·3^5·23;
1430784=disc(g), ratio 16=index², index 4 — spec bug, not field
mismatch. Ramified S=[2,3,23] unchanged. Certify toy2 done
(`cert=1 clgp=1 fu=2`, `drafts/pari_20261219_t3_certify_toy2.log`).
Pre-state re-verified at writing: `drafts/make_exporter.py` present,
`drafts/t3_selmer_fast_v3.gp` **absent** — generation is the next
artefact. Workflow artefact glob `drafts/*.json` (heavy-slot.yml:99)
so exporter JSON rides artefact; re-grep before dispatch.

## Exec order (main only, caps frozen)

1. **Gate A — generate schema-v2 directly** (skip v1), frozen params
   t=3, S=[2,3,23], amb=8, targets=[2,1,1], M 8×8, norm tests
   `[[-1,2,5],[-1,3],[5,23]]`, fieldDisc=89424 (never 1430784 as
   d_K), certify merged from toy2 log. Exact command per
   `drafts/gate_t3_gen_exec.md` Gate A. Pass: EXIT:0,
   `grep -c nfhilbert` = 0, 89424 present / 1430784 absent-or-
   labelled disc(g), sha256 recorded, no hand-patching generated
   output (drift = regenerate, never edit).
2. **Gate B — definitions-load toy**: per-row assignments only,
   `quit;` terminator, toy RESULT required; missing RESULT =
   failure even at EXIT:0 (GP exits 0 on syntax error).
3. **Gate C — dispatch** GHA heavy-slot, kind=gp,
   target=`drafts/t3_selmer_fast_v3.gp`, inner_timeout_seconds=900
   frozen, job timeout headroom only, parallel-safe per-target.
   Push of generated .gp rides Jason's authorised queue scope;
   record head sha in fold.
4. **Gate D — acceptance bundle**: slot.log EXIT + exact RESULT +
   exporter JSON in artefact + verifier same slot. Pre-registered
   routing: kerDim=1 = PASS shape with FAIL_ker_above_threshold
   expected (threshold 0 by design, not a failure); kerDim=0 = bug,
   STOP; kerDim≥2 = Chabauty-dead routing; EXIT:124 = expiry as
   finding, no cap raise; missing RESULT = failure.
5. **Fold same turn**: STATUS/status_2217 supersede-in-place,
   plan/OBLIGATIONS/README on material change, labels whole
   (t3 kerDim vs threshold 0, certify-backed unconditional field,
   Coleman/Chabauty still owed). No leaf/reduction closed by t3
   alone; nothing uploadable to LTS from this slot.

## Do-not list

No nfhilbert exporter; no v1 schema; no hand-edited survivor tables;
no cap escalation in-slot; no quoting disc(g) as d_K; no bare "H1"
(leaf is R1.H2.R1.H1 Branch A; t3 is small-t wiring inside it).

## Friction footer

Trouble: t3 accumulated probe/adjudication/apply/gate sheets while
the generated exporter — a light local artefact — stayed absent;
prep:gate ratio regressed again. Rule (smallest fix): generation
cards ship with the exact command and are executed by main in the
same turn they are accepted; a fourth t3 prep sheet is returned
unstaffed. Measure: next t3 artefact is .gp sha + toy RESULT +
dispatch log. Also: discriminant constants must name field vs
polynomial kind + index (the 16× disc slip), and dispatch cards
grep workflow artefact-copy globs against their acceptance bundle
before dispatch.
