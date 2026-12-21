# t3 G2 exporter generation — apply sheet (2026-12-21)

Scope: this file only. No Lean/git/heavy CAS run by author.
H2 open; t3 small-t, not a solved reduction, nothing uploadable.
This is the executable apply step for `drafts/impl_t3_g2_exporter.md`
(supersedes the v1-first build in `drafts/build_t3_g2_card.md`).
Main agent applies; generation itself is light local python.

## 0. Pre-state verified at writing

- `drafts/make_exporter.py` exists (40,987 B);
  `drafts/pari_20261219_t3_certify_toy2.log` exists (462 B);
  `drafts/t3_selmer_fast_v3.gp` does **not** exist yet — generation
  is the next artefact, not another design sheet.
- G1 probe (GHA run 50848709075, EXIT:0, runner GP apt [2,17,3]):
  `disc=89424 disc_ok=0 clgp_order=1 fu_count=2 n2=1 n3=2 n23=2`.
  Adjudicated: d_K=89424=2^4·3^5·23; pre-registered 1430784 was
  disc(g), ratio 16=index², index 4. Exporter fieldDisc must be
  89424; never quote 1430784 as d_K. G2 unblocked, no probe rerun.
- Parameters fixed by probe, no guessing: t=3, S=[2,3,23],
  amb=3+1+2+2=8, targets=[2,1,1], M 8×8 square,
  norm tests `[[-1,2,5],[-1,3],[5,23]]` (per-place sets span
  Q_v*/squares; fixed {-1,2,5} at odd places is the known
  under-constraint bug — do not "simplify").
- Expected kerDim=1 vs threshold t−3=0, slack=−1,
  FAIL_ker_above_threshold pre-registered as expected (genus 2,
  rank 1; NOT Exact-3, no Stoll cond2/halving at t3). Expected
  kerDim is a report, never a GP assert.

## 1. Apply: generate schema-v2 directly (main, light)

Skip v1 discovery export (t4/t5 lesson). Exact command:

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

Accept generation only if: EXIT:0, nfhilbert count 0 at the v=2
path (norm-image Gram rule), fieldDisc 89424 present and 1430784
absent-or-labelled-disc(g), sha256 recorded in the fold.
Do not hand-patch the generated .gp. If generation fails loudly
(ambient/targets assert), that is the finding — fix
`make_exporter.py` in its own scope, never edit the output.

## 2. Definitions-load toy before dispatch (mandatory)

GP exits 0 on parse error; missing RESULT = failure (paircheck
friction). Before any dispatch: load-only check that the script
parses, per-row assignments only (no multi-line top-level
literals — generated code inherits the t8 template, verify by
grep), and prints its header/START line. A toy that cannot print
a RESULT-shaped line does not dispatch.

## 3. Workflow artefact gap — fix before dispatch, not after

Verified at writing: `.github/workflows/heavy-slot.yml:98-99`
copies only `drafts/*.log` and `drafts/*DISCARD*.json` into
`slot-out/`. The exporter JSON (`drafts/t3_selmer_fast_v3.json`)
would **not** be in the artefact, and acceptance is
RESULT+JSON+verifier — a green run without the JSON is a burned
slot. Main applies this one-line widening (both R1.H2 and default
R1.H1 workflow copies, Jason-approved push chain) in the same
commit as the generated .gp:

    cp drafts/*.json slot-out/ 2>/dev/null || true

(If artefact size is a concern, narrow to
`cp drafts/t3_selmer_fast_v3.json slot-out/` — but a named-file
copy must be re-edited per curve; the glob is the durable rule.)

## 4. Commit + dispatch (main only, caps frozen)

Prerequisite: generated .gp + workflow fix committed and pushed
to R1.H2 (workflow reads the branch, not the working tree;
Jason approval covers the GHA dispatch chain — no new approval
needed inside that scope, none claimed beyond it).

    gh workflow run heavy-slot.yml \
      --ref Goormaghtigh.goormaghtigh_conjecture.R1.H2 \
      -f kind=gp -f target=drafts/t3_selmer_fast_v3.gp \
      -f inner_timeout_seconds=900 -f timeout_minutes=30

Parallel per-target concurrency: fine alongside other targets,
never two dispatches of this target. Runner GP is apt version,
not Sage-env 2.17.4; version rides every quoted number.

## 5. Acceptance / routing (pre-registered)

Bundle = slot.log (RESULT + EXIT + elapsed + peak RSS + head
sha) + JSON artefact + verifier, same slot. RESULT alone is
not done.

- PASS shape: RESULT present, EXIT:0, kerDim=1, kerEqD0=1,
  Md0ok=1, isoUsed=0, cond1 quoted whole (no cond2 consumer at
  t3), gate FAIL_ker_above_threshold expected. isoUsed>0 ⇒
  quote kerDimUpper=kerDim+isoUsed, never kerDim.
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
turn the RESULT lands.

## Friction footer

- Trouble: artefact copy globs in the workflow (`*.log`,
  `*DISCARD*.json`) silently exclude the very JSON the
  acceptance bundle requires; discovered by reading the
  workflow at apply time, would otherwise burn a green slot.
  Rule: every dispatch card greps the workflow artefact-copy
  lines against its acceptance bundle before dispatch; bundle
  files not matched by a copy glob block the dispatch.
- Trouble: disc_ok=0 (disc(g) vs d_K, factor 16=index²) and
  v1-then-v2 export path both cost cycles on a deg-5 toy.
  Rules carried: probe specs name disc kind + index; new
  exporters generate schema-v2 directly.
- Next artefact must be the generated .gp sha + dispatch log,
  not another sheet. Measure: gate artefacts vs prep sheets.
