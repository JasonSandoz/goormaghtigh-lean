# C19 Slot V design — own valuation artefact before GS mirror

Date: 2026-12-20 (H2 swarm57 8/10). Scope: this file only.
No Lean, no git, no CAS run by this agent; nothing
committed/pushed/submitted. Design sheet only — it authorises
no run by itself; the slot below is main-held, serialised
(one heavy CAS at a time), cap pre-registered.

Companions: `drafts/gs_delta_class_c19_exec.md` §2 Slot V
(the experiment this sheet makes runnable; its bare-`gp`
command is superseded by §2 here), `drafts/delta_class_queue_v3.md`
(queue: C19 second, shave 1, B = 9),
`drafts/next_slots_after_slotv.md` §3 (C19 mirror behind
C13 Slot GS; own Slot V first), `drafts/c13_sgen_valuations.gp`
(script template; C13 Slot V landed as expected,
`RESULT c13_valuations rankV=32 kerVdim=13 permBlock=1
unitValsZero=1 decPinned=1`, EXIT:0,
`drafts/pari_20261220_c13_sgen_valuations_retry4.log`),
`drafts/c7_slot_v_design.md` (control precondition shape).
Mirror discipline: every number below redone from C19's own
export/logs, none transplanted from C13. If a newer RESULT
line contradicts a number here, the RESULT line wins and
this sheet is superseded in place.

## 0. Why C19 needs its own Slot V, and what it is for

C19 is the second shave-1 field: honest slack **B = 9**
(threshold 16 − kerDimUpper 7; isoUsed = 1, so quote 7,
never bare kerDim 6 — nominal slack 10 would make GS
d ≤ 10 look like closure with no shave at all), GS bound
d ≤ 10 **conditional on unproved 2-tower finiteness**, so
exactly one Route A shave pays: δ_class ≤ 9 conditional,
with δ_unit^hi = 0 landed
(`drafts/delta_unit_legendre_c19_20261220.log`,
`RESULT delta_unit C19 rank=19 t=19 dunit_hi=0 rows=19
pmax_used=19 GRH_class=open slack=9`, EXIT:0). Route B
needs relation shave c ≥ 4, no known mechanism, not
staffed (`gs_delta_class_c19_exec.md` §0/§3.2).

The GS mirror cannot run on the expected-space script
until C19's own Slot V has landed as expected, because
the candidate space is ker V and the export carries
neither V nor dec order (`normalisation` says a20..a51
are principal gens "in dec order" but does not emit the
list; do not guess dec order from
`ambientGeneratorCoeffs`). Slot V's whole job: pin dec
order, measure V and ker V, and discharge (or reroute)
the S-unit identification still owed since the δ_unit
landing. It tests no shave and proves no δ_class bound.

Ceilings: a clean C19 Slot V moves no GRH label, closes
no curve, does not predict the GS outcome (u0-not-in-span
/ sign / all-symbols-plus are all live decided negatives),
and leaves δ_class unbounded unconditionally (≤ 10 only
conditional on finiteness, one over B = 9). σ/Stoll route
untouched (needs δ = 0 or immunity; slack never closes
σ; C19 cond2 stays GRH + iso-labelled regardless).
Rank-bound closure stays provisional on ambient injection
B1/B2a. Root discriminant ≈ 171.25: finiteness will not
be supplied by a literature threshold, so even GS success
here is conditional-only and worth less than at C13 —
never inherit C13's framing by analogy.

Queue gate: behind the C13 chain (C7 Slot V → control
`shave=0` → C13 GS) per `next_slots_after_slotv.md` §3.
C19 Slot V itself is nf-only and cheap, but it does not
jump the serial heavy-CAS queue, and the C19 GS mirror
additionally re-owes / cites the negative control per
`gs_delta_class_c19_exec.md` §2 G5: identical pipeline
code with a landed negative control log discharges G5, a
rewritten pipeline re-owes it. Slot V landing does not
discharge G5.

## 1. C19 numbers, from its own export and logs

From `drafts/c19_selmer_export.json` (sha256
`af8a79385febcfdfe73fe8e2eebe74fed14ee5752e2b0828554928c2b70c3286`,
134,399 B, schemaVersion 2; exporter
`drafts/c19_exporter_port.gp` sha256 `e5abc6ba…465b1a` per
provenance; provenance flags: field EXACT, class/units
GRH-conditional `bnfinit`, certifyMode = 0, bnfcertify
never run at C19 and full certify at deg 37 is not a
plan; **no** `fuCount` / `clgpOrder` keys — a copy-pasted
loader asserting them fails; omittedModelBadPrimes = [],
no C13-[269]-analogue audit owed):

- t = 19 (Branch B), genus 18, deg 37, signature (1,18),
  threshold 16, kerDim 6, kerDimUpper 7 (isoUsed = 1,
  depUsed = 0), fakeDim 6, kerPsiDim 0, selmerDim 6,
  ambientDim 52, honest slack B = 16 − 7 = 9.
- S_fin = `descentPrimes` = `modelBadPrimes` =
  [2, 3, 433, 467, 22259, 393611657377,
  362510470041896853815854444840444253302767198698173]
  (also stated in `normalisation`).
- fieldDisc =
  44134557526850067085772155893365344863673826893970734616210386191930332078348959744,
  index = 262144 = 2^18 (odd index part 1).
- Ambient order (export `normalisation`, pinned a0..a51):
  a0 = −1, a1..a18 = `bnf.fu`, a19 = x^19/2 (piIdx 20),
  a20..a51 principal gens of the remaining S primes in
  dec order. `ambientGeneratorCoeffs`: 52 × 37 rationals,
  ascending, denominators ⊆ {1,2} (verified in the
  export by this agent); a0 sole nonzero coeff −1 at x^0,
  a19 sole nonzero coeff 1/2 at x^19 (both verified).
- Dyadic block for the later GS spec:
  `localRowsFast.places["2"].coordGens` is 39 × 52
  (coordDim at 2 is 39 = deg + 2), `gram` is 39 × 39.
  Light-Python F2 ranks computed by this agent from the
  export: columns a0..a18 of coordGens have **rank 19**
  (computed units inject dyadically), full coordGens rank
  39, gram rank 39. The GS writer re-asserts these from
  the same export; never infer them from this sheet, and
  never from kerDimUpper arithmetic (the isoUsed = 1
  completion, true span 17/18 in fast3 per provenance,
  concerns the Selmer local rows, not coordGens).
  (Trap: `testLabels` lists only 39 ambient labels and
  skips a29/a34/a37/a40/a43..a51 — coordUnits are
  coordGens columns a0..a18, not testLabels.)
- Dec types already on record in the C19 selmer logs
  (`drafts/pari_20261219_c19_selmer_export.log` and
  successors, identical in each): dec 2 [[37,1]];
  dec 3 [[1,1],[1,18],[1,18]];
  dec 433 [[2,1],[1,1],[1,2],[1,2],[1,3],[1,8],[1,19]];
  dec 467 [[2,1],[1,3],[1,4],[1,11],[1,17]];
  dec 22259 [[1,1],[2,1],[1,1],[1,2],[1,3],[1,28]];
  dec 393611657377 [[2,1],[1,1],[1,2],[1,2],[1,13],[1,17]];
  dec 362510470041896853815854444840444253302767198698173
  [[1,1],[2,1],[1,2],[1,4],[1,28]] — counts
  1+3+7+5+6+6+5 = 33, each p's e·f summing to 37.
- From `drafts/pari_20261219_c19_bnfinit.log` (the export
  carries none of these): sign [1,18], clgp = [1, [], []],
  fu_count = 18, bnfinit_ms = 112905 (≈113s — inside any
  later GS cap, not a reason to raise it; Slot V itself
  runs no `bnfinit`).

Derived, not exported: |S_K| = 33, since ambientDim
52 = t 19 + 33 with a19 the prime-above-2 generator and
a20..a51 thirty-two further principal gens; independently
consistent with the logged dec counts 1+3+7+5+6+6+5 = 33.
This is a Slot V assertion, not a fact to assume: the
script asserts |S_K| = 33, exactly 1 prime above 2
(e = 37, f = 1, residue field F2) and 32 odd S-primes,
per-p counts and types as above, and emits the full dec
list. Expected V is 33 × 52, rankV = 33, kerVdim = 19
(= span{a0..a18} if unitValsZero = 1), permBlock on the
a19..a51 block (33 × 33, one 1 per row and column),
unitValsZero on a0..a18. Under that shape plus dyadic
rank 19 there is at most one GS candidate combo — the
binary test of `gs_delta_class_c19_exec.md` §1 — but
Slot V does not run it.

## 2. Exact slot — script, stages, RESULT

Script does not exist yet; writing it is a separate scope
from running it. Mirror `drafts/c13_sgen_valuations.gp`
structure with every constant replaced from §1. Log
contract: tool/version, command/flags, START/stage/
RESULT/EXIT; **missing RESULT = failure even on EXIT:0**;
never overwrite a log (`test ! -e` guard); no `bnfcertify`
and no `bnfinit` anywhere (nf-only — fu/clgp provenance
is the export + bnfinit log, not recomputed here); gp by
exact path `~/miniforge3/envs/sage/bin/gp` with stdin from
/dev/null (bare `gp` died EXIT:127 at C13 Slot V, and a
GP script error without redirected stdin hangs to the
cap — both lessons from the C13 attempts; echo the
resolved path in the log header; this supersedes the
bare-`gp` command in `gs_delta_class_c19_exec.md` §2).
No `strsearch`/`strleft` (not GP functions — the other
C13 Slot V bug class); sha assert by
`externstr("sha256sum … | cut -c1-64")` string equality,
as in the landed C13 script.

```sh
test ! -e drafts/pari_20261220_c19_sgen_valuations.log && \
timeout 300 ~/miniforge3/envs/sage/bin/gp -q \
    drafts/c19_sgen_valuations.gp < /dev/null \
    > drafts/pari_20261220_c19_sgen_valuations.log 2>&1; \
echo EXIT:$?
```

Cap 300s, main-held, serialised behind the C13 chain;
MemAvailable logged in the START header, defer (never
shrink parisize) if below the standing gate. Stages:

- **V0 provenance.** Runtime `sha256sum` of
  `drafts/c19_selmer_export.json` asserted against
  `af8a7938…3286` (drift = stop; also forces repo-root
  cwd). `g = x^37 + 4*sum(i=0,36,x^i)` (exporter line
  900), `nfinit(g)` only; assert deg 37,
  `nf.sign == [1,18]`,
  `nf.disc == 44134557526850067085772155893365344863673826893970734616210386191930332078348959744`,
  `nf.index == 262144 == 2^18`. No fu/clgp asserts from
  the export (keys absent); GRH-conditional clgp/fu
  values are cited from the bnfinit log in the script
  header, not asserted in-run.
- **V1 dec pinning.** `idealprimedec` over S_fin
  [2, 3, 433, 467, 22259, 393611657377,
  362510470041896853815854444840444253302767198698173]
  in that order. Assert |S_K| = 33, exactly 1 prime above
  2 (e = 37, f = 1) and 32 odd, per-p counts
  1/3/7/5/6/6/5 with the §1 types; emit per-p dec
  counts/types plus the full `SK[i] p= e= f= norm=` list
  — this pins dec order for every later consumer (GS
  sweep over the 32 odd primes, S-unit identification,
  any (★) character). Do not guess dec order from
  `ambientGeneratorCoeffs`, and do not treat the selmer
  logs' type list as a dec order — it pins counts/types
  only. Any other count/shape = stop: the §1 candidate
  arithmetic (33 × 52, 32-prime sweep) is void until
  re-derived; do not patch expectations in-run.
- **Coeffs.** a0..a51 embedded verbatim from export
  `ambientGeneratorCoeffs` (52 × 37 rationals, ascending,
  denominators ⊆ {1,2}; GP has no JSON parser, so embed +
  runtime sha assert, as C13). Assert a0 = −1,
  a19 = x^19/2, all gens nonzero. Writing agent
  round-trips embedded coeffs against the export in
  Python before handing over (C13 precedent).
- **V2 valuation matrix.** `Vraw[i,j] = idealval(nf,
  gens[j], SK[i])`, `V = Vraw mod 2` (sign-safe), all 33
  V rows emitted as bit strings (length 52) in dec order;
  `rankV = matrank(Mod(V,2))`, `kerVdim = 52 − rankV`;
  `unitValsZero` = raw valuations of a0..a18 all exactly
  0; `permBlock` = a19..a51 block (33 × 33) has exactly
  one 1 per row and column. On any deviation from
  expected shape, print ker V basis columns verbatim as
  bit strings before the RESULT. Assert failure prints
  `stage FAIL …` and errors with no RESULT (= failure per
  log contract).

Final line exactly:

```
RESULT c19_valuations rankV=<r> kerVdim=<52-r> permBlock=<0|1> unitValsZero=<0|1> decPinned=1
```

**Expected:** `rankV=33 kerVdim=19 permBlock=1
unitValsZero=1`, EXIT:0. permBlock = 1 ∧ unitValsZero = 1
discharges C19 S-unit identification (computed ambient =
units × principal S-gens as claimed, GRH-conditional
ambient provenance unchanged), completing the δ_unit = 0
landing's owed identification; the pinned dec list + V
bit-strings are what the GS mirror embeds, exactly as
C13's were.

## 3. Decision tree on the RESULT

- **Expected shape** (rankV = 33, kerVdim = 19, permBlock =
  unitValsZero = 1): GS-mirror precondition discharged.
  The GS writer may embed the C19 spec block pinning this
  log's sha (dec list, V bit-strings, coordUnits rank 19
  re-asserted from the export, gram 39 × 39); the mirror
  then runs only behind the C13 chain and its G5 control
  disposition (identical-pipeline citation or re-owed
  control), cap 600s, own log
  `drafts/pari_20261220_c19_gs_shaving.log` per
  `gs_delta_class_c19_exec.md` §2. Nothing else is
  licensed by this RESULT: in particular it does not
  predict the shave outcome, and δ_class stays unbounded
  unconditionally / ≤ 10 conditional on finiteness until
  a shave=1 RESULT says otherwise, whole.
- **kerVdim > 19** (extra ker V directions): stop; record
  the basis verbatim (script does this); extra vectors
  are computed Cl[2]-dual candidates — re-derive the
  δ_class accounting and candidate count before any
  (★)/GS quote (`gs_delta_class_c19_exec.md` §1
  contingency: enumerate the affine candidate coset only
  if dimension ≤ 10, else stop and report; never sample).
  Do not proceed to Slot GS on the expected-space script,
  and do not quote the at-most-one-candidate arithmetic.
- **permBlock = 0 or unitValsZero = 0 or |S_K| ≠ 33 or
  dec types ≠ §1:** ambient-shape defect. S-unit
  identification not discharged — it reroutes to the
  52-column fallback δ_S-unit ≤ 52 − rank φ_52 and must
  be quoted until resolved (`gs_delta_class_c19_exec.md`
  §2); the φ δ_unit = 0 landing itself is not impeached
  (it used a0..a18 only, provenance asserted), but no GS
  consumer may use the ambient until the defect is
  diagnosed against the exporter
  (`drafts/c19_exporter_port.gp`, sha256 `e5abc6ba…465b1a`
  in export provenance). Do not patch coefficients by
  hand.
- **Timeout / no RESULT:** failure, recorded as such; cap
  does not grow by queue pressure — a rerun at a larger
  cap is a fresh pre-registered decision. (C13 Slot V
  landed in well under a second of GP time once the
  script bugs were fixed; deg 37 nfinit + 33×52 idealval
  is bigger but a cap-300s timeout would itself be a
  defect signal, not a sizing problem. The ≈113s bnfinit
  on record is not in this slot and must not be smuggled
  in as a sizing argument.)

## 4. Acceptance and quotable form

A landed C19 Slot V is quotable only whole, e.g.: "C19
Slot V RESULT rankV=33 kerVdim=19 permBlock=1
unitValsZero=1 EXIT:0
(`drafts/pari_20261220_c19_sgen_valuations.log`): dec
order and V pinned, S-unit identification discharged
(GRH-conditional ambient), GS-mirror precondition met
behind the C13 chain + G5 disposition; no shave tested,
δ_class still unbounded unconditionally (GS d ≤ 10
conditional on unproved 2-tower finiteness, one over
honest slack B = 9, kerDimUpper = 7 isoUsed = 1),
δ_unit^hi = 0, GRH labels unchanged, σ untouched."
STATUS/OBLIGATIONS and the `delta_class_queue_v3.md` C19
row updated in the swarm that lands the RESULT; supersede
this sheet in place, do not stack a v2 beside it.

Non-authorisations: no certify run at C19 (Jason
machine-commitment decision, not a plan at deg 37); no
Route B slot (c ≥ 4, dead); no GS run before this slot
lands as expected and the control disposition is written;
no cap grows by queue pressure; nothing
committed/pushed/submitted without Jason approval.

## Friction footer

- Trouble: C19 looks like "C13 with bigger numbers" and
  invites transplanting the landed C13 script wholesale,
  but the load-bearing facts differ: |S_K| = 33 is derived
  (52 − 19), not exported, so V is 33 × 52 only as a
  Slot V assertion; the export omits fuCount/clgpOrder
  (provenance from the bnfinit log, not the JSON);
  isoUsed = 1 makes honest slack B = 9, not 10, so a
  nominal-slack misread manufactures closure with no
  shave; `testLabels` skipping a29/a34/a37/a40/a43..a51
  invites a wrong coordUnits extraction for the GS spec;
  the dec types are already half-known from the selmer
  logs, inviting dec order to be guessed from types; and
  `gs_delta_class_c19_exec.md` §2 still carries the
  pre-C13-lesson bare-`gp` command, inviting an EXIT:127
  / stdin-hang repeat. Root disc 171.25 also makes the
  finiteness hypothesis strictly weaker than at C13, so
  a clean Slot V here invites a "mirror is routine"
  headline the conditional arithmetic does not support.
- Rule: every constant redone from C19's own export/logs
  and sha-pinned (§1), derived-not-exported quantities
  labelled as Slot V assertions, dec order taken only
  from this slot's emitted SK list, coordUnits defined as
  coordGens columns a0..a18 with rank re-asserted by the
  GS writer; gp by exact path with stdin redirected, sha
  assert by cut-and-compare; deviation stops the mirror
  and is reported as a defect/candidate-count
  re-derivation, never patched in-run; the RESULT is
  quoted only with B = 9 / kerDimUpper = 7, finiteness
  status, and GS-still-owed in the same sentence.
- Expected effect: one cap-300s nf-only slot either pins
  the C19 dec order / V / S-unit identification against a
  landed log (making the shave-1 GS mirror admissible
  behind the C13 chain, with the binary candidate test
  well-posed), or surfaces the extra ker V / ambient
  defect that voids the expected-space arithmetic —
  before it can manufacture a spurious shave; no label
  moves on Slot V alone either way.
