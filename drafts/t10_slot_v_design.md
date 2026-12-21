# t10 Slot V design — valuation artefact + S-unit identification

Date: 2026-12-20 (H2 swarm54 4/10). Scope: this file only.
No Lean, no git, no CAS run by this agent; nothing
committed/pushed/submitted. Design sheet only — it authorises
no run by itself; the slot below is main-held, serialised
(one heavy CAS at a time), cap pre-registered.

Companions: `drafts/delta_class_queue_v3.md` (queue: t10
fifth, shave 3, Slot V gate for s ≥ 2 fields),
`drafts/gs_delta_class_c13_exec.md` §2 (Slot V template),
`drafts/c13_sgen_valuations.gp` (script template),
`drafts/gs_delta_class_c19_exec.md` (mirror discipline:
every number redone from the field's own export, none
transplanted). If a newer RESULT line contradicts a number
here, the RESULT line wins and this sheet is superseded in
place.

## 0. Landed input, exact target, ceilings

**Landed:** `drafts/delta_unit_legendre_t10_20261220.log`,
`RESULT delta_unit t10 rank=10 t=10 dunit_hi=0 rows=10
pmax_used=19 GRH_class=open slack=5`, `EXIT:0`. So
**δ_unit^hi = 0** (units a0..a9; S-unit identification still
owed — that is half of what Slot V discharges, §2).

t10 (Branch A), all values read from
`drafts/t10_selmer_fast_v3.json` (sha256
`339fa5af1a06b6b8608247f92d487afccbc076dedcc5f070a57484aa078ccdaf`,
50,635 B) at design time: t = 10, deg 19, signature (1,9),
thr 7, kerDim = kerDimUpper = 2 (isoUsed = depUsed = 0 —
no iso completion, honest slack needs no upper correction),
**B = 7 − 2 = 5**, ambientDim 39, index 512 = 2^9 (odd index
part 1, `omittedModelBadPrimes = []` — no C13-[269]-analogue
audit owed), fieldDisc = −305001524786371789870011466344300544
(log10|d_K| ≈ 35.48, root discriminant ≈ 73.72),
S_fin = [2, 3, 3253, 346501, 17594986063, 58665747109]
(= `descentPrimes` = `modelBadPrimes` ∪ {3}; note 3 ∈ S_fin
but 3 ∉ modelBadPrimes — the script asserts S_fin as
exported, it does not re-derive it),
computed clgp trivial (`clgpOrder = 1`, `clgpCyc = []`),
`fuCount = 9` — both GRH-conditional computed values
(provenance `certifyMode = 0`, `certifyResult = 0`; field
EXACT via `nfinit`, class/units uncertified). Unlike
C13/C19 this export *carries* fu/clgp keys; assert them as
computed provenance, never as certified facts.

Rank-bound closure needs δ_class^hi + δ_unit^hi ≤ 5, i.e.
now exactly **δ_class ≤ 5** (zero headroom; δ_class ≤ 6
closes nothing). Provisional until ambient injection B1/B2a
is proved; σ/Stoll route untouched (needs δ = 0 total or a
cond1/cond2 immunity proof; slack absorption never
de-conditions the t10 cond2 prod row, which stays
GRH-labelled regardless of anything in this sheet).

GS arithmetic redone for t10: Shafarevich r − d ≤
r1 + r2 − 1 + 1 = 1 + 9 − 1 + 1 = 10 (d = dim Cl_K[2]);
**if the 2-tower is finite**, GS gives d² < 4r ≤ 4(d+10),
so d ≤ 8 (64 < 72; 81 ≮ 76). δ_class = dim Cl_S(K)[2]_true
≤ d (computed clgp trivial, Cl_S a quotient of Cl) — three
over budget. **Shave needed = 3**, cheapest combos
(relation c, S-quotient s) = (0,3) or (2,2)
(`delta_class_queue_v3.md` §1). Every GS number in this
sheet is **conditional on unproved 2-tower finiteness** —
never quote one without that hypothesis in the same
sentence; GS trades GRH for a named hypothesis, it does not
remove the GRH label. Root discriminant 73.72 puts t10
among the three fields (t9 63.48, C13 67.36, t10) where a
finiteness-threshold literature check is not a foregone
kill; expect a kill anyway, and finiteness alone closes
nothing (d_GS = 8 > B = 5) — it only de-conditions a shave
already landed.

## 1. Why Slot V is the gate at t10 (and what it cannot do)

Route A shave s needs s independent (★)-type characters
from candidate α ∈ ker V (valuation-parity kernel of the
computed ambient). Expected ker V = span{a0..a9} (the
computed units, 10-dim). Dyadic cut, computed by this agent
in light Python on the export's `localRowsFast.coordGens2`
(21 × 39, coordDim at 2 is 21 = deg + 2): columns a0..a9
have **rank 10** — computed units inject into
K_{P2}×/squares (full coordGens rank 21, as expected; this
must be re-asserted from the same export by any later GS
sheet, never inferred). Hence from computed units alone at
most **one** combo lands on the 1-dim unramified line ⟨u0⟩,
so s ≤ 1 — but t10 needs s = 3 (or s = 2 with c = 2, and
c ≥ 2 is an open literature question with no mechanism on
record). **GS at t10 is therefore dead unless ker V
strictly contains the units**, with at least two (for
(2,2)) or three (for (0,3)) independent extra candidate
directions surviving the dyadic, sign, and Legendre cuts.
Extra ker V vectors are computed Cl[2]-dual candidates and
force re-derivation of the δ_class accounting before any
quote (`delta_class_queue_v3.md` §1 cap 1). Slot V is the
cheap nf-only diagnostic that decides this; it is also
owed anyway for S-unit identification before the δ_unit
half and any δ_class half can be summed in one claim.

Slot V by itself proves **no** δ_class bound, moves no GRH
label, and staffs no Slot GS. Its outcomes are exactly:
expected shape (GS dead at t10 in writing, §3) or deviation
(re-derive, §3). Do not staff a t10 GS slot on hope, and do
not read kerVdim = 10 as a near-miss — it is the predicted
kill.

## 2. Exact slot — script, stages, RESULT

Script does not exist yet; writing it is a separate scope
from running it. Mirror `drafts/c13_sgen_valuations.gp`
structure with every constant replaced from §0 (no C13/C19
number transplanted). Log contract: tool/version,
command/flags, START/stage/RESULT/EXIT; **missing RESULT =
failure even on EXIT:0**; never overwrite a log (`test ! -e`
guard); no `bnfcertify` and no `bnfinit` anywhere (nf-only);
gp by exact path `~/miniforge3/envs/sage/bin/gp` (bare `gp`
is not on PATH in the exec environment — the C13 Slot V
first attempt died EXIT:127 on exactly this; echo the
resolved path in the log header).

```sh
test ! -e drafts/pari_20261220_t10_sgen_valuations.log && \
timeout 300 ~/miniforge3/envs/sage/bin/gp -q \
    drafts/t10_sgen_valuations.gp \
    > drafts/pari_20261220_t10_sgen_valuations.log 2>&1; \
echo EXIT:$?
```

Cap 300s, main-held, serialised; MemAvailable logged in the
START header, defer (never shrink parisize) if the machine
is below the standing gate. Stages:

- **V0 provenance.** Runtime `sha256sum` of
  `drafts/t10_selmer_fast_v3.json` asserted against
  `339fa5af…cdaf` (drift = stop; also forces repo-root
  cwd). `g = x^19 + 4*sum(i=0,18,x^i)`, `nfinit(g)` only;
  assert deg 19, `nf.sign == [1,9]`,
  `nf.disc == -305001524786371789870011466344300544`,
  `nf.index == 512 == 2^9`. Assert exported `fuCount = 9`,
  `clgpOrder = 1` as GRH-conditional provenance only.
- **V1 dec pinning.** `idealprimedec` over S_fin
  `[2, 3, 3253, 346501, 17594986063, 58665747109]` in that
  order. |S_K| is **derived, not exported**: ambientDim
  39 = t 10 + 29, with a10 = x^10/2 the special generator
  (verified in the export: sole nonzero coeff 1/2 at x^10)
  and a11..a38 the remaining 28 principal gens, so expected
  |S_K| = 29. Assert |S_K| = 29, exactly 1 prime above 2
  and 28 odd; emit per-p dec counts/types plus the full
  `SK[i] p= e= f= norm=` list — this pins dec order for
  all later consumers (the export carries neither V nor dec
  order; do not guess dec order from
  `ambientGeneratorCoeffs`).
- **Coeffs.** a0..a38 embedded verbatim from export
  `ambientGeneratorCoeffs` (39 × 19 rationals, ascending;
  GP has no JSON parser, so embed + runtime sha assert, as
  C13). Assert a0 = −1, a10 = x^10/2, all gens nonzero.
  Writing agent round-trips embedded coeffs against the
  export in Python before handing over (C13 precedent).
- **V2 valuation matrix.** `Vraw[i,j] = idealval(nf, gens[j],
  SK[i])`, `V = Vraw mod 2` (sign-safe), all 29 V rows
  emitted as bit strings in dec order;
  `rankV = matrank(Mod(V,2))`, `kerVdim = 39 − rankV`;
  `unitValsZero` = raw valuations of a0..a9 all exactly 0;
  `permBlock` = a10..a38 block (29 × 29) has exactly one 1
  per row and column. On any deviation from expected shape,
  print ker V basis columns verbatim as bit strings before
  the RESULT. Assert failure prints `stage FAIL …` and
  errors with no RESULT (= failure per log contract).

Final line exactly:

```
RESULT t10_valuations rankV=<r> kerVdim=<39-r> permBlock=<0|1> unitValsZero=<0|1> decPinned=1
```

**Expected:** `rankV=29 kerVdim=10 permBlock=1
unitValsZero=1`, EXIT:0. permBlock = 1 ∧ unitValsZero = 1
discharges t10 S-unit identification (computed ambient =
units × principal S-gens as claimed), which is owed
regardless of the GS verdict.

## 3. Decision tree on the RESULT

- **Expected shape** (rankV = 29, kerVdim = 10, permBlock =
  unitValsZero = 1): S-unit identification discharged;
  ker V = units (given unitValsZero and dim count), dyadic
  rank-10 injection (§1) caps s ≤ 1 < 3, so **GS Route A is
  dead at t10** and (2,2) still needs both c = 2 literature
  and an s = 2 the candidate space cannot supply. Record
  the kill in `delta_class_queue_v3.md` t10 row and
  STATUS/OBLIGATIONS in the swarm that lands the RESULT;
  t10's GRH label then moves only via quotient certify
  (§4, Jason-gated), an immunity proof, finiteness +
  a shave mechanism not currently known, or a new method.
  No t10 Slot GS is staffed.
- **kerVdim > 10** (extra ker V directions): record the
  basis verbatim (script does this), stop, re-derive the
  δ_class accounting — extra vectors are computed
  Cl[2]-dual candidates, and the §0 coupling
  δ_class ≤ d must be rechecked before any shave arithmetic
  is quoted. Only after re-derivation, and only if ≥ 2–3
  independent extra directions plausibly survive dyadic /
  sign / Legendre cuts, may a t10 GS sheet be designed
  (own scope, numbers redone). Deviation is not
  automatically good news: it can also mean the ambient is
  not what the export claims.
- **permBlock = 0 or unitValsZero = 0 or |S_K| ≠ 29:**
  ambient-shape defect. S-unit identification not
  discharged; the δ_unit = 0 half cannot yet be summed
  with any δ_class half. Diagnose against the exporter
  (`drafts/t10_selmer_fast_v3.gp`, sha in export
  provenance) before any further δ slot at t10; do not
  patch coefficients by hand.
- **Timeout / no RESULT:** failure, recorded as such; cap
  does not grow by queue pressure — a rerun at a larger cap
  is a fresh pre-registered decision.

## 4. Quotient certify — the other t10 route (Jason-gated)

t10 is the queue's best non-GS candidate
(`delta_class_queue_v3.md` §3): smallest degree (19) /
root disc (73.72) of the s ≥ 3 fields, and quotient
certify `bnfcertify(bnf,1)=1` ⇒ δ_class = 0 is
**unattempted** at t10 (full certify expired EXIT:124
@900s, `drafts/pari_20261219_t10_certify.log`; quotient
expired at C13 @3600s and t9 @900s, both pre-registered
no-rerun). Cliff evidence (full-certify success only
≤ log10|d_K| ≈ 25.9; t9 quotient dead at 30.64) makes t10
quotient at 35.48 unlikely — but it is the cheapest
δ_class = 0 test in the queue, and δ_class = 0 is the only
outcome that also feeds the σ route (δ = δ_unit + δ_class
= 0 total, no slack argument needed).

**This sheet queues no certify run.** Any t10 quotient slot
is Jason's machine-commitment decision: cap and log name
pre-registered by him, `certify_one.gp` only, stage prints
mandatory, t9 diagnostic before production fields per
standing rule, no silent cap extension, expired cap =
recorded failure not a retry prompt. Slot V (§2) is not a
substitute, a prerequisite, or evidence for/against
certify feasibility; the two routes share only the S-unit
identification bookkeeping. Hecke/KASH install remains a
separate standing Jason decision and is not staffed here.

## 5. Acceptance and quotable form

A landed Slot V is quotable only whole, e.g.: "t10 Slot V
RESULT rankV=29 kerVdim=10 permBlock=1 unitValsZero=1
EXIT:0 (`drafts/pari_20261220_t10_sgen_valuations.log`):
S-unit identification discharged, ker V = computed units,
so with dyadic rank 10 the GS S-quotient shave is capped
at s ≤ 1 against shave-needed 3 (GS bound d ≤ 8 conditional
on unproved 2-tower finiteness) — GS dead at t10, δ_class
still unbounded, GRH label unchanged, δ_unit^hi = 0
unchanged; quotient certify remains Jason-gated and
unattempted." STATUS/OBLIGATIONS and the
`delta_class_queue_v3.md` t10 row updated in the swarm
that lands the RESULT; supersede this sheet in place, do
not stack a v2 beside it.

## Friction footer

- Trouble: t10's B = 5 and smallest-in-class degree make it
  look like the easiest δ_class field, but shave-needed 3
  against the dyadic s ≤ 1 cap makes GS the *least*
  promising route here; conversely the expected Slot V
  outcome is a kill, which invites either not running it
  (leaving S-unit identification owed and the kill
  unrecorded) or running it and quoting kerVdim = 10 as
  progress toward δ_class ≤ 5. Schema also differs from
  the C13/C19 template fields: t10's export carries
  fu/clgp keys and isoUsed = 0, so a copy-pasted C13 script
  asserts on absent/present keys wrongly, and bare `gp`
  already cost one EXIT:127 at C13 Slot V.
- Rule: order and staff by shave-needed vs candidate cap,
  not by B or degree; Slot V runs as the S-unit
  identification + GS-kill diagnostic with the kill
  pre-registered as the expected outcome (§3), and its
  RESULT is quoted only with δ_class status, the
  finiteness hypothesis, and the certify gate in the same
  sentence; per-field constants redone from the field's own
  export (sha-pinned), gp by exact path echoed in the log
  header; quotient certify stays Jason-gated with t9
  diagnostic first, no cap grows by queue pressure.
- Expected effect: one cap-300s nf-only slot either
  discharges S-unit identification and kills GS at t10 in
  writing (freeing δ_class staffing for C13/C19 shave-1
  fields and the Jason certify decision), or surfaces extra
  ker V structure that forces honest re-derivation before
  any number is quoted; no GRH label moves on Slot V alone
  either way.
