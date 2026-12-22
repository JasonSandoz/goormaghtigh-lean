# lane115 — Poitou Lean slot harvest (GHA 51140578411)

Head `7a4d9f3` (local = slot head
`7a4d9f393984b33130c3146dc7ec9d2cfe9bbb0c`). Scope:
`drafts/lane115_poitou.*` only. No git, no local Lean.
Evidence banked: `drafts/lane115_poitou_slot.log`
(sha256 `e57c5cc1dc6242c5a3bd144cea8bea88d315d5a6e1902c04014eb9ecc94b5672`,
verbatim artifact `slot.log`).

## Verdict: Lean PASS, delta_paid stays 0

Run 51140578411 (heavy-slot, kind=lean,
target=`drafts/lane114_poitou.lean`): status completed,
conclusion success, created 2026-12-22T18:48:28Z, done
18:50:21Z. Guard step passed (target on ref, unlike lane114's
run 51136923693 REFUSE). slot.log scoring lines verbatim:

```
kind: lean
target: drafts/lane114_poitou.lean
head: 7a4d9f393984b33130c3146dc7ec9d2cfe9bbb0c
'PoitouLinkageNs.delta_class_le_of_linkage' depends on axioms: [propext, Classical.choice, Quot.sound]
elapsed_seconds: 5
EXIT:0
```

Non-vacuous: target file is the lane114 copy (1007 lines,
sha256 `7cd1fae1…ec91f`, matches lane114_poitou.md), sorry/admit
count 0, axioms exactly the standard three (no sorryAx), zero
error/sorry tokens in slot.log. Only diagnostics: 2 linter
warnings at lines 75–76 (unnecessarySimpa / unusedSimpArgs `hi`,
in inlined cert `autocorr_zero`) — cosmetic, exact fix if wanted:
`simpa using i.isLt` → `simp` form per linter hint and drop `hi`
from `simp [hi]`; not required for PASS. 5s elapsed / 3.49 GiB
maxRSS is credible, not a skip: imports are cache-prebuilt and
the bridge proof is projection + linarith (see below); Lean
4.34.1 banner and LEAN_PATH in log.

## What this buys / does not buy

Buys: the defaults105 3-line import fix is now slot-validated
(SetIntegral→Bochner.Basic, NumberField.Embeddings→
InfinitePlace.Basic, nrRealPlaces rename), and every
keep-unverified name from swarm123 resolves. The linkage bridge
statement + proof compiles as a self-contained file.

Does NOT pay delta: `delta_class_le_of_linkage` is a
hypothesis-projection theorem — conclusion `deltaClass ≤ B`
from `link : PoitouLinkage …` + `checkBDDFMargin cert = true`,
via fields `l5`, `m1`, `r4` only. Those fields, plus `fDom`,
`fPole`, `aPin`, `k1`–`k3`, `d1`–`d4`, `witnessData`, `w5`,
`d3d5`, `r1`, `w6`, `f1`, `f2`, remain owed hypotheses (m1
gated on the BDF08 journal waiver-vs-fetch decision), and
`r2`/`f3`/`f4`/`m2pin` are `True` placeholders. No consumption:
grep for `delta_class_le_of_linkage`/`PoitouLinkage` over
`*.lean` hits only `drafts/PoitouLinkage.lean` (original),
`drafts/lane114_poitou.lean` (this copy), and a comment in
`drafts/PoitouLogSound.lean`. Labels unchanged:
delta_paid=0 poitou_owed=1 grh=1. Nothing discharged, no slice
closes from this.

Next (main, out of lane scope): fold the 3-line fix into
`drafts/PoitouLinkage.lean` (still has old imports at lines 6, 9
and `import drafts.PoitouBDDFCert` at line 1) so the original
is pin-correct modulo a prebuilt cert olean; the slot-checkable
form remains the lane114 inlined copy. Real payment still needs
field discharge (steps 8/9/10/11) + consumption into assembly.

RESULT lane115_poitou run=51140578411 head=7a4d9f3 target=drafts/lane114_poitou.lean slot_EXIT=0 elapsed=5s axioms=[propext,Classical.choice,Quot.sound] sorry=0 warnings=2_linter_only lean_checked=1 consumption=0 delta_paid=0 poitou_owed=1 grh=1

## Friction

- slot.log carries `EXIT:0` but no `RESULT` token (grep count 0);
  scoring briefs asking for "RESULT+EXIT" must accept EXIT +
  axioms line as the score, or the workflow should emit a RESULT
  line. Cost here: none beyond checking, but a strict RESULT
  grep would mis-score a genuine PASS as missing.
- Artifact `heavy-slot-log` is the whole slot-out tree: 525
  files / 47 MB unpacked (10.6 MB zipped, mostly banked logs)
  to retrieve a 2.2 KB slot.log. Harvest lanes pay full download
  every time; a slot.log-only artifact (or excluding banked_*)
  would cut this to seconds. Install step (82s) also dwarfs the
  5s check — expected with cache, noted so 5s is not misread as
  vacuous.
