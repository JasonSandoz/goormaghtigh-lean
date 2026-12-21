# swarm95 replacement — t8 slice shape decision (A vs B)

Light decision brief only: no Lean/git/heavy/GHA dispatch/downloads
run here. Scope: this file only. Input:
`drafts/swarm95_t8_slice_tie.md` (§§1–4). Question for main: pay the
slice-to-curve tie debt via **Shape A** (model equation inside the
`T8Slice` definition) or **Shape B** (congruence-only slice plus a
separate threaded `T8OnCurve` hypothesis)? H2 OPEN; nothing here is
checked, discharges C2/C3, or moves a percentage.

## Recommendation

**Adopt Shape A**, subject to the one audit gate in §3 below. Shape A
is the only shape that pays the debt through the interface as pinned:
`DiskSpec 8 3 T8Disk slice t8DiskOf param T8CentreMatches
T8NotInfinity` hands the `centre_matches`/`not_infinity` proofs a
slice point and nothing else, so whatever those proofs may use must
already be inside `T8Slice s`. Under Shape B the equation lives
outside that interface; unless main also amends `DiskSpec` (or
whatever quantifies the slice points for those fields) to thread
`T8OnCurve`, B does not pay the debt at all — it merely renames it,
and the gap reappears at discharge time as exactly the
sorry/smuggled-hypothesis/dropped-conjunct defect the tie sheet
flags. A needs no interface amendment: `t8_slice_curve_eq` is the
second projection, `t8_slice_curve_eq_mod3` is its cast, and both
field proofs cite the tie by name with the hypotheses they already
have.

Shape B's genuine advantage — keeping "slice" a pure congruence
notion and curve membership a separate, reusable predicate — is
real but buys separation at the price of plumbing: every consumer
needing the equation must thread `hc : T8OnCurve s`, the `DiskSpec`
interface (shared, presumably, with other t instantiations) must
grow a hypothesis channel or a per-instance wrapper, and each
threading site is a place the hypothesis can be silently dropped or
re-assumed. That is a larger, riskier diff to obtain a cosmetic
separation, and it sets a precedent other t slices would then have
to match or diverge from. If a reusable on-curve predicate is wanted
later, it can be *defined* as the equation conjunct and
`T8Slice` stated as `congruence ∧ T8OnCurve s` without changing the
shape decision — the equation still enters once, inside the slice.

## 1. Side-by-side

| Criterion | A: equation in `T8Slice` | B: threaded `T8OnCurve` |
|---|---|---|
| Pays tie through pinned `DiskSpec` | Yes, as-is | No; needs interface amendment |
| `t8_slice_curve_eq` proof | Second projection | Projection of `hc`, plus threading |
| `centre_matches`/`not_infinity` | Cite tie with existing `hs` | Need `hc` delivered by interface |
| Congruence consumers (`param_dvd`, `3 ∣ y`, `(s.y : ZMod 3) = 0`) | Unchanged content; take first projection | Unchanged, untouched |
| Slice producers (assigning a point to the slice) | Must now also supply equation | Unchanged |
| Spec drift risk | Strengthened predicate; prior consumers re-checked (§3.5 of tie sheet) | New hypothesis channel; each site audited |
| Vacuity risk | Low: equation inseparable from slice membership | Higher: hypothesis can be dropped/re-assumed per site |
| Semantic separation | Slice = congruence ∧ on-curve (conflated) | Clean separation, reusable predicate |
| Precedent for other t | One-line pattern per t | Interface change propagates to all t |

## 2. Consumer impact under Shape A (the recommended shape)

- **`centre_matches` / `not_infinity` proofs:** gain the equation
  conjunct via `t8_slice_curve_eq_mod3 s hs` with no new hypothesis;
  conjunct 1 (`(s.y : ZMod 3) = 0`) comes from the first projection.
  Acceptance unchanged: both proofs cite the tie by name.
- **Congruence-only consumers** (`param_dvd`, disjointness/residue
  steps, anything using only `s.y % 12 = 0`): statement-level impact
  only — they project `.1` (or a named congruence projection lemma
  main may add) instead of using `hs` directly. No proof content
  changes; the re-check is mechanical but mandatory and belongs in
  the same serialized check as the strengthened definition.
- **Slice producers / coverage:** the one substantive cost. Any
  proof that *constructs* `T8Slice s` must now supply the model
  equation alongside the congruence. For points already known to be
  actual curve points this is free (the equation is in hand at that
  boundary, possibly via the W-coordinate translation the tie sheet
  §4 keeps as a separate named step). For any producer quantifying
  over abstract `CurvePoint 8` with no equation available, Shape A
  is unprovable there — see the audit gate in §3.
- **`T8Checksum` and downstream residue arguments:** untouched. The
  checksum still consumes the mod-3 equation; it must not become a
  source of it (circularity bar in tie sheet §2 stands).
- **Other t instantiations:** no interface change, so no forced
  migration; each t adopts equation-in-slice (or not) independently,
  but main should note the t8 choice as the default pattern to avoid
  per-t divergence in how the tie is sourced.

Under Shape B, by contrast, congruence consumers and slice producers
are untouched, but `DiskSpec` (or its t8 instantiation wrapper) must
be amended to deliver `T8OnCurve s` to both field proofs, every
equation consumer threads `hc` explicitly, and acceptance §3.5
becomes a per-site threading audit instead of a one-time
strengthened-predicate re-check. If main nonetheless prefers B for
separation, the interface amendment is part of the same landing —
B without it is not a shape, it is the unpaid debt.

## 3. Audit gate before recording (main, at landing)

One check decides whether A is available at all: **does any
existing consumer or producer treat `T8Slice` as a partition/
coverage predicate over abstract `CurvePoint 8`** — i.e. must every
point (on-curve or not) land in the slice or a complementary disk,
or is `T8Slice s` constructed anywhere the model equation is not
already in hand? If no such consumer exists, record Shape A with
the sentence in §4. If one does, A would break coverage for
off-curve points; main then either (i) restricts that consumer's
quantification to on-curve points (preferred if it is really about
curve points), or (ii) falls back to Shape B **with** the
`DiskSpec` interface amendment landed in the same change, recording
the §4 sentence with "Shape B" substituted and the amendment named.
What main must not do is record A while a coverage consumer quietly
keeps the old congruence-only reading, or record B without the
threading — both are the vacuity defect under a ratified name.

## 4. Exact sentence to record

Paste verbatim into the discharge file header (and mirror in the
status/plan note main updates for this landing):

> Ratified: the t8 slice uses Shape A — `T8Slice s` is
> `s.y % 12 = 0 ∧ s.x ^ 2 + s.x = s.y + s.y ^ 2 + s.y ^ 3 + s.y ^ 4 +
> s.y ^ 5 + s.y ^ 6 + s.y ^ 7 + s.y ^ 8 + s.y ^ 9 + s.y ^ 10 +
> s.y ^ 11 + s.y ^ 12 + s.y ^ 13 + s.y ^ 14 + s.y ^ 15`, so
> `t8_slice_curve_eq` is its second projection and
> `t8_slice_curve_eq_mod3` its cast to `ZMod 3`; no separate
> `T8OnCurve` hypothesis is threaded, both `centre_matches` and
> `not_infinity` cite `t8_slice_curve_eq_mod3` by name for their
> equation conjunct, and every prior consumer of the slice predicate
> is re-checked against the strengthened definition in the same
> serialized check.

If the §3 audit forces the fallback, the recorded sentence must
instead name Shape B, the `T8OnCurve` predicate, and the interface
amendment that threads it — a sentence recording B without naming
the amendment does not ratify a payable shape.

## 5. Ceilings

- This brief decides the *shape* only. It does not land the
  definition, the tie lemmas, or any consumer re-check; those land
  with main's serialized Lean check, axioms clean, per tie sheet §3.
- Shape A does not discharge C2/C3, prove `T8Checksum`, the
  `x ≡ 0 or 2` consequence, or any disjointness conjunct, and says
  nothing off-slice (tie sheet §4 ceilings apply unchanged).
- No percentage movement. H2 remains OPEN.

Friction footer:
Trouble: A-vs-B looks like a style choice, but only A pays through
the pinned `DiskSpec` interface; B without an interface amendment
leaves the equation conjunct unsourced while every definition still
elaborates, so the defect surfaces late as a sorry, a smuggled
hypothesis, or a dropped conjunct — and A recorded without the
coverage audit can silently break a partition consumer instead.
Rule: record Shape A with the §4 sentence verbatim after the §3
coverage audit passes; B is ratifiable only together with its named
interface amendment in the same landing. Measure: discharge header
contains the ratification sentence; both field proofs cite
`t8_slice_curve_eq_mod3`; zero `sorry`/new axioms in the discharge
axiom report; prior slice consumers re-checked in the same
serialized check.
