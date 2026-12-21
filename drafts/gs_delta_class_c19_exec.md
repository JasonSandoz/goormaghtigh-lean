# C19 GS δ_class ≤ 9 — exact experiment (δ_unit = 0 landed)

Date 2026-12-20. Scope: this file only. No Lean, no git, no CAS run
by this agent; nothing committed/pushed. All CAS below is for the
main agent's serialised slot (one heavy job at a time), caps
pre-registered, no cap extension, no `bnfcertify` anywhere.

Mirror of `drafts/gs_delta_class_c13_exec.md` with every number
redone from `drafts/c19_selmer_export.json` (sha256
`af8a79385febcfdfe73fe8e2eebe74fed14ee5752e2b0828554928c2b70c3286`);
no C13 number is transplanted. Companions:
`drafts/delta_class_queue_v3.md` (queue: C19 second, shave 1),
`drafts/delta_class_gs_shaving.md` (mathematics, Routes A/B).

## 0. Landed input and exact target

**Landed:** `drafts/delta_unit_legendre_c19_20261220.log`,
`RESULT delta_unit C19 rank=19 t=19 dunit_hi=0 rows=19
pmax_used=19 GRH_class=open slack=9`, `EXIT:0`. So **δ_unit = 0**
(units a0..a18; S-unit identification still owed, §2 stage V1/V2).

C19 (Branch B): deg 37, signature (1,18), t = 19, kerDim 6,
kerDimUpper 7 (isoUsed = 1 — quote 7, never bare 6), thr 16,
**honest slack B = 16 − 7 = 9** (largest budget in the queue),
ambientDim 52 (a0 = −1, a1..a18 = `bnf.fu`, a19 = x^19/2
(piIdx 20), a20..a51 principal gens of remaining S primes in dec
order, per export `normalisation`),
S_fin = [2, 3, 433, 467, 22259, 393611657377,
362510470041896853815854444840444253302767198698173],
computed clgp trivial (export carries no fuCount/clgpOrder keys —
do not assert them from the export; provenance flags say
GRH-conditional `bnfinit`, certify never run at C19),
index 262144 = 2^18 (odd index part 1, omittedModelBadPrimes = [],
no omitted-prime audit owed — unlike C13's [269]),
fieldDisc = 44134557526850067085772155893365344863673826893970734616210386191930332078348959744
(log10|d_K| ≈ 82.645, root discriminant ≈ 171.25).

|S_K| is **derived, not exported**: ambientDim 52 = t 19 + 33 and
a20..a51 are 32 principal gens for the primes other than the
a19 prime, so expected |S_K| = 33 (1 above 2, 32 odd). Slot V
asserts this; it is not assumed anywhere below.

Rank-bound closure needs δ_class^hi + δ_unit^hi ≤ 9, i.e. now
exactly **δ_class ≤ 9** (zero headroom; δ_class ≤ 10 closes
nothing). Provisional until ambient injection B1/B2a; σ/Stoll
route untouched (needs δ = 0 or immunity; slack never closes σ;
cond2 C19 row stays GRH + iso-labelled regardless).

GS arithmetic redone for C19: Shafarevich r − d ≤ r1 + r2 − 1 + δ
= 1 + 18 − 1 + 1 = 19 (d = dim Cl_K[2], r = relation rank of the
maximal unramified pro-2 extension); **if the 2-tower is finite**,
GS gives d² < 4r ≤ 4(d+19), so d ≤ 10 (100 < 116; 121 ≮ 120).
δ_class = dim Cl_S(K)[2]_true ≤ d (computed clgp trivial, Cl_S a
quotient of Cl) — one over budget. Exactly one shave pays:

- **Route A (S-quotient shave ≥ 1):** dim Cl_S[2] ≤ d − 1 via
  (★) some 𝔭 ∈ S_K with [𝔭] ∉ 2·Cl(K). Finite exact test on
  computed elements (§1–§2). This is the experiment.
- **Route B (relation shave ≥ 4):** r − d ≤ 15 ⇒ d ≤ 9 directly
  (100 ≮ 100). Shave ≤ 3 is arithmetically useless (r − d ≤ 16
  still allows d = 10: 100 < 104) and does not stack with A.
  No known mechanism gives c ≥ 4 (`delta_class_queue_v3.md`);
  Route B is not staffed at C19 beyond recording this arithmetic.

**Finiteness is the honesty gate:** root discriminant ≈ 171.25 is
far outside any plausible unconditional Odlyzko/Martinet threshold
at signature ratio r1/n = 1/37, so every δ_class ≤ 9 from GS is
conditional on unproved 2-tower finiteness — it trades GRH for a
named hypothesis, it does not remove the GRH label. Never quote
the number without that hypothesis in the same sentence. (The
§3.1 literature check is still owed once, to replace "far outside"
with a cited number; expect the kill.)

## 1. Candidate space (exact)

(★) is certified by an unramified quadratic K(√α)/K with some
odd 𝔭 ∈ S_K inert. α must satisfy, in K×/K×2:

- (i) v_𝔮(α) even at every finite 𝔮 ((α) a square ideal);
- (ii) α > 0 at the unique real place (α < 0 = narrow-class
  shave only, does not pay δ_class; no sign fix, since −1 = a0
  moves α off the dyadic line, see below);
- (iii) at P2 (expected unique prime above 2, e = 37 — asserted
  in Slot V, not assumed): coord(α) in the exporter's 39-dim
  K_P2×/squares basis (`localRowsFast.places["2"].coordDim = 39`
  = deg + 2) lies on the 1-dim unramified line ⟨u0⟩, u0
  characterised by v_P2(u0) even, Hilbert(u0, x) = 1 ∀ units x,
  Hilbert(u0, π_P2) = −1 ("unit with non-square residue" is
  empty: residue field F2 if f = 1, also Slot-V-asserted);
- (iv) α non-square mod some odd 𝔭 ∈ S_K:
  α^((N𝔭−1)/2) ≡ −1 mod 𝔭 (then φ_α([𝔭]) = 1, [𝔭] ∉ 2Cl).

Candidate α come only from computed ambient combos satisfying
(i): α ∈ ker V, V = 33 × 52 valuation-parity matrix (S_K dec
order × a0..a51). Expected ker V = span{a0..a18} (19-dim;
a19..a51 block a 33 × 33 permutation matrix) — **not yet
evidenced**: the export JSON carries neither V nor dec order
(`normalisation` says a20..a51 are "in dec order" but does not
emit the list); do not guess dec order from
`ambientGeneratorCoeffs`. True-unit/true-class α would be
circular (that is δ itself); Selmer-kernel α are local squares
at every S prime, so (iv) fails by construction.

Dyadic cut (computed by this agent, light Python on
`localRowsFast.places["2"].coordGens`, 39 × 52): columns
a0..a18 have **rank 19** — computed units inject into
K_P2×/squares (full coordGens rank 39, as expected). Hence under
expected ker V there is **at most one** candidate combo (unique
c ∈ F2^19 with Σ c_j coord(a_j) = u0, if u0 ∈ span at all), and
Route A is a binary test: u0 ∈ span? → sign(α) > 0? → some
Legendre symbol −1? Note the isoUsed = 1 completion at v = 2
(true span 17/18 in fast3, per provenance flags) concerns the
Selmer local rows, **not** coordGens: the dyadic rank-19 fact
above is read off the exported coordGens directly and must be
re-asserted in Slot GS from the same export, never inferred
from kerDimUpper arithmetic.

Contingency if ker V ⊋ span{a0..a18} (extra basis vectors
recorded verbatim; they are computed Cl[2]-dual candidates and
the §0 coupling must be re-derived before quoting): candidate
set = {α ∈ ker V : coord_P2(α) = u0, sign(α) > 0}, an affine
coset of {α ∈ ker V : coord_P2(α) = 0, sign(α) > 0}; enumerate
it exhaustively only if its dimension ≤ 10 (≤ 1024 combos,
each a 32-prime Legendre sweep); dimension > 10 = stop and
report, do not sample. coord_P2(α) = 0 (trivial extension)
never shaves; the weaker "H ∩ Cl[2] ≠ 0" never shaves
(Cl = Z/4, H = ⟨2⟩ counterexample). Do not staff either.

## 2. Exact CAS experiment (two serial slots, second gated)

Scripts do not exist yet; writing them is a separate scope from
running them. Each script self-describes in its log: tool/version
that actually ran, command/flags, START/stage/RESULT, EXIT;
**missing RESULT = failure even on EXIT:0**; never overwrite an
existing log (guard `test ! -e` before each run). Queue position:
behind C13 Slot V/GS (`delta_class_queue_v3.md` §2); one heavy
CAS at a time, and deg 37 `bnfinit` provenance (~113s on record)
is inside the Slot GS cap, not a reason to raise it.

### Slot V — shared valuation artefact (nf-only, cap 300s)

```sh
test ! -e drafts/pari_20261220_c19_sgen_valuations.log && \
timeout 300 gp -q drafts/c19_sgen_valuations.gp \
    > drafts/pari_20261220_c19_sgen_valuations.log 2>&1; echo EXIT:$?
```

Stages, each printing before the next starts:
V0 provenance: `nfinit(g)`; assert deg 37, signature (1,18),
fieldDisc and index 262144 = 2^18 as in §0 (no odd index prime;
nothing analogous to C13's 269 may appear in dec).
V1 dec: `idealprimedec` over S_fin in S_fin order; assert
|S_K| = 33 (1 above 2 with e = 37, f = 1; 32 odd); emit the full
dec list (p, e, f, norm per prime) — this log pins dec order for
every later consumer. Any other count/shape = stop: the §1
candidate arithmetic (33 × 52, 32-prime sweep) is void until
re-derived, do not patch expectations in-run.
V2 V matrix: emit V (33 × 52) in V1 dec order × a0..a51 from
export coeffs; RESULT line carries both verdicts:
`RESULT c19_valuations rankV=<r> kerVdim=<52−r> permBlock=<0|1> unitValsZero=<0|1> decPinned=1`
where permBlock/unitValsZero test the a19..a51 permutation /
a0..a18 zero-valuation claims. permBlock=1 ∧ unitValsZero=1
also discharges S-unit identification of δ_unit = 0; failure
reroutes that identification to the 52-column fallback
δ_S-unit ≤ 52 − rank φ_52 and must be quoted until then.
Expected: rankV=33, kerVdim=19, permBlock=1, unitValsZero=1.
Any deviation: record ker V basis, re-derive §1 candidate
count, do not proceed to Slot GS on the expected-space script.

### Slot GS — Route A test (cap 600s, only if Slot V as expected)

```sh
test ! -e drafts/pari_20261220_c19_gs_shaving.log && \
timeout 600 gp -q drafts/c19_gs_shaving.gp \
    > drafts/pari_20261220_c19_gs_shaving.log 2>&1; echo EXIT:$?
```

Consumes Slot V's dec/V verbatim (no recomputation in a second
dec order). Stages:
G0 provenance: `bnfinit(g,1)` clgp trivial, #fu = 18 asserted
against the C19 bnfinit log on record (GRH-conditional
provenance only; the export itself carries neither key; the test
itself is explicit-element arithmetic). Also re-assert dyadic
rank of coord(a0..a18) = 19 from the export (§1). Mismatch =
stop.
G1 u0: construct explicitly in K_P2 (e.g. unramified quadratic
θ²+θ+1 = 0, α0 = 1+4θ shape — exact form verified in-run, not
assumed), discrete-log into the exporter's 39-dim rep basis,
verify all three §1(iii) properties in-script (Hilbert vs a unit
basis of K_P2×/squares and vs π_P2; v_P2 even). Verification
failure = stop, no membership test. RESULT u0 coords (39 bits).
G2 membership: solve u0 = Σ_{j=0}^{18} c_j coord(a_j) over F2
(unique if solvable, dyadic rank 19). No solution ⇒ Route A
dead with computed units: RESULT `shave=0 reason=u0-not-in-span`,
stop; do not widen to true units or odd-valuation α.
G3 sign: α = ∏ a_j^{c_j} from export coeffs; certify sign at
the real embedding by root isolation/interval evaluation of the
explicit element. α < 0 ⇒ RESULT `shave=0 reason=sign`, stop
(narrow only; −1 = a0 cannot fix it without leaving the dyadic
line). Emit α coeffs + c vector either way.
G4 Legendre sweep: for the 32 odd 𝔭 ∈ S_K in Slot-V dec order,
α^((N𝔭−1)/2) mod 𝔭 exactly. Symbol 0 anywhere = bug alarm
(α is a unit at 𝔭 by (i)), stop. Emit full symbol vector in dec
order. Some −1 ⇒ (★) certified. All +1 ⇒ Route A dead via the
unique candidate; symbol vector retained as φ_α-on-S-classes
datum for any future immunity argument.
G5 negative control, same script behind a flag, run **first**
if cheap: identical G1–G4 pipeline at a certified field (C7 or
t8, δ = 0, clgp trivial). A shave-positive there contradicts
certify (implies d ≥ 1) ⇒ pipeline bug, abort the C19 claim
regardless of G1–G4. (If C13 Slot GS already ran G5 negative
with the identical pipeline code, citing that log discharges G5;
a rewritten pipeline re-owes it.) Positive control for the
Legendre code: known non-square unit at a chosen odd prime must
return −1.

No stage may call `bnfcertify` (never run at C19; full certify
at deg 37 is not a plan, per export provenance), `bnfisprincipal`
on a non-S ideal, or a discrete log outside the exporter rep
basis; needing one = stop and report (different, unbudgeted
computation), never a reason to extend the 600s cap. Timeout =
failure to decide, reported as such.

## 3. Literature checks (parallel, no CAS; each with kill criterion)

### 3.1 Finiteness threshold

Deliverable: exact unconditional Odlyzko/Martinet root-
discriminant lower bound for infinite 2-towers at signature
ratio r1/n = 1/37, with citation (statement + hypotheses, not
folklore), compared against 171.25.
- Threshold > 171.25 unconditional ⇒ tower finite; Slot-GS shave
  becomes unconditional δ_class ≤ 9. (Not expected; if a source
  appears to give this, suspect a misread hypothesis first.)
- Threshold ≤ 171.25, or > 171.25 only under GRH ⇒ finiteness
  stays an unproved hypothesis. GRH-conditional Odlyzko is
  circular here (GRH already gives the computed clgp) and must
  not be quoted as progress. This check exists to replace
  "far outside" in §0 with a cited number, once, shared with
  the C13 §3.1 deliverable if the cited bound is ratio-explicit.

### 3.2 Shafarevich correction terms (Route B — recorded dead)

Needed: r − d ≤ 15, i.e. a correction of ≥ 4 below the §0 bound
19. Deliverable is only the exact Shafarevich statement
(Koch/Neukirch theorem number) with correction terms recomputed
for K — signature (1,18), μ2 ⊂ K, μ4 ⊄ K (deg 37 odd), one
dyadic prime (e = 37, f = 1, Slot-V-asserted), unit signature
map at the one real place — sufficient to record the best
available r − d bound and close Route B in writing.
- Best bound r − d ≥ 16 ⇒ Route B dead at C19 (expected);
  record exact bound, stop. Never present shave 1–3 as partial
  progress toward B = 9; it does not stack with Route A.
- r − d ≤ 15 with hypotheses all verified for K ⇒ d ≤ 9
  conditional on finiteness, δ_class ≤ 9 without Route A.
  Treat any such claim as a probable G_S substitution
  (d(G_S) ≠ d(Cl[2])) until the cited formula's group is
  checked — that is the known trap, and c ≥ 4 has no known
  mechanism.

Killed, do not re-staff: genus/ambiguous-class (non-Galois
odd-degree K), S-tower GS (|S_K| = 33, no finiteness reason, GS
bounds relations below, never d above), d = 10 parity exclusion
without a cited theorem, Minkowski/analytic/regulator routes,
quotient certify at deg 37 (no expired cap to extend; any
certify run is a fresh Jason machine-commitment decision, t9
diagnostic first per queue rules), Magma (no licence).

## 4. Success criterion and claim assembly

**CAS success (Route A):** Slot V RESULT as expected
(rankV=33, kerVdim=19, permBlock=1, unitValsZero=1) **and**
Slot GS EXIT:0 with G5 control negative (or cited identical-
pipeline discharge), G1 three-property verification passed, G2
solution c emitted, G3 sign(α) > 0 certified, G4 symbol vector
emitted with ≥ 1 entry −1, final line of shape
`RESULT c19_gs_shaving shave=1 star_prime_index=<i in dec order> sign=+1 control=negative dclass_hi=9 finiteness=open dunit=0 slack=9`.
Any `shave=0 reason=…` line, missing RESULT, control positive,
or timeout = Route A dead/undecided as labelled, no δ_class
claim of any strength from CAS.

**Full success (δ_class ≤ 9 unconditional):** CAS success **∧**
§3.1 threshold > 171.25 unconditional. Then, with δ_unit = 0
landed and S-unit identification from Slot V: δ ≤ 9, rank-bound
route closed modulo B1/B2a. Not expected (§0).
**Conditional success:** shave without §3.1 ⇒ strongest honest
sentence: "C19 δ_class ≤ 9 by S-quotient shave of GS d ≤ 10,
conditional on 2-tower finiteness (unproved); with δ_unit = 0
this closes the rank-bound route modulo finiteness and B1/B2a;
GRH label not removed; σ untouched; kerDimUpper = 7 (isoUsed =
1) still quoted." Every claim sentence carries route, shave
size, finiteness status, δ_unit status, scope (rank-bound only,
σ untouched, B1/B2a provisional). STATUS/OBLIGATIONS updated
same turn by main agent; labels shrink field-by-field, never
wholesale; iso debt untouched by anything here. If Route A dies
at G2/G3/G4: δ_class stays ≤ 10 conditional / unbounded
unconditional, rank-bound route does not close at C19 via GS —
report that plainly, next route is a class bound stronger than
GS+shave or an immunity proof, not a rerun and not Route B.

## Friction footer

- Trouble: C19 looks like "C13 with bigger numbers" and invites
  transplanting C13 shapes, but four load-bearing facts differ:
  |S_K| = 33 is derived (52 − 19), not exported, so V is 33 × 52
  only as a Slot-V assertion; the export omits fuCount/clgpOrder
  (G0 provenance comes from the bnfinit log, not the JSON);
  isoUsed = 1 makes honest slack 9 = 16 − 7, not 16 − 6 = 10 —
  quoting nominal slack would make GS d ≤ 10 look like closure
  with no shave at all; and Route B needs shave 4, not C13's 2,
  so a C13-style "relation shave" slot staffed here would burn
  literature time on arithmetic that cannot pay. Root disc
  171.25 also makes the finiteness hypothesis strictly weaker
  than at C13, so conditional success here is worth less and
  must not inherit C13's framing by analogy.
- Rule: every number in a mirror sheet is recomputed from the
  field's own export (ambient split, dyadic rank, GS bound,
  honest slack from kerDimUpper) and derived-not-exported
  quantities are labelled as Slot-V assertions; every δ_class
  quote carries finiteness status + δ_unit = 0 + slack 9 +
  route scope in the same sentence; shave claims state (★)
  explicitly and pass the Z/4 check (no torsion-intersection
  substitutes).
- Expected effect: one 300s nf-only slot pins dec order, |S_K|,
  candidate space and S-unit identification; one gated 600s
  explicit-arithmetic slot decides Route A binarily via the
  unique dyadic candidate; literature checks record Route B
  dead and finiteness unproved with citations — and no outcome,
  including shave=0 or a nominal-slack misread, can be
  misreported as near-closure against honest slack 9.
