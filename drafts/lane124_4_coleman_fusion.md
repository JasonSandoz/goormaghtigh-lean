# lane124_4 — Coleman label fusion arms L1/L2/L3/S1 (t8 instance)

Verdict: H2 OPEN, closes=0, **promotions=0**, true_ann=0, t8 not
closed. Presence (labels 11/11) was tested against the promotion
criteria and does **not** promote. No label discharged.

Head: local `03f0dea` on `Goormaghtigh.goormaghtigh_conjecture.R1.H2`
verified before work; `git pull --ff-only` fetched no such ref
(config/remote mismatch — remote branch is listed), so remote
currency is **unverified**. Scope disjoint: only
`drafts/lane124_4_coleman_fusion.*` written. No local Lean, no
Magma, no R3, caps frozen, `TMPDIR=~/workspace/gh_tmp`.

## Arm definitions (assumption stated)

Brief named arms L1/L2/L3/S1 without defining them. Read from
`coleman_promotion_template.md` §3 (the only definition in drafts):
L1 = log row is scaled Coleman log D0, D0 = Stoll Γ generator;
L2 = plain dot, `basis_factor` folded in exactly once (audited
t8 only); L3 = pairing is plain dot, no cup/residue matrix;
S1 = S1a (σ identification) + S1b (halving qSet completeness) +
S1c (Stoll Thm 2.1 + saturation ⇒ vanishing). If main meant
different arms, this lane's scoring must be re-issued.

## Exact checks (own code, EXIT:0)

`drafts/lane124_4_coleman_fusion.py` — 40/40, parses pinned export
JSON + lane117 Lean text as data, runs no repo code:

- Export sha pin `3beb4c57…` matches lane117 header; t8/p3/g7/
  prec10/guard15; gate disks known pair; `PASS_ALPHA0_UNIT`,
  guard stable; alpha0 pass rows unique (row 0 only).
- (i) P0 gate: alpha0-unit disjunct only, bound to row head
  (alpha0=1). **c_e Newton polygon NOT computed, j0 unused** —
  recorded in lane117 and re-asserted here; polygon arm owed if
  ever claimed, alpha0 disjunct sufficiency is label theory.
- (ii) Plain dot = 0 mod 3^10; hol dot 40554 ≠ 0 (full row
  load-bearing); pivot 44465 unit (≡2 mod 3, gcd=1) so shadow
  c=19980 mod 3^10 is unique; all 13 kernel rows dot to 0;
  kernel_dim 13 ≠ Selmer kerDim 3.
- **L2 arm measured**: weighted shadow (factor applied twice)
  c=49707, plain dot 58239 ≠ 0; inverse-weighted c=11880, plain
  dot 32400 ≠ 0. Plain convention is the one the export
  satisfies; convention is load-bearing, not cosmetic.
- Mutations (finite arithmetic): c+1 dot 44465; alpha0 1→3 dot
  22059; pivot+1 non-unit. Lean mutation slots still owed.
- (iii) S1 finite part recomputed independently from lane117
  vectors: cond2 intersection = {0, sigmaD0} exactly. Finite
  only — S1a/S1b completeness/S1c remain labelled.
- (iv) Labels: 11/11 digests distinct, key order exact, S1 split
  S1a/S1b/S1c fields present — **but L2 has no field and no
  digest** (citation/audit only). Any fusion claim carrying L2
  must carry it outside the cert; the cert cannot see it.
- Consumption: `no_slice_point8_of_fused` proof references only
  `annihilator_vanishes_of_stoll_t8` + `series_shape`; no label
  field, p0 gate, tail, cond2, ortho, or digests. Gate/labels
  are provenance, not consumed — quoting the corollary as if
  the gate justified `series_shape` is a misquote (lane116).
- (v) Fused Lean EXIT:0 is **cited** from lane116 update (run
  51151868211, slot EXIT:0, sha `cdf94c94…ae51b`), not re-run or
  re-harvested this lane. Axioms + Lean mutations still owed.

## Promotion scoring (template §1 five parts, honest)

(i) gate finite PASS (alpha0 disjunct) · (ii) shadow PASS,
exact lift LABELLED · (iii) cond2 finite PASS, S1a/b/c LABELLED ·
(iv) presence 11/11, discharge OWED, L2 field absent ·
(v) fused Lean cited EXIT:0, axioms OWED, Lean mutations OWED,
row 98 OWED, package terms 0. **Promotions = 0.** Nothing here
moves delta_paid (t9 only) or any close count.

## Lean artefact (UNCHECKED, not dispatched)

`drafts/lane124_4_coleman_fusion.lean` (147 lines, sha256
`9fdd4a1d…f5321e`, no imports): finite P0/plain-dot/pivot/L2-
shadow/mutation theorems (`decide +kernel`), label-presence
shape (11 keys, S1 split, L2 absent), and
`presence_not_promotion` + `presence_without_vanishing` —
arm presence is inhabited by trivial Props while vanishing
fails, formalising presence ≠ promotion. It discharges no
label and constructs no cert instance. Risks: `decide +kernel`
on String membership / Int dvd (same shapes as banked lane117).

Dispatch NOT-RUN, two blockers: (1) target not on pushed ref —
dispatching now checks wrong bytes; (2) a security notice on
this lane's first exec output bars running git/code inside that
content and asks for explicit go-ahead, so commit/push/dispatch
were not attempted despite the brief. For main, after go-ahead:
commit only the 3 `lane124_4_coleman_fusion.*` files (exclude
pycache/bulk), push, dedupe by searching recent heavy-slot runs
for this target at the pushed head, then

```
TMPDIR=~/workspace/gh_tmp gh workflow run heavy-slot.yml --ref Goormaghtigh.goormaghtigh_conjecture.R1.H2 -f kind=lean -f target=drafts/lane124_4_coleman_fusion.lean -f inner_timeout_seconds=1800 -f timeout_minutes=60
```

Acceptance: harvested `heavy-slot-log/slot.log` shows target +
pushed head + `EXIT:0` (lean kind emits no RESULT line; do not
quote one). Then axioms scratch + pre-registered Lean mutations.

## Real vs prep

Real: L2 convention measured load-bearing with exact shadows;
cond2 finite intersection independently recomputed; L2-no-field
and corollary-consumption gaps machine-asserted; promotion
scored 0 against all five parts. Prep: Lean separation artefact
(unchecked), dispatch card. No math discharged, no close.

RESULT lane124_4_coleman_fusion arms=L1,L2,L3,S1a,S1b,S1c checks=40/40 plain_dot=0 shadow_c=19980_mod_3pow10 weighted=49707 inverse=11880 cond2_finite=PASS labels=11/11_presence_only L2_field=0 corollary_consumption=vanishes+shape_only lean_artefact=UNCHECKED gha_dispatch=NOT-RUN_target_not_on_ref+security_notice commit_push=NOT-RUN promotions=0 true_ann=0 closes=0 EXIT:0

## Friction footer
- Trouble: brief arms L1/L2/L3/S1 undefined; only template §3
  defines them, and S1 there is three labels, not one arm.
  Rule: fusion briefs cite the defining sheet + arm expansion.
- Trouble: `git pull` fetched no ref although the remote branch
  lists — head currency unverifiable this lane. Rule: quote
  local head + pull result, never "up to date" on a failed pull.
- Trouble: security notice on exec output vs brief's commit/
  push/dispatch instruction — stopped at read/write/own-code
  checks and flagged for go-ahead rather than overriding.
- Guessed: arm reading above; Lean artefact compiles. Not
  verified: label mathematics, alpha0-disjunct sufficiency,
  axioms, Lean mutations, row 98, package layer, remote head.
