# t3 G2 Selmer exporter — implementation card (2026-12-21)

Scope: this file only. No Lean/git/heavy CAS run by author.
H2 open; t3 is small-t, not a solved reduction. Route/acceptance
source: `drafts/smallt_t3_exact.md` §2 steps 2–3,
`drafts/t3_next_exact.md` §2–§3. This card instantiates them with
the landed G1 probe numbers; it does not fork the design.

## 0. G1 probe landed — disc adjudication (read first)

GHA heavy-slot run 50848709075, EXIT:0:

    RESULT t3_field_probe disc=89424 disc_ok=0 clgp_order=1
      fu_count=2 n2=1 n3=2 n23=2 gp=[2,17,3]

- `disc_ok=0` is a **spec bug, not a field surprise**:
  89424 = 2^4·3^5·23; the pre-registered 1430784 = 2^8·3^5·23 is
  exactly 16× larger. `nf.disc` is the field discriminant d_K;
  the 2^8 figure is disc(g) for g=x^5+4(x^4+…+1), i.e. index
  [O_K:Z[z]] contributes the missing 2^4 = index² with index 4
  (consistent with zk containing z³/2, z⁴/2). Record d_K=89424,
  index=4; do not rerun the probe to chase disc_ok=1, and do not
  quote 1430784 as d_K anywhere downstream (exporter fieldDisc
  must be 89424).
- Everything else passes: clgp order 1, fu=2, n2=1 (template
  gate), n3=2, n23=2. G2 is unblocked.
- Runner GP is apt [2,17,3], local Sage-env is 2.17.4 — version
  rides every RESULT/log quote (provenance, per queue discipline).

## 1. Concrete parameters (from probe, no hand-guessing)

- t=3, S=[2,3,23] (disc primes, no omitted model-bad prime).
- amb = 3+n2+n3+n23 = 3+1+2+2 = **8**.
  Schema-2 ambient check: t+1+Σ_odd(targets+1) = 4+2+2 = 8 ✓.
- targets = [2, n3−1, n23−1] = **[2,1,1]** (v2: t−1=2; odd v:
  #primes above v − 1). Rows: norm 4 + local (2+1+1) = 8 = amb,
  M square ✓ (verify in log header, do not assume).
- norm tests `[[-1,2,5],[-1,3],[5,23]]` (least nonsquares:
  3→2 in pair shape, 23→5; per-place sets span Q_v*/squares —
  fixed {-1,2,5} at odd places is the known under-constraint bug,
  do not "simplify" to it).
- Expected: kerDim=1, threshold t−3=0, slack=−1,
  gate FAIL_ker_above_threshold **pre-registered as expected**
  (genus 2, rank 1; NOT Exact-3, no Stoll cond2/halving at t3).
  Expected kerDim is a report, never a GP assert.

## 2. Generate (light, local; no CAS slot)

Go straight to schema-v2 with certify merged from the toy2 log —
skip the v1 discovery export (t4/t5 lesson: v1 JSON is
discovery-only and costs a re-export; make_exporter --schema2
already emits verifier-shaped JSON + kernelCert + d0Coords):

    cd ~/workspace/goormaghtigh-lean
    python3 drafts/make_exporter.py 3 8 '[2,3,23]' '[2,1,1]' \
      '[[-1,2,5],[-1,3],[5,23]]' drafts/t3_selmer_fast_v3.gp \
      --schema2 --certify-mode 2 --certify-result 1 \
      --certify-log drafts/pari_20261219_t3_certify_toy2.log \
      --expected-ker 1
    grep -c 'nfhilbert' drafts/t3_selmer_fast_v3.gp   # expect 0 at v=2 path
    sha256sum drafts/t3_selmer_fast_v3.gp

Do not hand-patch the generated .gp. If generation fails loudly
(ambient/targets assert), that is the finding — fix
make_exporter.py in its own scope, never edit the output.
Definitions-load toy before dispatch (GP exits 0 on parse error;
missing RESULT = failure): load-only check that the script
parses and prints its header/START line, per the paircheck
friction rule (per-row assignments, no multi-line top-level
literals — generated code inherits the t8 template, verify).

## 3. Dispatch (GHA heavy-slot, cap900 frozen)

Local mem gate is superseded by venue: runner has ~15 GiB.
One dispatch; parallel per-target concurrency is fine alongside
other targets, never two dispatches of this target.

    gh workflow run heavy-slot.yml \
      --ref Goormaghtigh.goormaghtigh_conjecture.R1.H2 \
      -f kind=gp -f target=drafts/t3_selmer_fast_v3.gp \
      -f inner_timeout_seconds=900 -f timeout_minutes=30

Prerequisite: generated .gp committed+pushed first (Jason
approval for that push; workflow reads the branch, not the
working tree). Acceptance bundle = slot.log with RESULT +
EXIT + elapsed + peak RSS + head sha, plus the JSON artefact
(drafts/*.log and DISCARD json are copied to slot-out/; confirm
the t3 JSON is in the artifact — if the exporter writes
drafts/t3_selmer_fast_v3.json and it is not copied, that is a
workflow gap to fix before dispatch, not after).

## 4. Acceptance / routing (pre-registered)

- PASS shape: RESULT present, EXIT:0, kerDim=1, kerEqD0=1,
  Md0ok=1, isoUsed=0, cond1 reported (quote whole; t3 has no
  cond2 consumer), gate FAIL_ker_above_threshold expected.
  isoUsed>0 ⇒ quote kerDimUpper=kerDim+isoUsed, never kerDim.
- kerDim=0 ⇒ bug (d0≠0 must lie in ker). Stop, diagnose
  exporter/normalisation; do not staff G3/G4.
- kerDim≥2 ⇒ rank could be 2=genus, Chabauty dies. Stop,
  re-scope; do not staff Coleman.
- EXIT:124 at cap900 ⇒ record as expiry finding (deg-5 field,
  seconds expected — expiry itself is the result); never extend
  cap in-slot, never rerun without changed hypothesis.
- Missing RESULT / syntax errors in log ⇒ failure even EXIT:0.

## 5. Verifier (light, same slot as fold)

    python3 drafts/generic_selmer_verifier.py \
      --allow-over-threshold --require-no-omitted \
      --expect-t 3 --expect-primes 2,3,23 \
      drafts/t3_selmer_fast_v3.json; echo EXIT:$?

Exit 0 required. Do NOT pass --canonical (kerDim 1 > threshold
0 is non-canonical by design; canonical FAIL is pre-registered
noise). Wording ceiling until verifier passes:
"kerDim=1 exporter-asserted, cert=1 separate log" — never
"unconditional/verifier-backed". After PASS: kerDim=1
verifier-backed, certifyMode=2/certifyResult=1 in-export
(CERTIFIED), still only the Selmer half — closure needs
G3 rank=1 + G4 p=13 Coleman together; sieve alone closes
nothing. Docs (STATUS/plan/OBLIGATIONS/status sheet) folded
same turn as the RESULT lands; one live status sheet.

## Friction footer

- Trouble: G1 acceptance encoded disc(g) as expected nf.disc;
  disc_ok=0 burned a reading cycle and could have blocked G2
  on a correct probe. Rule: probe specs state disc(g) and d_K
  as separate named quantities with the index factor between
  them, and RESULT carries both (disc_g, disc_K, index) so
  adjudication is arithmetic, not archaeology.
- Trouble: v1-then-v2 export path in older cards wastes a CAS
  slot now that make_exporter --schema2 + certify-merge exists.
  Rule: new per-t exporters generate schema-v2 directly;
  v1 only where a named consumer still reads it.
- Next artefact must be the generated .gp sha + dispatch log,
  not another design sheet.
