# H2 estimate re-judge 30 — 2026-12-20 (swarm68 1/10)

Scope: this file only. No Lean, no git, no CAS run for this
note; nothing committed/pushed/submitted. **Judgement
estimate, not a result.** H2 remains **open**. Prior:
`drafts/estimate_rejudge29_20261220.md` at **~82%
unconditional (74–88%) / ~56% LTS-submittable (48–61%)**,
scored ~82.5/~55.75. That 82/56 is a **ceiling to score
honestly against**, not a floor to defend: it predates the
R1 kills and the immunity audits, and nothing below
re-earns it.

## New since rejudge29

1. **R1 killed on all three prongs.**
   - `drafts/c13_shafarevich_c2_lit.md`: no literature
     theorem proves Shafarevich c ≥ 2 at C13, and none
     proves c ≥ 1 either; exact bound r − d ≤ 13, no
     harvestable correction term. c ≥ 2 is Minkowski-rank
     λ ≥ 2 content with heuristics predicting λ = 0.
     G_S local-term formulas and Hajir–Maire splitting
     (which *adds* |T|) are group substitutions, not
     refinements. Pre-registered reading stands: c = 1
     is a kill, not half a shave (d = 9 survives GS,
     81 < 84; does not stack with Route A s = 0 at every
     t, both parities). Even a hypothetical c ≥ 2 would
     give δ_class ≤ 8 only conditional on unproved
     2-tower finiteness, rank-bound leaf only.
   - `drafts/finiteness_thresholds_odlyzko.md`: best
     unconditional threshold ≈ 23.0–23.7 vs root
     discriminants 63.48–171.25 at all 11 GRH-conditional
     fields; even the GRH-conditional threshold
     ≈ 46.7–49.1 is below every rd_K. No cited threshold
     de-conditions GS anywhere; every GS number keeps
     "conditional on unproved 2-tower finiteness" in the
     same sentence. Finiteness alone would close nothing
     anyway — no landed shave exists for it to
     de-condition.
   - `drafts/hecke_kash_proofmode.md`: Hecke.jl
     `GRH=false` and KASH proof mode are genuinely
     unconditional for the *whole* class group, but
     neither documents a 2-part-only proof mode; the
     mechanism is the same Minkowski-bound generation
     check PARI certify dies on, with a worse constant
     and no stage evidence. The undocumented
     `ray_class_group(..., n_quo=2)` loophole has no GRH
     keyword and is a source-reading research question,
     not a feature. Do not install either system for
     this purpose.
   Net: the front of the δ_class queue in rejudge29 §4
   cap 1 — R1 literature pack — is gone, not merely
   delayed. δ_class remains unbounded at all eleven
   GRH-conditional curves; δ_unit^hi = 0 stands, so the
   per-field rank close is still exactly δ_class^hi ≤ B,
   B = 2 at t9/t12, zero headroom beyond B.
2. **Immunity dead: immunity ⟺ δ_class = 0.**
   `drafts/immunity_4a_audit.md` (swarm67 1/10): under
   exactly the assumptions the immunity statement itself
   needs (Sel_c ↪ Sel_true, σ_true restricting to σ_c,
   δ_unit^hi = 0, exported S/M fixed, B2a row
   identification), Poitou–Tate/reciprocity plus the
   square-matrix dimension identity force ψ = 0 and
   q = dim ker ψ = dim Cl_S(K)[2] = δ_class. Every
   missing class direction lifts to a true Selmer
   direction whose local profile already occurs among
   computed directions; if q > 0 then (I1) fails. Hence,
   modulo those same labelled identifications,
   **immunity (I1)+(I2) ⟺ q = 0 ⟺ δ_class = 0**. There
   is no weakening to collect; 4a's "strictly weaker than
   δ_class = 0" is false in this setup, and no finite
   check on exported data proves q = 0 without proving
   δ_class = 0. Caveats do not rescue it: if B1/B2a
   identifications fail, 4a is still dead as stated and
   immunity must be restated before any mechanism is
   staffed; [269]/iso debts scope the conclusion to the
   exported S/M at those curves. Either branch kills 4a.
   Corollaries already on record:
   - `drafts/immunity_4b_c13_profile.md`: the C13 profile
     kill test passes on exported S_fin (dim P = 2 = s,
     projection exactly im σ_c) — but 4a inverts that
     reading: dim P = s with clean projection is the
     generic outcome whether q = 0 or q > 0, and
     distinguishes nothing. At best 4b is cond2-immunity
     (I2) modulo the undecided [269] datum h and labelled
     inputs; it does not prove (I1) at all, and (I1) is
     exactly what 4a shows fails when δ_class > 0. A
     clean h therefore earns no de-conditioning credit.
   - `drafts/immunity_4c_cassels_tate.md`: Cassels–Tate
     killed in both directions — wrong quotient, explicit
     countermodels with identical CT data realising I1
     failure, I2 failure, and immunity, and circularity
     (CT on Sel_true needs the missing representatives;
     at C13/t10 it is identically zero for trivial
     reasons). CT/ρ/parity must never appear in an
     immunity claim sentence.
   Net: R3, the σ-route bypass of δ_class, is removed
   from the queue. σ/Stoll de-conditioning now needs
   δ = 0 total (δ_class = 0 with δ_unit^hi = 0), full
   stop — there is no labelled-immunity middle state to
   ship behind, and a `SigmaImmunity`-style field would
   be δ_class = 0 under a weaker-sounding name.
3. **Prep landed, nothing checked.** φ split static audit
   + M1–M6 mutation card, t16 Slot V launch card, t8
   disposition prep2: all design/prep, zero new checked
   bytes, no t8 promotion, no Slot V RESULT. Priced +0/0
   by the standing precedent (rejudge29 §2/§3): menus,
   cards, and unrun edits contain downside, they do not
   earn points.

No δ_class bound landed; no GRH label moves; no new
RESULT of any kind since rejudge29. Items 1–2 are paper
kills of named routes; item 3 is prep.

## Headline (judgement)

- **~81% unconditional** (range 72–87%), scored ~81.25 —
  **−1.25 scored** on rejudge29, below the 82 ceiling.
- **~55% LTS-submittable** (range 46–60%), scored ~55.0 —
  **−0.75 scored**, below the 56 ceiling.

Breakdown: R1 arithmetic fails on all prongs
**−0.5/−0.25** (rejudge29 §5 pre-registered clause, at
its stated price; LTS at half by the GRH-critical-path
split — R1 was rank-leaf-only and finiteness-conditional
even in success); immunity ⟺ δ_class = 0, R3 escape
removed **−0.75/−0.5** (see §2 — no pre-registered down
price existed, because rejudge29 carried immunity as an
unpriced escape hatch; that omission is corrected here,
not compounded); prep sheets **+0/0**. Range tops drop
88→87 / 61→60: two named upside paths (C13 c ≥ 2,
immunity-as-weakening) no longer exist in any future
being priced, so the best case itself is worse, not just
the centre. Low ends drop 74→72 / 48→46: the δ_class
queue is now R2 coord-0 contingency + Jason-gated certify
behind a measured cliff + R5 expected kills + R6 labelled
fallback, with no literature pack and no immunity theory
in front of it. Scored ledger vs the rejudge12 baseline
(82.5/55.0) is now −1.25/0.0: unconditional is below
baseline for the first time in this ledger, and the LTS
packaging gains since rejudge12 are fully given back.
Saying "unchanged at 82/56" would be defending a ceiling
that predates both kills.

## 1. R1 death: −0.5/−0.25, at the pre-registered price

Rejudge29 §5: "R1 arithmetic fails (c < 2 after
correction terms) −~0.5 (last named C13 mechanism gone;
queue becomes contingency + gated certify + fallback)."
That is exactly the world now, in stronger form: not
"c < 2 after correction terms" but "no correction term
exists in the literature, c ≥ 1 also unproved, finiteness
thresholds short by factors 2.67–7.45 unconditional and
1.29–3.67 even under GRH, and no 2-part proof mode in
either alternative system." Pay the −0.5 at par; the
extra strength is taken in the range tops, not stacked
as a second charge — overlapping down-clauses never
stack, and the three prongs are one route (R1) dying
three ways, not three routes.

Not more: R1 success was always C13-only, rank-leaf-only,
and finiteness-conditional in the same sentence, with σ
untouched; its death removes a conditional partial
close, not a de-conditioning. Certified fields
(C7/t6/t8, δ = 0 by certify) are untouched. No
δ_class^hi > B has been proved anywhere; what died is
the cheapest named witness route, again — the pattern
(Route A, then R1) is itself information about how the
remaining queue should be discounted, and §2 prices the
second instance of it.

## 2. Immunity death: −0.75/−0.5, the unpriced escape repriced

Rejudge29 carried R3 immunity as "+0, already the σ-route
requirement, re-ranking does not advance it" and armed
+~0.5 if discharged at any field — with no down clause,
because immunity had never been scoped enough to kill.
Scoping (`drafts/immunity_scoping.md`) plus the 4a/4b/4c
audits now show the discharge predicate was equivalent
to δ_class = 0 all along. The +0.5 clause is therefore
deleted, not merely untriggered: it priced a weakening
that does not exist.

Why −0.75, larger than R1's −0.5: R1 was one field, one
leaf, conditional. Immunity was the only named route
that de-conditioned the σ/Stoll leaf at *every* consumer
curve (C13, C19, t10, t11, t12, t14) without δ_class = 0,
and its value was highest exactly where the rank route
is deadest (t12 B = 2). Its death collapses two
requirements into one: rank leaf needs δ_class^hi ≤ B,
σ leaf needs δ_class = 0, and the second now strictly
dominates — any future δ_class work that lands
0 < δ_class^hi ≤ B closes rank leaves while leaving
every σ row GRH-conditional. That coupling is the real
loss, and it is why LTS takes −0.5 here against −0.25
for R1: LTS-submittable form is precisely where a
labelled immunity field might have shipped, and that
option is gone.

Why not more: immunity was never staffed per-curve, no
argument was on record at any curve, t9 was already
immunity-impossible and t15–t18 premature — the priced
mass was an escape hatch, not a programme. And the kill
is clarifying in one direction that partially offsets:
δ_class = 0 is now unambiguously *the* target, the 4b
h-datum and CT slots should not be staffed, and effort
concentrates on coord-0/certify/δ_class = 0 outright
instead of a three-mechanism immunity queue. Clarity
contains the downside (range lows fall 2, not more); it
does not earn points.

## 3. What the δ_class queue actually is now

After Route A (s = 0, every t, both parities), R1 (all
prongs), and R3 (immunity ⟺ δ_class = 0), the surviving
named routes to GRH removal are: R2 Slot V coord-0
contingency (needs ker V unexpectedly large; no current
datum suggests it; Slot V S-unit identification still
owed per field); R4 certify, Jason-gated, measured cliff
(full certify success ≤ log10|d_K| 25.9 at t8, t9
EXIT:124 already, no silent cap extension, Hecke/KASH
offer no cheaper cliff); R5 re-derivation candidates
(expected outcome recorded kills); R6 labelled
GRH-conditional fallback (Jason decision, downside tail
made explicit). Every GS-derived number remains
conditional on unproved 2-tower finiteness in the same
sentence, and now additionally: GS can at best bound
δ_class, which after §2 closes rank leaves only — a GS
shave, even a perfect one short of δ_class = 0, does
not de-condition any σ row. Sheets quoting GS or
profile/CT data as σ evidence are ceiling-drop offences,
not results.

## 4. Caps (why not higher), binding order

1. **δ_class unbounded everywhere; Route A, R1, and
   immunity all dead.** Sole GRH defect, now with a
   single dominating target (δ_class = 0 for σ,
   δ_class^hi ≤ B for rank). Queue is contingency +
   gated certify + expected kills + fallback; B = 2 at
   t9/t12; still no δ_class RESULT anywhere. This cap
   forbids returning to 82 until something in §5 pays.
2. **φ transcription unchecked.** Split edit + static
   audit + mutation card landed, zero checked bytes;
   serialized check + axioms + binding mutations +
   measured peak owed before any φ credit re-arms.
3. **t9 rescue execution.** Unchanged (paircheck owed;
   cond1 = 0 defect stands, t9 accounting flag stands;
   t9 also immunity-impossible, now moot — immunity is
   impossible everywhere short of δ_class = 0).
4. **Cond2 rollout + t15 fork.** Unchanged; fork still
   Jason's decision (worst-reps diag vs full N, cap
   2700–3600 s).
5. **Cond1 hazard (t16/t17 iso).** Unchanged — t16 has
   lost both its (1,1) δ upside (Route A) and any
   immunity rescue; a cond1 failure there lands on a
   field with no remaining named rescue path.
6. **Theory + Coleman + LTS packaging.** Still caps LTS
   hardest, and B1/B2a now carries extra weight: the
   immunity ⟺ δ_class = 0 equivalence itself is modulo
   B1/B2a, so B1/B2a failure restates the σ problem
   rather than reopening immunity. B1/B2/C1/C2 + S1*,
   t8 promotion owed (+0.25/+0.25 armed), C19 ortho
   re-export owed.

## 5. Next estimate moves (pre-registered)

Up: R2 coord-0 witness exhibited at any field (ker V
large + Legendre −1 at odd 𝔭 ∈ S_K) **+~0.5**, each
further curve δ_class^hi ≤ B +~0.25 (rank leaf only —
quote it that way); δ_class = 0 outright at any
GRH-conditional curve (certify-class, Jason-approved
caps) **+~0.75** — now the only σ de-conditioning
predicate, priced up from rejudge29's split because it
collects the deleted immunity clause's mass; φ split
file Lean EXIT:0 + axioms clean + binding mutations
rejected, peak measured <2 GiB **+0.5/+0.5**; t8
promotion **+0.25/+0.25**; t15 fork resolved + diag
verifier ok=1 (+~0.5); B1/B2/C1/C2 any one discharged;
t9 D1 hit (+~2–3). Deleted clauses, do not re-arm under
new names without new mathematics: R1 c ≥ 2 refund
+~0.5 (literature route dead; a *proved* λ ≥ 2 at C13
would be a new theorem and reprices from scratch, still
finiteness-conditional, rank-only); R3 immunity
discharged +~0.5 (predicate ≡ δ_class = 0, collected
above); 4b h-datum clean (cond2-profile only, (I1)
untouched, +0); CT/ρ data of any shape as σ evidence
(+0, permanently).
Down: Slot V ker V small at C13/C19/t16/t15, coord-0
contingency empty everywhere staffed **−~0.25** (queue
then certify-or-fallback only); second φ OOM after split
/ deg-17 row alone >2 GiB −~0.5; δ_class^hi > B proved
at t9/t12 −~1 each (δ_class > 0 proved anywhere also
kills that curve's σ de-conditioning outright — price
the σ half in the same move, do not discover it later);
t15 EXIT:4 at raised N −~0.75; t16/t17 cond1=0 −~2–3
each; certify at Jason-approved raised caps still
EXIT:124 at the smallest expired field −~0.5 (cliff
confirmed as wall, R4 mass collapses to R6); R6 fallback
invoked (GRH-conditional ship) — unconditional headline
falls to the conditional claim's own discount, rejudge
from scratch, do not patch; ceiling-drop (GS number
without finiteness hypothesis, c = 1 quoted as half a
shave, Hecke loophole quoted as 2-part proof, profile/CT
quoted as immunity, immunity quoted as weaker than
δ_class = 0, φ prep quoted as checked) corrected only
after propagation −~0.25 LTS. Not moves: further
design/launch-card/mutation-card sheets alone; docs
fold-in; gate PASS snapshots; unrun edits; script-bug
retries landing the pre-registered shape; kill sheets
for routes already priced dead here.

## Friction footer

- Trouble: rejudge29 armed +~0.5 for "R3 immunity
  discharged" with no down clause, because immunity was
  an unscoped escape hatch — the ledger was long an
  option that turned out to be δ_class = 0 in disguise,
  and the correction had to be priced ad hoc here
  (−0.75/−0.5, guessed). Rule: any named escape route
  carried in the estimate gets a kill price at the time
  it is first carried, even if the price is "unscoped,
  kill = −0.5±0.25"; an up-clause with no down-clause is
  a defect in the rejudge sheet, flagged in its own
  footer.
- Trouble: the 4b sheet's "kill test PASSES" headline
  and the 4a sheet's inversion of that reading landed in
  the same swarm; quoting either without the other
  misprices immunity in opposite directions. Rule:
  immunity is quoted only as "⟺ δ_class = 0 modulo
  B1/B2a (4a/4c dead, 4b profile generic, (I1)
  untouched)"; a bare "4b passes" or "immunity alive"
  in a brief is a defect-stop for the brief. Same shape
  for R1: quoted only as killed on all three prongs,
  c = 1 never as half a shave.
- Kept/working: pre-registered clauses adjudicated
  cleanly again (R1 −0.5 paid at par on the kill, φ
  +0.5/+0.5 correctly not triggered by audit/card
  sheets, prep priced +0 without argument); the
  alternatives sheet's R-numbering made "R1 dead, R3
  dead, queue is R2+R4+R5+R6" statable in one line.
- Guessed: immunity kill price −0.75/−0.5 (no
  pre-registered number; anchored on R1 −0.5 for one
  field/one leaf vs immunity all consumers/σ leaf,
  discounted for never-staffed); range-top drops
  88→87/61→60; δ_class = 0 up-price raised to +~0.75
  to collect the deleted immunity clause.
- Rule: kept from rejudge3–29 — prior number + counted
  scope + pre-registered triggers up front, ceilings
  in-sentence, price the predicate not the token,
  overlapping down-clauses never stack, emitted ≠
  checked ≠ submittable, menus/cards/unrun edits earn
  +0. New: when a route death *couples* two previously
  separate requirements (rank ≤ B and σ immunity →
  δ_class = 0 dominates both), price the coupling, not
  just the route; and delete the dead route's up-clause
  in the same sheet that pays its down-clause, so the
  ledger never carries both.
