# Batch P P03 — Pham degree-12 genus-0 cover R audit (t25 M6)

Light/paper only, 2026-12-21. No git/Lean/heavy/GHA/download run; no
spectral computation. `delta_paid=0`, closes=0, GRH/certify labels
unchanged. Hexagon 2612.03209 is an unrefereed **lead**, not a fact.
Inputs read-only: `drafts/swarm97_theories_batch_p.md` P03 row,
`drafts/batchP_P00_comparator.md` template, `drafts/theories/t25.md`
Moonshot 6 (lines 183–210), and the prior in-tree audit trail
(`STATUS.md` 2612.03209 audit, `REFERENCES.md` preprint entry,
`drafts/d12_constants_transfer.md`, `plan.md` not-investing list).
The Pham source itself is not in-tree; where a sub-question needs it,
that is recorded BLOCKED below — but the kill is already decided by
in-tree evidence, so the row verdict is KILL, not BLOCKED.

## Verdict

Kill criterion, quoted verbatim from the P03 row:

> Kill if any needed hypothesis is missing in unformalised form —
> specifically if the missing item is the full spectral theorem.

**Verdict: KILL — criterion triggered on its specific clause.** The
missing item is exactly the full spectral theorem: Pham's even-`n≥16`
elimination is conditional on OpenAI Theorem 3.3 (variable-order
spectral / fiber-master inequality) plus Hotta local bounds, and
"Theorem 3.3 is not formalized; full formalization is not a feasible
single-file LTS route" (`STATUS.md`, 2612.03209 audit; same in
`REFERENCES.md`: "conditional on OpenAI Theorem 3.3 plus Hotta local
bounds, unrefereed"). What we have vendored/discharged is the cyclic
specialisation only (`hg : Global Shape.Local`, `Shape = square|hex`),
which provably cannot be re-pointed at Map R: no 12th-root/dihedral
`Shape` constructor, `Local` measures contact with `x = ±1` only, and
the slope shortfall at C13 is structural (~7×), not tuning
(`drafts/d12_constants_transfer.md` §0–§3). Per P00 Field 9, a
triggered kill clause decides the row; the BLOCKED sub-items below do
not soften it to BLOCKED, and no Batch Q/R staffing follows from P03.

## Hypothesis inventory (P00 Fields 1–3, adapted: paper theorem, no import artefact)

| # | Hypothesis Pham's elimination consumes | Status | Evidence pointer |
|---|---|---|---|
| H1 | OpenAI Theorem 3.3, variable-order spectral / fiber-master inequality for the degree-12 cover (sum over 12 roots of local gains ≤ height + overhead) | **missing-unformalised — the kill item** | `STATUS.md` audit; `d12_constants_transfer.md` §4 item 1: "This is Theorem 3.3 / EMW 3.5 content. Not in Mathlib, not in OAI closure, not derivable from `Global Shape.Local`" |
| H2 | Hotta local bounds: `p=2` (§4.5, `β2`), `p=3` (§4.4 zero-weight, `β3`, worst-case branch `3∤y` applies to us), good-prime defect bookkeeping at `p∣y`, `p∣(y−1)`, `p∣(3y+1)`, `p∣(2x+1)` | **missing in usable form** | `d12_constants_transfer.md` §0.3, §4 items 2–7: "None exists in the repo in that form"; items 1, 6, 7 are "the real content" |
| H3 | Cover R itself: degree 12, ramification `(1^6 6, 2^6, 12)`, `F(U) = 4Y(U^6−1) − X1 U^12`, `X1 = 4y^n`, `Y = 3y+1`, `X1 − Y = (y−1)(2x+1)^2` pairwise coprime, 2-full free fibre | paper-only (Pham source lines 288–297, 835–845 as quoted in-tree); not formalised in our tree | `d12_constants_transfer.md` §1; companion-repo "34 theorems zero sorry (v4.33.1), structural identities + conditional assembly" is a lead in `t25.md` Moonshot 6, artefact not in-tree: `BLOCKED fetch-needed: robertkohahimn/goormaghtigh-powerful-repunits at a named commit (statement files + axioms output)` — moot for the verdict, H1 already kills |
| H4 | Profile/constants: `(L,a,b)`, `λ`, `R*`, rate `s(n)`, master inequality and margin table (`n=26`: margin `+3.44767`, `C0 = 11.667`, `y ≤ 29`; `n=38`: `y ≤ 6`), `ε∞` archimedean bound, `y_min` branches | paper constants, unverified by us; not formalised | `d12_constants_transfer.md` §1 (Pham lines 253–281, 837–968 as quoted), §4 item 8; D12-variant constants `Y/R`, `C0_D12` additionally undefined/unstated in Pham (§1, K1/K2) |
| H5 | Case/parity reduction: even `n ≥ 16` eliminated, `m=3` reduced to `n ∈ {6,8,10,12,14}`; covers C13 (`y≤29`) and C19 (`y≤6`) on H1+H2 | conditional claim only; finite check of the resulting `y` bounds not run here (Batch Q/R territory, and pointless while H1 is missing) | `t25.md` Moonshot 6; `STATUS.md` audit; `d12_constants_transfer.md` §4 item 10 |
| H6 | Non-rationality/stability of the root set, `y_cov ∉ {0,1}` | elementary on paper, part of the unformalised leaf | `d12_constants_transfer.md` §4 item 9 |
| H7 | Independence from powerful-repunit machinery (t25 Q2: does cover R stand alone for `m=3`?) | **unresolved** | `BLOCKED fetch-needed: hexagonmath.org 2612.03209v1 LaTeX source (main.tex) + companion repo above`; in-tree excerpts do not settle it. Does not affect verdict: even a standalone cover still consumes H1 |

Answers to t25's three questions: (1) No — the spectral input is
stronger than the vendored OAI theorem; ours is the cyclic
degree-6/`hex` case, Pham needs variable-order Theorem 3.3 (H1).
(2) Unresolved, BLOCKED fetch-needed as H7. (3) No — our discharged
spectral slice does not imply his input at the needed parameters;
shape, slope, and local-estimate obstructions are each sufficient
(`d12_constants_transfer.md` §0).

## Ceiling / venue (P00 Field 10)

**BYPASS, in-repo only in the counterfactual; LTS 0.** If H1+H2 were
formalised and composed, even `n ≥ 16` elimination would bypass
t17/t18/C19 outright and delta_class there would be moot — the
cheapest potential t17–19 kill on the list, which is why it was
audited first. As it stands: in-repo ceiling realised = 0 (a
Map-R leaf assumed as a labelled hypothesis "moves the wall, doesn't
remove it", `d12_constants_transfer.md` §5); LTS ceiling = 0 direct,
full Theorem 3.3 formalisation explicitly "not feasible single-file"
(`STATUS.md`, `plan.md` not-investing list). `delta_paid` stays 0;
nothing here re-prices R6/R4/cap forks, which remain Jason decisions.

## Sign-off (P00 Field 11)

No field above was filled by reputation: every status is an in-tree
file pointer, a quoted Pham line range via the prior audit, or an
exact `BLOCKED fetch-needed` artefact. The two BLOCKED items (H3
companion repo, H7 source) are recorded for completeness only;
fetching them cannot revive the row while H1 stands, so no fetch is
requested.

RESULT batchP_P03=0 verdict=KILL delta_paid=0

Friction footer: this row was nearly a re-audit — the decisive
evidence (STATUS 2612.03209 audit + d12_constants_transfer §0–§4)
already existed in-tree from 2026-12-19, but neither t25 Moonshot 6
nor the Batch P P03 row pointed at it, so the "wild-card retest" read
as open when only the companion-repo lead was new. Rule: every
moonshot row must cite the prior in-tree audit of the same artefact
(or state "none") before dispatch; a retest brief names what evidence
is actually new. Memory-tight respected: queue + template + t25
section + three bounded greps/seds, one write; no
git/Lean/heavy/GHA/download.
