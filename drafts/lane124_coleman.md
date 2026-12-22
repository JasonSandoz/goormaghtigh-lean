# lane124-3 — Coleman fusion: next promotion gate instance

Verdict first: **H2 OPEN ~86% uncond / ~60% LTS (judgement,
unchanged), closes=0, promotions=0, true_ann_fused=0.**
Two things executed: (1) the owed GHA slot for the t8 conditional
cert packaging was already dispatched and **PASSED** — harvested
and bound here, not redispatched (dedupe); (2) the next gate
instance, C13 fused-cert packaging (Route A), exact-verified
19/19 + mutations 9/9, Lean staging emitted. Its GHA slot is
**not dispatchable this lane**: target not on ref + no-commit
brief. Labels whole throughout; packaging buys no promotion.

## 1. Prior gate slot harvested (stale-md correction)

`drafts/lane_next_coleman.md` says lean_checked=0 / slot owed
commit-then-GHA. In fact target committed at 444f73d and slotted:
run **51180705836**, head 444f73d1…, target
`drafts/lane_next_coleman.lean` (sha256 b2b4bfff…c21b, pinned),
slot.log saved `drafts/lane124_coleman_slot51180705836.log`:
target+head match, elapsed 2s, **EXIT:0**, 8 axiom lines all
standard, sorryAx=0 — row98_rKnown_coeffVal_finite [propext],
t8FusedCert_of_labels [propext], no_slice_point8_of_labels
[propext, Classical.choice, Quot.sound], plus lane122's five.
So t8 packaging is Lean-checked; rows 87–97 OPEN 11/11, row98
rank citation + canonical 2-file landing still owed, cert
instances at discharged strength 0 ⇒ promotions=0 unchanged.
Redispatch would be a byte-identical duplicate — not run.

## 2. Next instance: C13 fused packaging (`lane124_coleman.py`)

C13 chosen: only other slice with Coleman export + Stoll cond2 +
saturation244-live (sat3), and lane123-6 left it at
slice_true_ann_modulo_labels=1 with lean_cert=0 — exactly the
gap t8 packaging filled. Route A Γ=⟨D0⟩; **saturation244 not
consumed** (only Route B enlarged Γ=⟨D0,D5⟩ consumes it, still
missing log-D5 row, lane123-6 §4 spec stands).

Exact recomputation (pins: Coleman export 8dd9c0dd…, Stoll
export c2b3d040…, lane_next lean b2b4bfff…; own code, no
true_ann import): g=12, nbasis=24, prec10; 23 kernel rows ortho
vs log reps mod 3^10; gate row e₀+19476·e₂₃ ∈ kernel, Branch-B
A(2)-unit (A_hol≡1 mod 3, hol=e₀; no c0, no α₀/polygon, j0
unused); scaling exponent −2 ⇒ true row + lift shadow certified
**mod 3^8 only** (19476≡6354 mod 3^8; gate dot on reps
=760·3^10 exactly; quoting shadow mod 3^10 overclaims by 3²);
pivot L₂₃ true unit (2304/9=256, ¬3∣256); cond1 s=2,
kerSigmaDim=0, σD0∈span; cond2 recomputed Y∩span(im σ)⊆
{0,σD0}, π₂Γ={0,σD0}, claimed cond2=true; GRH=true + [269]
present in export. Mutations 9/9 predicate-level killed
(gate e₀→3, shadow+1, mod-3^10 overclaim, pivot→3∣, cond2
Y-inject, tail-3→1 witness, b0 unit→3∣, drop hS1c/hVanishes).

Emitted `drafts/lane124_coleman_gate.lean` (6486 B, sha256
70b1f6ca…b29e, generated, deterministic rerun byte-identical
log): finite layer (lengths/prefix, ortho reps, shadow mod 3^8,
pivot unit, A(2)-unit, cond1 transcription s=2/kerSigmaDim=0,
cond2 Bool-check over enumerated F₂ span — decide+kernel),
`C13FusedCert` structure + `c13FusedCert_of_labels` packaging
exactly **10 labelled inputs** (L1, L2, L3, S1a, S1b, S1c,
shape, vanishes, series_shape, P0 identification; finite P0
conjuncts internal), slice corollary, 4 `#print axioms`.
No sorry/admit/axiom (grep-checked). Labels whole in header:
L1 scaled-log ID, L2 basis-factor audit owed at C13, L3
plain-dot, S1a **GRH + [269]** (certify EXIT:124×2, no rerun
authorised), S1b halving completeness, S1c Stoll Thm 2.1,
shape S-disk y≡2 mod 3 series ID (b0=2A(2) finite side only).

## 3. GHA slot for C13 staging — coordinator, after commit

Not dispatched: `git ls-tree HEAD drafts/lane124_coleman_gate.lean`
empty (untracked) and brief forbids commit; dispatch now would
guard-refuse/be vacuous. Coordinator: commit exactly
`drafts/lane124_coleman_gate.lean` (+ .py/.log/.md + slot log),
verify on pushed ref, then
`gh workflow run heavy-slot.yml --ref Goormaghtigh.goormaghtigh_conjecture.R1.H2 -f kind=lean -f oai=false -f target=drafts/lane124_coleman_gate.lean -f timeout_minutes=60`;
acceptance = slot.log target+head+EXIT:0 + 4 axiom lines
(subset of propext/Classical.choice/Quot.sound, sorryAx=0);
lean kind emits no RESULT, never quote one. Syntax risk:
cond2 Bool/decide over 27-wide lists, structure-where
constructor, linarith corollary — all in new file, no banked
prefix. Even on PASS: promotions=0 until label discharge/LTS
theory-field instance + log-D5 (Route B) or Route-A label
closure; C13 GRH/[269] travel regardless.

```
RESULT lane124_coleman gate=c13_fused_packaging_routeA prior_slot=51180705836_EXIT0_axioms8_standard_sorryAx0 slice=C13 s=2 cond1=1 cond2=1 gate=A2_unit_mod3 lift_shadow_mod=3^8_not_3^10 constructor_inputs=10 labels=L1_L2_L3_S1a_GRH269_S1b_S1c_shape_whole sat244_consumed=0 routeB_missing=logD5 checks=19/19 mutations=9/9 lean_checked=0 gha_dispatch=NOT-RUN_not_on_ref_no_commit cert_instances_discharged=0 promotions=0 true_ann_fused=0 closes=0
EXIT:0
```

## Friction footer
- Trouble: lane_next md stale within one cycle (lean_checked=0
  after slot PASS at 51180705836); brief "execute GHA slot"
  would have redispatched a duplicate. Rule: dedupe by
  run-log `target ok:` line before dispatch, never by md
  lean_checked field. Measure: harvested, 0 duplicate slots.
- Trouble: first cond2 Lean form (∀ a b : Nat, a<2 → …) is not
  decidable; caught at authoring, replaced with enumerated-span
  Bool check. Rule: finite ∀ over Nat needs Bool/enumeration
  form before slot, same class as swarm8 header pre-flight.
- Guessed: nothing load-bearing; H2 % unchanged judgement.
  Not verified: Lean compilation/axioms of C13 staging (slot
  owed), label mathematics, log-D5, GRH/[269] discharge.
