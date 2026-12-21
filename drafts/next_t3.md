# next t3 — execute-or-STOP trigger (swarm11 4/10)

Scope: ONLY this file. NO Lean/git/heavy CAS run by author.

## State, quoted whole

- Leaf in progress: R1.H2.R1.H1 (Branch A, y≡0 mod 6) first; H2 open,
  ~81% unconditional / ~55% LTS-submittable (judgement estimates, unchanged).
  Nothing solved, nothing uploadable to Left to Solve.
- t3: genus 2, Exact-3 threshold 0 fails by design (kerDim=1 expected shape),
  certify toy2 done unconditional (`cert=1 clgp=1 fu=2`).
- Probe landed GHA run 50848709075, EXIT:0:
  `RESULT t3_field_probe disc=89424 disc_ok=0 clgp_order=1 fu_count=2 n2=1 n3=2 n23=2 gp=[2, 17, 3]`
- Disc adjudication: not a field mismatch. Acceptance constant was polynomial
  disc(g)=1430784=2⁸·3⁵·23; probe measured field disc d_K=89424=2⁴·3⁵·23;
  ratio 16=index² (index 4, consistent with zk denominators). Ramified
  {2,3,23} unchanged; kill conditions not triggered (clgp=1, fu=2, n2=1,
  n3=n23=2).
- Frozen G2 params: amb=8, targets=[2,1,1], S=[2,3,23],
  norm tests `[[-1,2,5],[-1,3],[5,23]]`, M 8×8.
- Pre-state at writing: `make_exporter.py` present,
  `drafts/t3_selmer_fast_v3.gp` absent — generation is the next artefact.
  Workflow artefact glob `drafts/*.json` (heavy-slot.yml:99) so exporter JSON
  rides the artefact; gap closed, re-grep rule stands.

## Next order (main, same turn or dated STOP)

1. Gate A — generate schema-v2 exporter directly via make_exporter with frozen
   params above, certify merged from toy2 log (skip v1). Pass: EXIT:0,
   nfhilbert count 0, sha256 recorded, no hand-patching.
2. Gate B — definitions-load toy: per-row GP assignments, `quit;`, toy RESULT
   required. Missing RESULT = failure (GP exits 0 on syntax error).
3. Gate C — GHA dispatch: kind=gp, target generated .gp, inner cap900 frozen,
   timeout_minutes=30 headroom only, parallel per-target concurrency.
   Push of generated .gp rides Jason's authorised H2/GHA queue scope.
4. Gate D — conjunctive artefact acceptance parsed from slot.log + JSON:
   EXIT + exact RESULT + export JSON sha + verifier same slot.
   Pre-registered routing: kerDim=1 = PASS shape with
   FAIL_ker_above_threshold expected (threshold 0 by design);
   kerDim=0 = bug, STOP; kerDim≥2 = Chabauty-dead route;
   EXIT:124 = expiry-as-finding, no cap raise; missing RESULT = failure.
   Verifier `--allow-over-threshold` is non-canonical, label it.
5. Same-turn fold: STATUS/plan/OBLIGATIONS/status sheet supersede-in-place,
   stale-phrase grep, replacement work launched before reporting.
   Ceiling: closes no leaf, δ_class untouched, no LTS upload from t3 alone.

## Do-not list

- No cap escalation, no tolerance widening, no hand-edited survivor tables.
- No quoting disc without kind: d_K vs disc(g) named separately, index stated.
- No further t3 prep sheet: next t3 artefact must be generated .gp sha +
  toy RESULT log + dispatch RESULT, or a dated STOP.

## Friction footer

Trouble: t3 prep-sheet stacking across many swarms (≥10 prep artefacts,
zero gate logs) while the generated exporter still does not exist; expiry
clauses written in prior sheets were breached by staffing another sheet,
this one included — logged, not hidden. Also disc-kind slip
(disc(g) vs d_K) burned an adjudication cycle, and the workflow artefact
glob originally would have dropped the exporter JSON from a green slot.
Smallest fixing rules: (1) generation cards execute same-turn or expire —
next staffing of an expired lane must be a gate artefact or dated STOP,
prep assignment returned unstaffed; (2) discriminant constants name
field-vs-polynomial kind + index in the probe spec; (3) dispatch cards
grep workflow artefact-copy globs against their acceptance bundle before
dispatch. Expected effect: prep:gate ratio falls, green-but-unfoldable
slots stop. Measure next swarm by artefact kind: ≥1 t3 gate log,
0 new t3 prep sheets; keep/revise/prune by that count.
