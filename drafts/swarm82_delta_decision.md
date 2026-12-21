# swarm82 5/10 — delta variant landed vs swarm80 diff: accept variant vs C+B+D on top

2026-12-21 ~08:55 PST. Scope ONLY this file. NO Lean/git/heavy/dispatch;
nothing applied here. Decision owed per `swarm81_apply_order.md` §6
(step 5 STOP): main picks (i) accept landed variant `f03a7946…` as
superseding, or (ii) apply remaining hunks C+B+D on top of it.
Nothing committed/pushed/submitted without Jason approval for that push.

## Recommendation: (ii) C+B+D on top of the variant — keep variant's A

Apply swarm80 hunks C (docstring, +5), B (CHECK-ONLY `gp_path=`, +1 net),
D (BEGIN/END-FROZEN-LOG dump, +8) as a fresh mechanically generated diff
against the landed variant. Expected: 337 → 351 lines, pre-sha
`f03a79460103f439fcd4d9aa29ad9040cf3853a4e187dff0554ca9434def15ea`,
post-sha stated by the generator before main applies (scratch dry-run +
compile first, per swarm80 §0 protocol). Do NOT replace the variant's
one-line resolver with swarm80's `_resolve_gp()` — no functional gain,
extra churn. Bundle in the same Jason-approved push as the variant if it
is not yet pushed; if it is already pushed, a `--check-only` probe may
proceed on the variant but the slot should wait for the C+B+D push and a
re-probe (probe evidence is not scored slot evidence; see B below).

## Evidence (re-verified at writing, ~08:55 PST)

Current state, matching swarm81 §6 exactly for the wrapper:
- `drafts/delta_r2_t16_wrapper.py` 337 lines, sha256 `f03a7946…` (full
  above), `compile()` ok. Resolver at :66–67 (`import os, shutil` +
  one-liner: `$GP_BIN` > Sage-env gp if `.exists()` > `shutil.which`
  > `"gp"`); `gp_path={GP}` in START (:239), absent from CHECK-ONLY
  (:221–222); `BEGIN-FROZEN-LOG` count 0. Pins unchanged: script
  `ac991143…` (:63), export `dc65c5c4…` (:65), cap 300 (:68); frozen log
  `drafts/pari_20261220_t16_sgen_valuations.log` absent locally.
- Workflow has drifted AGAIN since swarm81 (~08:52): still 107 lines
  but sha now `769ebf452b034b4c2fa873590944ba523f6d9e5cc0f6b4cf5961af5603564dd`
  ≠ swarm81's `08ab809f…`. Relevant lines present as read: `GP_BIN`
  export (:71), `cp drafts/*.log slot-out/ … || true` (:98),
  `cp drafts/*.json` (:99), upload `slot-out/` `if: always()` (:102–107).
  What changed since `08ab809f…` is unknown here (no git in scope) —
  main re-shas and diffs before any push that quotes the workflow.

Why the variant's A is acceptable as-is:
- On GHA both resolvers take the `$GP_BIN` branch (workflow :71 exports
  `command -v gp`); locally both take the Sage-env gp when present and
  executable. The only divergences are pathological and fail closed:
  Sage path exists but is not executable (variant picks it, swarm80
  falls through to PATH) and no gp anywhere (variant `GP="gp"`,
  swarm80 the Sage path) — preflight refuses either way
  (`gp-not-executable`, wrapper :147–148). Cost is cosmetic only:
  duplicate `import os` (:50 and :66), mid-file import, one long line.
  Record the deviation from swarm79/80 text in the fold-in either way.

Why (i) accept-variant-alone is the weaker option:
- B missing ⇒ probe cannot prove gp identity. `CHECK-ONLY pass` proves
  some executable gp resolved, not that it is the apt PATH gp the
  acceptance recipe requires quoting (swarm79 §1.2/§4, swarm80 §2.4).
  START would reveal `gp_path=` only after the frozen log name is
  burned — exactly what the probe exists to de-risk.
- D missing ⇒ scored evidence depends on the workflow `cp` line
  instead of the pre-registered BEGIN-FROZEN-LOG extraction
  (swarm79 §3.1, swarm80 §2.5). That line is in a file that has now
  drifted twice in minutes (93-line anchor → `08ab809f…` →
  `769ebf45…`) and that phi H9 will edit again; its failure is
  swallowed (`|| true`, no copied-file/sha line in `slot.log`); the
  glob copies every `drafts/*.log` in the pushed tree (315 locally),
  so a stale same-name log would be copied into the artifact and is
  distinguishable from slot output only by START-line inspection,
  whereas under D a preflight REFUSE produces no BEGIN block at all.
  The cp'd file is byte-identical evidence when it works — but (i)
  requires rewriting the acceptance recipe around a moving,
  failure-silent mechanism to save a +14-line diff.
- C missing ⇒ resolver undocumented; and swarm80's C text is only true
  once B+D land (it claims `gp_path=` in CHECK-ONLY and the frozen-log
  dump), so C belongs with (ii), not as a standalone patch on (i).

Why (ii) is cheap and safe:
- +14 lines, no pin/gate/cap/workflow change; D prints text the wrapper
  already read for counts, unconditionally (defect/timeout logs are
  evidence too), after DONE and before DEFECT returns. Redundancy with
  the workflow `cp` (log in artifact twice: file + slot.log block) is
  harmless and cross-checkable — extraction sha vs cp'd file sha.
- Acceptance stays exactly swarm80 §2.4–5 with new pre/post shas
  substituted: probe quotes `gp_path=` = system PATH gp, swap REFUSE
  ⇒ stop (§2.2 waiver still a separate decision + push + re-probe),
  slot scored from the BEGIN/END extraction, never wrapper rc.
- Sha gate protects the apply: if the wrapper moves again before main
  applies, pre-sha mismatch = STOP and regenerate, never force.

Fallback if main still picks (i) (e.g. variant already pushed and slot
cannot wait): rewrite the acceptance recipe in the dispatch card
before dispatch — artifact file `pari_20261220_t16_sgen_valuations.log`
(not BEGIN extraction) as scored evidence, START timestamp/`gp_path=`
checked against slot.log DONE counts, frozen log verified absent from
the pushed tree, probe gp identity stated as inferred from workflow
`GP_BIN` export + CHECK-ONLY pass, wrapper `f03a7946…` and the pushed
workflow sha both quoted. Note: if the wrapper is touched at all
(e.g. adding B alone, +1 line, new sha), do C+B+D in the same touch.

FOLD: delta decision = (ii) C+B+D on top of landed variant f03a7946 (337→351 lines expected, fresh generated diff + post-sha, keep variant one-line resolver, deviation recorded); (i) accept-alone rejected because CHECK-ONLY lacks gp_path= (probe can't prove apt gp before burning frozen log) and scored evidence would depend on workflow cp drafts/*.log (|| true, all-logs glob, workflow sha drifted again 08ab809f→769ebf45 at 107 lines) instead of pre-registered BEGIN-FROZEN-LOG extraction; acceptance = swarm80 §2.4–5 with new shas, same Jason-approved push if variant unpushed, else probe may run but slot waits for C+B+D push + re-probe.
Friction: the workflow target drifted a second time between swarm81 (~08:52) and this sheet (~08:55) while the wrapper held still, so any decision resting on workflow text (option i) was written against a moving file. Rule: a decision sheet that relies on a second file's behaviour re-shas that file at writing and quotes the lines relied on; if it moved since the sheet that posed the decision, say so in the recommendation, not a footnote. Measure: workflow sha/lines and cp/GP_BIN lines quoted above; main's push quotes a workflow sha ≥769ebf45 or explains the difference.
