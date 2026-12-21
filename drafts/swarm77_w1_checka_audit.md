# swarm77 2/10 — w1_checka_snippet audit

2026-12-21. Scope ONLY this file. NO Lean/git/heavy CAS run by
this agent; all checks below are grep/sha/textual.
Inputs: `drafts/w1_checka_snippet.lean` (319 lines, sha256
`c8ae53a4e33fe57290144b1643b436a2ce72c708977b2a33430fb99b55a96048`)
vs `drafts/w1_gate_call_20261221.md` §3.2 (Check A) +
`drafts/assembly_wire_only_exact.md` (Route I). Target/glue
pins re-verified exact, no drift: `h2_spectral_bridge_full.lean`
3379 lines `72dc569a…c39c`; `h2_bridge_glue.lean` 311 lines
`0ca38491…e47b`. No `drafts/check_*assembly_w1*.log` exists;
W1 not landed, snippet not Lean-checked in target context.

## Verdict

**READY for main's serialized Check A, modulo two comment-only
fixes at insert time (§4) and the mem gate (§3) — which FAILS
at audit snapshot, so launch is deferred, not authorised here.**
Snippet is exactly the gate §3.2 16-decl closure, bodies
verbatim from glue modulo 4 visibility tokens, no
sorry/axiom/import, names collision-free in target. Check A
leaves all 10 `BridgeInputs` fields untouched (field/ht6
deletion = Check B, never combined); closes no curve/branch/H2.

## 1. Names / imports minimal

Decls (snippet :92–317): exactly 16 = 1 def + 15 lemmas/
theorems, glue order, 13 private + 3 public. Public, frozen
statements matching gate/assembly field shapes:
`prime_factor_of_rawSol (s) (p) (hp) (h) : p = 3 ∨ p % 3 = 1`
(:206; field :3070-71), `exists_prime_two_mod_three (n)
(hn : 1 < n) (h3 : n % 3 = 2) : ∃ p, p.Prime ∧ p ∣ n ∧
p % 3 = 2` (:238; field :3075-76), `ht6_of_rawSol (s)
(h8 : s.y % 12 = 8) : s.t % 6 = 1` (:317).

- Verbatim: every decl body byte-identical to glue modulo
  `private` on `repunit`, `eq_repunit_of_mul`,
  `eq_repunit_of_rawSol`, `ht6_and_y36_of_rawSol` (scripted
  per-decl diff, all 16 VERBATIM-mod-private) — exactly the
  adaptations the snippet header declares, no other token.
- Minimal closure: textual dependency graph — every private
  helper is used (`repunit_succ/add`→`two_mul/double/mod_of_one/
  geom_identity`; `geom_identity`→`eq_repunit_of_mul`→
  `eq_repunit_of_rawSol`; `prime_dvd_x2x1`→public prime +
  `dvd_x2x1_mod_three`; `two_mul/double/mod_of_one/not_nine_dvd/
  eq_repunit_of_rawSol/dvd_x2x1_mod_three`→`ht6_and_y36`→
  `ht6_of_rawSol`). No dead decl; nothing droppable without
  breaking a public statement. Note assembly step-7's skip of
  `dvd_x2x1_mod_three` correctly does NOT apply (ht6 needs
  it), and assembly step-4 `closed_mod4` is W2, absent here.
- Excluded, absent as decls (comment-only mentions):
  glue `RawSol` (target `RawSol` :3012 used; importing
  `h2_bridge_glue` forbidden — duplicate-type defeq trap,
  assembly Route I), `repunit_three`, `mul_of_eq_repunit`,
  `repunit_eq_of_rawSol`, `y36_of_rawSol`. Similar included
  names `eq_repunit_of_mul/of_rawSol` are distinct, present.
- Collisions in target: none. 14/16 names zero hits;
  `repunit` hits are comments/qualified `Goormaghtigh.repunit`/
  `repunit_sum_eq_of_rawSol` only (no decl; `open
  OAI.NumberTheory.Beal[.Cyclic]` :2992 brings no `repunit`
  decl in oai-lean grep), so `private def repunit` inside
  `GoormaghtighH2Spectral` (reopened :2990) is free — stale
  replace-with-`Goormaghtigh.repunit` instruction correctly
  marked superseded. `exists_prime_two_mod_three` hits are
  only the field (:3075, becomes `BridgeInputs.…`) + use
  site `H.…` (:3155): Check A theorem coexists, no shadow;
  field deletion/use-site rewrite stays Check B.
- Insert point verified: after `pronic19` ends :3028
  (`1056, 1260, 1332, 1560, 1640, 1892, 1980]`), before
  section comment :3029 / `BridgeInputs` :3037; `RawSol`
  :3012 already in scope. Blank line before/after.
- Imports: snippet has none — correct. Target :1-13 already
  has `Mathlib.Tactic.NormNum`, `Mathlib.Tactic.IntervalCases`
  (2 of glue's 8 imports :35-42); the snippet's six candidates
  are exactly glue-minus-those-two, i.e. minimal candidate
  set, add-only-on-unknown-identifier, one per re-check,
  never wholesale Mathlib, never `h2_bridge_glue`:
  `Mathlib.Algebra.BigOperators.Group.Finset.Basic`
  (∑/`Finset.sum_range_succ/add` — target already uses ∑,
  `Finset.mul_sum/sum_congr`, so may be transitive),
  `Mathlib.Data.Nat.Factorization.Induction` (`Nat.recOnMul`;
  target has only `…Factorization.Basic` :3 — assembly step 7
  flags this), `Mathlib.Data.ZMod.Basic`
  (`ZMod.natCast_eq_zero_iff`), `Mathlib.FieldTheory.Finite.Basic`
  (`ZMod.pow_card_sub_one_eq_one`; target has
  `FieldTheory.IsAlgClosed.Basic`, transitivity unproven),
  `Mathlib.Tactic.NormNum.Prime` (prime `norm_num`s; assembly:
  only if demanded), `Mathlib.Tactic.Ring` (`ring` already
  used 56× in target, header says core — likeliest unneeded,
  keep last). Which are actually needed is evidence-driven
  at Check A; pre-adding any would violate minimal-imports.

## 2. sorry / axiom scan

Clean. Grep of snippet for `sorry|axiom|native_decide|admit`
and `^import `: **zero hits** (not even in comments — header
says "not Lean-checked", carries no DRAFT/UNCHECKED token,
per gate §3.2). No `#print axioms` in snippet (that is
Check C scratch, never landed). `decide` once (:145,
`ZMod 9` exhaustion in `not_nine_dvd`) — kernel `decide`,
not `native_decide`, so no `Lean.ofReduceBool` expected;
axiom expectation ⊆ {propext, Classical.choice, Quot.sound}
remains Check C's to prove, not claimed here.

## 3. Exact main serialized check command + mem gate

Main only, serialized, one Lean at a time, swarm/heavy CAS
quiesced. Gate call (A or B) recorded in log header BEFORE
any edit (gate §3.1.1); this audit does not make that call.

Mem gate (gate §2, recommended B): `reqFree=1024Mi` AND
SwapFree ≥512 MiB, launch-minute `/proc/meminfo`, bare-PASS-
defer rider (bare clearance or PASS under residual load =
defer; real margin required), re-read before EACH check
A–D, stop between checks on FAIL, never lower to fit, OOM
on A = stop + reprice upward, no same-gate retry. Fallback
A (only if B declined, conditions gate §2): `reqFree=300Mi`,
MemAvailable ≥307,200 KiB + rider + margin number pinned
before quiesce. Audit snapshot (swarm running, NOT a launch
reading): MemAvailable 227,956→276,772 kB (~223–270 MiB),
SwapFree ~711–736 MB, Balloon ~6.44 GB — **fails B and
fails A**; defer until quiesced launch-minute re-read.
φ never shares this slot/band; A+B never combined.

Preflight (any failure = STOP): re-pin target/glue sha256
vs §Verdict; field-count grep = 10; `test -x
~/.elan/bin/lean` (bare `lean` EXIT:127 trap; version
4.34.1 `5045d0056…`); oleans present (verified this audit:
`h2_t20_t21_finite.olean` `1a689fd4…`,
`h2_t22_y4096_ext.olean` `caec2c0b…` — main re-pins full
sha in header; missing/stale = separate pre-slot, W1 does
not rebuild); `test ! -e drafts/check_20261221_assembly_w1_glue.log`
(never overwrite; new attempt = new log name).

Check A command (after insert, gate PASS; START header
first: timestamp, step=A, cap=900, gate option, launch-
minute avail=/balloon=/swapFree=, reqFree=, computed
memGate=PASS/FAIL, sha256 of exact bytes checked,
`lean_path=`, `mutations_pre_registered=`; peak RSS via
python `resource.getrusage(RUSAGE_CHILDREN).ru_maxrss`
wrapper, semantics stated — `/usr/bin/time` absent; NOT
`h2_check.sh` as-is):

```sh
cd ~/workspace/goormaghtigh-lean
LEAN_PATH=/home/hatch/workspace/goormaghtigh-lean:/home/hatch/workspace/oai-lean:/home/hatch/workspace/mathlib4/.lake/build/lib/lean:/home/hatch/workspace/mathlib4/.lake/packages/LeanSearchClient/.lake/build/lib/lean:/home/hatch/workspace/mathlib4/.lake/packages/Qq/.lake/build/lib/lean:/home/hatch/workspace/mathlib4/.lake/packages/aesop/.lake/build/lib/lean:/home/hatch/workspace/mathlib4/.lake/packages/batteries/.lake/build/lib/lean:/home/hatch/workspace/mathlib4/.lake/packages/importGraph/.lake/build/lib/lean:/home/hatch/workspace/mathlib4/.lake/packages/plausible/.lake/build/lib/lean:/home/hatch/workspace/mathlib4/.lake/packages/proofwidgets/.lake/build/lib/lean \
  timeout 900 ~/.elan/bin/lean -j1 -s65536 h2_spectral_bridge_full.lean
# log: drafts/check_20261221_assembly_w1_glue.log
# end of log mandatory: wall, peak RSS, EXIT:<n>
```

(LEAN_PATH verbatim from `drafts/check_20261219_bridge_wiring.log`.)
EXIT discipline (gate §4): EXIT:0 gates Check B; missing
RESULT/EXIT line = failure even on process exit 0; first
non-EXIT:0 stops A→B→C→D; unknown identifier = add ONE
candidate import (§1) + re-check under new log name; body
break on real `RawSol` = fix in place, one lemma per check,
never re-add a field, never weaken the 3 frozen statements;
cap expiry/OOM = record + reprice, never silent raise/retry.

## 4. Comment-only fixes at insert (not blockers)

1. Stale line refs copied from glue section comments:
   snippet :148 `bridge_full:2811-2818`, :167 `2864-2865`,
   :233 `2869-2870`, :261 `3001-3002` — current anchors are
   fields :3070-71/:3075-76, `no_rawSol` :3309. Update or
   drop line numbers on insert; do not land stale refs.
2. "Insert this whole block" (snippet header) is ambiguous
   re its 90-line header: insert code from :91 (`/-- Local
   repunit…`) + a short provenance comment (glue sha, R3
   origin, credit), not the full audit header verbatim.

## Friction footer

- Slowed by: nothing material — pins, anchors, decl diff,
  and LEAN_PATH all re-derived by grep/sha in minutes; the
  only archaeology was confirming the six import candidates
  = glue imports minus target's existing two.
- Guessed: nothing load-bearing. Unmeasured, labelled:
  which candidate imports Check A actually needs
  (transitivity through OAI/IsAlgClosed/finite-cert imports
  unknown without running Lean, forbidden here), Class-M
  peak RSS, and whether 1024 MiB suffices — Check A under
  gate B is the measurement probe (gate §0), not proof.
- Rule that would help: snippets carry insert-ready code
  delimited explicitly (e.g. `-- INSERT BELOW` / `-- INSERT
  ABOVE` markers) with line refs re-based to current target
  anchors at snippet-write time, so main's insert is a pure
  copy with zero comment surgery inside the serialized slot;
  measure = comment edits made during a check slot. Keep if
  next snippet lands copy-only.
