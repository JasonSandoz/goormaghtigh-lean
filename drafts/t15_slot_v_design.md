# t15 Slot V design — valuation-parity diagnostic (δ_class gate)

Date 2026-12-20 (H2 swarm54 3/10). Scope: this file only.
No Lean, no git, no CAS run by this agent; nothing
committed/pushed/submitted. Design/queue sheet only — it
authorises no run by itself. The run below is for the main
agent's serialised slot (one heavy CAS at a time), cap
pre-registered, no cap extension, no `bnfcertify` anywhere.

Companions: `drafts/delta_class_queue_v3.md` (queue: t15
fourth, shave 2, (0,2) only), `drafts/gs_delta_class_c13_exec.md`
§2 Slot V (template), `drafts/c13_sgen_valuations.gp` (script
shape to mirror), `drafts/gs_delta_class_c19_exec.md`
(per-field numbers redone, never transplanted). Every number
below is redone from the t15 export/log, not copied from
C13/C19.

## 0. Landed input and exact target

**Landed:** `drafts/delta_unit_legendre_t15_20261220.log`,
`RESULT delta_unit t15 rank=15 t=15 dunit_hi=0 rows=15
pmax_used=23 GRH_class=open slack=7`, `EXIT:0`. So
**δ_unit^hi = 0** (units a0..a14; S-unit identification
still owed — Slot V discharges or reroutes it, §2).

t15 (Branch A): t = 15, deg 29, signature (1,14), genus 14,
kerDim = kerDimUpper = 5 (isoUsed = depUsed = 0, so honest
slack needs no upper correction), thr 12,
**honest slack B = 12 − 5 = 7** (= export `slack`),
ambientDim 38, computed clgp trivial (`clgpOrder = 1`,
`fuCount = 14`, both GRH-conditional `bnfinit`,
certifyMode = 0 — certify never landed at t15),
index 49152 = 2^14·3, omittedModelBadPrimes = [] (no
C13-[269]-analogue), fieldDisc =
1151874665166850397284804676934979125587060634946942361665536
(root discriminant ≈ 117.78). Export pin:
`drafts/t15_selmer_fast_v3.json` sha256
`ab73496125d116a0eee7b9d2da5c62e952fbc0bd84cc0cb8538ac112fcbbd2c3`
(68,306 B); exporter `drafts/t15_selmer_fast_v3.gp` sha256
`8e57939c…a1043cb` (per export provenance); run log
`drafts/pari_20261220_t15_selmer_v3.log`.

Ambient order (exporter §"ambient basis", pinned a0..a37):
a0 = −1, a1..a14 = `bnf.fu` (14 units, asserted
`#bnf.fu == 14`), a15 = x^15/2 (the prime above 2),
a16..a37 = principal generators of the 22 odd S-primes in
dec order (`bnfisprincipal`, exponent vector `[]~` each —
computed clgp trivial). S_fin =
[2, 3, 3559559, 338336653, 43188611737, 3606249139079]
(= modelBadPrimes, none omitted).

|S_K| is **exporter-logged, to be re-asserted, not assumed**:
dec types in the v3 log are 2:[[29,1]] (one prime, totally
ramified), 3:[[2,1],[3,1],[3,4],[3,4]],
3559559:[[2,1],[1,9],[1,9],[1,9]],
338336653:[[1,1],[2,1],[1,1],[1,2],[1,23]],
43188611737:[[2,1],[1,2],[1,4],[1,4],[1,17]],
3606249139079:[[2,1],[1,2],[1,7],[1,18]] — counts
1+4+4+5+5+4 = **23** (1 above 2, 22 odd), log prints
`|SK|=23`, `rest=22`, and `bnfsunit` S-classgroup trivial.
Consistency: ambientDim 38 = t 15 + |S_K| 23. Slot V
re-derives all of this from `nfinit` alone; any mismatch
is a stop, not a number to absorb.

Rank-bound closure needs δ_class^hi + δ_unit^hi ≤ 7, i.e.
now exactly **δ_class ≤ 7** (zero headroom; δ_class ≤ 8
closes nothing). Provisional until ambient injection
B1/B2a; σ/Stoll route untouched (needs δ = 0 or immunity;
slack never closes σ; t15 cond2 is in any case not landed —
diag EXIT:4, Jason fork pending — and stays GRH-labelled
regardless of anything here).

GS arithmetic redone for t15: Shafarevich r − d ≤
r1 + r2 − 1 + 1 = 15 (d = dim Cl_K[2], r = relation rank
of the maximal unramified pro-2 extension); **if the
2-tower is finite**, GS gives d² < 4r ≤ 4(d+15), so
d ≤ 9 (81 < 96; 100 ≮ 100). δ_class = dim Cl_S(K)[2]_true
≤ d (computed clgp trivial, Cl_S a quotient of Cl) — two
over budget. Shave needed = 2, and per
`delta_class_queue_v3.md` §1 the only paying combo in
range is **(c,s) = (0,2)**:

- **Route A (S-quotient shave ≥ 2):** dim Cl_S[2] ≤ d − 2
  via two independent (★)-type characters (primes
  𝔭 ∈ S_K with [𝔭] ∉ 2·Cl(K), independent in the dual).
  This is the only staffed route; Slot V is its gate.
- **(1,1) does not pay at t15** (queue §1, explicit):
  relation shave c = 1 with s = 1 leaves the bound at 8.
  Do not staff a c = 1 literature/computation slot for t15
  as if it were half the shave. Route B alone: c = 1,2,3
  leave d ≤ 9 (c=3: 81 < 4·21 = 84), c = 4,5,6 give
  d ≤ 8, and d ≤ 7 needs c ≥ 7 (d=8 excluded iff
  64 ≥ 4(23−c), i.e. c ≥ 7) — no known mechanism,
  recorded dead, not staffed. Do not quote any of these
  bounds without the finiteness hypothesis in the same
  sentence.

**Structural cap (the reason Slot V gates everything):**
candidate α for (★) lie in ker V (valuation-parity kernel
of the computed ambient), expected = span{a0..a14}
(computed units, dim 15). If the unit columns inject into
K_{P2}×/squares (dyadic rank 15 — to be measured, §2 V3;
C13 analogue was 13, verified), at most **one** unit combo
lands on the 1-dim unramified line ⟨u0⟩, so Route A from
computed units alone gives s ≤ 1 < 2: **t15 GS is then dead
unless ker V ⊋ units** (extra ker V vectors are computed
Cl[2]-dual candidates and force re-derivation of the
δ_class accounting before any quote). Slot V exists to
measure exactly this. A clean expected-shape Slot V result
is therefore a *kill* for the (0,2) route as staffed, not
a green light — say so in the same swarm that lands it;
do not let "Slot V PASS" be quoted as δ_class progress.

## 1. What Slot V must establish

1. **Dec order pinned** for S_K (23 primes, S_fin order,
   `idealprimedec` order within each p) — every later
   consumer (GS sweep, S-unit identification, any (★)
   character) consumes this order verbatim from the log.
2. **Valuation-parity matrix V** (23 × 38, dec order ×
   a0..a37) and its rank/kernel: expected rankV = 23,
   kerVdim = 15 = span{a0..a14}.
3. **S-unit identification:** unitValsZero (a0..a14 raw
   valuations all exactly 0 at every 𝔭 ∈ S_K) and
   permBlock (a15..a37 block is a permutation matrix:
   exactly one 1 per row and column) together identify the
   computed ambient as units ⊕ principal S-prime gens,
   discharging the identification owed since the φ landing.
4. **Dyadic rank** of the unit columns (a0..a14 in
   K_{P2}×/squares, P2 the unique prime above 2, e = 29):
   expected 15 (injection ⇒ s ≤ 1 cap binds ⇒ (0,2) dead
   from computed units). Any rank < 15 reopens the
   candidate count and must be re-derived before quoting.
   Note e = 29 is odd and large; the local computation is
   the expensive-looking part — cap discipline §3 applies,
   and a timeout here is "dyadic rank unmeasured", never
   "cap binds" by default.

Slot V proves no δ_class bound by itself. Its outputs are
a gate verdict (ker V shape + dyadic rank) and the pinned
dec order. Every δ_class number downstream remains
**conditional on 2-tower finiteness (unproved)**, quoted
with that hypothesis in the same sentence, rank-bound
route only, B1/B2a provisional, σ untouched.

## 2. Exact Slot V protocol (script to be written, then run)

Script does not exist yet; writing it is a separate scope
from running it (mirror `drafts/c13_sgen_valuations.gp`:
embed coefficients verbatim — GP has no JSON parser —
with a runtime sha assert on the export). Proposed name
`drafts/t15_sgen_valuations.gp`. Log contract: tool/version,
command/flags, START/stage/RESULT/EXIT; **missing RESULT =
failure even on EXIT:0**; never overwrite a log
(`test ! -e` guard); no `bnfcertify`, no `bnfinit` (nf
only — provenance of fu/clgp is the export + v3 log, not
recomputed here).

```sh
test ! -e drafts/pari_20261220_t15_sgen_valuations.log && \
timeout 300 ~/miniforge3/envs/sage/bin/gp -q \
    drafts/t15_sgen_valuations.gp \
    > drafts/pari_20261220_t15_sgen_valuations.log 2>&1; \
echo EXIT:$?
```

(gp is not on default PATH on this machine — pin the exact
path and echo it in the log header, per agents.md rule;
same for the resolved script/export sha256s.)

Stages, each with stage prints and asserts (assert failure
prints `stage FAIL …` and errors, no RESULT):

- **V0 provenance:** runtime `sha256sum` of
  `drafts/t15_selmer_fast_v3.json` asserted =
  `ab734961…bbd2c3` (drift = stop; forces repo-root cwd);
  `g = x^29 + 4*sum(i=0,28,x^i)`, `nfinit(g)` only;
  assert deg 29, `nf.sign == [1,14]`,
  `nf.disc == 1151874665166850397284804676934979125587060634946942361665536`,
  `nf.index == 49152 == 2^14*3`.
- **V1 dec:** `idealprimedec` over S_fin
  [2, 3, 3559559, 338336653, 43188611737, 3606249139079]
  in that order; assert per-p counts [1,4,4,5,5,4] and
  (e,f) types exactly as §0; assert |S_K| = 23, exactly 1
  prime above 2 (e = 29, f = 1) and 22 odd; emit full
  `SK[i] p= e= f= norm=` list (pins dec order).
- **Coeffs:** a0..a37 embedded verbatim from export
  `ambientGeneratorCoeffs` (38 × 29 rationals, ascending;
  denominators ⊆ {1,2,3,6}); script-writing scope must
  Python-round-trip them against the export before the run
  is queued; assert a0 = −1, a15 = x^15/2, all gens nonzero.
- **V2 valuations:** `Vraw[i,j] = idealval(nf, gens[j],
  SK[i])`, `V = Vraw mod 2` (sign-safe); emit all 23 V rows
  as bit strings in dec order; `rankV = matrank(Mod(V,2))`,
  `kerVdim = 38 − rankV`; `unitValsZero` = raw valuations
  of a0..a14 all exactly 0; `permBlock` = a15..a37 block
  exactly one 1 per row and column. On any deviation from
  expected shape, print ker V basis columns verbatim as
  bit strings before the RESULT.
- **V3 dyadic rank:** rank of a0..a14 in K_{P2}×/squares
  (P2 = SK[1], e = 29) by the same local method as the C13
  sheet's dyadic check; emit `dyadicRank=<r>` stage line.
  If V3 cannot be made nf-only/cheap at e = 29, the script
  scope must say so in writing and split V3 into its own
  capped slot — never silently drop it, since the s ≤ 1
  cap verdict depends on it.

RESULT line exactly:

```
RESULT t15_valuations rankV=<r> kerVdim=<38-r> permBlock=<0|1> unitValsZero=<0|1> dyadicRank=<r2> decPinned=1
```

Expected: `rankV=23 kerVdim=15 permBlock=1 unitValsZero=1
dyadicRank=15 decPinned=1`.

## 3. Decision tree on the RESULT

- **Expected shape (23/15/1/1/15):** S-unit identification
  discharged; ker V = units and dyadic injection ⇒ s ≤ 1
  cap binds ⇒ **(0,2) Route A dead from computed units;
  t15 GS dead as staffed** (Route B needs c ≥ 7, dead;
  (1,1) does not pay). Record the kill in
  `delta_class_queue_v3.md` t15 row + STATUS/OBLIGATIONS
  in the landing swarm; t15 δ_class then moves only via
  δ_class = 0 outright (certify — Jason-gated, no cap
  extension by queue pressure), an immunity proof, or new
  mathematics. Do not staff a t15 Slot GS.
- **kerVdim > 15 (extra ker V vectors):** stop; record ker
  V basis verbatim; extra vectors are computed Cl[2]-dual
  candidates — re-derive the δ_class accounting and the
  candidate count before any (★)/GS quote. This is the
  only branch that can reopen s = 2.
- **dyadicRank < 15:** stop; candidate count re-derivation
  owed (more than one unit combo may reach ⟨u0⟩); do not
  quote s ≤ 1 or s = 2 until redone.
- **permBlock = 0 or unitValsZero = 0 or dec mismatch:**
  ambient identification defect — the φ δ_unit = 0 landing
  is not impeached (it used a0..a14 only, provenance
  asserted), but S-unit identification stays owed and no
  GS consumer may use the ambient until resolved.
- **Timeout / missing RESULT:** failure, recorded as such;
  no silent cap raise (a longer cap is a fresh
  pre-registered decision); V3-split is the priced fallback
  if V0–V2 land and V3 is the bottleneck.

## 4. Acceptance / quoting

Log self-describes (gp version, exact gp path, command,
script + export sha256, START/stage/RESULT/EXIT, elapsed);
provenance asserts before computation; claim states
δ_unit^hi = 0 with its φ RESULT cited, B = 7, shave
needed 2 via (0,2) only, and — for any GS-derived number
— **conditional on 2-tower finiteness (unproved)** in the
same sentence; rank-bound only, σ untouched, B1/B2a
provisional, GRH label unmoved by Slot V in every branch.
STATUS/OBLIGATIONS and the queue's t15 row updated in the
swarm that lands the RESULT; supersede this sheet in place,
no v2 stacked beside it.

Fallback unchanged: if δ_class lands nowhere, GRH-conditional
H2 labelled as such; Jason decision points (longer certify,
t15 cond2 fork, GRH-conditional submission vs waiting,
Hecke/KASH) explicitly his and not pre-empted by this slot.

## Friction footer

- Trouble: t15's expected Slot V shape is a *kill* for its
  only paying GS combo (s ≤ 1 cap vs (0,2) needed), so a
  clean RESULT invites exactly the wrong headline ("Slot V
  PASS, δ_class progressing"); ambientDim 38 = 15 + 23 and
  the exporter's principal-gen construction make permBlock
  look pre-proved, inviting a script that asserts the
  conclusion instead of measuring V; e = 29 at P2 makes V3
  the silent-drop candidate; (1,1) is a standing temptation
  to staff as "half a shave" although it does not pay.
- Rule: decision tree written before the run with the kill
  branch first; V measured from `nfinit` + embedded coeffs
  with dec types re-asserted, never read off the exporter's
  construction; V3 either in the RESULT line or split in
  writing with its own cap; (1,1) named non-paying wherever
  t15 shave arithmetic appears; finiteness hypothesis in
  the same sentence as any GS number.
- Expected effect: one cap-300s nf-only slot either kills
  t15 GS in writing (freeing the queue) or surfaces the
  extra ker V / dyadic defect that is the only way s = 2
  lives; dec order pinned for any future consumer either
  way; no δ_class, GRH, or cond2 claim moves on Slot V alone.
