# Fold: assembly kill GHA failure (run 50851678582)

Scope: this file only. No Lean/git/heavy CAS run by author.

## Artefact

- Target `h2_y_mod4_eq2_kill.lean` (1967 lines, sha256
  `2416665e891067a056bcb8eb82116765c5b5f20be67daa6a42bc7ed5a35388b6`
  at writing), kind=lean, GHA run 50851678582, completed failure.
- Sole error in slot.log:
  `h2_y_mod4_eq2_kill.lean:130:47: error: unsolved goals`, EXIT:1.
- Line 130, in private `prime_mod_three_eq_one_of_quad_root`:
  `exact hq3 ((Nat.prime_dvd_prime_iff_eq hq (by norm_num)).mp h3)`
  Column 47 is the `(by norm_num)` block. Its goal is `Nat.Prime 3`
  (second argument of `Nat.prime_dvd_prime_iff_eq`, signature
  `(pp : p.Prime) (qp : q.Prime) : p ∣ q ↔ p = q`,
  Mathlib/Data/Nat/Prime/Defs.lean:188).
- Root cause (diagnosis, not yet gate-verified): the file imports
  `Mathlib.Tactic.NormNum` (:2) but no norm_num prime extension, so
  `norm_num` leaves `Nat.Prime 3` unsolved. This is an import/tactic
  gap in a copied proof body, not a math failure: `q ∣ 3`, `hq`,
  `hq3 : q ≠ 3` are all in hand and the step is sound.

## Ceiling — what this failure does and does not mean

- The y%4=2 kill (`h2_y_mod4_eq2_impossible`, wiring owed into
  BridgeInputs field `closed_mod4`) is **not checked** at this sha.
  Any prior "kill exists" wording must carry "unchecked, one-line
  tactic fix owed" until a green slot.log lands. Do not quote the
  kill as discharged, and do not wire field 6→7→4 on its strength.
- Nothing else in the file is implicated: elaboration reached :130
  and reported no other error, but Lean stops reporting usefully
  after failure in a declaration chain — downstream declarations are
  unverified, not verified. H2 open, ~81%/55% judgement unchanged,
  leaf R1.H2.R1.H1 Branch A first, nothing solved/uploadable.
- Venue note: this target has no OAI imports, so GHA parallel was
  the right venue; the failure is content, not venue/balloon.

## Fix (main applies; one line, no new import)

Replace `(by norm_num)` at :130 with `Nat.prime_three`
(Mathlib/Data/Nat/Prime/Defs.lean:173, `theorem prime_three :
Prime 3`, already transitively imported via
`Mathlib.Data.Nat.Prime.Basic` :15). Preferred over adding a
norm_num-extension import: smaller import closure, LTS-friendlier.
Do not edit any other copied body in the same commit; if a second
error surfaces downstream, it gets its own fold.

## Acceptance for the rerun

1. Same dispatch shape: kind=lean, target
   `h2_y_mod4_eq2_kill.lean`, timeout_minutes=60, parallel-safe.
2. Parse artefact slot.log, not run conclusion: EXIT:0 + head sha
   (post-fix commit) + peak RSS recorded.
3. Axioms scratch on `h2_y_mod4_eq2_impossible` ⊆
   {propext, Classical.choice, Quot.sound}; sorryAx = FAIL.
   (Kill file carries a `#print axioms` near :1964 per earlier
   audit — LTS flag; strip/relocate before any LTS packaging,
   not in this fix commit.)
4. Same-turn fold: STATUS/status_2217 headline kill wording
   upgraded only on green log; OBLIGATIONS field `closed_mod4`
   wiring unblocked, fields 6→7→4 order unchanged.
5. If rerun fails at a new site: fold verbatim, one fix per slot,
   no batch-editing copied bodies on speculation.

## Friction footer

- Trouble: a "kill exists" artefact sat quoted for days before its
  first serialized/GHA check exposed a one-token tactic gap;
  prep:gate again — existence of a proof file ≠ checked proof.
- Rule: every quoted kill/bridge file carries its last check
  artefact (run id + EXIT + sha) in the same line; a file with no
  green log is labelled UNCHECKED wherever quoted, and wiring
  briefs may not consume it. Copied bodies get a definitions-load /
  first-check slot in the same swarm they land, not at wiring time.
- Measure: next swarm, count quoted Lean files lacking a green
  slot.log reference; target 0. This lane's next artefact must be
  the rerun slot.log, not another assembly sheet.
