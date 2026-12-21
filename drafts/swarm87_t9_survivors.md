# swarm87 9/10 — t9 stage B survivors=2, target_hits=2: meaning + next gate

Date: 2026-12-21. Scope: this file only; no Lean/git/heavy/dispatch.
Sources: `drafts/t9_box_B_result.md` (artefact extraction, run
50854715969), `drafts/t9_box_A_result.md`, `drafts/t9_box_search.py`
(local copy), `drafts/t9_enlarged_gamma_next.md` §§1–2.4, 4.

FOLD: stage B's `survivors=2 target_hits=2 offtarget_hits=0 exact=1`
means both sieve survivors were exact-verified in-slot as D1
candidates with coords in {T1, T2} — in principle the cond1 repair
under enlarged Γ=⟨D0,D1⟩ — but the survivor records never reached
the artefact (`.jsonl` copy-glob miss), so no u/coords/label is
quotable or usable as pinned input yet; labels stay GRH-conditional,
cond1=0 (pre-repair export label), s=4. Next gate is a cheap rerun
at head 4754ede (survivor-print) recovering the 2 records verbatim
in `slot.log`, then exact re-verification — before any enlarged-Γ
claim. Nothing closed; H2 open.

## 1. What the numbers mean

Verbatim RESULT (run 50854715969, head `1e3aa30e`, EXIT:0):

```text
RESULT t9_d1 stage=B scanned=6161972 survivors=2 target_hits=2 offtarget_hits=0 s=4 cond1=0 GRH=1 status=EXHAUSTED cond_hash=2e91be995e2beee6 elapsed=10.4s rate=593425/s exact=1
```

- `scanned=6161972` = full B box (B1 6,558 + B2 390,620 +
  B3 5,764,794; u-polynomials deg 2..8, heights H=1/2/3, c0≠0).
  `status=EXHAUSTED` is box exhaustion only, never `NONE-EXIST`.
  Calibration gate passed first (`CALIBRATE_OK aux=64`,
  D0/y² all-pass, same `cond_hash`).
- In the driver, `survivors` counts sieve survivors; `target_hits`
  counts those whose exact record label is T1 or T2, and
  `offtarget_hits` those labelled OFF-TARGET. Equality
  `survivors = target_hits = 2` with `offtarget_hits=0` therefore
  says: exactly 2 candidates passed the 64-condition sieve in the
  whole B box, both were exact-verified in-slot (`exact=1`;
  Mumford identity + δ-coords + exact square certificate via
  `t9_exact_verifier`), and both landed on target coords. No
  known-D0, span{d0}, zero, or off-target survivor occurred in B.
  (Contrast stage A-int: `survivors=1 target_hits=0`, the sole
  survivor deduced to be known D0 at y=0.)
- Checkpoint (final B3 state, overwritten per substage):
  B3 scanned 5,764,794 with 1 survivor, so B1+B2 together produced
  the other 1. No per-substage target split beyond that.

## 2. Meaning vs the D1 candidates T1/T2

- The repair targets are coords(D1) ∈ {T1=v=(1,0,1,1),
  T2=v+d0=(0,0,1,0)} (ambient supports {0,2,4,5,6,8} / {0,4},
  α1=a0·a2·a4·a5·a6·a8, α2=−a4; pure units). Cond1 for
  Γ=⟨D0,D1⟩ repairs iff D1 has one of these coords; the other 12
  Selmer classes outside span{d0} do not repair (off-target =
  finite-index/Coleman exit, never a cond1 claim). So the 2 hits
  are, by the driver's exact labelling, precisely D1 candidates of
  the repairing kind — not merely sieve near-misses.
- What is **not** known: which target each hit is. The counts are
  consistent with T1+T2, T1+T1, or T2+T2 (distinct u, possibly the
  same coords / same class mod ⟨D0⟩). Do not quote "both T1 and
  T2 found", "two independent D1", or any u/v/coords/ambient/mask:
  `t9_box_B_survivors.jsonl` is absent from the artefact because
  the workflow copy glob (`drafts/*.log` + `drafts/*.json`) misses
  `.jsonl` — same failure as stage A-int. One verified D1 suffices
  for the repair; whether the second hit adds anything (e.g. the
  other coset) is undecidable until records are recovered.
- Records carry `saturation: UNKNOWN` by construction. Even after
  recovery, a verified D1 proves existence of that class only —
  not r, saturation, or finite index — and closes nothing alone.

## 3. Labels: GRH, cond1=0, s=4 (quotable only whole)

- `GRH=1`: t9 v3 export is GRH-conditional (uncertified bnfinit,
  clgp order 2, certify EXIT:124 on record). cond1=0, kerDim s=4
  (threshold 6, slack 2), kerSigmaDim=1, and the existence of v as
  a Selmer direction all inherit that label; a found D1 is exact
  data but its cond1 interpretation inherits every label.
  `delta_class <= 2` remains open; enlarged Γ upgrades none of it.
- `cond1=0` in the RESULT line is the standing pre-repair export
  label (hardcoded in the driver's RESULT format), **not** a
  post-hit recomputation and not evidence the hits failed. Until
  survivor records are recovered and the enlarged-Γ halving/
  verifier work is done, cond1=0 genuine remains the quotable
  state; "cond1 repairs under enlarged Γ" becomes quotable only
  after §4's gate, and then only with GRH-conditional +
  cond2/Coleman/Lean-owed attached. Never "t9 closed".

## 4. Next gate: rerun at head 4754ede (survivor print)

The fix is already in the local driver: both stage loops now emit
`print("SURVIVOR", json.dumps(rec), flush=True)` alongside the
JSONL write (`t9_box_search.py` lines 217, 271), so records land
in `slot.log` (always uploaded) regardless of the copy glob.
Parent brief identifies head `4754ede` as carrying this
survivor-print; this slot did not verify the head (no git/gh in
scope) — the rerun's slot header must show head ≥4754ede.

Gate (main dispatch only; not launched here):

1. Rerun `--stage B` at head 4754ede (previous slot: 10.4s,
   23,576 kB RSS, cap 3600 frozen — no cap change needed or
   authorised here). Outputs must not pre-exist.
2. Acceptance, conjunctive: EXIT:0; calibration line with same
   `cond_hash=2e91be995e2beee6`; RESULT reproducing
   `scanned=6161972 survivors=2 target_hits=2 offtarget_hits=0
   status=EXHAUSTED exact=1`; **and 2 `SURVIVOR` lines verbatim in
   `slot.log`** with stage/u/v/coords/label/ambient/sieve_mask/
   selmer_sha256/saturation fields. Counts without records =
   bundle FAIL again, however green the workflow.
3. Exact re-verification of the recovered records (independent of
   the in-slot check) before any enlarged-Γ claim; then record
   which of T1/T2 each hit is, their relation mod ⟨D0⟩, and pick
   the pinned D1 input (path+sha, no hand-edited cond1).
4. Only then downstream, in order (`t9_enlarged_gamma_next.md`
   §2.4): halving driver/verifier generalisation to 4 Γ/2Γ cosets
   {0,D0,D1,D0+D1} + toy/calib re-run under enlarged Γ; cond2
   diag+prod at repriced N; Coleman p=5 rows annihilating log D0
   and log D1 (annihilator dim 6, six disks); Lean instantiation
   with Γ=⟨D0,D1⟩ named in the cond1 field; GRH removal /
   delta_class≤2 / theory fields as for every curve.

## Friction footer

- Trouble: the hit-bearing stage-B artefact lost exactly the
  records that were the point of the run (`.jsonl` glob miss,
  second consecutive t9 box artefact), leaving counts that prove
  target hits occurred but cannot identify a single D1; the
  per-substage-overwritten checkpoint cannot substitute. Brief
  also handed this slot "head 4754ede survivor print" as fact
  while barring git/gh, so head contents could only be matched
  against the local driver, not verified.
- Rule: hit-bearing box acceptance must require survivor records
  verbatim in `slot.log` (print, as now in the driver) — counts
  alone never pass; checkpoint writes append per-substage lines
  instead of overwriting. Briefs citing a head's contents should
  either permit a light head check or mark the claim
  parent-supplied, as done here.
- Measure: next t9 artefact contains the 2 SURVIVOR records
  verbatim + exact re-verification RESULT, or a dated failure;
  0 new t9 prep sheets before that artefact.
