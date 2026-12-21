# C7 Slot V design — negative-control precondition for C13 Slot GS

Date: 2026-12-20 (H2 swarm55 8/10). Scope: this file only.
No Lean, no git, no CAS run by this agent; nothing
committed/pushed/submitted. Design sheet only — it authorises
no run by itself; the slot below is main-held, serialised
(one heavy CAS at a time), cap pre-registered.

Companions: `drafts/c13_slot_gs_script_design.md` §6 (G5
negative control: control field C7, own Slot V log as
precondition, control runs first, `shave=1` aborts the whole
experiment), `drafts/gs_delta_class_c13_exec.md` §2 (Slot V
template + G5), `drafts/c13_sgen_valuations.gp` (script
template; C13 Slot V landed as expected,
`RESULT c13_valuations rankV=32 kerVdim=13 permBlock=1
unitValsZero=1 decPinned=1`, EXIT:0,
`drafts/pari_20261220_c13_sgen_valuations_retry4.log`),
`drafts/delta_class_queue_v3.md` §4. Mirror discipline:
every number below redone from C7's own export/logs, none
transplanted from C13. If a newer RESULT line contradicts a
number here, the RESULT line wins and this sheet is
superseded in place.

## 0. Why C7, and what this slot is for

C7 is the G5 negative control for the C13 GS Route A test:
a field where the answer is already known. C7 is certified
δ = 0 (`bnfcertify=1`, `drafts/pari_20261219_c7_bnfcertify.log`;
clgp trivial, fu_count = 6), so a correctly working
G1–G4 pipeline must return `shave=0` there; `shave=1` would
imply d ≥ 1 at a δ = 0 field, i.e. a pipeline bug, and
aborts the C13 claim regardless of the C13 outcome
(`c13_slot_gs_script_design.md` §6). The control is not
runnable until its own Slot V analogue has landed as
expected — that precondition is this sheet. Slot V itself
tests no shave and proves no δ_class bound at any field;
at C7 there is not even a δ debt to pay (δ_unit = δ_class
= 0 certified). Its whole job is to pin the control spec
block (dec order, V, S-unit identification) that the GS
script's control mode embeds, with the same artefact shape
as C13 Slot V so the pipeline is genuinely identical, not
merely analogous.

Ceilings: a clean C7 Slot V moves no GRH label, closes no
curve, and is not evidence for or against the C13 shave;
it only makes the control runnable. The control verdict
itself (`shave=0`, any reason) belongs to the GS control
log, never to this slot.

## 1. C7 numbers, from its own export and logs

From `drafts/c7_selmer_export.json` (sha256
`8f82d4382b4fd134f16378d46fcfe49f03be11dbf7b811dc24f8b131f1b0303e`,
16,670 B; note the older schema: `json`-prefixed file, and
**no** `fieldDisc` / `index` / `fuCount` / `clgpOrder` /
`threshold` / `kerDim` keys — a copy-pasted C13/t10 loader
asserts on absent keys; provenance flags state
field/units/class CERTIFIED, bnfcertify=1):

- t = 7 (Branch B), deg 13, signature (1,6),
  ambientDim 18, selmerDim 1, fakeDim 1, kerPsiDim 0.
- S_fin = `descentPrimes` = [2, 3, 17, 30337082355658157]
  (also stated in `normalisation`).
- `ambientGeneratorCoeffs`: 18 × 13 rationals, ascending,
  denominators ⊆ {1,2}; a0 = −1; a7 = x^7/2 (sole nonzero
  coeff 1/2 at x^7, verified in the export); a1..a6 the
  computed fundamental units, a8..a17 the remaining
  principal S-gens (exporter claim, tested by this slot
  only via valuations).
- Dyadic block for the later control spec:
  `localRowsFast.coordGens2` is 15 × 18 (coordDim at 2 is
  15 = deg + 2), `gram2` is 15 × 15. Light-Python F2 ranks
  computed by this agent from the export: columns a0..a6
  of coordGens2 have **rank 7** (units inject dyadically,
  as the control spec requires: coordUnits rank =
  t_control = 7), full coordGens2 rank 15, gram2 rank 15.
  The GS writer re-asserts these from the same export;
  never infer them from this sheet. (Trap: `stollSigma.
  testLabels` lists only 15 ambient labels and skips
  a13/a16/a17 — coordUnits are coordGens2 columns a0..a6,
  not testLabels.)
- Dec types already on record in
  `drafts/pari_20261219_c7_selmer.log`: dec 2 types
  [[13,1]]; dec 3 [[1,1],[1,6],[1,6]]; dec 17
  [[1,1],[2,1],[1,10]]; dec 30337082355658157
  [[2,1],[1,2],[1,4],[1,5]] — counts 1+3+3+4 = 11.

From the C7 logs (the export carries none of these):
fieldDisc = 2112431718589188788224
(= 2^12 · 17 · 30337082355658157), index = 64 = 2^6,
sign = [1,6], clgp = [1, [], []], fu_count = 6
(`drafts/pari_20261219_c7_selmer.log`,
`drafts/pari_20261219_c7_bnfinit.log`); bnfcertify = 1
(`drafts/pari_20261219_c7_bnfcertify.log`). Root
discriminant ≈ 43.69 — recorded only to note C7 needs no
finiteness hypothesis anywhere: δ = 0 is certified, which
is exactly why it can serve as the control.

Derived, not exported: |S_K| = 11, since ambientDim
18 = t 7 + 11 with a7 = x^7/2 the special generator and
a8..a17 ten further principal gens; independently
consistent with the logged dec counts 1+3+3+4 = 11. This
is a Slot V assertion, not a fact to assume: the script
asserts |S_K| = 11, exactly 1 prime above 2 (e = 13,
f = 1) and 10 odd S-primes, and emits the full dec list.
Expected V is 11 × 18, rankV = 11, kerVdim = 7
(= span{a0..a6} if unitValsZero = 1), permBlock on the
a7..a17 block (11 × 11, one 1 per row and column),
unitValsZero on a0..a6.

## 2. Exact slot — script, stages, RESULT

Script does not exist yet; writing it is a separate scope
from running it. Mirror `drafts/c13_sgen_valuations.gp`
structure with every constant replaced from §1. Log
contract: tool/version, command/flags, START/stage/
RESULT/EXIT; **missing RESULT = failure even on EXIT:0**;
never overwrite a log (`test ! -e` guard); no `bnfcertify`
and no `bnfinit` anywhere (nf-only — C7's certification is
already on record and is not re-run); gp by exact path
`~/miniforge3/envs/sage/bin/gp` with stdin from /dev/null
(bare `gp` died EXIT:127 at C13 Slot V, and a GP script
error without redirected stdin hangs to the cap — both
lessons from the C13 attempts; echo the resolved path in
the log header). No `strsearch`/`strleft` (not GP
functions — the other C13 Slot V bug class); sha assert by
`externstr("sha256sum … | cut -c1-64")` string equality,
as in the landed C13 script.

```sh
test ! -e drafts/pari_20261220_c7_sgen_valuations.log && \
timeout 300 ~/miniforge3/envs/sage/bin/gp -q \
    drafts/c7_sgen_valuations.gp < /dev/null \
    > drafts/pari_20261220_c7_sgen_valuations.log 2>&1; \
echo EXIT:$?
```

Cap 300s, main-held, serialised; MemAvailable logged in
the START header, defer (never shrink parisize) if below
the standing gate. Stages:

- **V0 provenance.** Runtime `sha256sum` of
  `drafts/c7_selmer_export.json` asserted against
  `8f82d438…03e` (drift = stop; also forces repo-root
  cwd). `g = x^13 + 4*sum(i=0,12,x^i)`, `nfinit(g)` only;
  assert deg 13, `nf.sign == [1,6]`,
  `nf.disc == 2112431718589188788224`,
  `nf.index == 64 == 2^6`. No fu/clgp asserts from the
  export (keys absent); certified clgp/fu values are
  cited from the logs in the script header, not asserted
  in-run.
- **V1 dec pinning.** `idealprimedec` over S_fin
  [2, 3, 17, 30337082355658157] in that order. Assert
  |S_K| = 11, exactly 1 prime above 2 and 10 odd, per-p
  counts 1/3/3/4 with the §1 types; emit per-p dec
  counts/types plus the full `SK[i] p= e= f= norm=` list
  — this pins dec order for the GS control spec block
  (the export carries neither V nor dec order; do not
  guess dec order from `ambientGeneratorCoeffs`, and do
  not treat the selmer log's type list as a dec order —
  it pins counts/types only).
- **Coeffs.** a0..a17 embedded verbatim from export
  `ambientGeneratorCoeffs` (18 × 13 rationals, ascending;
  GP has no JSON parser, so embed + runtime sha assert,
  as C13). Assert a0 = −1, a7 = x^7/2, all gens nonzero.
  Writing agent round-trips embedded coeffs against the
  export in Python before handing over (C13 precedent).
- **V2 valuation matrix.** `Vraw[i,j] = idealval(nf,
  gens[j], SK[i])`, `V = Vraw mod 2` (sign-safe), all 11
  V rows emitted as bit strings (length 18) in dec order;
  `rankV = matrank(Mod(V,2))`, `kerVdim = 18 − rankV`;
  `unitValsZero` = raw valuations of a0..a6 all exactly
  0; `permBlock` = a7..a17 block (11 × 11) has exactly
  one 1 per row and column. On any deviation from
  expected shape, print ker V basis columns verbatim as
  bit strings before the RESULT. Assert failure prints
  `stage FAIL …` and errors with no RESULT (= failure per
  log contract).

Final line exactly:

```
RESULT c7_valuations rankV=<r> kerVdim=<18-r> permBlock=<0|1> unitValsZero=<0|1> decPinned=1
```

**Expected:** `rankV=11 kerVdim=7 permBlock=1
unitValsZero=1`, EXIT:0. permBlock = 1 ∧ unitValsZero = 1
discharges C7 S-unit identification (computed ambient =
units × principal S-gens as claimed) — at C7 this is a
consistency check on a certified ambient, and its real
content is that the control spec block the GS script
embeds (dec list, V bit-strings, coordUnits rank 7,
gram 15 × 15) is pinned against a landed log, exactly as
C13's was.

## 3. Decision tree on the RESULT

- **Expected shape** (rankV = 11, kerVdim = 7, permBlock =
  unitValsZero = 1): control precondition discharged. The
  GS script writer may embed the C7 spec block pinning
  this log's sha; control mode then runs **first**
  (cap 600s, own log
  `drafts/pari_20261220_c7_gs_control.log` per
  `c13_slot_gs_script_design.md` §8), and C13 mode asserts
  the control log sha + `shave=0` before G0. Nothing else
  is licensed by this RESULT: in particular it does not
  predict the control outcome (any of u0-not-in-span /
  sign / all-symbols-plus is a passing negative), and it
  says nothing about C13.
- **kerVdim > 7** (extra ker V directions): at a certified
  field this cannot be new mathematics — it is an ambient
  or transcription defect until proved otherwise. Record
  the basis verbatim (script does this), stop; the
  control is **not runnable** on the expected-space spec,
  and C13 Slot GS does not start (no control log, no C13
  run — `control=partial` is not a success shape).
  Diagnose against the exporter
  (`drafts/c7_selmer_export.gp`, sha256 `2c82d97e…34` in
  export provenance) before any GS slot; do not patch
  coefficients by hand, and do not silently switch the
  control to t8 to route around the defect — a control
  switch is a recorded decision with its own Slot V
  precondition, not a fallback inside this slot.
- **permBlock = 0 or unitValsZero = 0 or |S_K| ≠ 11 or
  dec types ≠ §1:** ambient-shape defect, same handling:
  S-unit identification not discharged, control not
  runnable, C13 GS blocked on the control precondition.
  Because C7's ambient is certified-by-construction, a
  shape defect here impeaches the Slot V script/export
  transcription first — which is precisely the class of
  bug the negative control exists to catch before it can
  contaminate a C13 `shave=1`.
- **Timeout / no RESULT:** failure, recorded as such; cap
  does not grow by queue pressure — a rerun at a larger
  cap is a fresh pre-registered decision. (C13 Slot V
  landed in well under a second of GP time once the
  script bugs were fixed; a C7 timeout would itself be a
  defect signal, not a sizing problem.)

## 4. Acceptance and quotable form

A landed C7 Slot V is quotable only whole, e.g.: "C7 Slot
V RESULT rankV=11 kerVdim=7 permBlock=1 unitValsZero=1
EXIT:0 (`drafts/pari_20261220_c7_sgen_valuations.log`):
negative-control precondition for C13 Slot GS discharged,
dec order and V pinned, S-unit identification consistent
with the certified ambient; no shave tested, no δ claim
at any field, C13 δ_class still unbounded (GS bound
d ≤ 9 conditional on unproved 2-tower finiteness), GRH
labels unchanged; control run (cap 600s) still owed and
must return shave=0 before any C13 GS run." STATUS/
OBLIGATIONS and the `delta_class_queue_v3.md` C13 row
updated in the swarm that lands the RESULT; supersede
this sheet in place, do not stack a v2 beside it.

## Friction footer

- Trouble: C7 looks like the easiest Slot V in the queue
  (smallest degree, certified everything), which invites
  treating it as a formality and copy-pasting the C13
  script — but C7's export is the older schema
  (`json`-prefixed, no fieldDisc/index/fu/clgp keys,
  disc/index living only in logs), its dec types are
  already half-known from the selmer log (inviting dec
  order to be guessed from types), and `testLabels`
  skipping a13/a16/a17 invites a wrong coordUnits
  extraction for the control spec. A defect here also
  has asymmetric blast radius: it blocks the entire C13
  GS experiment via the control precondition, so a
  sloppy "expected anyway" run that deviates would be
  misread as a C13 problem instead of a control-spec
  problem. The C13 Slot V attempt history (EXIT:127
  bare `gp`, EXIT:124 stdin hang, `strsearch`/`strleft`
  script bugs) is the standing warning that these slots
  fail on plumbing, not mathematics.
- Rule: every constant redone from C7's own export/logs
  and sha-pinned (§1), dec order taken only from this
  slot's emitted SK list, coordUnits defined as
  coordGens2 columns a0..a6 with rank re-asserted by the
  GS writer; gp by exact path with stdin redirected, sha
  assert by cut-and-compare; deviation at the control
  field is a defect stop that blocks C13 GS and is
  reported as such, never routed around by an unrecorded
  control switch; the RESULT is quoted only with the
  control-still-owed and C13-δ_class status in the same
  sentence.
- Expected effect: one cap-300s nf-only slot either pins
  the C7 control spec block against a landed log (making
  the G5 negative control runnable, hence the C13 GS
  experiment admissible), or surfaces a plumbing/ambient
  defect at the one field where the right answer is
  known — before that defect can manufacture a spurious
  C13 shave; no label moves on Slot V alone either way.
