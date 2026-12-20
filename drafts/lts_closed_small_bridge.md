# LTS bridge 8/10 — closed_small (y ≤ 2000 slice of R3 H4)

Date: 2026-12-19. FOCUS H2, LTS bridges swarm. No Lean/git/heavy
CAS by author; main agent checks serially, smallest first.
Nothing committed/submitted until both walls finished + Jason
approval (Jason 2026-12-19). Credit: Gemini (Google) Neon High,
theorem guidance, in every derived submission header.

Exact target (`lab/tree/R1.lean:33-36`):

```lean
def H2: Prop:=
  ∀ x y n: ℕ, 2 ≤ x → 2 ≤ y → x ≠ y → 3 ≤ n → Even n →
    Goormaghtigh.repunit x 3 = Goormaghtigh.repunit y n →
      Goormaghtigh.repunit x 3 = 31 ∨ Goormaghtigh.repunit x 3 = 8191
```

## 0. Where closed_small sits in LTS shape

R3 leaf H4 (`reductions/Goormaghtigh.goormaghtigh_conjecture.R1.H2.R3.lean:82-85`,
glue checked EXIT:0 stubbed, header stale):

```lean
def H4 : Prop := ∀ x y t : ℕ, 2 ≤ x → 2 ≤ y → 2 ≤ t →
  (y % 4 = 2 ∨ y ≤ 2000 ∨ t ≤ 5) →
  (y - 1) * (x ^ 2 + x + 1) ≠ y ^ (2 * t) - 1
```

closed_small is exactly the middle disjunct. It is NOT a separate
LTS leaf: R3 is the last reduction slot, 4 leaves is the cap
(`drafts/lts_packaging_plan.md` §0, §5). closed_small work either
lands inside the single H4 proof file or forces a reduction of
the H4 step itself (allowed; does not break the R3 cap) — decide
before R3 is submitted, because leaf shape is then fixed.

Repo bridge form today: `BridgeInputs.closed_small`
(`h2_spectral_bridge_full.lean:3027`, grep-verified
`drafts/assembly_wiring_ready.md` §0) states
`∀ s : RawSol, s.y ≤ 2000 → False` with t unbounded. **That
field cannot be discharged as stated** and must never be copied
into an LTS file as a hypothesis to be proved later: the 19
pronic bases survive closed_small_52 with `t % 2520 = 1`,
`t ≥ 2521` (`h2_closed_small_52.lean:1674`), and the spectral
`t ≤ 22` bound applies only on `2000 < y`, so it does not close
them (`drafts/closed_small_assembly_audit.md` §0.1, §3).

## 1. Honest restatement (already checked as fields)

`h2_assembly_restatement.lean` EXIT:0 carries the replacement
shape; wiring into the bridge is still pending
(`assembly_wiring_ready.md` §1–2):

```lean
closed_small_assembly : ∀ s : RawSol, s.y ≤ 2000 →
  s.t % 2520 = 1 ∧ s.y ∈ pronic19
pronic_large_t : ∀ s : RawSol, s.y ∈ pronic19 →
  2521 ≤ s.t → False   -- labelled, bridge owed
```

Dispatch: assembly conclusion + `t ≤ 2520` gives `t = 1`,
contradicting `3 ≤ t` (omega); `t ≥ 2521` is exactly
`pronic_large_t`. For LTS H4 the same split must be reproduced
in x/y/t multiplied-equation form (no RawSol import — leaf files
import only the merged R3 parent + specific Mathlib modules).
State the assembly theorem in repunit form
`x^2+x+1 = repunit y (2*t)` matching the pieces, with one glue
lemma cancelling `y-1 > 0` (`sub_one_mul_repunit_add_one`,
`h2_free_kills.lean:33`, or 6-line reproof) to reach H4's
multiplied form. Per-file local `repunit` defs are all
`∑ i ∈ Finset.range n, y^i`; qualify names, budget defeq
`show`s, never import a heavy file for one lemma.

`pronic19` needs ONE canonical definition in the submission
copy. Three copies exist today (restatement, assembly-generated,
closed52 literals); interim copies must be verbatim.

## 2. Coverage partition (machine-verified, quote this form)

Even y in [62,2000]: **970 = 538 frontier + 52 closed52 +
216 mod4 + 162 mod12=4 + 2 prime-power {128,512}**
(`closed_small_assembly_audit.md` §0.2; generator script
`drafts/closed_small_assembly_script.py` PASS). Literal dispatch
after residue pre-filter: 323 cases (269 frontier y%12∈{0,8} +
52 + 2), script-generated rcases, one `exact` per case — never
`interval_cases` over 1939 goals, never hand-copy survivor
tables into Lean (agents.md generated-certificate rule: generator
recomputes/asserts the table, exact integer bounds stated).

Pieces, all repunit form, RawSol-compatible:
- y ≤ 60: `h2_trackB_closed` (:1254, all 2≤y≤60, t≥2) —
  import-blocked, §3.
- 62≤y≤2000: frontier 538 per-base theorems
  (`h2_frontier_62_to_2000_rq.lean`); frontier header "863/970"
  does not reconcile — parsed partition above is authoritative,
  do not quote 863.
- closed52: 33 bases killed all t, 19 pronic bases reduced to
  `t%2520=1 ∧ y∈pronic19` only.
- y%4=2 (216): `h2_y_mod4_eq2_impossible`
  (`h2_y_mod4_eq2_kill.lean:1938`, checked, wiring owed).
- y%12=4 (162): `h2_not_mod_three_eq_one`
  (`h2_free_kills.lean:156`) kills directly; do not also carry
  the prime_factor/exists_prime route for this slice.
- {128,512}: prime-power kill
  (`h2_trackB_engine.lean:144`, needs quad-eq form).
- Odd y: excluded by RawSol.hy_even / H4 dispatch parity glue.

## 3. Blockers, in dependency order

1. **Assembly Lean file does not exist.**
   `h2_closed_small_assembly.lean` absent (verified this draft);
   only generator coverage PASS + restatement fields checked.
   Until its own serialized check EXIT:0, `closed_small_assembly`
   stays a labelled field everywhere, LTS included.
2. **hensel_split module missing.** `h2_trackB_closed.lean:7` /
   `h2_trackB_engine.lean:8` import `hensel_split`; only
   `hensel_split_full.lean` exists, quad import commented out
   (:12). Fix = create module + uncomment, check alone first;
   checklist `drafts/hensel_apply_checklist.md`, not applied.
   No local oleans in repo root; `h2_check.sh` does not emit
   `-o` oleans — dep oleans topo-order first (audit §6 list),
   one heavy job at a time, ~7.8 GiB RAM.
3. **Pronic bridge lemma unproved.** `pronic_large_t` discharge
   = m=1 orientation bridge (solution → pronicSeq = ±1; the ℓ
   relation is the content) + checked unconditional
   `h2_pronic_universal_non_wieferich`
   (`h2_pronic_universal.lean:391`, all 19 bases, small
   non-Wieferich p≤89). BHV is NOT the route: `BHVOddLehmerHyp`
   false as quantified (Q=0 counterexample,
   `drafts/bhv_q_repair_patch.md`); repaired form still needs
   the same bridge. Never write "closed modulo BHV" — correct
   label is modulo `pronic_large_t`, sequence kill unconditional.
   Orientation generator: 134 patterns, 8 patterns/4 splits
   survive; u-order kills need new Lean lemma
   (`drafts/pronic_u_order_lean_design.md`), one split
   end-to-end gate first (`drafts/pronic_next.md` queue).
4. **Elaboration cost unknown.** 323-case dispatch + frontier
   decide load (below) unmeasured in one file; measure before
   promising H4 shape.

## 4. LTS budget reality (from lts_packaging_plan §5, lint audit)

Naive H4 concatenation: 7,766 lines / 445K / 1,573 decide
occurrences / 1,411 kernel — ~6x the soft ceiling
(~1,300 lines / ~130 KB / few hundred kernel decides, CI
30 min / ~7 GB). closed_small share: frontier 1,098 lines /
1,303 `decide +kernel`, frontier deps 2,956 lines, closed52
1,745 lines / 238 decide / 108 kernel (decide OOM fix in its
history). Decide load is the binding constraint, not lines.

Packaging sequence once assembly checks in repo form:
1. Dedup shared repunit/quadratic-residue lemmas across frontier
   deps + mod4 kill (target −20–30%).
2. Batch per-base finite checks into single `decide +kernel`
   over a list predicate (one kernel reduction per batch);
   budget gate: frontier batch form timed locally — if 1,303
   decides cannot drop under ~10 min / ~4 GB, H4 needs its own
   reduction split (y≤2000 | y%4=2 | t≤5) before any LTS attempt.
   Do not assume `decide +kernel`→`decide` saves budget
   unmeasured.
3. Import minimization after first green concatenation (mod4
   kill alone lists 22 Mathlib imports; union audited, only
   needed modules, never wholesale `import Mathlib`).
4. Realistic target 3,000–4,500 lines — still over ceiling, so
   H4-as-one-file is a measured-budget gamble; reduction split
   is the fallback, decided before R3 submission.
5. Pin check at submission Lean v4.33.1 (repo v4.34.1/Mathlib
   d13f23b7): lemma renames, tactic drift, `decide +kernel`
   semantics; green logs at both pins or not packaging-ready.
   Forbidden tokens zero textually incl. comments
   (sorry/admit/axiom/native_decide/macro/syntax/elab/attribute,
   line-initial `#`, any double-quote, `@[`); standard axioms
   only (`propext/Classical.choice/Quot.sound`) verified in
   separate scratch, never submitted. Credits: Gemini Neon
   High; OpenAI/Tariolle only if spectral t≤22 bound is used
   inside H4 — pronic closure against t≤22 would trigger it,
   another reason the pronic_large_t route is preferred.

## 5. Landing order (main agent, serial checks, smallest first)

1. hensel_split module fix, check alone.
2. Dep oleans topo order; assembly file generated dispatch
   proving `y≤2000 → t%2520=1 ∧ y∈pronic19`; check assembly,
   then bridge field swap (delete `closed_small`, add
   `closed_small_assembly` discharged + `pronic_large_t`
   labelled). STATUS/plan/README/OBLIGATIONS same turn as
   EXIT:0, not before; per-field OBLIGATIONS rows.
3. Pronic orientation bridge: general-k bridge check (blocked
   on hensel rename), BHV Q≠0 repair if BHV file kept, u-order
   abstract lemma, one split ClassEq gate, 44 split certs,
   4 collapse survivors, even-t check.
4. H4 assembly in repo form (mod4 + closed_small + t≤5 slices,
   statement-matched to R3 H4), then decide-batching timing
   gate, then LTS copy + pin check. Jason approval before any
   submission; R3 slot spent once.

## 6. Do-not-write list

- "y≤2000 closed" unqualified (today: coverage exact, assembly
  file absent, pronic_large_t open).
- "`closed_small` discharged" for the as-stated field — it is
  undischargable; only the restated pair is honest.
- "closed modulo BHV" (see §3.3).
- Frontier "863/970" (parsed 970 partition is authoritative).
- Any H4 packaging-ready claim before decide-batching timing
  gate + both-pins green logs.

## Friction footer

- Trouble: closed_small was quoted for hours as
  "DISCHARGED-ELSEWHERE" (OBLIGATIONS row 14) while the field
  as stated is undischargable and the assembly file does not
  exist; three `pronic19` copies, three equation forms
  (RawSol multiplied / repunit / quad-eq), frontier header
  863/970 irreconcilable with parsed 538 named theorems, and a
  missing `hensel_split` module visible only via import closure.
  Each stale label made the LTS H4 estimate look like pure
  concatenation when it is assembly + pronic bridge + decide
  compression.
- Rule: bridge/LTS briefs state per consumed theorem its exact
  input form, canonical definition owner, whether the consuming
  file exists and its check log, and the measured decide budget
  — before any packaging estimate; fields that cannot discharge
  as stated are restated in the same turn they are discovered,
  never carried as "discharged elsewhere"; import-closure lint
  (every import resolves to repo/Mathlib/OAI module) runs before
  Lean starts.
- Expected effect: H4 shape decision (one file vs reduction
  split) made on measured numbers before R3 is spent, no
  pronic slice silently re-labelled as closed, assembly pulled
  into bridge/LTS only after standalone EXIT:0.
