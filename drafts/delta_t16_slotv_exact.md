# δ t16 Slot V — exact slot sheet (R2 coord-0 contingency)

Date: 2026-12-21. Scope: this file only. No Lean/git/heavy CAS
run to write it; writing it launches nothing. Launch is
main-agent only, main-held, serialised (one heavy CAS at a
time, no concurrent Lean check). Nothing committed/pushed/
submitted without Jason approval. This sheet is the δ-side
exact companion to `drafts/r2_slotv_t16_run_card.md` (wrapper
bytes live there, not duplicated here); δ staffing authority
is `drafts/finish_delta.md` §2 R2. If this sheet and the run
card disagree on a pin, stop — do not launch off either.

## 0. Artefact existence + launch gate (read at writing, re-read at launch)

- Script `drafts/t16_sgen_valuations.gp` exists, sha256
  `ac991143332021ec9f9724f4e47bfeec78d80bf73314149e423fbc972e2abb30`
  (re-hashed at writing, matches run card §0). WRITTEN NOT RUN.
- Export `drafts/t16_selmer_fast_v3.json` sha256
  `dc65c5c4fe9f9ca309f719a1c59afaf7f5806b2c76dac3cd864b2ff0e28bbe3a`
  (re-hashed at writing, matches run card §0).
- Log `drafts/pari_20261220_t16_sgen_valuations.log` absent at
  writing; name frozen, `test ! -e` guarded, never overwritten.
- Memory at writing: MemAvailable 391,920 kB (~383 MiB),
  SwapFree 886,144 kB (~865 MiB). Jason approved defaults
  2026-12-21 including mem gate B+D, so the gate in force is
  **variant B: MemAvailable ≥ 1024 MiB AND SwapFree ≥ 512 MiB**,
  read fresh at the launch minute, logged in START. Current
  reading fails variant B on MemAvailable — slot stays queued,
  deferral is the correct outcome, not a stall. Never lower
  the gate, shrink parisize (2e9 pinned), or launch-and-hope.
- Cap frozen **300 s**. No in-run/in-slot extension; a larger
  cap is a fresh pre-registered decision on a re-dated card.

## 1. Why t16, why this slot (δ accounting, quotable whole)

t16 field: deg 31, signature (1,15), thr 13, kerDim 3,
kerDimUpper **5** (isoUsed = 2 — quote 5, never bare 3),
honest slack **B = 8** (export `slack = 10` is nominal;
quoting 10 fakes two units), ambientDim 56, expected
|S_K| = 40 (1 above 2, e = 31, f = 1; 39 odd).
δ_unit^hi = 0 landed: `RESULT delta_unit t16 rank=16 t=16
dunit_hi=0 rows=16 pmax_used=29 GRH_class=open slack=8`
(`drafts/delta_unit_legendre_t16_20261220.log`). Remaining
debt is exactly δ_class^hi ≤ B = 8. clgpOrder 1 / fuCount 15
are GRH-conditional export values, never quoted as certified.

R2 is the only live GS candidate line (Route A dead at every
t, immunity R3 dead, R1/R5 killed — `finish_delta.md` §1).
Coord-0 line: α ∈ ker V, coord_P2(α) = 0, α > 0, Legendre −1
at some odd 𝔭 ∈ S_K. t16 is first in R2 order (t16 → t15 →
t10) and one of only four fields where a shave could pay
(s-needed = 2 at t16/t15, s = 1 at C13/C19; d_GS = 10
conditional on unproved 2-tower finiteness, B = 8).
Pre-registered expectation: ker V = span{a0..a15} (16-dim),
coord-0 set = {1}, **s = 0** — S-unit identification landed
+ dec order pinned. That is a landed result, not a failure
and not a near-miss; it pays nothing toward δ_class ≤ 8.

## 2. Exact launch (pointer, not a copy)

Use the wrapper in `drafts/r2_slotv_t16_run_card.md` §2 with
exactly the three `VARIANT` assignment lines replaced by
variant B (`GATE_MI=1024; SWAP_REQ_MI=512;
GATE_LABEL='>=1024Mi+swapFree>=512Mi'`), per Jason's
2026-12-21 defaults approval; record that approval in the
fold-in. Nothing else changes. Gates at launch minute, in
order: script/export sha = §0 pins; exclusivity (no gp/sage/
lean/lake running, no higher-priority serial CAS owed first —
R4b t9 diag and t15 B+C were authorised in the same defaults
batch; main orders the serial lane, this slot does not
leapfrog); variant-B memory gate; cap300. All refusals exit
99 pre-log, log name unburned, REFUSE line recorded verbatim.

## 3. Acceptance — PASS is conjunctive, RESULT-scored

PASS = all of: `EXIT:0`; stages `V0_provenance` / `V1_dec` /
`V2_valuations` in order, no `stage FAIL`, no GP `***` error;
40 `SK[` dec lines (1 above 2, e = 31, f = 1; 39 odd) and 40
`Vrow` bit-strings of length 56; final line exactly:

```
RESULT t16_valuations rankV=40 kerVdim=16 permBlock=1 unitValsZero=1 decPinned=1
```

Missing RESULT is failure even on EXIT:0 (GP exits 0 after
syntax errors). EXIT:124 = cap300 timeout; 128+sig with
`SIGNAL=` = trapped signal; 137/139 or no EXIT line =
silent-death class. Parse from the log, never wrapper rc alone.

## 4. What each outcome proves re δ_class (never blurred)

- **Expected RESULT** → ker V = span{a0..a15} exactly,
  coord-0 s = 0 decided, S-unit identification discharged
  (GRH-conditional ambient provenance unchanged), so
  δ_unit^hi = 0 and any future δ_class half may be summed
  in one claim. Does NOT prove δ_class ≤ 8, does not move
  d_GS = 10 (conditional on unproved 2-tower finiteness, in
  the same sentence as any quote) toward B = 8, moves no GRH
  label, de-conditions no cond2 row (t16 cond2 still owed
  behind the iso gate, separate slot). t16 δ_class then
  rests on certify (R4, Jason-gated) or new mathematics
  (R6, deferred). No GS slot staffed off s = 0.
- **kerVdim > 16** (only paying surprise; basis printed
  verbatim) → decided off-shape, stop before quoting:
  re-derive δ accounting against the extra vectors first;
  only then design coord-0 enumeration as its own slot
  (exhaustive only if affine dim ≤ 10, else stop, never
  sample). s = 1 alone leaves δ_class ≤ 9 > B = 8, closes
  nothing, never quoted as half-closure. Any bound still
  conditional on tower finiteness. "Solvable u0"/sign < 0
  anywhere = defect-stop, never a shave.
- **kerVdim < 16 / permBlock=0 / unitValsZero=0 / |S_K| ≠ 40**
  → ambient-shape defect, proves nothing about coord-0 or
  δ_class; S-unit identification not discharged, reroutes to
  56-column fallback δ_S-unit ≤ 56 − rank φ_56. φ δ_unit = 0
  landing not impeached, but no consumer uses the ambient
  until diagnosed against the exporter. No hand-patched
  coefficients, no in-run expectation edits.
- **REFUSE / defect stop / timeout / silent death** → proves
  nothing about ker V, s, or δ_class. No same-bytes rerun;
  a rerun needs a named changed input, fresh retry number,
  re-dated card. Silent death: audit launch discipline in
  agents.md same turn before any further CAS slot.

## 5. Non-authorisations + bookkeeping

No certify at t16 (R4 Jason decision), no GS run off s = 0,
no Route A/R3/R5 or (0,2)/(1,1) revival, no coord-0
enumeration inside this slot, no cap/gate change in-slot.
Same swarm that lands RESULT/REFUSE: quote RESULT + EXIT
verbatim with log path, script sha, gate variant + avail
from START, wall time; update STATUS/OBLIGATIONS + queue t16
row; R2 advances to t15 on its own card (constants redone,
none transplanted); honest B = 8 wherever t16 slack quoted;
slot never reported as "ran" unless START + EXIT both in log.

## Friction footer
- Trouble: t16 Slot V sat "next" behind a never-passable
  2560 MiB gate while design/run sheets stacked and its
  expected s = 0 reads like failure — the shape that invites
  gate-trimming, a burned log name, or restaffing a dead
  route after a "disappointing" decided result. Jason's
  defaults approval (variant B) existed in chat before any
  sheet recorded which variant is in force.
- Rule: every exact slot sheet opens with dated artefact
  existence (script/export sha re-hashed, log absent), the
  gate variant actually in force with its authorisation, and
  a fresh resource reading; wrapper bytes live in exactly
  one run card, companion sheets point, never copy; expected
  outcome pre-registered as landed-not-failed in §1.
- Expected effect: slot launches only under variant B at a
  passing launch-minute reading, lands s = 0 identification
  or a named refusal/defect, and no memory state, queue
  pressure, or dead route talks gate, cap, or
  pre-registration down. Measure: next δ brief cites this
  sheet + run card only; any t16 launch under variant A
  arithmetic or without START gate label is a rule violation
  to log, not a slot to run.
