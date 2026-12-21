# t16 Slot V design — valuation artefact gating the shave-2 GS attack

Date 2026-12-20 (H2 swarm54 2/10). Scope: this file only.
No Lean, no git, no CAS run by this agent; nothing
committed/pushed/submitted. Design/queue sheet only — it
authorises no run by itself. The CAS below is for the main
agent's serialised slot (one heavy job at a time), cap
pre-registered, no cap extension, no `bnfcertify` anywhere.

Companions: `drafts/delta_class_queue_v3.md` (queue: t16
third, shave 2, (1,1) pays; §1 dyadic cap, §2 gate),
`drafts/gs_delta_class_c13_exec.md` + `drafts/c13_sgen_valuations.gp`
(Slot V template), `drafts/gs_delta_class_c19_exec.md`
(mirror-sheet discipline: every number redone from the
field's own export, none transplanted).

## 0. Landed input and exact target

**Landed:** `drafts/delta_unit_legendre_t16_20261220.log`,
`RESULT delta_unit t16 rank=16 t=16 dunit_hi=0 rows=16
pmax_used=29 GRH_class=open slack=8`, `EXIT:0`. So
**δ_unit^hi = 0** (units a0..a15; S-unit identification
still owed — Slot V below is what discharges it).

t16 (Branch A), all numbers from
`drafts/t16_selmer_fast_v3.json` (sha256
`dc65c5c4fe9f9ca309f719a1c59afaf7f5806b2c76dac3cd864b2ff0e28bbe3a`,
re-hashed by this agent): t = 16, deg 31, genus 15,
signature (1,15), thr 13, kerDim 3, kerDimUpper 5
(isoUsed = 2 — quote 5, never bare 3), **honest slack
B = 13 − 5 = 8** (export `slack = 10` is the nominal
13 − 3; quoting 10 would fake two units of headroom),
ambientDim 56, fuCount 15, clgpOrder 1 (computed,
GRH-conditional `bnfinit`, certifyMode 0 — the export
carries both keys, unlike C13/C19; assert them, never as
certified), index 32768 = 2^15 (odd index part 1,
omittedModelBadPrimes = [], no omitted-prime audit owed),
fieldDisc = −2173564357329844639464365295593288168704001206491035615968746274816
(log10|d_K| ≈ 66.34, root discriminant ≈ 138.01),
S_fin = [2, 3, 7, 101, 107, 8651143,
3093114177462977494686107993820441047204845537],
normalisation "S-unit ambient; D0 counted; torsion not
subtracted", a0 = −1, a16 = x^16/2 (verified from coeffs
by this agent), local coordDims at S_fin places
[33, 16, 14, 12, 6, 10, 20] (`localRowsFast`).

|S_K| is **derived, not exported**: ambientDim 56 =
t 16 + 40, so expected |S_K| = 40 (1 above 2 — coordDim
33 = deg + 2 at v = 2 is consistent with a unique prime
above 2, e = 31, f = 1 — and 39 odd), with a16..a55 the
40 principal gens in dec order. Slot V asserts this; it
is not assumed anywhere below. Do not guess dec order
from `ambientGeneratorCoeffs`; the export carries neither
V nor the dec list.

Rank-bound closure needs δ_class^hi + δ_unit^hi ≤ 8, i.e.
now exactly **δ_class ≤ 8** (zero headroom; δ_class ≤ 9
closes nothing). Provisional until ambient injection
B1/B2a; σ/Stoll route untouched (needs δ = 0 or immunity;
slack never closes σ; any t16 cond2 row stays GRH +
iso-labelled regardless — t16 cond2 itself is still owed
behind the iso gate, a separate slot).

GS arithmetic redone for t16: Shafarevich r − d ≤ t = 16
(d = dim Cl_K[2]); **if the 2-tower is finite**, GS gives
d² < 4r ≤ 4(d+16), so d ≤ 10 (100 < 104; 121 ≮ 108).
δ_class ≤ d (computed clgp trivial) — two over budget,
shave needed **2**, payable only as:

- **(0,2) Route A s = 2:** two independent (★)-type
  S-quotient characters, dim Cl_S[2] ≤ d − 2 ≤ 8.
- **(1,1) combo:** relation shave c = 1 (r − d ≤ 15 ⇒
  d ≤ 9, since d = 10 needs 100 < 100) plus Route A
  s = 1 (dim Cl_S[2] ≤ d − 1 ≤ 8). This is the combo
  that makes t16 third in the queue ahead of t15, whose
  (1,1) does not pay. c = 1 alone (d ≤ 9) and s = 1 alone
  (≤ 9) each close nothing; neither half may be quoted
  as progress toward closure without the other.
- c ≥ 4 alone would also pay arithmetically (d ≤ 8) but
  has no known mechanism; not staffed. c = 2 or 3 alone
  gives d ≤ 9 — recorded dead, do not staff as a
  near-miss.

**Finiteness is the honesty gate:** root discriminant
≈ 138.01 is far outside any plausible unconditional
Odlyzko/Martinet threshold at r1/n = 1/31, so every
δ_class ≤ 8 from GS is conditional on unproved 2-tower
finiteness — it trades GRH for a named hypothesis, it
does not remove the GRH label. Never quote the number
without that hypothesis in the same sentence.

## 1. Why Slot V gates everything at t16 (the ker V question)

Candidate α for a (★) character lie in ker V, V the
|S_K| × 56 valuation-parity matrix (S_K dec order ×
a0..a55), expected shape 40 × 56 with
ker V = span{a0..a15} (16-dim; a16..a55 block a
40 × 40 permutation matrix) — **not yet evidenced**.

Dyadic cut (computed by this agent, light Python on the
export's `localRowsFast.coordGens2`, 33 × 56): columns
a0..a15 have **rank 16** — computed units inject into
K_{P2}×/squares (full coordGens2 rank 33, as expected).
Hence under expected ker V there is **at most one**
candidate combo on the 1-dim unramified line ⟨u0⟩, so
**s ≤ 1 from computed units alone**: the (0,2) route is
dead unless Slot V evidences **ker V ⊋ span{a0..a15}**
(extra basis vectors = computed Cl[2]-dual candidates,
forcing re-derivation of the §0 coupling before any
quote), and the (1,1) route additionally needs the c = 1
relation-shave literature check to produce a mechanism
(queue v3 §1: Route B is a C13/t16 adjunct only; c = 1
is arithmetically useless at C13 and pays at t16 only
paired with s = 1).

Decision tree the Slot V RESULT feeds, verbatim:

- **kerVdim = 16, permBlock = 1, unitValsZero = 1**
  (expected): s ≤ 1 cap binds. (0,2) dead in writing.
  t16 GS survives only as (1,1): staff the c = 1
  literature check and, only if it yields a mechanism,
  a Slot GS s = 1 test (u0 membership → sign → Legendre
  sweep over the 39 odd 𝔭 ∈ S_K, mirroring C19 §2
  G1–G5 with t16 numbers). If c = 1 literature fails,
  **t16 GS is dead — say so in the same swarm** that
  records the literature result (queue v3 §2 item 3);
  t16 then closes δ only via δ_class = 0 outright
  (certify/immunity, Jason-gated) or a new method.
- **kerVdim > 16** (ker V ⊋ units): record the extra
  basis vectors verbatim (bit strings, dec order);
  re-derive the candidate count and the δ_class
  accounting before staffing anything — extra vectors
  are computed Cl[2]-dual candidates and the §0
  "δ_class ≤ d" coupling must be rechecked against
  them. Only after that re-derivation may an s = 2
  Slot GS be designed, enumerating
  {α ∈ ker V : coord_{P2}(α) = u0, sign(α) > 0}
  exhaustively only if the affine dimension ≤ 10;
  dimension > 10 = stop and report, do not sample.
  coord_{P2}(α) = 0 never shaves; sign(α) < 0 is
  narrow-class only and −1 = a0 cannot fix it without
  leaving the dyadic line.
- **kerVdim < 16 or unitValsZero = 0 or permBlock = 0:**
  export/ambient shape defect. Stop; S-unit
  identification of δ_unit = 0 reroutes to the
  56-column fallback δ_S-unit ≤ 56 − rank φ_56 and
  must be quoted until resolved. Do not patch
  expectations in-run.

Note the isoUsed = 2 completion concerns the Selmer
local rows / kerDimUpper, **not** coordGens2 or V: the
dyadic rank-16 fact is read off the exported coordGens2
directly and must be re-asserted in any Slot GS from the
same export, never inferred from kerDimUpper arithmetic.

## 2. Exact Slot V protocol (nf-only, cap 300s)

Script does not exist yet; writing it
(`drafts/t16_sgen_valuations.gp`, mirroring
`drafts/c13_sgen_valuations.gp` stage-for-stage) is a
separate scope from running it. Log contract: tool/version
that actually ran, command/flags, START/stage/RESULT,
EXIT; **missing RESULT = failure even on EXIT:0**; never
overwrite an existing log (`test ! -e` guard); exact gp
path pinned in the START line (bare `gp` is not on PATH —
the C13 Slot V first attempt died EXIT:127 on exactly
this; use `~/miniforge3/envs/sage/bin/gp`).

```sh
test ! -e drafts/pari_20261220_t16_sgen_valuations.log && \
timeout 300 ~/miniforge3/envs/sage/bin/gp -q \
    drafts/t16_sgen_valuations.gp \
    > drafts/pari_20261220_t16_sgen_valuations.log 2>&1; \
echo EXIT:$?
```

Stages, each printing before the next starts:

- **START** self-description: gp `version()`, date,
  command, runtime `sha256sum` of
  `drafts/t16_selmer_fast_v3.json` asserted against
  pinned `dc65c5c4…bbe3a` (drift = stop; also forces
  repo-root cwd). `parisize` set explicitly in-script
  (C13 script used 2 GB; deg 31 nf-only should need
  less — record the value, do not silently inherit).
- **V0 provenance:** g = x^31 + 4·Σ_{i=0}^{30} x^i,
  `nfinit(g)` only (no `bnfinit`, no `bnfcertify`
  anywhere); assert deg 31, signature (1,15),
  nf.disc = fieldDisc as in §0, nf.index = 32768 = 2^15.
- **V1 dec:** `idealprimedec` over S_fin in S_fin order
  [2, 3, 7, 101, 107, 8651143,
  3093114177462977494686107993820441047204845537];
  assert |S_K| = 40 (1 above 2 with e = 31, f = 1;
  39 odd); emit per-p dec counts/types plus the full
  `SK[i] p= e= f= norm=` list — this log pins dec order
  for every later consumer (Slot GS Legendre sweep
  included). Any other count/shape = stop: the §1
  candidate arithmetic (40 × 56, 39-prime sweep) is
  void until re-derived.
- **Coeffs:** a0..a55 embedded verbatim from export
  `ambientGeneratorCoeffs` (56 × 31 rationals, ascending;
  GP has no JSON parser — embed + runtime sha assert as
  in the C13 script, Python round-trip checked at
  script-writing time); assert a0 = −1, a16 = x^16/2,
  all gens nonzero.
- **V2 V matrix:** `Vraw[i,j] = idealval(nf, gens[j],
  SK[i])`, V = Vraw mod 2 (sign-safe), emit all 40 V
  rows as bit strings in dec order;
  `rankV = matrank(Mod(V,2))`, `kerVdim = 56 − rankV`;
  `unitValsZero` = raw valuations of a0..a15 all exactly
  0; `permBlock` = a16..a55 block has exactly one 1 per
  row and column. On any deviation from expected shape,
  print ker V basis columns verbatim as bit strings
  before the RESULT. Final line exactly:
  `RESULT t16_valuations rankV=<r> kerVdim=<56−r> permBlock=<0|1> unitValsZero=<0|1> decPinned=1`
  with stage timing lines V0/V1/V2. Assert failure
  prints `stage FAIL …` and errors (no RESULT =
  failure per log contract).
- **Expected:** rankV = 40, kerVdim = 16, permBlock = 1,
  unitValsZero = 1 — which also discharges S-unit
  identification of δ_unit = 0. Any deviation routes
  per the §1 decision tree; do not proceed to any Slot
  GS on an expected-space script.

Queue position: behind C13 Slot V/GS and the C19 mirror
(queue v3 §2); one heavy CAS at a time. Slot V is
nf-only and cheap relative to deg-31 `bnfinit`
provenance, which is **not** in this slot — fuCount/
clgpOrder are asserted from the export JSON at design
time only, never recomputed here.

## 3. Acceptance and ceilings

A landed Slot V RESULT is quotable only whole: rankV/
kerVdim/permBlock/unitValsZero with the §1 branch it
selects, δ_unit^hi = 0 with its φ RESULT cited, and —
for any downstream GS number — "conditional on 2-tower
finiteness (unproved)" in the same sentence. Slot V
alone bounds no δ_class, moves no GRH label, and closes
no curve/branch/H2; its entire value is the gate verdict
(s ≤ 1 cap binds vs ker V ⊋ units) plus S-unit
identification and the pinned dec order. STATUS/
OBLIGATIONS and queue v3's t16 row updated in the swarm
that lands the RESULT; supersede this sheet in place,
do not stack a v2 beside it. Certify caps unchanged
(Jason decision; t9 diagnostic first); killed routes
stay killed.

## Friction footer

- Trouble: t16's export `slack = 10` invites B = 10
  quoting (honest B = 8 via kerDimUpper = 5); "(1,1)
  pays" invites staffing an s = 1 Slot GS before the
  c = 1 mechanism exists, or reading s = 1 / c = 1 alone
  as half-closure when each alone leaves δ_class ≤ 9;
  |S_K| = 40 and ker V = units are derived/expected, not
  exported, so a mirror-copied C13/C19 script with
  transplanted counts (32/33, 45/52 columns) would
  assert-fail or, worse, silently test the wrong shape;
  bare `gp` already burned one C13 Slot V attempt
  (EXIT:127, PATH).
- Rule: every t16 number in a brief/log header is
  recomputed from `t16_selmer_fast_v3.json` at write
  time (sha pinned above); B always quoted as
  thr − kerDimUpper with isoUsed = 2; (1,1) halves are
  staffed only as a pair (c = 1 literature first, Slot
  GS gated on it, unless kerVdim > 16 reopens (0,2));
  exact gp path in the START line; deviation from
  expected Slot V shape = stop and re-derive, never
  patch expectations in-run.
- Expected effect: one cheap nf-only slot either kills
  (0,2) in writing and focuses t16 on the (1,1) pair,
  or evidences ker V ⊋ units and forces the accounting
  re-derivation before any s = 2 design; S-unit
  identification and dec order land either way, and no
  δ_class ≤ 8 quote can leak without its finiteness
  hypothesis.
