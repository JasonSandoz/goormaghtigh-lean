# BHV `Q ≠ 0` repair patch — exact locations, consumers, check order

Date: 2026-12-19. Focus H2. Spec only: no Lean run, no git, no CAS.
Source audit: `drafts/bhv_pronic_audit.md` §0.1, §2, §5.1.
All line numbers verified by direct read/grep this session.

## 0. Why

`BHVOddLehmerHyp.odd_ne_pm_one` (`h2_pronic_complete_bhv.lean:208-214`)
does not exclude `Q = 0` and is **false as stated**: counterexample
`(R, Q, ℓ) = (-1, 0, 15)` satisfies every hypothesis
(`IsCoprime (-1) 0`, `R - 4Q = -1 < 0`,
`R ∉ {0, Q, 2Q, 3Q, 4Q} = {0}`, `15 ≤ ℓ`) but
`lehmerOddSeq (-1) 0 15 = -1`. `dead_end.md:8` already records this
("BHV hypothesis as formalized (no Q≠0) — false at (-1,0,15). Repair
before use"); the earlier repair added the `R ≠ c·Q` exclusions but
not `Q ≠ 0`, so it never repaired it. BHV Thm 1.4 requires
`αβ = Q ≠ 0` (Lehmer pair: `(α+β)^2`, `αβ` nonzero coprime).
With `Q ≠ 0` added the hypothesis is an honest corollary of BHV
(audit §2); without it, it is not dischargeable by anything and
poisons claim discipline for every consumer.

## 1. The patch (2 hunks, one file)

### Hunk A — hypothesis, `h2_pronic_complete_bhv.lean:208-214`

```diff
 structure BHVOddLehmerHyp : Prop where
   odd_ne_pm_one : ∀ (R Q : ℤ) (ℓ : ℕ),
     IsCoprime R Q →
+    Q ≠ 0 →
     R - 4 * Q < 0 →
     (R ≠ 0 ∧ R ≠ Q ∧ R ≠ 2 * Q ∧ R ≠ 3 * Q ∧ R ≠ 4 * Q) →
     15 ≤ ℓ →
     lehmerOddSeq R Q ℓ ≠ 1 ∧ lehmerOddSeq R Q ℓ ≠ -1
```

Placement rationale: immediately after `IsCoprime R Q`, mirroring
BHV's "nonzero coprime" phrasing, and before the `R ≠ c·Q`
exclusions whose root-of-unity justification needs `Q ≠ 0` to state
the ratio `R/Q` (audit §2). Any other position also works; this one
keeps the diff to the call site a single inserted argument (Hunk B).

Also update the docstring at `:204-207` in the same edit: change
"every coprime, negative-discriminant, non-degenerate Lehmer pair
`(R, Q)`" to "every coprime, negative-discriminant, non-degenerate
Lehmer pair `(R, Q)` with `Q ≠ 0`" (or equivalent), so the prose
cannot drift from the statement again.

### Hunk B — sole call site, `h2_pronic_complete_bhv.lean:231-232`

Current:

```lean
    have hL := hBHV.odd_ne_pm_one M (y ^ 2) ℓ
      (pronic_lehmer_coprime y) (pronic_lehmer_disc_neg hy2) (pronic_lehmer_nondeg hy2) (by omega)
```

Patched (insert one argument after coprimality, matching Hunk A order):

```lean
    have hL := hBHV.odd_ne_pm_one M (y ^ 2) ℓ
      (pronic_lehmer_coprime y) (pow_ne_zero 2 (by omega : y ≠ 0))
      (pronic_lehmer_disc_neg hy2) (pronic_lehmer_nondeg hy2) (by omega)
```

`hy2 : 2 ≤ y` is in scope (proved `:225-230`, same branch), so
`y ≠ 0` by `omega`; `Q = y^2 ≥ 4` in the application, hence no
consumer breaks. If `pow_ne_zero` name/shape differs at this Mathlib
pin, fallback `(by positivity : (0:ℤ) < y ^ 2).ne'` — but try
`pow_ne_zero` first; do not add imports for this (file already
imports `Mathlib.Tactic.NormNum`, `Mathlib.Algebra.Ring.Parity`, …;
minimal-imports rule).

Nothing else in the file changes. In particular
`h2_pronic_le_14_unconditional` (`:181`) and the `ℓ ≤ 14` branch of
`h2_pronic_complete_all_k` do not touch the hypothesis.

## 2. Consumers (complete list, grep-verified)

Inside `h2_pronic_complete_bhv.lean` only:

| Consumer | Location | Effect of patch |
|---|---|---|
| `hBHV.odd_ne_pm_one M (y^2) ℓ …` | `:231-232` | Hunk B, one inserted argument |
| `h2_pronic_complete_all_k` | `:219` | statement unchanged (takes `hBHV : BHVOddLehmerHyp`); proof via Hunk B |
| `h2_pronic_quadElt_complete_all_k` | `:247`, calls `:260` | unchanged; delegates to `h2_pronic_complete_all_k` |
| `#print axioms` block | `:264-271` | unchanged; re-run is the axiom evidence (§4) |

Outside the file: **no Lean consumer**. Grep for `odd_ne_pm_one`,
`h2_pronic_complete_all_k`, `h2_pronic_quadElt_complete_all_k`,
`import h2_pronic_complete_bhv` across `*.lean` returns only the
file itself and its concatenated check copy (§3). The one external
reference is a comment: `h2_assembly_restatement.lean:46-49`
("LABELLED, BHV-conditional (h2_pronic_complete_bhv.lean)") on the
`pronic_large_t` field — no code dependency, but see §5 wording.

Consequence: the patch is self-contained. No other `.lean` file
needs editing, and no checked theorem statement changes (the two
closure theorems keep their statements; only the labelled
hypothesis they are conditional on becomes true).

## 3. The concatenated check copy — do not leave it stale

`h2_pronic_complete_bhv_check.lean` (5678 lines) is a standalone
concatenation containing a second copy of the structure
(`:5615-5621`), the call site (`:5638`-ish, inside its
`h2_pronic_complete_all_k` at `:5626`), and the QuadElt form
(`:5654`). Patching only the source leaves a false hypothesis
standing in a file whose name says "check", and
`h2_pronic_complete_bhv_check4.log` (the only log with standard
axioms; logs 1–3 contain `sorryAx`, do not cite) would then
describe a statement that no longer exists anywhere.

Options, in preference order:

1. **Regenerate** the concatenation from the patched source by
   whatever process produced it, then recheck (§4). Cleanest
   provenance.
2. If regeneration is not reproducible, apply Hunks A+B verbatim
   at `:5615-5621` and its call site, and note in the new check log
   header that the copy was hand-patched to match source.

Either way, the new log supersedes `check4.log`; update every
citation of `check4.log` (§5) to the new log name. Do not edit the
old logs — they are evidence of the pre-repair state.

## 4. Check order (main agent, serialized, one Lean at a time)

Pre-flight per `agents.md`: quiesce swarm / check memory before
Lean; confirm no other Lean or heavy CAS job running.

Dependency fact (verified this session): there are **no `.olean`
files at repo root**, and `h2_pronic_complete_bhv.lean:8` imports
`h2_pronic_universal`, which imports `quad_ideal_bridge` and
`h2_trackB_ruleB`. So checking the source file directly needs those
oleans built first, in dependency order. The concatenated
`_check.lean` exists precisely to avoid that chain. Choose one
route:

**Route 1 (preferred, matches existing evidence): concatenated copy.**

```bash
cd ~/workspace/goormaghtigh-lean
# apply Hunks A+B to source; regenerate or hand-patch _check.lean (§3)
./h2_check.sh h2_pronic_complete_bhv_check.lean \
  drafts/check_20261219_h2_pronic_complete_bhv_qrepair.log
```

**Route 2: source file with dependency oleans.** Build in order,
each serialized, only if olean missing (same pattern `h2_check.sh`
uses for OAI modules): `quad_ideal_bridge` → `h2_trackB_ruleB` →
`h2_pronic_universal` → `h2_pronic_complete_bhv`. More moving
parts; only if Route 1 regeneration is impossible *and* hand-patch
is rejected.

Acceptance criteria for the check, all from the new log:

1. `EXIT:0`.
2. `#print axioms` output for `h2_pronic_complete_all_k` and
   `h2_pronic_quadElt_complete_all_k` shows only
   `[propext, Classical.choice, Quot.sound]` — no `sorryAx`.
   (Pre-repair `check4.log` tail shows exactly this shape; the
   repair must reproduce it.)
3. No new `sorry`/`admit`/`axiom`/`native_decide` tokens in the
   diff (grep the diff, not the whole file — `#print axioms` lines
   at `:264-271` are pre-existing and stay out of any submission
   file per LTS rules).

Failure diagnosis pre-registered: if Hunk B fails to elaborate, it
is the `pow_ne_zero` argument shape (try the `positivity` fallback
in §1) — not the hypothesis change, which is a pure strengthening
of a labelled field with one call site. If Route 1 fails on
unrelated names, the concatenation has drifted from source;
regenerate rather than patching around it.

## 5. Doc updates (same turn as the check lands)

Per `agents.md` (update all relevant `.md` on material change;
STATUS is single source of truth):

- `OBLIGATIONS.md:52` row 24: statement now includes `Q ≠ 0`;
  status stays OPEN-PUBLISHED (repaired ≠ formalized); point check
  evidence at the new log; note pronic19 specifically does not need
  this row if the non-Wieferich bridge lands (audit §4.1) — row 24
  then covers only pronic `y > 2000` beyond finite curves.
- `dead_end.md:8`: append resolution note — repaired 2026-12-19 by
  adding `Q ≠ 0`, new check log cited; keep the original entry
  (it is the record that the first repair was incomplete).
- `plan.md:24-25` and `README.md:118`: "conditional on BHV" is
  currently an overstatement in a different direction — sequence-
  level only, bridge to `pronic_large_t` unwired, pronic19
  unconditional modulo bridge via
  `h2_pronic_universal_non_wieferich` (audit §4.1, §5.4). Fix
  wording in the same pass; do not just add "`Q ≠ 0` repaired".
- `STATUS.md` BHV mentions (`:14, :43, :195, :210`): reflect
  repaired-and-rechecked hypothesis; `pronic_large_t` field in
  `h2_assembly_restatement.lean:46-51` comment should eventually
  drop "BHV-conditional" if discharged via non-Wieferich — that is
  the bridge task (audit §4.4), not this patch; flag, don't fold in.
- `h2_zones_readme.md:1603, :1629, :1643`: update check-log
  citation from `check4.log` to the new log; "cond. BHV" wording
  stands for all-`k` closure.
- Drafts citing the old statement (`drafts/repo_scan_A.md:69,159`,
  `repo_scan_B.md:39`, `branchA_landscape.md:116`,
  `zone3_audit.md:126-128`, `obligations_rows.md:71`,
  `closed_small_assembly_audit.md:90`): historical drafts; leave,
  except `obligations_rows.md` if it is ever merged — merge the
  repaired row, not the stale one.

## 6. What this patch does not do

- Does not formalize BHV (infeasible; stays labelled published).
- Does not discharge `pronic_large_t`: that needs the `m = 1`
  solution→sequence bridge (audit §4.4), after which pronic19
  closes unconditionally via the non-Wieferich kill and BHV is
  needed only for pronic `y > 2000` outside finite-curve leaves.
- Does not change any theorem statement or any other file's proof.
- Not committed/pushed: leave uncommitted with the rest until both
  walls finish (Jason, 2026-12-19).

## Friction footer

- Slowed by: the concatenated `_check.lean` copy — a second,
  easily-missed home for the false statement, with its own line
  numbers; and no root oleans, which forces the Route 1/Route 2
  choice in §4 instead of a plain source check.
- Guessed: `pow_ne_zero 2 (by omega : y ≠ 0)` elaborates at this
  Mathlib pin (fallback given); regeneration process for
  `_check.lean` unknown, hence option 2 in §3.
- Rule that would help: labelled hypotheses get a counterexample
  sanity check at creation *and at every repair* (quantifier audit:
  degenerate values `Q = 0`, `R = 0` re-tested against the recorded
  counterexample) — the `Q = 0` hole survived one repair round
  because the repair targeted the counterexample's shape without
  re-testing the counterexample itself. Also: concatenated check
  copies state their regeneration command in a header, so a source
  patch never silently strands a stale copy.
