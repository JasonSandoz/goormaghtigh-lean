# C7 verifier next steps — discharge bridge gate 1, C7 half

Date: 2026-12-20 (H2 swarm53 10/10). Scope: this file only. No Lean,
no git, no CAS run by author; nothing committed/pushed/submitted.
Author did **not** run the verifier this turn — this is the exact
next-step sheet for main (light python, seconds; no CAS slot, no
serialized-Lean slot consumed by the verifier runs themselves).

Template: `drafts/c13_verifier_next.md` (swarm50 3/10), whose C13
half has since landed and been folded into the bridge header
(gate 1: "C13 half DISCHARGED … C7 half OPEN", bridge sha256
`f2709ae30b1bf2d0b51f55b6b2daf8a247d45568c010d60fdea8e9428e7284f4`,
68 theorems, Lean EXIT:0 + axioms 50 none / 18 propext / 0 other
on record). This sheet discharges the remaining C7 half only.

## 0. State: validation export exists, independent PASS not on record

This is a recording debt, not a mathematics debt. Do not rerun
halving, do not rerun the Selmer export, do not touch either JSON.

- Bridge gate 1 (current header) states verbatim in substance:
  no independent `stoll_q_verifier.py` PASS (+ mutation tests) on
  the C7 export is on record yet; its internal
  `acceptance.overall = true` is exporter-asserted. Grep this turn
  confirms: no `RESULT stoll_q_verifier t=7` in any `drafts/*.log`.
- C7 evidence shape in the bridge is the **vacuity route**:
  `cond2_c7_im_eq_pi2Gamma` (im σ = π₂(Γ), s = 1, σ(D0) ≠ 0;
  S1b not applicable, GRH none). The computed C7 Y set is
  validation-only (tag `q_computed_validation`, flag
  `VALIDATION-ONLY-NOT-C7-GATE`) and is deliberately **not**
  transcribed as a qSet in the bridge: wiring it as the C7 proof
  would import the S1b obligation vacuity avoids. The verifier
  run below therefore corroborates the frozen export; it does not
  become the C7 proof route, and a PASS must never be quoted as
  replacing the vacuity argument.

Frozen inputs (re-hashed this turn):

- `drafts/stoll_q_c7_export.json` sha256
  `b8e14a1b2bda2cc58ced16288846b0c02fc3fd9bad7fb0cd7623e00752e656f3`
  (71,837 B; t=7, branch B, s=1, rankSigma=1, kerSigmaDim=0,
  cond2=true, tag `q_computed_validation`, depth 1, |Y|=4,
  excluded=[], N_pair [90,100], disk y ≡ 4 (mod 8), reps
  [4,12,20,28], constancy mod 8, header.grh=false,
  acceptance.overall=true exporter-asserted,
  σ(D0) = e₁₁, π₂(Γ) = {0, e₁₁}).
- `drafts/c7_selmer_export.json` sha256
  `8f82d4382b4fd134f16378d46fcfe49f03be11dbf7b811dc24f8b131f1b0303e`
  (16,670 B; t=7, selmerDim=1, ambientDim=18, localRows=18,
  fakeDim=1, kerPsiDim=0; header of the q-export already binds
  this sha256 as `selmer_json_sha256` — a mismatch there is a
  verifier FAIL by design, mutation M4 below).
- Current verifier bytes (bind in the logs; a PASS binds code,
  not filenames): `stoll_q_verifier.py` sha256
  `0f864e91596c1e99991647815ce8f467d81431b734a0db10f331dc8a031e97ee`
  (same bytes that produced the C13 PASS on record).
- Fold-in targets, for §3 only: generator
  `drafts/gen_cond2_bridge.py` sha256
  `0730899ee11c69374c2b351cca04e8246a5b90bf1163112e76ccd3b3b44927b0`;
  bridge `drafts/h2_stoll_cond2_bridge.lean` sha256 `f2709ae3…84f4`
  (full above), 68 theorems.

## 1. Exact runs for main (in order, light python only)

Preflight: re-hash the three §0 input/verifier files; any mismatch
= stop, the sheet no longer describes the bytes on disk. Never
overwrite an existing log (`test ! -e` guard on each target).

```sh
cd ~/workspace/goormaghtigh-lean
# 1a. Q-verifier self-test (synthetic mutation coverage, incl. the
#     s=1 C7-shaped clean/flip pair already in the verifier)
test ! -e drafts/stoll_q_verifier_selftest_c7_20261220.log && \
python3 drafts/stoll_q_verifier.py --self-test \
  > drafts/stoll_q_verifier_selftest_c7_20261220.log 2>&1; echo "EXIT:$?" >> drafts/stoll_q_verifier_selftest_c7_20261220.log
# 1b. Q-verifier on the frozen C7 pair
test ! -e drafts/stoll_q_c7_verify_20261220.log && \
python3 drafts/stoll_q_verifier.py drafts/stoll_q_c7_export.json drafts/c7_selmer_export.json \
  > drafts/stoll_q_c7_verify_20261220.log 2>&1; echo "VERIFY_EXIT:$?" >> drafts/stoll_q_c7_verify_20261220.log
```

Each log gets a header (date + the three sha256 pins from §0)
prepended by main, C13 verify-log precedent, so the RESULT binds
bytes. Note 1a reruns the same self-test already on record for
C13 (`stoll_q_verifier_selftest_c13_20261220.log`, same verifier
sha); if main prefers, cite that log instead of rerunning — but
then gate 1's "(+ mutation tests)" for C7 rests on §2's C7-copy
mutations, which are not optional either way (see below).

Expected, if current code agrees with the export (derived from
export fields this turn, **not** a run result — quote the log,
never this sheet):

- 1a: `RESULT stoll_q_verifier self_test=PASS failures=0`, EXIT:0.
- 1b: exactly `RESULT stoll_q_verifier t=7 s=1 rankSigma=1
  cond2=1 claimed=1 excluded=0 consistent=1 ok=1`, VERIFY_EXIT:0.

## 2. Mutation tests on C7 copies (gate 1 "(+ mutation tests)")

Mutations only on /tmp copies; frozen exports never edited.
Pre-registered here with binding labels — quote per-mutation,
never a bare "mutations EXIT:1". Each mutated copy is verified
against the **unmutated** Selmer export; expected outcome is
verifier FAIL (nonzero exit, ok=0) naming the mutated field.
Log: `drafts/stoll_q_c7_mutations_20261220.log` (header pins as
§1, one `MUTATION <name> binding=<field> EXIT:<n>` line each).

- M1 binding=sigmaMatrix: flip one entry of
  `sigma.sigmaMatrix` in the q-export copy. Expect FAIL
  (export/Selmer sigma mismatch and/or colspace recomputation).
  This is the C7 vacuous-case mutation the self-test already
  models synthetically; here it runs on the real bytes.
- M2 binding=sigmaD0/pi2Gamma: flip one bit of `sigma.sigmaD0`
  (e₁₁ → e₁₁+e₀) in the copy. Expect FAIL (σ(D0) ∉ colspace
  and/or π₂(Γ) ≠ {0, σ(D0)}; cond1 content).
- M3 binding=testLabels: reverse `header.testLabels` echo in
  the copy. Expect FAIL (coordinate-drift check vs Selmer).
- M4 binding=selmerSha256: zero `header.selmer_json_sha256`
  in the copy. Expect FAIL (provenance sha check).

Explicitly **not** a mutation: appending/flipping a Y element to
an "extra im-σ element". At s=1, im σ = {0, σ(D0)} exactly, so
no such element exists and the cond2 inclusion
Y ∩ im σ ⊆ {0, σ(D0)} cannot be made to fail through Y — that
is precisely the vacuity the bridge proof uses. A Y-flip test
here would be non-binding and must not be counted toward gate
1's mutation coverage (cf. t12 col1 non-binding precedent:
label it, never quote it as binding).

## 3. Decision tree

- **1a/1b EXIT:0 and M1–M4 all FAIL as pre-registered** → §4
  fold-in. Gate 1 then fully discharged (C13 half already on
  record; C7 half by 1b + §2 log paths).
- **1b FAIL** → first suspect plumbing/version drift, not the
  vacuity argument (which does not consume this export): diff
  FAIL lines against the export fields in §0. A
  consistent-but-cond2=0 outcome is arithmetically near-impossible
  at s=1 (see §2 Y note) and would indicate sigma/pi2Gamma
  inconsistency — stop and report verbatim; never patch the
  export, Y, or sigma to pass. The bridge's C7 vacuity theorem
  is unaffected by a 1b FAIL unless the FAIL impeaches the
  Selmer sigma itself, in which case stop and escalate before
  quoting `cond2_c7_im_eq_pi2Gamma` further.
- **Any of M1–M4 passes (EXIT:0)** → verifier hole on real C7
  bytes: gate 1 stays open, record the surviving mutation
  verbatim, fix the verifier (never the export), rerun §1–§2
  under fresh log names. Do not fold in.
- **Trap — do not "upgrade" the tag**: if a rerun or edit ever
  presents this export as `q_computed` (dropping
  `VALIDATION-ONLY-NOT-C7-GATE`), that is a route change
  importing S1b, not a verifier discharge. Refuse; the
  validation-only labelling is load-bearing.

## 4. Fold-in owed on success (same turn as the logs)

1. Bridge header gate 1 via generator only (`gen_cond2_bridge.py`
   gate-1 text; never hand-edit the .lean): replace "C7 half
   OPEN …" with C7 half DISCHARGED citing
   `drafts/stoll_q_c7_verify_20261220.log` (ok=1) +
   `drafts/stoll_q_c7_mutations_20261220.log` (M1–M4 binding
   labels), keeping "this generator does not assert it" and the
   vacuity-route evidence-shape paragraph unchanged. Gate count
   and numbering unchanged (header-only diff, theorem bodies
   byte-identical — verify by diff against `f2709ae3…84f4`
   before installing). Any bridge byte change re-owes main
   serialized Lean check + axiom gate (expect EXIT:0,
   AXIOMS total=68 none=50 propext=18 other=0) before quoting
   the new sha; mutations not re-owed if bodies are identical.
2. `cond2_rows_landed` next version: C7 Q-verifier cell → ✅ with
   log paths; keep validation-only + vacuity labels verbatim.
3. `status_2217.md` / STATUS / plan / OBLIGATIONS (next md pass,
   update in place): kill "C7 verifier not on record" wording at
   point of quote; gate 1 then reads discharged both halves.
4. This sheet: mark superseded by the §1/§2 logs in place.

## 5. Ceilings that survive the PASS (quote with every claim)

- **Validation-only, vacuity is the proof**: the PASS corroborates
  the frozen validation export; C7's bridge evidence remains
  `cond2_c7_im_eq_pi2Gamma` (im σ = π₂(Γ)). S1b stays
  not-applicable *because* the Y route is not wired in — never
  quote the verifier PASS as a qSet/S1b discharge.
- **GRH none, labels stand**: C7 is certify-backed
  (bnfcertify=1, header.grh=false); pairing rows remain
  THEORY-BRIDGE-B2a, selmer_dim_eq B2b, rank_le_selmer B3,
  σ identification S1a — verifier PASS discharges none of these.
  Quadpair/divpoly certs remain exporter-asserted residue.
- **Verifier scope**: recomputes shape/provenance/colspace/cond2
  inclusion from exported data; does not check halving arithmetic
  beyond doubling flags, tree completeness, disk constancy
  (Cor 3.2 label), or the Newton cert behind J(Q₂)[2]=0.
  Stage-1/validation evidence only, not true-annihilator/Coleman.
- Forbidden after fold-in, same as before: "C7/Branch B/H2
  closed" on these logs, `curve_B` shrinking on verifier logs
  alone, bare "cond2 PASS at C7" without validation-only +
  vacuity-route wording in the same sentence.

Quotable on success: "C7 validation export (s=1, depth1, |Y|=4,
N=90/100, disk 4 mod 8, tag q_computed_validation) with
independent Q-verifier ok=1 and M1–M4 binding mutations on
record, discharging bridge gate 1's C7 half — proof route
remains vacuity (im σ = π₂(Γ), S1b n/a), GRH-free via certify,
B2a/B2b/B3/S1a labels stand, no curve closed."

## Friction footer

- Trouble: C7 is the one curve where the obvious mutation
  (flip Y to an extra im-σ element, the C13/self-test template)
  is arithmetically non-binding because s=1 vacuity leaves no
  extra element; copying the C13 sheet uncritically would have
  pre-registered a vacuous test and quoted it as gate-1
  mutation coverage. The validation-only tag is a second trap:
  a PASS invites "C7 cond2 done via Y", silently importing the
  S1b obligation the vacuity route exists to avoid.
- Guessed: expected 1b RESULT line (derived from export fields,
  labelled not-a-run); log filenames follow C13 precedent but
  are main's to rename; that M2's specific bit flip fails via
  colspace/pi2Gamma rather than an earlier shape check (either
  FAIL satisfies the pre-registration; quote the log's field).
- Rule that would help: mutation pre-registrations state the
  binding field and why the mutation can bind at that curve's
  s/kerDim before running (non-binding mutations labelled at
  registration time, not discovered after); validation-only
  exports carry their route ceiling in every quotable form,
  same sentence, no exceptions.
- Expected effect: gate 1 closes with real-bytes mutation
  coverage that actually binds at s=1, and no later quote can
  mistake the corroborating PASS for the C7 proof route.
