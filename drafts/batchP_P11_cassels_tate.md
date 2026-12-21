# Batch P P11 — Cassels–Tate / Morgan–Smith SMod (t07 T0/T1)

Light/paper only, 2026-12-21. No git/Lean/heavy/GHA/download/CAS run.
`delta_paid=0`, closes=0, GRH/certify labels unchanged. Sources:
`drafts/swarm97_theories_batch_p.md` P11 row (Wave P2);
`drafts/theories/t07.md` §0–§6 (T0/T1 at lines 205–218);
`drafts/immunity_4c_cassels_tate.md` §4–§5 (C13 vacuity, 4a/4b
boundary); `drafts/batchP_P00_comparator.md` evidence discipline.
Every external claim (Morgan–Smith, Hexagon, OpenAI Sha finiteness)
is a **lead**, not a fact; none is relied on below.

## Verdict

Kill criterion, quoted verbatim from the P11 row:

> Kill if T0 formula contains dim Q both sides equal coefficient, or
> T1 SMod forced zero on C13. Pre-registered expected outcome: T0/T1
> kill. Nonzero classical rho at t17–19 is explicitly not progress.

**Verdict: KILL** (the pre-registered outcome). Clause 1 (T0) is
triggered by the dimension bookkeeping in §T0 below: every decoration
pair that targets `dim Q` puts `dim Q` on both sides with coefficient
1, where it cancels; the decoration pair that targets
`dim ker sigma_true` instead puts the full `dim Q` on the dual side.
Either way no upper bound on `dim Q` or `dim ker sigma_true` is
extractable from landed exports alone — the dual side is `Q` in
disguise, exactly as t07 §4's honest ceiling warned (t07:196–200:
"dual Selmer side is exactly as unknown as `Q` (circularity in SMod
clothing)") and as the immunity boundary rule requires checking
(`immunity_4c_cassels_tate.md` §5: 4a/4b lives "only if it …
computes/bounds the dual side from exported data" — it does not).

Clause 2 (T1 forced zero) is **not** claimed in its literal form:
the modified-condition pairing is between two *different* Selmer
groups, so alternating/`d0`-radical alone does not force it zero
(see §T1). T1 nevertheless dies by t07's own second T1 kill clause
(t07:216–218), which the P11 row abbreviated away: the entries need
local covering data `theta_{j,v}` that is not in the exports. The row
kill rests on clause 1; T1's theta clause is corroborating, and the
abbreviation discrepancy is logged in the friction footer.

## Ceiling / venue

**Zero delta, both venues; at most one in-repo calibration slot.**
Classical CT: `r <= s - rho` measures Sha, not rank, and needs a true
Selmer basis (t07:36–42); at t17/t18/C19 the BDDF deficits are
18.35/28.62/26.35 in weight (t07 §2 table, lines 57–61) while
`rho <= s-1` rounded even caps at 4/10/4 (t07:76–79), and raising
`B' = B + rho` barely moves — at t18 actively worsens — the BDDF
ceiling (t07:65–75). So classical CT is neither PAY nor BYPASS
in-repo, and a nonzero classical `rho` at t17–19 is not progress.
SMod modified-condition pairing: INDIRECT-at-best in principle
(it was mechanism 4a/4b in CT clothing, t07:14–17), killed above
before any computation. LTS: 0 direct — Mathlib at our pin has no
Selmer/Sha/CT (t07:148–155), so consumption would be labelled bridge
fields only, and there is no matrix to bridge. Sole surviving use:
one calibration slot, C7 then t8, as a rank-target instrument where a
true basis exists (t07:18–20, 92–96) — generator-search economics,
never delta/sigma evidence.

## T0 — SMod dimension formula audit (paper)

Setup per t07 §4 (lines 162–173): finite module `M = J[2]` (or the
`mu_2`-module over `K_t` via Schaefer/restriction of scalars), two
local-condition decorations `W, W'` differing only at `S ∪ {2}`,
strict at `2` (`sigma = 0`) on one side, relaxed at `S` on the other.
Write `s_c` for the landed computed Selmer dimension, `Q =
Sel_true / Sel_c` for the missing class-group directions, so
`s_true = s_c + dim Q`. A Greenberg–Wiles-type formula has the shape

```
dim Sel_W(M) - dim Sel_{W^perp}(M^vee) = C_local
```

with `C_local` built from local dimensions and `H^0` terms — the only
part computable from landed exports (kerDimUpper, sigma rank, ambient
dim, `|S|`; t07:205–209). The kill does not depend on the value of
`C_local`, only on where `dim Q` sits. Case split on the decoration:

- **W standard (targets `dim Q` directly).** LHS first term is
  `s_true = s_c + dim Q`. The complementary dual condition is the
  standard dual Selmer condition, whose dimension is the same unknown
  `s_true = s_c + dim Q` (self-duality of `J[2]`). `dim Q` appears
  both sides, coefficient 1, and cancels: the formula reduces to a
  consistency check `0 = C_local`-shaped identity among landed/local
  quantities. It bounds nothing.
- **W relaxed at `S` on the dual side (t07's proposal).** Relaxing
  the `S`-primes admits exactly the `S`-ramified/class-group
  directions; t07 itself identifies this dual side as "`S`-unit /
  class-group data of `K_t`" (t07:182–184). The dimension jump over
  the standard dual Selmer group is therefore the dual copy of the
  missing directions: dual side `= s_c + dim Q + (local jump at 2)`.
  Again `dim Q`, coefficient 1, both sides; cancels.
- **W strict at `2` (targets `dim ker sigma_true`).** First term is
  `dim ker sigma_true = kerDim_c + dim(Q ∩ ker sigma)`: the unknown
  is the part of `Q` invisible to `sigma`. The complementary dual is
  relaxed at `2`, standard elsewhere, hence contains the full dual
  true Selmer group: dual side `= s_c + dim Q + jump_2`, where
  `jump_2` (the relaxation jump at the dyadic place) is not a landed
  export — it is determined by the dual localisation image, i.e. by
  `sigma` on the very directions `Q` we do not have. The formula then
  relates `dim(Q ∩ ker sigma) - dim Q = -dim sigma(Q)` to
  `C_local + jump_2`: at best a statement about the `sigma`-image of
  `Q`, with the unknown `jump_2` on the other side. Bounding
  `jump_2` by the ambient local dimension at `2` recovers only the
  trivial sigma-image bound already in the landed sigma rank. The
  cond1-relevant part, `Q ∩ ker sigma`, is precisely what cancels /
  stays invisible. No bound on `dim Q`, none on
  `dim ker sigma_true`.

Conclusion T0: the formula restates `dim Q`, it does not bound it
(t07:209–211 kill clause, triggered). This is a coefficient/
bookkeeping kill and needs no external theorem. Upgrading it to a
theorem-cited statement, or any revival attempt, would need the
exact Morgan–Smith duality statement, which is not in-tree:

`BLOCKED fetch-needed: Morgan–Smith, arXiv:2103.08530 — SMod
Cassels–Tate pairing CTP_E definition, Greenberg–Wiles dimension
formula for Sel_W vs Sel_{W^perp}, and §6.1 identification with the
classical Sha pairing; plus Morgan–Smith field-change companion,
Res. Number Theory 10:61 (2024), class-group pairing statement`
(citations as leads from t07:126–134). Fetching is a separate
parent-authorised slot; it is not needed for this kill and must not
be staffed to re-litigate it without a decoration whose dual side is
shown computable from exports first.

## T1 — C13 modified-condition matrix, forced-zero check (paper)

Landed inputs, quoted from the row/t07: C13 `s = 2`, `kerDim = 2`,
`cond1 = 1` (P11 row; t07:212–215). No CAS run; hand linear algebra
only.

- **Classical CT at C13 is forced zero.** Basis `{d0, x}`, `d0` in the
  radical (global point), pairing alternating, so the `2×2` matrix is
  `[[0,0],[0,0]]` (t07:43–46; `immunity_4c_cassels_tate.md` §4,
  "Vacuity at the prototype"). A zero reading there is forced and
  must never be quoted as a satisfied constraint.
- **Modified-condition pairing is not forced zero by that argument.**
  It pairs `Sel_W` with `Sel_{W'}^vee`, two different groups; the
  matrix is rectangular, not alternating, and while the `d0` row is
  expected zero (`d0` in the image of `Sel M`, and Morgan–Smith
  kernels are exactly those images, t07:128–130 — lead, unaudited),
  an `x`-row entry is not excluded on paper. Claiming clause 2
  literally would be a false kill; not claimed.
- **But the entries are not computable from exported Gram/coords.**
  Exports give representatives `alpha, beta ∈ K*/K*^2`; the naive
  pairwise Hilbert product over all places is `1` by reciprocity
  (t07:27–29). A nonzero modified entry requires choosing local
  lifts/trivialisations at `S ∪ {2}`: local divisors `D_{j,v}`,
  Mumford `u_{j,v}`, `theta_{j,v}` with `w_{j,v} = theta_{j,v}^2`,
  combination vectors `e_{j,v}` — and "combination vectors `e_{j,v}`
  are not in current exports", `theta ∉ K` in general so `nfhilbert`
  does not typecheck on it (t07:29–35). That is t07's second T1 kill
  clause verbatim (t07:216–218: "entries need `theta_{j,v}` local
  square roots (then it is classical CT feasibility, §1.4, parked)"),
  and §1.4 records that feasibility frontier as elliptic/genus-2
  only, no Magma licence (t07:47–51). Triggered.
- **Consistency with `kerDim = 2`, `cond1 = 1` proves nothing about
  `Q`.** At C13 the strict-at-2 side already contains all of `Sel_c`
  (`kerDim = s = 2`), and any matrix built from `Sel_c` exports has
  the `Q` directions absent by construction; agreement with the known
  values is a check on the computed subspace only, exactly the
  exportability gap flagged in `immunity_4c_cassels_tate.md` §4.

Calibration expectations (T2, not run here, no CAS): C7 end-to-end
classical matrix must be `[0]`; t8 (`s = 3`, certified) matrix zero
diagonal, `d0` row zero, even rank `rho ∈ {0,2}` deciding `r = 3`
vs `r = 1` modulo CT2 (t07:92–96, 220–226). These price a possible
future calibration slot only; they are not Batch P results and a
pass there would still pay zero delta.

## Disposition

- Do not staff: SMod/T3 (t18 modified pairing, t07:227–231 — gated on
  T0+T1 pass, both killed), classical CT at t17–19, CT-as-immunity
  (4c, already dead), any `rho`-raises-`B` BDDF rescue (§2 arithmetic).
- Survives, unstaffed: at most one classical-CT calibration slot
  (C7 `[0]`, then t8 `rho ∈ {0,2}`) if a rank target is ever needed
  where a true basis exists; generic alternating-`F2` rank checker
  (t07 T4) only if that slot produces a matrix.
- Revival condition (exhaustive): a named decoration `W/W'` whose
  dual Selmer dimension is computed/bounded from landed exports
  without `Sel_true` basis, `theta_{j,v}`, or class-group input —
  i.e. a dual side that is demonstrably not `Q` in disguise, shown
  on paper before any slot is spent. Absent that, this row stays
  killed and must not be re-proposed under the Cassels–Tate name.
- Jason decisions: none taken, none owed by this row. R6/R4/caps
  untouched.

RESULT batchP_P11=0 verdict=KILL delta_paid=0

Friction footer: the P11 row's kill criterion abbreviates t07's T1
kill to "forced zero on C13" and drops t07's second clause (entries
need `theta_{j,v}`); taken literally, clause 2 is false for the
modified pairing (rectangular, not alternating), so a careless agent
either claims a false kill or reports T1 alive — rule: queue rows
quote kill criteria in full, including every disjunct, or point to
the exact theory-file lines as the criterion. The exact Morgan–Smith
dimension formula is not in-tree, so T0 is a coefficient-bookkeeping
kill from t07 §4's own definitions plus a named BLOCKED fetch-needed
for theorem-grade citation — rule: state which part of a kill is
in-tree bookkeeping vs external theorem, so a fetch slot is never
spent re-deciding a kill that bookkeeping already settled.
Memory-tight respected: queue + t07 + P00 reads, two bounded greps/
seds, one write; no git/Lean/heavy/GHA/download/CAS.
