# C13 GS δ_class ≤ 8 — exact experiment (δ_unit = 0 landed)

Date 2026-12-20. Scope: this file only. No Lean, no git, no CAS run
by this agent; nothing committed/pushed. All CAS below is for the
main agent's serialised slot (one heavy job at a time), caps
pre-registered, no cap extension, no `bnfcertify` anywhere.

Companions: `drafts/delta_class_gs_shaving.md` (mathematics, Routes
A/B), `drafts/grh_delta_c13_exec.md` (coupling/sequencing),
`drafts/grh_delta_next_exec.md` (unit experiment, now landed).

## 0. Landed input and exact target

**Landed:** `drafts/delta_unit_legendre_c13_20261220.log`,
`RESULT delta_unit C13 rank=13 t=13 dunit_hi=0 rows=13
pmax_used=19 GRH_class=open slack=8`, `EXIT:0`. So **δ_unit = 0**
(units a0..a12; S-unit identification still owed, §2 stage V1).

C13: deg 25, signature (1,12), t = 13, kerDim 2, thr 10,
**slack = 8**, ambientDim 45 (a0 = −1, a1..a12 = `bnf.fu`,
a13 = z^13/2, a14..a44 principal gens of remaining S primes),
S_fin = [2, 3, 538073, 1167482317, 3456875449, 140841385373621],
|S_K| = 32, computed clgp trivial, index 1101824 = 2^12·269,
fieldDisc = 5131276625031220962583755683685140497929601024
(log10|d_K| ≈ 45.710, root discriminant ≈ 67.36).

Rank-bound closure needs δ_class^hi + δ_unit^hi ≤ 8, i.e. now
exactly **δ_class ≤ 8** (zero headroom; δ_class ≤ 9 closes
nothing). Provisional until ambient injection B1/B2a; σ/Stoll
route untouched (needs δ = 0 or immunity; slack never closes σ).

GS arithmetic on record: Shafarevich r − d ≤ r1 + r2 − 1 + δ
= 1 + 12 − 1 + 1 = 13 (d = dim Cl_K[2], r = relation rank of the
maximal unramified pro-2 extension); **if the 2-tower is finite**,
GS gives d² < 4r ≤ 4(d+13), so d ≤ 9 (81 < 88; 100 ≮ 92).
δ_class = dim Cl_S(K)[2]_true ≤ d (computed clgp trivial, Cl_S a
quotient of Cl) — one over budget. Exactly one shave pays:

- **Route A (S-quotient shave ≥ 1):** dim Cl_S[2] ≤ d − 1 via
  (★) some 𝔭 ∈ S_K with [𝔭] ∉ 2·Cl(K). Finite exact test on
  computed elements (§1–§2). This is the experiment.
- **Route B (relation shave ≥ 2):** r − d ≤ 11 ⇒ d ≤ 8 directly
  (81 ≮ 80). Literature check only (§3.2); shave 1 (r − d ≤ 12,
  81 < 84) is arithmetically useless and does not stack with A.

**Finiteness is the honesty gate:** until §3.1 lands a cited
unconditional threshold > 67.36, every δ_class ≤ 8 from GS is
conditional on unproved 2-tower finiteness — it trades GRH for a
named hypothesis, it does not remove the GRH label. Never quote
the number without that hypothesis in the same sentence.

## 1. Candidate space (exact)

(★) is certified by an unramified quadratic K(√α)/K with some
odd 𝔭 ∈ S_K inert. α must satisfy, in K×/K×2:

- (i) v_𝔮(α) even at every finite 𝔮 ((α) a square ideal);
- (ii) α > 0 at the unique real place (α < 0 = narrow-class
  shave only, does not pay δ_class; no sign fix, since −1 = a0
  moves α off the dyadic line, see below);
- (iii) at P2 (unique prime above 2, e = 25): coord(α) in the
  exporter's 27-dim K_P2×/squares basis lies on the 1-dim
  unramified line ⟨u0⟩, u0 characterised by v_P2(u0) even,
  Hilbert(u0, x) = 1 ∀ units x, Hilbert(u0, π_P2) = −1
  ("unit with non-square residue" is empty: residue field F2);
- (iv) α non-square mod some odd 𝔭 ∈ S_K:
  α^((N𝔭−1)/2) ≡ −1 mod 𝔭 (then φ_α([𝔭]) = 1, [𝔭] ∉ 2Cl).

Candidate α come only from computed ambient combos satisfying
(i): α ∈ ker V, V = 32 × 45 valuation-parity matrix (S_K dec
order × a0..a44). Expected ker V = span{a0..a12} (13-dim;
a13..a44 block a permutation matrix) — **not yet evidenced**: the
export JSON carries neither V nor dec order; do not guess dec
order from `ambientGeneratorCoeffs`. True-unit/true-class α
would be circular (that is δ itself); Selmer-kernel α are local
squares at every S prime, so (iv) fails by construction.

Dyadic cut (already computed, light Python on
`localRowsFast.places["2"].coordGens`, 27 × 45): columns
a0..a12 have **rank 13** — computed units inject into
K_P2×/squares. Hence under expected ker V there is **at most
one** candidate combo (unique c ∈ F2^13 with Σ c_j coord(a_j)
= u0, if u0 ∈ span at all), and Route A is a binary test:
u0 ∈ span? → sign(α) > 0? → some Legendre symbol −1?

Contingency if ker V ⊋ span{a0..a12} (extra basis vectors
recorded verbatim; they are computed Cl[2]-dual candidates and
the §0 coupling must be re-derived before quoting): candidate
set = {α ∈ ker V : coord_P2(α) = u0, sign(α) > 0}, an affine
coset of {α ∈ ker V : coord_P2(α) = 0, sign(α) > 0}; enumerate
it exhaustively only if its dimension ≤ 10 (≤ 1024 combos,
each a 31-prime Legendre sweep); dimension > 10 = stop and
report, do not sample. coord_P2(α) = 0 (trivial extension)
never shaves; the weaker "H ∩ Cl[2] ≠ 0" never shaves
(Cl = Z/4, H = ⟨2⟩ counterexample). Do not staff either.

## 2. Exact CAS experiment (two serial slots, second gated)

Scripts do not exist yet; writing them is a separate scope from
running them. Each script self-describes in its log: tool/version
that actually ran, command/flags, START/stage/RESULT, EXIT;
**missing RESULT = failure even on EXIT:0**; never overwrite an
existing log (guard `test ! -e` before each run).

### Slot V — shared valuation artefact (nf-only, cap 300s)

```sh
test ! -e drafts/pari_20261220_c13_sgen_valuations.log && \
timeout 300 gp -q drafts/c13_sgen_valuations.gp \
    > drafts/pari_20261220_c13_sgen_valuations.log 2>&1; echo EXIT:$?
```

Stages, each printing before the next starts:
V0 provenance: `nfinit(g)`; assert deg 25, signature (1,12),
fieldDisc and index 1101824 as in §0 (269 is an index prime,
unramified — it is **not** in S_K and must not appear in dec).
V1 dec: `idealprimedec` over S_fin in S_fin order; assert
|S_K| = 32 (1 above 2, 31 odd); emit the full dec list
(p, e, f, norm per prime) — this log pins dec order for every
later consumer.
V2 V matrix: emit V (32 × 45) in V1 dec order × a0..a44 from
export coeffs; RESULT line carries both verdicts:
`RESULT c13_valuations rankV=<r> kerVdim=<45−r> permBlock=<0|1> unitValsZero=<0|1> decPinned=1`
where permBlock/unitValsZero test the a13..a44 permutation /
a0..a12 zero-valuation claims. permBlock=1 ∧ unitValsZero=1
also discharges S-unit identification of δ_unit = 0; failure
reroutes that identification to the 45-column fallback
δ_S-unit ≤ 45 − rank φ_45 and must be quoted until then.
Expected: rankV=32, kerVdim=13, permBlock=1, unitValsZero=1.
Any deviation: record ker V basis, re-derive §1 candidate
count, do not proceed to Slot GS on the expected-space script.

### Slot GS — Route A test (cap 600s, only if Slot V as expected)

```sh
test ! -e drafts/pari_20261220_c13_gs_shaving.log && \
timeout 600 gp -q drafts/c13_gs_shaving.gp \
    > drafts/pari_20261220_c13_gs_shaving.log 2>&1; echo EXIT:$?
```

Consumes Slot V's dec/V verbatim (no recomputation in a second
dec order). Stages:
G0 provenance: `bnfinit(g,1)` clgp trivial, #fu = 12 asserted
against Selmer log (GRH-conditional provenance only; the test
itself is explicit-element arithmetic). Mismatch = stop.
G1 u0: construct explicitly in K_P2 (e.g. unramified quadratic
θ²+θ+1 = 0, α0 = 1+4θ shape — exact form verified in-run, not
assumed), discrete-log into the exporter's V2 rep basis, verify
all three §1(iii) properties in-script (Hilbert vs a unit basis
of K_P2×/squares and vs π_P2; v_P2 even). Verification failure
= stop, no membership test. RESULT u0 coords (27 bits).
G2 membership: solve u0 = Σ_{j=0}^{12} c_j coord(a_j) over F2
(unique if solvable, dyadic rank 13). No solution ⇒ Route A
dead with computed units: RESULT `shave=0 reason=u0-not-in-span`,
stop; do not widen to true units or odd-valuation α.
G3 sign: α = ∏ a_j^{c_j} from export coeffs; certify sign at
the real embedding by root isolation/interval evaluation of the
explicit element. α < 0 ⇒ RESULT `shave=0 reason=sign`, stop
(narrow only). Emit α coeffs + c vector either way.
G4 Legendre sweep: for the 31 odd 𝔭 ∈ S_K in Slot-V dec order,
α^((N𝔭−1)/2) mod 𝔭 exactly. Symbol 0 anywhere = bug alarm
(α is a unit at 𝔭 by (i)), stop. Emit full symbol vector in dec
order. Some −1 ⇒ (★) certified. All +1 ⇒ Route A dead via the
unique candidate; symbol vector retained as φ_α-on-S-classes
datum for any future immunity argument.
G5 negative control, same script behind a flag, run **first**
if cheap: identical G1–G4 pipeline at a certified field (C7 or
t8, δ = 0, clgp trivial). A shave-positive there contradicts
certify (implies d ≥ 1) ⇒ pipeline bug, abort the C13 claim
regardless of G1–G4. Positive control for the Legendre code:
known non-square unit at a chosen odd prime must return −1.

No stage may call `bnfcertify`, `bnfisprincipal` on a non-S
ideal, or a discrete log outside the exporter rep basis; needing
one = stop and report (different, unbudgeted computation), never
a reason to extend the 600s cap. Timeout = failure to decide,
reported as such; C13 full/quotient certify EXIT:124 @3600s
stays pre-registered no-rerun.

## 3. Literature checks (parallel, no CAS; each with kill criterion)

### 3.1 Finiteness threshold

Deliverable: exact unconditional Odlyzko/Martinet root-
discriminant lower bound for infinite 2-towers at signature
ratio r1/n = 1/25, with citation (statement + hypotheses, not
folklore), compared against 67.36.
- Threshold > 67.36 unconditional ⇒ tower finite; Slot-GS shave
  (or Route B) becomes unconditional δ_class ≤ 8.
- Threshold ≤ 67.36, or > 67.36 only under GRH ⇒ finiteness
  stays an unproved hypothesis. GRH-conditional Odlyzko is
  circular here (GRH already gives the computed clgp) and must
  not be quoted as progress. Companion sheets record C13 as
  infinite-tower territory; expect this kill — the check exists
  to replace that phrase with a cited number.

### 3.2 Shafarevich correction terms (Route B)

Deliverable: exact Shafarevich statement (Koch/Neukirch theorem
number) with correction terms recomputed for K: signature
(1,12), μ2 ⊂ K, μ4 ⊄ K (deg 25 odd), one dyadic prime
(e = 25, f = 1), unit signature map at the one real place
(surjectivity certifiable from computed units alone: one
computed unit negative at the real embedding suffices, computed
units being true units — note landed norms of a0..a12 are mostly
−1, but norm sign ≠ real-embedding sign; certify the latter).
Needed: r − d ≤ 11.
- Only r − d ≤ 12 ⇒ insufficient alone (§0), does not stack with
  Route A; record exact bound, stop. Never present ≤ 12 as
  "half the shave".
- r − d ≤ 11, hypotheses all verified for K ⇒ d ≤ 8 conditional
  on finiteness, δ_class ≤ 8 without Route A.
- Any r − d ≤ 10 via local H² sums over dyadic+infinite places
  is almost certainly the G_S bound with d(G_S) ≠ d(Cl[2])
  substituted — check which group's d the cited formula bounds
  before staffing; that is the known trap.

Killed, do not re-staff: genus/ambiguous-class (non-Galois
odd-degree K), S-tower GS (|S_K| = 32, no finiteness reason, GS
bounds relations below, never d above), d = 9 parity exclusion
without a cited theorem, Minkowski/analytic/regulator routes,
Magma (no licence).

## 4. Success criterion and claim assembly

**CAS success (Route A):** Slot V RESULT as expected
(rankV=32, kerVdim=13, permBlock=1, unitValsZero=1) **and**
Slot GS EXIT:0 with G5 control negative, G1 three-property
verification passed, G2 solution c emitted, G3 sign(α) > 0
certified, G4 symbol vector emitted with ≥ 1 entry −1, final
line of shape
`RESULT c13_gs_shaving shave=1 star_prime_index=<i in dec order> sign=+1 control=negative dclass_hi=8 finiteness=open dunit=0 slack=8`.
Any `shave=0 reason=…` line, missing RESULT, control positive,
or timeout = Route A dead/undecided as labelled, no δ_class
claim of any strength from CAS.

**Full success (δ_class ≤ 8 unconditional):** CAS success (or
Route B r − d ≤ 11) **∧** §3.1 threshold > 67.36 unconditional.
Then, with δ_unit = 0 landed and S-unit identification from
Slot V: δ ≤ 8, rank-bound route closed modulo B1/B2a.
**Conditional success:** shave without §3.1 ⇒ strongest honest
sentence: "C13 δ_class ≤ 8 by S-quotient shave of GS d ≤ 9,
conditional on 2-tower finiteness (unproved); with δ_unit = 0
this closes the rank-bound route modulo finiteness and B1/B2a;
GRH label not removed; σ untouched." Every claim sentence
carries route, shave size, finiteness status, δ_unit status,
scope (rank-bound only, σ untouched, B1/B2a provisional).
STATUS/OBLIGATIONS updated same turn by main agent; labels
shrink field-by-field, never wholesale; 269-omission audit and
iso debts untouched by anything here. If Route A dies at
G2/G3/G4 and Route B gives only ≤ 12: δ_class stays ≤ 9
conditional / unbounded unconditional, rank-bound route does
not close at C13 via GS — report that plainly, next route is a
class bound stronger than GS+shave, not a rerun.

## Friction footer

- Trouble: δ_unit = 0 landing makes "δ_class ≤ 8" look like the
  last arithmetic step, but the GS half is conditional on
  unproved tower finiteness and the shave is exactly 1 with a
  unique candidate α — three separate binary gates (u0 ∈ span,
  sign, Legendre) plus a literature gate, any of which kills
  closure; the candidate-space claim ker V = span{a0..a12} is
  still unevidenced because the export JSON lacks V/dec, so an
  agent staffing Slot GS first would guess dec order and could
  "certify" (★) at the wrong prime.
- Rule: Slot V (dec + V + S-unit identification) runs and is
  cited before Slot GS consumes it; every δ_class quote carries
  finiteness status + δ_unit = 0 + slack 8 + route scope in the
  same sentence; shave claims state (★) explicitly and pass the
  Z/4 check (no torsion-intersection substitutes).
- Expected effect: one 300s nf-only slot pins the candidate
  space and S-unit identification, one gated 600s explicit-
  arithmetic slot decides Route A binarily, two literature
  checks decide whether success removes GRH or trades it for
  finiteness — and no outcome, including shave=0, can be
  misreported as near-closure against slack 8.
