# Generator extension design: t12/t14 cond2, after L1 (t5+C19)

H2 swarm46 4/10. Design only: **no Lean, no git, no CAS, no commit;
generator and bridge `.lean` untouched; this file is the only file
created.** Registry rows/gates are taken from
`drafts/bridge_t12_t14_design.md` (swarm44 7/10, frozen inputs §0
there: t12 s=7/localDim 25/d0Coords `[0,0,0,1,0,1,0]`, t14
s=6/localDim 29/d0Coords `[0,1,1,0,0,0]`, both `q_computed`
depth 4, |Y|=4, GRH=true, certify 0/0, depUsed=isoUsed=0, Q-verifier
PASS). This sheet re-sequences that design **after L1**, the combined
t5+C19 generator patch audited in `drafts/bridge_t5c19_patch_audit.md`
(ORDER `c7,c13,t6,t8,t5,c19,t4`, 40 theorems, warnings=8,
`CERTIFY_BACKED={t5,t6,t8}`, `expected_n_pair`, provenance gates in
`validate_selmer`, max-s `allCoeffs` doc tiers). Nothing here closes
t12/t14: S1a/S1b/S1c + Coleman assembly remain labelled, both curves
GRH-conditional.

## 0. Precondition: L1 actually landed as audited — verify, don't assume

At slot start, before any edit, confirm against the on-disk generator
(L1 may have landed with deviations; this sheet's counts/predicates
are void if it did):

- `ORDER == ["c7","c13","t6","t8","t5","c19","t4"]`, t4 selmer-only
  refuse checked first, `CERTIFY_BACKED == {"t5","t6","t8"}`.
- Canonical L1 emit = 40 theorems, warnings=8, `--check` clean;
  record its bridge sha256 as the new regression pin (supersedes
  `2f5b94d1…231`, which is only the pre-L1 C7/C13/t6/t8 pin).
- t12/t14 frozen shas still match swarm44 §0 (q `ea180a41…f1` /
  `44ae5462…62`; Selmer `b5efe3fd…01` / `c98391f1…2a`). A re-export
  invalidates the registry rows below, not just the header.
- Author-side light-Python facts rechecked for this sheet:
  header `branch="A", grh=true, disk 4/0, iso_used=0`,
  `N_pair=[1970,1980]` / `[2510,2520]`, constancy mod 4; Selmer
  `kerDim=kerDimUpper=7/6`, depUsed=isoUsed=0, no kerDimNoIsoRows;
  `imSigmaBasis` ≠ sigma columns at both (7×25 / 6×29), so exactly
  one RREF span-equality warning per curve is expected, as t6/t8/C19.

## 1. Registry rows (insert before `t4`; t4 stays last)

```python
"t12": dict(key="t12", display="t12", suffix="12", infix="t12", t=12,
            branch="A", local_dim=25, expected_ker_dim=7,
            tag="q_computed", grh=True, disk=(4, 0),
            emit_qset=True, vacuity=False, enum_nodup=False,
            expected_iso_used=0, expected_dep_used=0,
            expected_ker_dim_upper=7, expected_certify=(0, 0),
            expected_n_pair=[1970, 1980],
            sigma_cols_note="", sigma_d0_note="",
            labels_note=" (25 labels; a22/a25 absent, ends ambient_a26)",
            claim_note="quotable under amended gate, benign sqrt-Newton "
                       "sawtooth (drafts/t12_loss_shift_reconcile.md); "
                       "exact-loss gate NOT met as written",
            verifier_log="drafts/stoll_q_t12_prod_v7_verify_20261220.log"),
"t14": dict(key="t14", display="t14", suffix="14", infix="t14", t=14,
            branch="A", local_dim=29, expected_ker_dim=6,
            tag="q_computed", grh=True, disk=(4, 0),
            emit_qset=True, vacuity=False, enum_nodup=False,  # §3
            expected_iso_used=0, expected_dep_used=0,
            expected_ker_dim_upper=6, expected_certify=(0, 0),
            expected_n_pair=[2510, 2520],
            sigma_cols_note="", sigma_d0_note="",
            labels_note=" (29 labels; a20/a24/a29/a30 absent, "
                        "ends ambient_a32)",
            claim_note="quotable under benign tolerance; Stage-1 not "
                       "true-annihilator",
            verifier_log="drafts/stoll_q_t14_prod_v7_verify_20261220.log"),
ORDER = ["c7", "c13", "t6", "t8", "t5", "c19", "t12", "t14", "t4"]
```

Notes, each load-bearing:

- **Insert before `t4`, never append after it.** L1 put t4 last so a
  selmer-only row can never interleave into render loops; appending
  t12/t14 after t4 silently breaks that invariant (and CLI arg order).
  Header curve list becomes "C7, C13, t6, t8, t5, C19, t12, t14"
  (landing order, L1 precedent).
- **All three `*_note` fields present** (L1 audit §2.6: code indexes
  them unconditionally; C19's sketch omitted them ⇒ KeyError).
  `labels_note` records the label gaps verbatim — gaps are data.
- **`expected_n_pair` is mandatory, not optional** (L1 Finding A,
  generalised): diag exports exist on disk
  (`stoll_q_t12_diag_v7_n5700_retry3_export.json`,
  `stoll_q_t14_diag_v7_n2800_retry1_export.json`) and, by the t5/C19
  pattern, would pass A1–A6 without it. Exact-match in `validate_q`;
  a prod re-run at different N refuses for human re-pinning.
- **Provenance expectations in `validate_selmer`** (L1 Finding C), so
  selmer-only pre-flight prints PASS only if iso/dep/kerDimUpper/
  certify all match; q-header `iso_used` agreement stays in
  `validate_q`. Exact-int, bool rejected. `expected_certify=(0,0)`
  pins GRH-conditional status: a future certify success must refuse
  and be re-pinned by a human, not silently upgrade the claim.
- `claim_note`/`verifier_log` are `.get`-gated new fields (swarm44
  trap 3): loss wording cannot be derived from JSON and must enter
  as spec text, or the header silently upgrades both claims.
  Existing curves lack the fields ⇒ byte-identical emit.

## 2. Predicate sites: what L1 already fixed vs what t12/t14 still break

Swarm44 §3 listed four traps against the pre-L1 generator. Re-audited
against the L1 predicate unification (audit §2.5):

1. **Certify gate (trap 1) — fixed by L1 iff implemented as audited.**
   Pre-L1, `branch=="A"` + `certify_result != 1` hard-refused exactly
   the GRH curves. L1 rekeys certify backing on `CERTIFY_BACKED`;
   t12/t14 (grh=True, not in the set) then pass with header.grh exact-
   matched true. Slot-start grep must confirm the rekey reached the
   backing gate, not only the grh=null site; if `branch=="A"` survives
   there, fix it in this slot (gate applies iff `key in
   CERTIFY_BACKED`) with the L1 regression byte-identical.
   Cross-term mutation: t12/t14 with grh=null or grh=false must
   refuse (relaxation must not leak from CERTIFY_BACKED).
2. **Data-section / ker-theorem GRH wording — new break, L1-shaped.**
   Pre-L1 `branch=="A"` printed "GRH-free (bnfcertify=1)" (false at
   t12/t14); L1 rekeys that branch to CERTIFY_BACKED, adds a C19
   branch, and leaves a neutral generic fallback. t12/t14 would fall
   into the neutral fallback: safe (no false claim) but label-free.
   Add one branch keyed on `claim_note` presence (not curve names):
   "GRH-conditional (certify 0/0); <claim_note> (see header gates)".
   C13/C19/CERTIFY_BACKED bytes unchanged. Same for `ker_theorem`
   doc: GRH-conditional wording via the same key, neutral fallback
   retained for the next curve.
3. **Shape `qSet.Nodup` predicate — silently drops t12/t14.** L1
   condition is `(key in CERTIFY_BACKED or key == "c19") and
   y_nodup`; t12/t14 Y is duplicate-free and swarm44 §2 requires the
   conjunct. Extend the key set to `{t12,t14}` in this slot (or
   migrate to a `shape_qset_nodup` spec flag with values
   c13=False, t5/t6/t8/c19/t12/t14=True — byte-preserving either way;
   flag preferred, it ends the key-set accretion). C7 emits no qSet.
4. **Selmer-mandatory predicate — same accretion.** L1:
   `key in CERTIFY_BACKED or key == "c19"`, t4 refuse first. Add
   t12/t14 (branch A q export without Selmer must refuse: certify/
   provenance/sha-pin all live there). Spec flag `selmer_required`
   (False only c7/c13) is the byte-preserving generalisation.
5. **cond2 section paras (trap 2) — pattern set by L1, follow it.**
   L1 keeps the t6/t8 para filtered to t6/t8 explicitly and adds
   separate t5 and C19 paras. Add t12 para (s=7, 126 non-π₂(Γ)
   members) and t14 para (s=6, 62 members) as separate conditional
   paras in ORDER order; do not re-key the t6/t8 para on a wider set.
   (Per-curve loop generation is the right end state but churns
   existing paras; not in this slot.)
6. **Pending-gates block (trap 3) — dynamic counter, gates 6 and 7.**
   L1 gates: 4=t5, 5=C19 (existing 1–3 verbatim; note L1 audit §2.3
   gate-3 staleness — if L1 re-baselined it, inherit that text, don't
   re-litigate here). t12 gate then t14 gate, each recording:
   Q-verifier PASS log path, GRH=true/certify 0/0 owed, `claim_note`
   loss wording, S1a/S1b/S1c + Coleman labelled. The t6/t8 GRH-free
   sentence and C19 iso-row sentence must not cover t12/t14 by
   proximity. Header intro GRH list extends to "GRH at
   C13/C19/t12/t14, iso row at C19" conditional on t12/t14 presence,
   churn confined to emits containing them.
7. **`allCoeffs` doc (trap 4) — L1 tiers run out at s=7.** L1 selects
   legacy (s≤2) / extended (s≤3) / s≤6 text by max s present. t12
   s=7 exceeds the top tier. Add a fourth, s-generic tier (first
   coordinate fastest, s=2 example kept, **no numeric bound** — a
   "s ≤ 7" tier just re-arms this trap for t18 s=11) selected iff
   max s > 6. Emits with max s ≤ 6 byte-identical, L1 regression
   included.

Refuse-to-emit A1–A6 otherwise carry over unchanged (tag/acceptance/
cond2/excluded=[], disk 4/0, Selmer sha pin, σ cross-file identity
with RREF span fallback — warning expected, flagged not absorbed,
full-kernel s=7/6, combo(d0Coords)=σ(D0)≠0, Y shape + 0/σ(D0)∈Y,
Python simulation of every emitted theorem, deterministic output +
`--check`). `simulate` needs the `enum_nodup=False` branch (length
only) if not already added for C19 — C19 kept Nodup, so it wasn't.

## 3. Enumeration Nodup: swarm44 decision vs C19 precedent — pre-register

Swarm44 §4 drops enumeration Nodup for s≥6 (`enum_nodup=False` both
curves; content already in `ker_sigma_*_trivial`, kernel-whnf cost
~128²/2 pairs at t12). But L1 lands C19 at s=6 **with** length∧Nodup
(64 elements, localDim 39) — a measured datapoint swarm44 didn't
have. Decision rule, fixed before the slot: if the L1 serialized
check passed within cap with C19 enumeration Nodup, flip **t14 only**
to `enum_nodup=True` (same s=6, smaller localDim 29<39, so no new
sizing risk) and keep t12 `False` (s=7, 4× the pair count); if L1
hit its cap or dropped C19 Nodup, keep both `False` as swarm44
specified. Either way the flag is per-curve spec, `simulate` mirrors
it, and no tactic/`simp` restatement is introduced. Record which
branch fired in the slot report; statement-shape uniformity across
the pair is explicitly not a goal.

## 4. Emit shape, counts, canonical command

Per curve exactly swarm44 §2: `zero25`/`zero29` (suffix=localDim),
`sigmaCols12/14`, `sigmaD0_12/14`, `pi2Gamma12/14`, `qSet12/14`
(export order, never sorted/deduped), `testLabels12/14` verbatim;
7 theorems each (`shape/cond1/ker_sigma_*_trivial/sigmaD0_*_eq/
cond2/cond2_*_excluded/im_sigma_*_enumeration`), `decide +kernel`,
no imports, no `native_decide`, Bool literals only.

Counts (combined emit): 40 + 14 = **54 theorems**; warnings
8 + 2 RREF = **10** (no grh=null warnings: grh=true exact-matches).
Any slot report quoting 40/8 or swarm44's pre-L1 numbers (26+14)
for the combined emit is quoting a stale baseline — stop.
Byte-identity guard: regeneration reproduces all L1 data sections
and 40 theorems byte-identically; allowed diffs exhaustively:
(a) header frozen-inputs/gates/evidence blocks gain t12/t14 lines
(gates 6–7, intro GRH list); (b) `allCoeffs` doc → generic tier;
(c) cond2 section gains t12/t14 paras. Any other diff = stop, do
not hand-merge; diff against the §0 L1 pin before the Lean slot.

```sh
python3 drafts/gen_cond2_bridge.py \
  --c7 drafts/stoll_q_c7_export.json \
  --c13 drafts/stoll_q_c13_export.json \
  --t6 drafts/stoll_q_t6_export.json --t6-selmer drafts/t6_selmer_fast_v3.json \
  --t8 drafts/stoll_q_t8_export.json --t8-selmer drafts/t8_selmer_fast_v3.json \
  --t5 drafts/stoll_q_t5_export.json --t5-selmer drafts/t5_selmer_fast_v3.json \
  --c19 drafts/stoll_q_c19_export.json --c19-selmer drafts/c19_selmer_export.json \
  --t12 drafts/stoll_q_t12_export.json --t12-selmer drafts/t12_selmer_fast_v3.json \
  --t14 drafts/stoll_q_t14_export.json --t14-selmer drafts/t14_selmer_fast_v3.json \
  --out drafts/h2_stoll_cond2_bridge.lean
python3 drafts/gen_cond2_bridge.py --check …same args…   # drift = EXIT≠0
```

(If L1's landed canonical command differs in t5/C19 filenames, L1's
version wins; only the two t12/t14 lines are new here.) Docstring
canonical command updated once with both lines. Selmer-only
pre-flight first: `--t12-selmer` / `--t14-selmer` print s=7/6,
d0Coords, iso/dep 0/0, certify 0/0, sha; emit nothing.

## 5. Test matrix for the slot (light Python, /tmp only, main records)

- *Regression:* L1 canonical inputs ⇒ byte-identical to §0 pin,
  40 theorems, warnings=8 (proves §2.2–2.7 churn-free).
- *Staged positives:* L1+t12 only ⇒ 47 theorems, warnings=9;
  L1+t14 only ⇒ 47/9 (gate number 6 in each staged emit — dynamic,
  don't assert 7); combined ⇒ **54/10**, RESULT order
  `C7 C13 t6 t8 t5 C19 t12 t14`, `--check` PASS, L1 blocks
  byte-identical and in place.
- *Refusals* (exit 1, `--out` untouched; mutated Selmer cases re-pin
  q header sha): t12/t14 grh=null, grh=false; **both diag exports**
  as `--t12`/`--t14` (expected_n_pair); Selmer isoUsed=1/true,
  depUsed=1, kerDimUpper≠7/6, certifyResult=1; `--t12`/`--t14`
  without `--*-selmer`; t6 Selmer fed as `--t12-selmer` (sha pin);
  σ bit-flip, Y truncation/bit-flip per curve (A2/A4/A5);
  `--t4 <anything>` still selmer-only message (ORDER insertion
  didn't break the refuse-first path).
- *Then* main-only serialized Lean check + axiom gate over all 54
  theorems (swarm44 §5 list extended): `cond2_t12/t14`,
  `cond2_t12/t14_excluded` axioms ⊆ {propext}; shape/ker/sigmaD0/
  enumeration none; red flags `sorryAx`/`Lean.ofReduceBool`/
  `Classical.choice`/`Quot.sound` = stop. /tmp mutations: flip a
  `sigmaCols12` bit ⇒ ker/sigmaD0 fails; append excluded element to
  `qSet14` copy ⇒ `cond2_t14` fails. No subagent runs Lean.
- Claim wording ceiling = swarm44 §5 sentence verbatim (GRH-
  conditional, amended-gate/benign-tolerance loss wording, finite
  layer only, neither curve closed). Commit/push/submit: Jason
  approval first, always. `--allow-synthetic`/`--allow-y-missing-pi2`
  banned for prod emit.

## Friction footer

- Slowed by: swarm44's design predates L1, so every count, gate
  number, ORDER tail and predicate site needed re-derivation against
  the t5+C19 audit — and two of its four traps (certify gate,
  allCoeffs doc) change character after L1 (one fixed, one re-armed
  at s=7), while L1's own key-set predicates (shape Nodup,
  selmer-mandatory) silently exclude the next curves. The
  enumeration-Nodup decision also collided with C19's s=6 precedent,
  which swarm44 couldn't see.
- Guessed: L1 lands as audited (counts/predicates here are conditional
  on §0 verification, with the certify-gate grep as the one place a
  deviation is absorbed in-slot rather than re-queued); diag exports
  would pass A1–A6 without `expected_n_pair` (by t5/C19 pattern, not
  re-run here); flipping t14 to `enum_nodup=True` on L1 evidence is
  preferable to pair uniformity.
- Rule that would help: every generator-extension sheet should state
  its assumed predecessor state (ORDER, theorem/warning counts, gate
  numbers, predicate key-sets) in one §0 block — swarm44 and the L1
  queues each assumed sole-next-curve status, and the merge cost is
  entirely bookkeeping re-derivation. Longer term, replace key-set
  predicates (`CERTIFY_BACKED or key == "c19" or …`) with spec flags
  (`selmer_required`, `shape_qset_nodup`, `claim_note`) at first
  touch: each new curve then costs one registry row, not a predicate
  audit. Cheap invariant for the slot: grep generator for
  `t6|t8|t5|c19|s = 3|six` clean outside CURVES/legacy footers.
