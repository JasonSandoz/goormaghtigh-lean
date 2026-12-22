# lane123-9 delta consumption — t14 S-witness wiring (dispatch-ready, not dispatched)

**Verdict: H2 OPEN, closes=0, delta_paid=t9 only — does NOT move.
Next slice = t14, but the wiring gap is structural: every
remaining slice (t12/t14/t15/t16) has incl-S load-bearing margin,
and the Lean checker/linkage had no witness kind for S ideals, so
no cert literal at those slices could ever pass checkBDDFMargin.
This lane adds that kind + linkage field + t14 bridge, exact-priced.
hC at t14 is NOT discharged: exact prefix for margin>0 is
170496/220153 aggregated entries, so a literal cert + kernel
decide is infeasible (t10 subset was 790). No commit/push/dispatch
per brief; artefact is dispatch-ready for parent.**

## Slice choice (justify)
- t10: lane2 hC redispatch pending — not duplicated.
- t11/C13: lane3 chunked — not duplicated. Both excl-S positive.
- t12 (+2.183851 incl-S_lb), t15 (+2.4883 incl-S), t16
  (+2.216737 incl-all-S): alpha records artifact-only/partial
  in-repo (lane118 alpha caveat).
- t14 (+2.1440 incl-S, excl-S -0.8646 all-m plateau): alpha
  records in-repo, 32 banked shards, 348145 records; plateau
  A=B_taper=32.5 = C13 shape (M=195,h=1/2,H=65); S ideals
  enumerated (swarm120). Most-ready. n=27,B=5,d=64,ker=6.

## Exact checker (drafts/lane123_9_deltaconsume.py/.log, EXIT:0)
Fraction replication of Lean checker arithmetic (m=1 terms,
logNat 8-term bounds, fStep endpoint-min, FP 2^20, corrected
ceiling), 163s:
- records=348145 entries=220153 dupes=0 pmax=4999961, p∉S_fin.
- ceiling=46.009186 (cert shape; scorer continuous 45.9673),
  C_fp=48244128, logDK_num=128387871 exact ≥ logNatUpper(|disc|,12).
- W_fp principal=46920558 (44.746931); S witnesses m=1:
  Q=3:1151178, 9:919103, 729x4:148034, 487x2:104223,
  237169:202; S_fp=2322740 (2.215137; all-m W_S=3.008575,
  m≥2 loss 0.793438 — m≥2 entries would violate linkage w5
  disjointness as stated; weakening is a main decision).
- **Full FP margin +0.952883 (scaled 999170); excl-S -1.262255.**
  Margin>1 unreachable even full. Prefix margin>0: 170496
  entries, p≤3792809. Mutations: drop-S rejected, ceiling+2
  rejected, S-mult-collapse NOT rejected (margin still +0.80 —
  recorded, not hidden).
- Alpha not re-verified here (banked verifier PASS; swarm120
  caveat shards1-31 per-shard W lines not banked).

## Lean artefact (drafts/lane123_9_deltaconsume.lean, 2858L,
sha256 c9a7e56e…, sorry/native_decide grep 0)
Base lane122_poitou_fix.lean verbatim (its 2 direction fixes
still slot-unverified — lane2) + 4 asserted transforms:
1. `WitnessKind.sIdeal` constructor (norm Q=w.p, alphaNorm=Q).
2. `checkWitnessValid` sIdeal clause `alphaNorm = p`.
3. `WitnessData` gains `Sfin` parameter + `sIdeal_id` field
   (∃ p∈Sfin, f≥1, absNorm 𝔭 = p^f = w.p) — checker alone does
   not pin S membership; discharge owed step 11.
4. Linkage `witnessData` type updated.
Appended `Lane123DeltaT14`: sWitnessesT14 (5 entries, validity
`by decide`), certT14WithS (principal list parameter — no literal
emitted, see prefix size), delta_le_5_of_linkage_t14 +
budget_t14 (hC hypothesis, ker 6), 2× #print axioms.
Minimal disjoint Lean edit = transforms 1-4 above, in this file
only; canonical PoitouBDDFCert/PoitouLinkage untouched — applying
sIdeal there is a main decision (it changes WitnessData arity).

## Dispatch-ready (parent, after commit)
gh workflow run heavy-slot.yml --ref
Goormaghtigh.goormaghtigh_conjecture.R1.H2 kind=lean
target=drafts/lane123_9_deltaconsume.lean inner7200 timeout180.
Acceptance: slot.log RESULT+EXIT:0, all #print axioms standard
[propext,Classical.choice,Quot.sound], no sorryAx. Note this also
slot-verifies lane122's 2 direction fixes if lane2 hasn't landed.
Even PASS: delta_paid=0 (hC t14 + linkage fields + gamma/arch/
m1 owed; t14 hC needs a non-literal route — chunked slots
~170496/790≈216 t10-sized chunks, or FP-sum certificate with
per-entry floor proofs; priced here, not built).

RESULT lane123_9_deltaconsume slice=t14 checker_EXIT=0 records=348145 entries=220153 ceiling=46.009186 C_fp=48244128 W_fp_principal=46920558 S_fp=2322740 fp_margin=+0.952883 excl_S_fp_margin=-1.262255 prefix_gt0_entries=170496 lean=drafts/lane123_9_deltaconsume.lean lean_checked=0 dispatched=0 committed=0 delta_paid=0 poitou_owed=1 grh=1 closes=0
EXIT:0

## Friction footer
- Trouble: brief "wire next slice" implied a cert literal like
  t10/t11/C13; incl-S slices cannot pass at all without an
  S-witness kind, and t14's thin margin makes the literal
  170496 entries. Rule: price prefix size + S-inclusion before
  promising a cert slot; margin>0 ≠ subset-feasible.
- Trouble: cert-shape margin (+0.952883) ≠ banked scorer margin
  (+2.1440): m=1-only S loss 0.793, principal m=1/step loss,
  ceiling 46.009 vs 45.967. Rule: quote cert-shape margin
  separately from plateau margin at emission (lane118 warned).
- What worked: exact Fraction checker over 220k entries in 163s;
  asserted-transform diff vs lane122 base is 4 hunks + append.
