# swarm84 2/10 — assembly rerun 50852376977

Date: 2026-12-21 ~09:05 PST. Scope ONLY this file. No Lean/git/heavy/
dispatch by author; light read-only `gh run view` / artifacts API only.
Evidence: run log grep + `STATUS.md` fold ~09:02 PST +
`OBLIGATIONS.md` row 15 + `drafts/swarm83_bank_ledger.md` +
`drafts/assembly_fields_6_7_4.patch.txt` step 4.

## Verdict

**SUCCESS, verified in log (not run colour alone).** GHA heavy-slot
run 50852376977, `workflow_dispatch`, branch
`Goormaghtigh.goormaghtigh_conjecture.R1.H2`, created
2026-12-21T16:59:17Z, completed/success 17:01:34Z.

- **Target:** `kind: lean`, `target: h2_y_mod4_eq2_kill.lean`,
  `lean -j1 -s65536 h2_y_mod4_eq2_kill.lean` (Run slot
  17:01:02–17:01:31Z).
- **Head:** `6034bfd868c7e051e2fa033b318bcb51946450fe` (in log and
  run metadata) — the one-line `Nat.prime_three` fix commit.
- **EXIT:** `EXIT:0` (twice in log: slot echo + timed command).
  Elapsed 0:29.01, max RSS 4,151,500 KB (~3.96 GiB). Warnings only
  (unused variable/simp args), no errors, no `sorry` claim needed.
- **Supersedes:** prior run 50851678582 EXIT:1, sole error
  `h2_y_mod4_eq2_kill.lean:130:47` unsolved goals proving
  `Nat.Prime 3` by `norm_num` (missing extension); fix is
  `Nat.prime_three` at kill:130. Every "kill UNCHECKED / rerun in
  flight" line is dead.

## Axioms (in log)

Kill file ends with `#print axioms h2_y_mod4_eq2_impossible`
(kill:1964), and the run log carries its output verbatim:

```
'GoormaghtighH2YMod4Eq2.h2_y_mod4_eq2_impossible' depends on axioms: [propext, Classical.choice, Quot.sound]
```

Standard axioms only, no `sorryAx`. So the kill theorem's own
axioms scratch is **already in this log** — the "axioms scratch
owed" lines in STATUS/OBLIGATIONS row 15 should be read as owed
for the *wired* `closed_mod4_of_rawSol`/bridge after assembly
step 4, not for the kill theorem itself. (Same standard set was
in the stale 2026-12-19 `h2_y_mod4_eq2_kill_check.log`; this run
re-establishes it at head 6034bfd.) Note kill:1964 `#print axioms`
rides any import: fine in repo bridge, forbidden in an LTS copy —
strip only in the submission copy, never edit the kill file for it.

## What leaf it pays

**No leaf directly; it pays a precondition.** The theorem
`h2_y_mod4_eq2_impossible` (kill:1938: `2 ≤ y`, `y % 4 = 2`,
`2 ≤ t`, `x^2+x+1 = repunit y (2*t)` → `False`) is unconditional
for all `t ≥ 2`, but:

- OBLIGATIONS row 15 `BridgeInputs.closed_mod4`
  (`h2_spectral_bridge_full.lean:3060`, `y % 4 = 2 → False`) is
  **DISCHARGED-ELSEWHERE**, not discharged: statement match/wiring
  still owed. The field is still in `BridgeInputs` and still
  consumed at `no_rawSol` (`H.closed_mod4`, bridge:3319).
- It unlocks assembly **step 4** of
  `drafts/assembly_fields_6_7_4.patch.txt` (fields 8→7, after
  steps 6 `prime_factor` and 7 `exists_prime_two_mod_three`):
  import kill, add `closed_mod4_of_rawSol` reusing bridge's
  `repunit_sum_eq_of_rawSol` conversion (wire + conversion, NOT
  wire-only; defeq fallback recorded in patch), delete field,
  rewire use site. Preconditions still open: kill `.olean` built
  in the bridge check venue, step 4's own EXIT:0 + axioms scratch
  ⊆ {propext, Classical.choice, Quot.sound}.
- Ceiling whole: no assembly field deleted yet, no Branch A/B
  leaf (R1.H2.R1.H1/H2), R2, or R3 paid; `curve_A ≤19`, δ_class,
  Coleman/true-Ann untouched; H2 OPEN, ~81% unconditional / ~55%
  LTS-submittable judgement unchanged, nothing uploadable.

## Banking owed

**UNBANKED.** Artifact `heavy-slot-log`, 5,707,189 B (largest of
today's runs), created 2026-12-21T17:01:32Z, expires
2027-03-21T16:59:19Z, not expired. No `*20261221*.log` exists in
drafts/; the only local kill log is the stale 2026-12-19 one.
STATUS/OBLIGATIONS already quote EXIT:0 ahead of banking — this
sheet verified EXIT/axioms/head via `gh` log grep, but that is
not a banked artefact. Main still owes, in swarm83 risk order
(2nd, after t9 paircheck 50848701579): download artifact, extract
`slot.log` only (bundle carries drafts log copies; never
overwrite), fresh-dated filename, sha256, verifier pass, and fold
EXIT:0 / RSS 4,151,500 KB / head 6034bfd / axioms line above into
STATUS/OBLIGATIONS row 15, retiring its "axioms scratch owed"
wording for the kill theorem itself.

FOLD: 50852376977 = kill `h2_y_mod4_eq2_kill.lean` EXIT:0 at head 6034bfd, 29.01s, RSS 4,151,500 KB, axioms [propext, Classical.choice, Quot.sound] in log; pays no leaf — row 15 DISCHARGED-ELSEWHERE, unlocks assembly step 4 (8→7) after steps 6/7; artifact 5,707,189 B exp 2027-03-21 UNBANKED, main to bank slot.log fresh-dated + sha256 + verifier before the EXIT:0 quote is artefact-backed.
Friction: STATUS quoted EXIT:0 before any banked log existed, and "axioms scratch owed" survived although the axioms line is in the run log — fold lines should distinguish verified-via-gh-log vs banked-artefact and kill-theorem axioms (done) vs wired-bridge axioms (owed), else every rerun sheet re-litigates both.
