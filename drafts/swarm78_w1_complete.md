# swarm78 6/10 — Is `drafts/w1_checka_snippet.lean` complete or skeleton?

2026-12-21. Scope ONLY this file. NO Lean/git/heavy CAS/dispatch
run by this agent; checks below are grep/sha/`/proc/meminfo` only.
Sources: `drafts/w1_checka_snippet.lean` (319 lines, sha256
`c8ae53a4…6048`, re-verified unchanged this run),
`drafts/swarm77_w1_checka_audit.md` (191 lines). Target/glue pins
re-verified unchanged: `h2_spectral_bridge_full.lean`
`72dc569a…c39c`, `h2_bridge_glue.lean` `0ca38491…e47b`.
No `drafts/check_*assembly_w1*.log` exists.

## Verdict

**Complete as a snippet — not a skeleton. Not yet dispatchable
this minute, and not yet dispatched/landed.** The distinction
matters: nothing is missing *inside* the 16 declarations; what
is missing is entirely around them (insert surgery, gate call,
memory gate, serialized check, log). Per swarm77 audit:
"READY for main's serialized Check A, modulo two comment-only
fixes at insert time and the mem gate — which FAILS at audit
snapshot, so launch is deferred." That still holds verbatim.

Evidence it is complete, not skeleton:

- Exactly 16 declarations (grep count re-verified: 16 =
  1 `private def repunit` + 15 lemmas/theorems, 13 private +
  3 public), glue order, every body byte-identical to
  `h2_bridge_glue.lean` modulo the 4 declared `private`
  visibility tokens (swarm77 per-decl diff: all 16
  VERBATIM-mod-private). No stub bodies, no placeholders.
- Zero hits for `sorry|axiom|native_decide|admit|^import`
  (re-grepped this run; sole grep hit is the header words
  "INSERT POINT"). Sole `decide` is kernel `decide` on
  `ZMod 9` in `not_nine_dvd` (:145).
- Minimal closure, no dead decl, no missing helper: every
  private helper is used; excluded glue decls (`RawSol`,
  `repunit_three`, `mul_of_eq_repunit`, `repunit_eq_of_rawSol`,
  `y36_of_rawSol`) are correctly absent/comment-only.
- 3 public statements frozen and matching `BridgeInputs`
  field shapes: `prime_factor_of_rawSol` (:206),
  `exists_prime_two_mod_three` (:238), `ht6_of_rawSol` (:317).
- Names collision-free in target; insert point pinned
  (after `pronic19` ends :3028, before section comment :3029 /
  `BridgeInputs` :3037, inside `GoormaghtighH2Spectral`,
  target `RawSol` :3012 in scope).
- It is explicitly *not standalone* and *not Lean-checked in
  target context* (snippet header STATUS) — by design, not by
  incompleteness: glue original checked EXIT:0 on record, but
  the copy in target context has never been elaborated.

## Exact missing pieces to make dispatch-ready

In dispatch order; items 1–2 are snippet edits (do them
*before* the serialized slot so insert is pure copy), 3–7 are
main-only launch conditions, 8 is the evidence that closes it.
None requires new mathematics or new declarations.

1. **Delimit the insert block.** Header says "Insert this whole
   block" (:10) but the insertable code starts at :91
   (`/-- Local repunit…`); lines 1–90 are the audit header and
   must not land verbatim. Missing: explicit `-- INSERT BELOW`
   / `-- INSERT ABOVE` markers (or equivalent) plus the short
   provenance comment that *does* land (glue sha
   `0ca38491…e47b`, R3 origin, Gemini Neon High credit).
   Until then main must do comment surgery inside the slot.
2. **Re-base 4 stale line refs** copied from glue section
   comments: snippet :148 `bridge_full:2811-2818`, :167
   `2864-2865`, :233 `2869-2870`, :261 `3001-3002`. Current
   anchors: fields :3070-71 / :3075-76, `no_rawSol` :3309.
   Update or drop the numbers; do not land stale refs.
   (Items 1–2 are swarm77 §4, both comment-only, neither a
   content blocker — but both are "missing pieces" for a
   copy-only dispatch.)
3. **Gate call recorded before any edit**: A-vs-B decision in
   log header (gate §3.1.1, `drafts/w1_gate_call_20261221.md`).
   Check A leaves all 10 `BridgeInputs` fields untouched;
   field/ht6 deletion is Check B, never combined with A.
   This agent does not make that call.
4. **Memory gate PASS at launch minute** — currently the
   binding blocker. Recommended gate B: `reqFree=1024Mi` AND
   SwapFree ≥512 MiB, bare-PASS-defer rider, re-read before
   EACH check A–D, never lowered to fit. Snapshot this run
   (swarm running, NOT a launch reading): MemAvailable
   182,652 kB (~178 MiB), SwapFree 716,408 kB, Balloon
   6,443,824 kB (~6.44 GB) — fails gate B (1024 MiB) and fails
   fallback A (300 MiB) by a wide margin; worse than swarm77's
   223–270 MiB snapshot. Requires quiesced swarm/heavy CAS
   and a launch-minute re-read with real margin.
5. **Preflight re-pins by main**: target/glue sha256 vs above,
   field-count grep = 10, `test -x ~/.elan/bin/lean` (bare
   `lean` EXIT:127 trap; 4.34.1), oleans present
   (`h2_t20_t21_finite.olean`, `h2_t22_y4096_ext.olean`;
   missing/stale = separate pre-slot, W1 does not rebuild),
   `test ! -e drafts/check_20261221_assembly_w1_glue.log`
   (never overwrite; new attempt = new log name).
6. **The serialized Check A itself** (main only, one Lean at
   a time): insert at :3028/:3029 with blank lines, then
   `timeout 900 ~/.elan/bin/lean -j1 -s65536
   h2_spectral_bridge_full.lean` with the pinned LEAN_PATH
   (verbatim command + START-header fields + peak-RSS wrapper
   in swarm77 §3), log
   `drafts/check_20261221_assembly_w1_glue.log` ending with
   wall / peak RSS / `EXIT:<n>`. Missing RESULT/EXIT line =
   failure even on process exit 0.
7. **Import resolution, evidence-driven only**: snippet has no
   imports (correct). Which of the six candidates
   (`Mathlib.Algebra.BigOperators.Group.Finset.Basic`,
   `Mathlib.Data.Nat.Factorization.Induction`,
   `Mathlib.Data.ZMod.Basic`, `Mathlib.FieldTheory.Finite.Basic`,
   `Mathlib.Tactic.NormNum.Prime`, `Mathlib.Tactic.Ring`) are
   actually needed is unknown until Check A runs; add only on
   unknown-identifier failure, one per re-check under a new
   log name, never wholesale Mathlib, never `h2_bridge_glue`.
   This is a contingency, not a known gap — pre-adding any
   would violate minimal-imports.
8. **Post-check evidence chain** (what "done" looks like, all
   currently absent): Check A EXIT:0 log → Check B (field/ht6
   deletion + use-site rewrite, separate slot) → Check C
   `#print axioms` scratch (never landed; expectation
   ⊆ {propext, Classical.choice, Quot.sound}) → Check D per
   gate. W1 closes no curve, no branch, not H2; the 8 fields
   remaining after Check B stay labelled obligations. Nothing
   committed/pushed/submitted without Jason approval.

Explicitly NOT missing: any declaration, proof body, helper,
public statement, or mathematical argument. If Check A fails
on a body against the real target `RawSol`, that is a new
finding to fix in place one lemma per check (gate §4) — not
evidence the snippet was a skeleton.

## Friction footer

- Slowed by: nothing material. Answer was already in swarm77;
  this run only re-verified pins/counts/mem snapshot by
  grep/sha (minutes). The one judgement call was framing:
  "complete" (content) vs "dispatch-ready" (launch conditions)
  vs "landed" (evidence) are three different states and the
  brief's binary complete-or-skeleton invites conflating them.
- Guessed: nothing load-bearing. Unmeasured, labelled: which
  candidate imports Check A needs, Class-M peak RSS, whether
  1024 MiB suffices, and when MemAvailable recovers enough
  under quiesce (snapshot worsened since swarm77, but that is
  under swarm load, not a launch reading).
- Rule that would help: snippet briefs/audits state the three
  states separately (content-complete? dispatch-ready?
  landed-with-log?) so a follow-up swarm slot is not spent
  re-deriving a verdict the prior audit already gave; and
  snippets ship with INSERT markers + re-based refs (items
  1–2 above, same rule as swarm77 footer — still unapplied,
  so keep it). Measure: swarm slots spent re-asking a settled
  verdict; comment edits inside a check slot.
