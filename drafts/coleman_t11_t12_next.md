# Coleman bypass for halving-blocked t11/t12 — pricing (swarm27 10/10)

Date: 2026-12-20. Scope: this file only. No Lean, no git, no
heavy CAS run by author; nothing committed/pushed/submitted.
Sources: `drafts/status_2217.md` (live sheet),
`drafts/coleman_assembly_next.md` §0–1,
`drafts/t11_conditioning_diagnosis.md`,
`drafts/t12_diag_reprice2.md`,
`drafts/coleman_true_ann_plan.md` §§1–2,
`drafts/mw_generators_rank_gt1.md`,
`drafts/coleman_promotion_next.md` (t8 template),
`drafts/coleman_t8_p3_export_20261220.log`,
`drafts/coleman_export_contract.md` (schema `coleman_d0/v2`).

**Verdict: bank the Coleman row half for both curves now — it is
cheap and it is the only part of a "bypass" that is priced — but
do not sell it as a bypass. A Stage-1 D0 row plus no cond2 closes
nothing: membership (true-Ann-on-slice) is exactly what halving
was buying, and every replacement for it is either unpriceable
research (Route B generator search: 3 extra independent classes
at t11, 6 at t12, no Magma, designs unexecuted) or a theory audit
with no computation on record (parity/CT rank sharpening). The
cheapest real unblock remains fixing halving itself
(verify-without-Cantor-doubling, diagnosis §4.1) for t11, and a
measured diag for t12 once its anchor exists. Coleman exports
de-risk the gate half in parallel; they do not jump the
membership queue, and neither curve's GRH label moves.**

Labels travelling with every number below, same sentence:
t11/t12 both **GRH-conditional** (certify EXIT:124 @900s each on
record, certifyMode=0); t11 cond1=1 at s=kerDim=4, threshold 8,
slack 4, isoUsed=0, verifier PASS, cond2 **blocked** (diag
EXIT:4 at N=2100 and N=4200, hidden loss ≥4194 saturated at
rep32/depth1, STOP no ladder — precision exhaustion, never a
cond2 failure, no cond2 claim); t12 cond1=1 at s=kerDim=7,
threshold 9, slack 2, isoUsed=0, verifier PASS (0/3), cond2
**unattempted** (diag deferred, N=5000 void per
`t12_diag_reprice2.md` Gate 0(iii) — t12 is anchor-blocked, not
conditioning-blocked; it may be benign). Stage-1 ≠ true-Ann
everywhere below; kernel_dim=2g−1 (D0-log) ≠ Selmer kerDim.

## 1. What a bypass would have to buy

Assembly per curve = Stage-1 D0 gate row + exact lift + Stoll
cond1/cond2 membership (Route A) + shape C2/C3 + Lean
instantiation (`coleman_assembly_next.md` §0). Halving supplies
only the cond2 third of membership. So "Coleman bypass" splits
into two purchases with wildly different prices:

- **Row half (priced, cheap):** Sage D0-log export, schema
  `coleman_d0/v2`, named gate row, validator `--strict`.
  t11: p=3, g=10, 2 known disks only (y≡0 mod 3 pair; slice
  y≡0 mod 12), α₀-unit or c_e Newton-polygon gate (never j0).
  t12: p=5, g=11, 2 known disks only (#C₁₂(F₅)=3, Exact-3
  shape — cheapest gate structure on Branch A), α₀-unit gate,
  no unknown disks, no c0 owed. Anchor cost: t8 (g=7, p=3)
  export elapsed=29.08s at prec=10/guard=15, EXIT:0, stable=1
  (`coleman_t8_p3_export_20261220.log`). Genus +3/+4 and a
  prec/guard rerun do not change the order of magnitude;
  budget one serialized CAS slot per curve, cap 900s
  (judgement cap, ~30× the t8 anchor; expiry = record +
  reprice, never silent extension). Real cost is exporter
  generalisation, not CAS: the landed exporter
  (`coleman_t8_export_fix.py`) is t=8-hardcoded. t11 p3 is a
  parametrisation of the t8 template (same disk shape, same
  gate, same validator family) — one light code sheet +
  self-test, then the slot. t12 p5 additionally needs the p5
  disk table/validator shape (t6 p5 spec in flight is the
  template; t12 is its degenerate 2-known-disk case) — price
  t12's sheet after t6/t5 p5 shape lands, or accept writing
  the p5 validator twice. Order: **t11 export first, t12
  export second**, despite t12's cheaper gate geometry,
  because t11 reuses a landed template and t12 does not yet.
- **Membership half (unpriced):** everything in §2. No Coleman
  export, at any precision, substitutes for it: a D0-orthogonal
  row annihilates log D0 only, and dim Ann = g − rank with
  rank ∈ [1, s] (t11: dim Ann ≥ 6; t12: ≥ 4) — dimension
  counting never exhibits a true row, and a Selmer-basis "log
  matrix" at p=3/5 is meaningless (lift ambiguity is the whole
  log lattice since 2 is a unit; `mw_generators_rank_gt1.md`
  §2 — do not build it).

Gate-failure risk on the row half is low but unmeasured for
both curves (t8: alpha0_pass_rows=1 among kernel basis rows;
the named row is a combo, so what matters is whether the α₀
functional vanishes identically on the D0 kernel mod p — one
export settles it). Pre-registered routing if it does:
c_e polygon rows → subdisk refinement (mod 9/27 at p3 t11;
mod 25 at p5 t12) → backup prime (new bridge cost) → Route B.
Discovering this now, for ~a slot, is the entire value of
banking the row half early: a gate failure reprices §2 before
anyone funds it.

## 2. Membership replacements, priced

| route | t11 (s=4, g=10) | t12 (s=7, g=11) | price / risk |
|---|---|---|---|
| A. Fix halving (diagnosis §4.1 verify-without-doubling; §4.3 instrument first) | attacks measured bottleneck (+2196-bit Cantor amplifier); proof audit + driver change + toy/calib reruns + diag slot at repriced N | not needed yet — no diag attempted; d0-double-slope triage on first diag (survey §5: slope ≤~45 benign, 421 catastrophic) | **cheapest real unblock**; bounded, template-preserving; Jason/main decision to fund driver change |
| B. Route B finite-index (find s indep. classes ⇒ rank=s, Ann = log-matrix kernel) | 3 extra classes beyond D0 | 6 extra classes beyond D0 | **unpriceable**: Mumford-divisor sieve designs exist only for C13/C19, unexecuted; no Magma licence (MW generators/saturation pruned); search height unbounded a priori; t12 s=7 is the worst ratio on Branch A short of t18. Research project, not a slot. Staff only on a logged Route-A failure, per true-Ann plan §2 — a precision EXIT:4 is not that failure |
| C. Enlarged Γ Stoll | more allowed q classes, but q tree still needs the same halves — conditioning is in the computation, not the acceptance set | same | does not bypass the block; only useful if a future diag completes and cond2 *fails* (offending class logged). Price: zero now, do not staff |
| D. Parity / CT rank sharpening (r = s − ρ − dim Sha[2]∩Sha_div; CT ≡ 0 by reciprocity per true-Ann plan §2) | s=4: even if parity forced r ≤ 2, D0 alone still need not span; r=1 would be needed for the Stage-1 row to be true unaided | s=7: same, further away | theory audit first (what ρ is computable in PARI, what it bounds); no computation on record for either curve; do not price a slot until the audit names a bound that actually closes the gap. Last resort per plan |
| E. Larger-N halving | vetoed: hidden loss censored ≥4194, remaining-tree floor ≳7326, increments falsified twice; naming N prices a censor | N=5000 void; reprice formula keyed to t11 measured Lmax (`t12_diag_reprice2.md` §4) | Jason machine-commitment decision only; this sheet names no N for either curve |
| F. Quadratic Chabauty / p-adic heights | replaces bridge wholesale; NS rank presumably 1 ⇒ no dimension gain (r ≤ s ≤ g−2 already) | same | not a route to rows; do not staff unless A and B both fail |

Two cross-cutting non-bypasses, stated once: (i) **GRH does not
move** under any route above — Route B's rank=s consumes the
GRH-conditional Selmer upper bound, Route A's ambient is
GRH-conditional; GRH removal is the separate δ≤slack programme
(t11 slack 4, t12 slack 2, σ/cond2 route needs δ=0 or a
per-field argument). A Coleman row is an unconditional p-adic
computation whose *membership* is GRH-labelled; quote it that
way. (ii) **Shape C2/C3 and Lean instantiation are owed under
every route** (t8 promotion §4 shape mismatches — length-2g
ortho vs length-g log cert, two-row/rank shape — will recur at
t11/t12 verbatim); the bypass buys no relief there, which is
another reason t8 promotion lands first as template.

## 3. Recommended queue (main agent owns slots; one heavy CAS at a time)

1. **t8 promotion + Lean instantiation** (assembly §1.1) —
   unchanged, first; t11/t12 exports must not parallel-staff a
   second promotion shape before it lands.
2. **t11 Sage p3 D0 export** (light exporter-parametrisation
   sheet, then one CAS slot cap 900s, prec=10/guard=15,
   validator `--strict` + eyeball pins: basis_factor shape,
   branch/slice/gate_disks, #C₁₁(F₃) checksum, α₀/c_e gate
   recomputed from exported integers). Acceptance wording
   fixed in advance: "t11 Stage-1 D0 row, GRH-conditional
   membership owed, cond2 blocked EXIT:4 — closes nothing."
   This may run in a slot contested by cond2-done curves'
   exports (t10 p3 → t5 p5 → t6 p5) only if main judges gate
   de-risking worth more than a promotable row; default is
   behind them, since their rows can promote and t11's cannot
   yet.
3. **t11 halving decision** (diagnosis §5 menu): fund §4.3
   instrumented diagnosis or §4.1 proof audit, or explicitly
   defer t11 behind other curves. Coleman banking (step 2)
   does not substitute for this decision; it only ensures
   that when cond2 lands, promotion is template work.
4. **t12 Sage p5 D0 export** after p5 validator shape lands
   (t6/t5), same discipline, Exact-3 gate; **t12 halving diag**
   only via the mechanical reprice formula once t11 lands a
   measured Lmax (toy/calib at N=160 may proceed meanwhile
   under the prior sheet). If t12's d0 double slope comes back
   benign, t12 cond2 may land before t11's despite queue
   order — that is a measurement outcome, not a bypass.
5. **Route B / parity audit**: not staffed. Revisit only on
   (a) a completed diag whose cond2 genuinely fails, or
   (b) diagnosis §4.3 showing t11 conditioning is intrinsic
   and §4.1/4.2 cannot fix it — at which point Route B
   pricing starts from the banked Stage-1 row and the logged
   failure, for that curve only.

Bookkeeping on any landing: §0 table of
`coleman_assembly_next.md` + status sheet updated same turn,
sha256 + RESULT + validator log quoted with GRH labels,
nothing committed/pushed/submitted without Jason approval.

## Friction footer

- Slowed: "Coleman bypass" conflates two purchases — a ~30s-
  anchor Sage export and an unpriceable membership argument —
  and the cheap half's existence (t8 row landed) makes the
  pair sound like one slot; t12 also arrives labelled
  "halving-blocked" when it is only anchor-deferred, which
  would misprice it into Route B staffing it does not need.
- Guessed: 900s slot caps (30× t8 elapsed, judgement);
  exporter-parametrisation effort for t11 p3 (template reuse
  assumed, code not audited by author); α₀-functional
  non-vanishing on both D0 kernels (unmeasured until export);
  Route B search cost deliberately not guessed — no executed
  design exists to anchor it.
- Rule: any sheet proposing to bypass a blocked step must
  price the row half and the membership half separately, name
  which half the block actually sits in, and state what the
  cheap half closes on its own (here: nothing) — a bypass
  whose expensive half is "research, unbounded" is a deferral
  with extra steps, and should be queued as de-risking, not
  as an unblock.
