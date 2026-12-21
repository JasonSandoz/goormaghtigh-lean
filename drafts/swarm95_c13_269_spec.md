# swarm95 — C13 omitted prime 269: STOP-HOLD resolution spec

Scope ONLY this file. Light only: no Lean/git/heavy/GHA/downloads
by author. Source: `drafts/swarm95_sfin_reconfirm.md` (§§1–4).
This spec prices the two allowed resolutions of the C13 hold;
it authorizes neither. Choosing between them, and any heavy
run either needs, is a main-agent/Jason decision.

## 0. The hold, exactly

C13 tabulated `S_fin = [2, 3, 538073, 1167482317, 3456875449,
140841385373621]` matches `descentPrimes` in
`drafts/c13_selmer_export.json` (ordered, exact integers), but
the export has `omittedModelBadPrimes == [269]` and
`modelBadPrimes` contains 269 ∉ `S_fin`. 269 is the known
index prime (`index = 2^12*269`; warning in
`drafts/wall1_c13_selmer_pipeline.md`). So C13 fails
sfin-reconfirm check 4 and is STOP-HOLD despite literal
identity; the other 9 rows PASS and are unaffected (STOP is
per-row, never contagious).

While the hold stands, for C13 only:
- No Poitou-lemma row instantiation, no Lean `S_fin` literal
  data, no `H_known` list, no certificate work that presumes
  the current `S_fin` is complete.
- No editing either side to force agreement: neither the
  tabulated literal nor the export's `omittedModelBadPrimes`
  may be changed except through Option A or B below, with
  its acceptance lines on record.
- Labels stay, verbatim, on every C13 claim:
  `[269]` (omitted-bad-prime hold) and GRH, plus
  `delta_paid=0`, `poitou_owed=1`, `grh=1`. The `[269]`
  label is discharged only by §3 acceptance; the GRH label
  is NOT discharged by either option here (it turns on the
  separate delta_class work) and stays regardless.

## 1. Option A — redundancy proof for the 269 local condition

Claim to prove: the local condition that including 269 in
`S` would impose is already implied by the conditions at
`S_fin` (equivalently: enlarging `S` by 269 does not change
the Selmer/descent object the C13 row consumes), so the
current export and every downstream C13 artefact built on it
(Selmer matrix, kerDim, cond1/cond2, Slot V) remain valid
unchanged.

Required deliverables, all of them:
1. Exact statement: the local condition at 269 as it would
   be imposed if 269 ∈ `S`, quantified over the same object
   the C13 instantiation consumes (not a weaker proxy, not
   "for the known generators only" unless that set is proved
   to generate the whole object), with every prime of the
   C13 field above 269 enumerated — a rational-prime
   statement that silently covers only one prime above 269
   is a STOP.
2. The index factor accounted: where `269 | index` enters
   the argument (model vs maximal order at 269) must be
   explicit; an argument that assumes the chosen model is
   maximal/good at 269 assumes away the hold.
3. No circularity: the proof may not assume GRH, the
   delta_class bound, the Poitou row it is meant to unlock,
   or the conclusion of the C13 descent. Any CAS step needs
   a verifier artefact (`ok=1`-style), not a bare printout;
   any Lean step is checked serialized, main agent only,
   with axioms reported.
4. Negative control: exhibit (or prove impossible) a
   mutation — e.g. the same argument run at a prime where
   the local condition is known non-redundant must fail.
   A proof template that "proves" redundancy everywhere
   proves nothing.
5. Metadata handling: the export is NOT silently rewritten.
   Either (A1) it stays byte-identical with
   `omittedModelBadPrimes == [269]` and the instantiation
   brief carries both acceptance lines from §3 as the
   discharge record, or (A2) a metadata-only re-export sets
   `omittedModelBadPrimes == []` with provenance citing the
   redundancy proof, and a field-by-field diff proves every
   other field semantically identical. A2 without the diff
   is a STOP.

Blast radius if it lands: minimal — no recomputation, all
existing C13 certificates stand. Risk: existence/difficulty
of the proof is unknown; it is a mathematics task, not a
computation, so no cap bounds it — time-box it by decision,
and on expiry fall through to the Option B decision rather
than letting it drift. A failed attempt changes nothing:
hold and labels stand.

## 2. Option B — enlarged-S re-export with 269 included

Re-run the C13 export with
`S_fin' = [2, 3, 269, 538073, 1167482317, 3456875449,
140841385373621]` (269 inserted in sorted position; this
literal supersedes the old one only on §3 acceptance).

Required deliverables, all of them:
1. New export passing the sfin-reconfirm §2 checks against
   `S_fin'`: ordered `descentPrimes == S_fin'`, no
   duplicates, `modelBadPrimes ⊆ S_fin'`,
   `omittedModelBadPrimes == []`, and local-row coverage at
   every prime of `S_fin'` including 269 (if the new export
   format carries `localRowPlaces`, `set(localRowPlaces) ==
   set(S_fin')`; absence of the key must be stated, not
   papered over with `minimalS`). Python-`json` exact-integer
   comparison only, as in the reconfirm protocol.
2. Full downstream re-derivation, nothing carried over by
   analogy: Selmer matrix and kerDim recomputed at `S_fin'`,
   cond1/cond2 re-verified, and every C13 artefact that
   consumed the old `S_fin` (phi/Slot V/bridge rows) either
   re-emitted against the new export or explicitly retired.
   Old kerDim/threshold/slack numbers are void for the new
   row until recomputed — enlarging `S` can only grow the
   S-unit/Selmer side, so the new kerDim may exceed the old
   one and may break the threshold/slack the row relied on;
   that outcome is a STOP-and-report, not a reason to revert
   silently to the old literal.
3. Table updates (`S_fin` literal in the per-curve inputs
   and reconfirm §1) made only after acceptance, in the same
   change that records the acceptance lines, so no table
   ever shows `S_fin'` against an unaccepted export.
4. Caps frozen: the re-export and re-derivations run under
   existing caps; a timeout is `EXIT:124` reported as such.
   Raising any cap for this option needs Jason.

Blast radius: maximal for C13 — heavy CAS re-run plus
invalidation/re-verification of all downstream C13
certificates, with a real chance the enlarged row no longer
meets its kerDim threshold. Benefit: deterministic; no
unknown mathematics. It does not discharge GRH.

## 3. Acceptance (exact RESULT/EXIT)

Resolution is accepted iff exactly one option's lines appear,
verbatim, from a fresh run at acceptance time (stale lines
never carry over), and the run exits `EXIT:0`:

Option A:
```
RESULT c13_269_redundancy PASS
RESULT sfin_reconfirm C13 PASS-WITH-269-REDUNDANCY
EXIT:0
```
(`PASS-WITH-269-REDUNDANCY` is the A1 discharge token: §2
checks 1/2/3/5 pass and check 4's `[269]` is discharged by
the redundancy line above it. Under A2 the second line is
plain `RESULT sfin_reconfirm C13 PASS` against the
metadata-only re-export, with the field diff on record.)

Option B:
```
RESULT c13_269_enlargedS PASS
RESULT sfin_reconfirm C13 PASS
EXIT:0
```
where the first line is printed only after §2 items 1–2 all
pass (export checks AND downstream re-derivation with
kerDim within threshold); export-only success prints
`RESULT c13_269_enlargedS STOP` with the failing item named.

Any `STOP` line, missing/duplicated line, traceback, or
nonzero exit ⇒ `EXIT:1`, hold stands, labels unchanged:
`[269]`, GRH, `delta_paid=0`, `poitou_owed=1`, `grh=1`.
Acceptance discharges `[269]` only; it pays no delta, owes
the Poitou row still, and leaves `grh=1` until the separate
delta_class work lands. Prose ("269 is fine", "re-export
done") without these lines is not acceptance.

## 4. Recommendation and decision owed

Try A first, time-boxed by an explicit main-agent/Jason
decision (proof risk, zero blast radius, preserves all C13
certificates); if A fails or the box expires, B is the
deterministic fallback at heavy-CAS plus full C13
re-verification cost, with kerDim-threshold risk. Neither
option is authorized by this spec, and C13 instantiation
stays held until one is chosen, executed, and accepted
per §3. Decision owed: A (with time-box) vs B, from
main agent/Jason.

FOLD: C13 is STOP-HOLD solely on `omittedModelBadPrimes ==
[269]` (269 ∉ `S_fin`, index prime); resolution is either
(A) a non-circular redundancy proof for the 269 local
condition, covering all primes above 269 and the index
factor, preserving every downstream certificate, or (B) an
enlarged-S re-export at `S_fin' = S_fin ∪ {269}` with full
downstream re-derivation and kerDim-threshold risk under
frozen caps. Acceptance is exact RESULT lines + `EXIT:0`
per option; until then `[269]` + GRH labels and
`delta_paid=0 poitou_owed=1 grh=1` stay, and neither option
discharges GRH.

Friction footer:
- Trouble: literal identity (`descentPrimes == S_fin`) made
  C13 look ready while the omitted-bad-prime field carried
  the actual blocker; without a priced spec the hold invites
  either a silent literal/export edit or indefinite drift.
- Smallest fixing rule: this spec pins the only two
  resolutions, their deliverables, blast radii, and exact
  RESULT/EXIT acceptance, with `[269]`/GRH labels frozen
  until acceptance and the A-vs-B choice escalated as a
  named decision.
- Measure: C13 either stays visibly STOP-HOLD with labels
  intact, or unblocks on a §3 line set quoted verbatim in
  the instantiation brief; any C13 work proceeding on prose
  assurance, an edited omitted list, or a stale PASS is a
  HOLD.
