# t3 G2 exporter generation — gate execution card (2026-12-21)

Scope: this file only. No Lean/git/heavy CAS run by author.
H2 open; t3 is small-t (genus 2), not a solved reduction,
nothing uploadable. Main agent executes; generation is light
local python, the exporter run is one GHA heavy-slot dispatch.
Sources: `drafts/apply_t3_exporter_gen.md`,
`drafts/impl_t3_g2_exporter.md` (this card is the gate
checklist for those, not a fork).

## 0. Pre-state re-verified at writing

- `drafts/t3_selmer_fast_v3.gp` absent — generation is the
  next artefact. `drafts/make_exporter.py` (40,987 B),
  `drafts/pari_20261219_t3_certify_toy2.log` (462 B),
  `drafts/generic_selmer_verifier.py` present.
- Workflow artefact gap from the apply sheet is **closed**:
  `.github/workflows/heavy-slot.yml:98-99` now copies
  `drafts/*.log` and `drafts/*.json` into `slot-out/`, so
  `t3_selmer_fast_v3.json` rides the artefact. Re-grep before
  dispatch anyway (rule below); if either glob regresses,
  dispatch is blocked.
- G1 probe landed (GHA 50848709075, EXIT:0, apt GP [2,17,3]):
  `disc=89424 disc_ok=0 clgp_order=1 fu_count=2 n2=1 n3=2
  n23=2`. Adjudicated: d_K=89424=2^4·3^5·23; 1430784 was
  disc(g), ratio 16=index², index 4. fieldDisc must be 89424;
  never quote 1430784 as d_K. No probe rerun.
- Parameters frozen, no guessing: t=3, S=[2,3,23], amb=8,
  targets=[2,1,1], M 8×8, norm tests
  `[[-1,2,5],[-1,3],[5,23]]` (per-place sets span
  Q_v*/squares; fixed {-1,2,5} at odd places is the known
  under-constraint bug).
- Expected kerDim=1 vs threshold t−3=0, slack=−1,
  FAIL_ker_above_threshold pre-registered as expected (rank 1,
  NOT Exact-3, no cond2/halving at t3). Expected kerDim is a
  report, never a GP assert.

## 1. Gate A — generate schema-v2 directly (main, light)

    cd ~/workspace/goormaghtigh-lean
    python3 drafts/make_exporter.py 3 8 '[2,3,23]' '[2,1,1]' \
      '[[-1,2,5],[-1,3],[5,23]]' drafts/t3_selmer_fast_v3.gp \
      --schema2 --certify-mode 2 --certify-result 1 \
      --certify-log drafts/pari_20261219_t3_certify_toy2.log \
      --expected-ker 1
    echo EXIT:$?
    grep -c 'nfhilbert' drafts/t3_selmer_fast_v3.gp   # expect 0
    grep -n '89424\|1430784' drafts/t3_selmer_fast_v3.gp
    sha256sum drafts/t3_selmer_fast_v3.gp

Gate A passes iff: EXIT:0, nfhilbert count 0 (norm-image Gram
rule at v=2), 89424 present and 1430784 absent-or-labelled
disc(g), sha256 recorded in the fold. Never hand-patch the
generated .gp; loud generation failure (ambient/targets
assert) is the finding — fix `make_exporter.py` in its own
scope and regenerate.

## 2. Gate B — definitions-load toy (mandatory pre-dispatch)

GP exits 0 on parse error; missing RESULT = failure (paircheck
friction). Load-only check: script parses, per-row assignments
only (no multi-line top-level literals — grep the generated
file), header/START line prints, RESULT-shaped line reachable.
A toy that cannot print does not dispatch. Record toy EXIT +
first lines in the fold.

## 3. Gate C — commit + dispatch (main only, caps frozen)

Prerequisite: generated .gp committed+pushed to R1.H2 within
Jason's approved GHA chain (workflow reads the branch, not the
working tree; no approval claimed beyond that scope).
Re-grep artefact globs (§0) in the same minute.

    gh workflow run heavy-slot.yml \
      --ref Goormaghtigh.goormaghtigh_conjecture.R1.H2 \
      -f kind=gp -f target=drafts/t3_selmer_fast_v3.gp \
      -f inner_timeout_seconds=900 -f timeout_minutes=30

Cap900 frozen; job timeout is install headroom only.
Parallel per-target concurrency fine alongside other targets,
never two dispatches of this target. Runner GP is apt version,
not Sage-env 2.17.4; version rides every quoted number.

## 4. Gate D — acceptance bundle + routing (pre-registered)

Bundle = slot.log (RESULT + EXIT + elapsed + peak RSS + head
sha) + JSON artefact + verifier, same slot. RESULT alone is
not done; run conclusion alone is not done — parse slot.log.

- PASS shape: RESULT present, EXIT:0, kerDim=1, kerEqD0=1,
  Md0ok=1, isoUsed=0, cond1 quoted whole (no cond2 consumer
  at t3), gate FAIL_ker_above_threshold expected.
  isoUsed>0 ⇒ quote kerDimUpper=kerDim+isoUsed, never kerDim.
- kerDim=0 ⇒ bug (d0≠0 must lie in ker). Stop, diagnose
  exporter/normalisation; do not staff G3/G4.
- kerDim≥2 ⇒ rank could be 2=genus, Chabauty dies. Stop,
  re-scope; do not staff Coleman p=13.
- EXIT:124 at cap900 ⇒ expiry is the finding (deg-5 field,
  seconds expected); never extend cap in-slot, never rerun
  without changed hypothesis.
- Missing RESULT / syntax errors ⇒ failure even at EXIT:0.

Verifier (light, same slot as fold):

    python3 drafts/generic_selmer_verifier.py \
      --allow-over-threshold --require-no-omitted \
      --expect-t 3 --expect-primes 2,3,23 \
      drafts/t3_selmer_fast_v3.json; echo EXIT:$?

Exit 0 required; no `--canonical` (non-canonical by design).
Wording ceiling until verifier passes: "kerDim=1
exporter-asserted, cert=1 separate log". After PASS:
kerDim=1 verifier-backed, certifyMode=2/certifyResult=1
in-export (CERTIFIED) — still only the Selmer half; closure
needs G3 rank=1 + G4 p=13 Coleman (gate= alpha0-unit or c_e
Newton polygon, never j0) together. Docs
(STATUS/plan/OBLIGATIONS/one live status sheet) folded same
turn the RESULT lands; replacement work launched same turn.

## Friction footer

- Trouble: three sheets (build/impl/apply) preceded one
  light generation command; prep:gate ratio is the friction.
  Rule: next t3 artefact must be the generated .gp sha +
  toy log + dispatch RESULT, not a fourth sheet; measure
  gate artefacts vs prep sheets per swarm.
- Trouble carried: disc(g) vs d_K spec slip (factor
  16=index²), v1-then-v2 waste, workflow artefact globs
  excluding the acceptance JSON (now fixed, re-grep rule
  stands). Rules: probe specs name disc kind + index; new
  exporters generate schema-v2 directly; every dispatch card
  greps artefact-copy globs against its bundle before
  dispatch.
