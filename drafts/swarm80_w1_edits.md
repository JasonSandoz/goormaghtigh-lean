# swarm80 5/10 — W1 edits E1–E5 verified, copy-ready final strings

2026-12-21. Scope ONLY this file. NO Lean/git/heavy CAS/dispatch;
snippet NOT edited by this agent. Source: `drafts/swarm79_w1_fix.md`
§2, verified against `drafts/w1_checka_snippet.lean` as found:
319 lines, sha256
`c8ae53a4e33fe57290144b1643b436a2ce72c708977b2a33430fb99b55a96048`
(matches swarm79 pin). Target/glue shas also re-verified unchanged:
`h2_spectral_bridge_full.lean` `72dc569a…c39c`,
`h2_bridge_glue.lean` `0ca38491…e47b` (full glue sha in E1b below).

**Verdict: E1–E5 are all correct as written — apply verbatim.**
Every old-string occurs exactly once in the snippet (counted, not
eyeballed); every new-string is comment-only; no declaration,
statement, or body token changes. Two corrections to swarm79's
*verification* expectations and one to its line arithmetic are in
§3 — they do not change any E-string.

## 1. Verification of each edit

- **E1a** (header :10-11): old-string exact and unique. New text
  correctly restricts the insert to between the markers and states
  the audit header does not land. Net +2 lines, all above the
  insert block, so it cannot affect the landed text.
- **E1b** (insert before :91): anchor
  `/-- Local repunit, Finset-sum form matching Goormaghtigh.repunit. -/`
  exact and unique; :91 is indeed the first insertable line
  (`private def repunit` at :92, audit header ends :89, blank :90).
  Provenance content checked against snippet header :16-32, :65-68:
  glue sha full and correct, R3 origin path correct, the four
  visibility adaptations (`repunit`, `eq_repunit_of_mul`,
  `eq_repunit_of_rawSol`, `ht6_and_y36_of_rawSol`) are exactly the
  four listed at :65-68, Gemini Neon High credit retained. This is
  the only provenance that lands, and it is sufficient.
- **E1c** (append after :319): :319 is
  `  (ht6_and_y36_of_rawSol s h8).1`, file ends with newline, so the
  marker appends as a clean new final line.
- **E2** (:148): old exact/unique; following line :149
  `positive factor y - 1 against the geometric identity. -/`
  joins grammatically ("Cancellation of the / positive factor…").
  `RawSol.heq` is the right name-anchor: target `RawSol` :3012,
  `heq` field :3020, both above the insert point, so "above" is
  true in the landed file. Net +1 line inside the block.
- **E3** (:167): old exact/unique. "field below" true in landed
  file (`prime_factor` field below insert point). Minor retained
  imprecision, not introduced by E3: the section heads
  `prime_dvd_x2x1` (:169); the discharging public theorem
  `prime_factor_of_rawSol` is :206, still inside the same section
  (no intervening section header), so the comment is defensible
  as section-level. No change recommended — churn for no gain.
- **E4** (:232-233): old exact/unique, two lines → two lines,
  net 0 (swarm79 friction footer said +1; wrong, see §3).
  Following line :234 `dvd_x2x1_mod_three: in the mul case…`
  joins correctly. "field below" true as in E3.
- **E5** (:261): old exact/unique; following line :262
  `and gives the Branch B normalization y % 36 = 20.…` joins
  correctly. "`ht6` hypothesis of `no_rawSol` below" true in
  landed file (`no_rawSol` :3309, `ht6` hyp :3310, below insert).

Remaining `file:line`-style refs inside the insert block after
E1–E5 are only `R3:103-148`, `R3:150-208`, `R3:261-307`,
`R3:240-245` — references to the external checked R3 file, which
do not rot on insert. Correctly left alone.

## 2. Copy-ready final strings (apply to snippet only, one edit)

Order-independent (all old-strings unique); suggested order
E2–E5, then E1a, E1b, E1c. Strings below are byte-exact,
including trailing blank line in E1b and final newline in E1c.

### E1a — replace

Old:
```
-- comment at :3029 / `structure BridgeInputs` at :3037. Insert
-- this whole block there (with a blank line before and after);
```
New:
```
-- comment at :3029 / `structure BridgeInputs` at :3037. Insert
-- ONLY the text strictly between the INSERT BELOW / INSERT
-- ABOVE markers below (blank line before and after in target);
-- this audit header (lines above INSERT BELOW) does not land.
```

### E1b — insert immediately before the anchor line

Anchor (unchanged, stays after the inserted text):
```
/-- Local repunit, Finset-sum form matching Goormaghtigh.repunit. -/
```
Inserted text (12 lines, last line blank):
```
-- ===== INSERT BELOW: copy from the next line =====
/-! ## W1 glue closure (Check A)

Bodies verbatim from `h2_bridge_glue.lean` (sha256
0ca38491d0ad1481631fd8d4a7b1cb4eaca54be6d6cb996274d1d67234f3e47b),
adapted from the checked R3 file
`reductions/Goormaghtigh.goormaghtigh_conjecture.R1.H2.R3.lean`;
visibility-only adaptations (`private` on `repunit`,
`eq_repunit_of_mul`, `eq_repunit_of_rawSol`,
`ht6_and_y36_of_rawSol`). Credit: Gemini (Google) Neon High,
theorem guidance. -/

```

### E1c — append at end of file

```
-- ===== INSERT ABOVE: copy up to the previous line =====
```
(with terminating newline; file already ends with one after :319)

### E2 — replace

Old:
```
The conversion owed at bridge_full:2811-2818. Cancellation of the
```
New:
```
The conversion owed at the `RawSol.heq` interface above.
Cancellation of the
```

### E3 — replace

Old:
```
Discharges BridgeInputs.prime_factor, bridge_full:2864-2865. -/
```
New:
```
Discharges the `BridgeInputs.prime_factor` field below. -/
```

### E4 — replace

Old:
```
Discharges BridgeInputs.exists_prime_two_mod_three,
bridge_full:2869-2870. Same Nat.recOnMul pattern as
```
New:
```
Discharges the `BridgeInputs.exists_prime_two_mod_three` field
below. Same Nat.recOnMul pattern as
```

### E5 — replace

Old:
```
Discharges the ht6 hypothesis of no_rawSol, bridge_full:3001-3002,
```
New:
```
Discharges the `ht6` hypothesis of `no_rawSol` below,
```

## 3. Simulated post-edit state (in-memory apply, snippet untouched)

Applying §2 byte-exactly to the pinned snippet in memory gives a
deterministic result main can check the real apply against:

- 335 lines (319 +2 E1a +12 E1b +1 E1c +1 E2; E3/E4/E5 net 0).
- sha256
  `ea9865e0edb724b9b3bca9a65e6a4edfef304624b79585a60afcef50511c7663`
  — if the applied file's sha differs, the apply was not byte-exact
  (most likely suspects: E1b trailing blank line dropped, E1c final
  newline, editor whitespace). Investigate before re-pinning; do
  not just record whatever sha resulted.
- Marker lines at :93 (`INSERT BELOW`) and :335 (`INSERT ABOVE`);
  exactly **241 lines strictly between them** (11 provenance incl.
  trailing blank + 230 = snippet :91-319's 229 + E2's extra line).
  That 241-line block is what lands in the target; with the blank
  line each side, target lines below the insert point shift by
  exactly **+243** (e.g. `BridgeInputs` :3037→:3280,
  `prime_factor` :3070→:3313, `exists_prime_two_mod_three`
  :3075→:3318, `no_rawSol` :3309→:3552). swarm79's "~242, ±2" and
  "E2/E4 each add one net line" are superseded: E4 is net 0 and
  the exact shift is 243.
- `grep -c 'bridge_full:'` → 0. ✓ (swarm79 expectation correct)
- **Correction 1:** swarm79's `grep -n 'INSERT BELOW\|INSERT ABOVE'`
  → "exactly 2 hits" is wrong: E1a's new header itself contains
  both phrases, so that grep returns 4 hits (:11, :13, :93, :335).
  Use `grep -n '^-- ===== INSERT'` → exactly 2 hits, :93 and :335.
- **Correction 2:** naive declaration count
  `grep -cE '^(private )?(def|lemma|theorem) '` returns 17, not 16,
  because E1b's provenance line `theorem guidance. -/` matches.
  Use `grep -cE '^(private )?(def|lemma|theorem) [A-Za-z_][A-Za-z0-9_]*[ (:{]'`
  → 16 (the `.` after `guidance` excludes it). Verified =16 on the
  pre-edit snippet; simulation confirms 16 real declarations after.
- Zero `sorry|axiom|native_decide|admit|^import` hits, before and
  after (simulation). Diff of simulated vs original touches only
  the E1–E5 comment lines — confirmed line-by-line.

Nothing here changes swarm79 §1 items 3–8 (gate call, memory gate,
preflight, serialized Check A, imports-on-evidence, evidence
chain): still main-only, still not dispatch-ready until the memory
gate passes at a launch minute. W1 closes no curve/branch/H2.
Nothing committed/pushed/submitted without Jason approval.

## Friction footer

- Slowed by: little; the one real catch was that swarm79's own
  post-edit verification commands fail on swarm79's own E-strings
  (marker grep 4≠2, decl count 17≠16) — found only by simulating
  the apply, not by reading. Reading-only verification would have
  rubber-stamped both.
- Guessed: nothing. All counts/shas above are from counted
  old-string occurrences and a byte-exact in-memory simulation;
  the predicted post-edit sha is conditional on byte-exact apply
  (stated as such). Not checked (out of scope): target-context
  Lean validity — that is Check A, main-only, memory-gated.
- Rule that would help: any sheet proposing exact edits must
  simulate the apply (in memory / temp copy) and report the
  resulting sha + run its own verification greps against the
  simulated result before handing off. Cost: one short script.
  Measure: verification commands in handoff sheets that fail on
  first real use (this sheet: 2 of swarm79's 4 would have).
