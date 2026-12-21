# swarm94 3/10 — bank slot.log EXIT: theory B1 50854335906 + C1 50854345325

Checked 2026-12-21 ~09:46 PST (17:46Z) via light `gh` only
(`gh run view` + `gh run download` to workspace scratch, deleted after).
No Lean/git/heavy/dispatch by this agent. Scope ONLY this file: no
`banked_*.log` copies created here; sha256 below pins each `slot.log`
so main can bank verbatim copies under the usual names if wanted
(`drafts/banked_20261221_theory_b1_50854335906.log`,
`drafts/banked_20261221_theory_c1_50854345325.log`).
Scoring is by `slot.log` EXIT, never workflow conclusion.
H2 OPEN; both files statement-only, zero instances, discharge nothing.

## B1 — 50854335906 — EXIT:0 CHECKED (statement only)

- Run: heavy-slot, workflow_dispatch, branch
  `Goormaghtigh.goormaghtigh_conjecture.R1.H2`,
  head `a8ca9815e1e880e978f1048ab76d58306eabb54f` (a8ca981),
  created 2026-12-21T17:08:53Z, updated 17:10:44Z,
  workflow conclusion success (recorded, not scored).
  https://github.com/JasonSandoz/goormaghtigh-lean/actions/runs/50854335906
- slot.log: `kind: lean`, `target: drafts/theory_b1_selmer.lean`,
  `args:` (empty), `head: a8ca9815e1e880e978f1048ab76d58306eabb54f`,
  Lean 4.34.1, `timeout 900 lean -j1 -s65536 drafts/theory_b1_selmer.lean`,
  wall 0:01.40, `elapsed_seconds: 1`, max RSS 2278392 kB,
  `Exit status: 0`, **`EXIT:0`**. No `RESULT` line (lean kind;
  EXIT is the acceptance line, as in banked B2/C2 logs).
- slot.log size 1760 B, sha256
  `c5187f38bb535189c45616b67c300344a4a506f4bfaf3b2d7f563977ba9dac0a`.
- Verdict: B1 statement file (93 lines, `AmbientInjection` weak vs
  `AmbientExhausts` strong) is now **CHECKED EXIT:0 at a8ca981**,
  superseding swarm93 "dispatched, no banked EXIT, UNCHECKED".
  Discharge still owed everywhere: B1-weak needs delta_class <= B
  (tightest B=2 t9/t12, Route A dead, R2 identification-only,
  R4/R6 Jason-gated/deferred), B1-strong only at certify curves
  modulo B2a-rows. Checked statement pays zero math debt.

## C1 — 50854345325 — EXIT:1 FAILED, still UNCHECKED

- Run: heavy-slot, workflow_dispatch, same branch,
  head `a8ca9815e1e880e978f1048ab76d58306eabb54f` (a8ca981),
  created 2026-12-21T17:08:56Z, updated 17:10:42Z,
  workflow conclusion failure (recorded, not scored).
  https://github.com/JasonSandoz/goormaghtigh-lean/actions/runs/50854345325
- slot.log: `kind: lean`, `target: drafts/theory_c1_coleman.lean`,
  `args:` (empty), `head: a8ca9815e1e880e978f1048ab76d58306eabb54f`,
  Lean 4.34.1, `timeout 900 lean -j1 -s65536 drafts/theory_c1_coleman.lean`,
  wall 0:00.24, `elapsed_seconds: 0`, max RSS 492268 kB,
  `Exit status: 1`, **`EXIT:1`**. No `RESULT` line.
- slot.log size 8474 B, sha256
  `e7dda817e974d85c5d9a3039eb1d5000a479119aada8e2111657992eda6de3b8`.
- Errors (all elaboration, first at line 67): synthInstanceFailed
  `LE ℕ`, `OfNat ℕ 3`, `HSub ℕ Nat Nat` (67/69, repeated 102/103);
  `OfNat ℤ 0` (90/107/122/138); unknown identifier
  `AnnihilatorVanishes` (119) / `AnnihilatorVanishesGlobal` (133)
  via autoImplicit; `rw` motive failure (139) downstream of those.
- Root cause, grep-verified this slot: `drafts/theory_c1_coleman.lean`
  has **0 `import` lines** — unique among theory files
  (B1 3, B2 3, C2 1: `Mathlib.Tactic.Ring`). With no Mathlib import,
  Nat/Int order/numeral/subtraction instances are absent, the two
  structures never elaborate, and the consumer theorems fail.
  No sorry/admit/axiom text in B1 or C1 (grep this slot).
- Verdict: C1 statement file (153 lines) is **FAILED EXIT:1 at
  a8ca981, UNCHECKED — never quote as checked**. Fix owed before any
  consumer wiring cites it: add a minimal Mathlib import supplying
  the Nat/Int instances (sibling pattern; exact minimal module is
  main's preflight call, untested here), redispatch lean slot,
  bank new slot.log EXIT + sha. Discharge (true-Ann etc.) is a
  separate, later debt; this failure is purely the statement file.

FOLD: B1 50854335906 slot.log EXIT:0 at a8ca981 (1760 B, sha256
c5187f38bb535189c45616b67c300344a4a506f4bfaf3b2d7f563977ba9dac0a) —
B1 statement CHECKED, discharge still owed (delta_class/B2a-rows);
C1 50854345325 slot.log EXIT:1 at a8ca981 (8474 B, sha256
e7dda817e974d85c5d9a3039eb1d5000a479119aada8e2111657992eda6de3b8) —
C1 statement FAILED/UNCHECKED, root cause 0 imports, fix = minimal
Mathlib import + redispatch + bank new EXIT before citing C1.
Friction: a theory file with zero imports was dispatched and sat
"in flight/UNCHECKED" through swarm93 while its EXIT:1 was already
in the artefact — smallest rule: dispatch preflight for lean kind
asserts target has >=1 `import` line (or explicit no-import waiver)
and every dispatched theory run gets its slot.log EXIT banked at
the next fold, success or failure, never left as "dispatched".
