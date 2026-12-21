# swarm78 10/10 — fold prep: GHA run 50847253259 landing checklist

Scope ONLY this file. NO Lean/git/heavy CAS/dispatch by author;
nothing committed/pushed/submitted. This is the checklist main
executes in the same turn the run lands — it pre-registers the
fold so the result is banked with its labels, not quoted bare
and reconstructed later. Run 50847253259 does not yet appear in
any repo .md (checked at writing); the last recorded slots are
φ t10 Lean run 50845845193 and t9 paircheck gp run 50846501482
(`drafts/r1h1_t9_close.md`, `drafts/r1h1_gha_queue.md`), so §0
identity verification is mandatory, not ceremony.

## 0. Identity / provenance — capture before any fold

- [ ] Run URL + run id 50847253259 + workflow (`heavy-slot.yml`)
      + kind (gp/lean) + target path + inputs
      (timeout_minutes, parisize/env if any) + dispatch time +
      conclusion. If target/kind is not what main expected,
      STOP: fold nothing, report the mismatch first.
- [ ] **headSha as reported by GHA** — expected `68807b0`
      (the committed `drafts/t9_paircheck_ready.gp` pin per
      `r1h1_t9_close.md`). Record it verbatim; if it differs,
      the fold names the actual sha and §4 is re-priced.
- [ ] Downloaded `slot.log` banked in `drafts/` under a fresh
      dated name (never overwrite a prior log): EXIT line,
      elapsed, peak RSS, runner GP/Lean version (apt pari-gp ≠
      Sage-env 2.17.4 — version travels with the result),
      last HEARTBEAT/STAGE line if it died.
- [ ] Script/file sha256 of what actually ran, checked against
      its pin (paircheck ready script pin `9641f542…68b54` per
      `drafts/swarm77_t9_paircheck_audit.md`). Drift = VOID
      branch, do not adapt constants to fit.
- [ ] The three unrecorded supersessions from the swarm77
      audit, recorded explicitly in the fold (cap 600s header
      vs card 300s; gate B+D vs sheets' ≥2 GiB — moot on
      runner, 14 GiB available; ready script replacing the
      generator+F2-preflight artefact path). Omitted = result
      is quoted "template-faithful-but-discipline-unrecorded",
      never silently upgraded.

## 1. Decision branch (pre-registered; pick exactly one)

- **PASS** — EXIT:0 + exact RESULT line + expected sign
  patterns + verifier PASS in the same slot. For paircheck:
  σ pairing identification confirmed, t9 cond1=0 is genuine.
  Pays: pairing values only. Does NOT pay: cond1→1, GRH
  label, halving/cond2 (still blocked, Γ=⟨D0⟩), any curve,
  Branch A, H2. Next t9 step (repair input D1/enlarged Γ,
  `drafts/finish_t9.md` §2/§4) is staffed only when Jason's
  one-reduction-at-a-time sequencing reaches t9.
- **Sign failure** — EXIT:0 but signs/RESULT mismatch: σ
  rerun forced, export constants suspect. Fold as a finding,
  do not adapt constants, do not rerun hoping for different
  signs; next step is a fresh pre-registered sheet.
- **VOID** — EXIT:124 / OOM / missing RESULT / pin drift /
  cancelled: record EXIT + last HEARTBEAT/STAGE + peak RSS,
  diagnose, reprice under a new sheet. No in-slot cap
  extension, no same-shape retry (φ t10 OOM shape rule
  applies by analogy: EXIT:-9 shape is never retried as-is).
- RESULT alone is not done in any branch: acceptance bundle =
  run URL + slot.log + verifier same slot + docs fold (§2)
  same turn.

## 2. Which .md files get folded, in what order

Material change ⇒ all relevant .md updated same turn (Jason's
standing rule), STATUS first since README/plan link to it and
must never contradict it:

1. `STATUS.md` — new dated top fold ("As of 2026-12-21 …,
   swarm78 fold"): branch taken (§1), run id + headSha +
   log name, labels whole (§3), what it pays / does not pay,
   superseded next-step clause named explicitly (the
   "t9 paircheck gate" item in the current Next list),
   % estimates restated only if repriced — a paircheck PASS
   alone does not move ~81%/~55%; say "unchanged" rather
   than silently dropping them. H2 OPEN stated.
2. `plan.md` (+ `h2_plan.md` if its paircheck line is live) —
   retire/reprice the "t9 paircheck — ≥2 GiB gate / light
   lane" items (plan.md L93, L2404, L2527ff): venue is now
   GHA heavy-slot, local ≥2 GiB gate text must not survive
   as if still governing; next t9 item becomes repair-input
   staffing gated on sequencing, not a rerun.
3. `README.md` — only if it quotes t9/paircheck state
   (L1857 area): sync the one line to STATUS wording,
   labels whole; no new claims introduced in README.
4. `OBLIGATIONS.md` — only if a labelled hypothesis changes
   status (paircheck PASS discharges no B1/B2/C1/C2 theory
   field; expected edit: none — record "checked, no change"
   in the fold rather than editing for show).
5. `agents.md` — friction rule from §5 footer folded into
   the self-improving loop if the landing exposed friction
   (e.g. §4 push question); cond-quote rule (s=kerDim in
   same sentence) already there — cite, don't duplicate.
6. Drafts: `drafts/r1h1_t9_close.md` GHA-slot section updated
   or superseded-by pointer to the banked log (its run
   50846501482 line must not be left reading as the live
   slot if 50847253259 superseded it — name which run is
   authoritative and what happened to the other);
   `drafts/r1h1_gha_queue.md` queue line advanced (next
   heavy slot named, one at a time, concurrency group);
   this sheet marked folded with date + branch.

## 3. Labels that must travel whole (never quote bare)

Any t9 number in the fold carries, in the same sentence:
**v3 + GRH-conditional + kerDim 4 / threshold 6 / slack 2 +
kerDimUpper=4 + s=4=kerDim + cond1=0 / kerSigmaDim=1 +
isoUsed=0 + depUsed=0 + clgp order 2 + verifier PASS
(0 errors, 2 warnings)**; export pin
`drafts/t9_selmer_fast_v3.json` sha256 `7158fdee…21944`;
ker σ = ⟨v⟩, v=(1,0,1,1), rank σ=3<s=4. A cond1 quote
without `s=4=kerDim` + GRH label is void on sight; the
2026-12-19 cond1=1 (σ on ⟨d0⟩, s=1) stays void and is never
revived by a paircheck PASS. Runner labels travel too:
GHA heavy-slot venue, headSha (§4), apt pari-gp version,
cap actually in force. δ_class ≤ 2 (tightest slack, with
t12) remains the GRH-removal gate — untouched by this run.

## 4. headSha 68807b0 vs local 1a789ab — PUSH QUESTION (Jason/main)

**Flagged, not acted on: do not push.** The GHA run executed
headSha `68807b0`; the local paircheck fix sits at `1a789ab`,
unpushed. Therefore whatever lands tested the **pre-fix**
script, and the fold must say so in those words. Before the
result is quoted as settling anything, main classifies the
68807b0→1a789ab diff (author ran no git; classification is
main's, from the actual diff):

- If the fix is cosmetic/logging-only: fold records that
  classification + who made it, result stands for the
  mathematics, push still needs Jason's fresh approval for
  that specific push ("defaults go" / prior push approvals
  are not a blanket licence).
- If the fix touches constants, signs, template, or
  acceptance logic: the landed result is **provisional at
  best** — fold it as "pre-fix headSha, superseded script",
  do not bank it as the paircheck gate, and the rerun at
  the fixed head is a new dispatch that first needs Jason's
  approval to push `1a789ab` (nothing pushed without it),
  then a fresh run id recorded against the new headSha.
- Either way the question put to Jason is one line: "push
  local 1a789ab (paircheck fix) so GHA tests the fixed
  script, or hold?" — with the diff classification attached
  so he is deciding on facts, not on a sha pair. Until he
  answers, no dispatch that presumes the fix is live.

## 5. What NOT to claim / not to do at fold

- No curve closed, no cond1=1, no GRH label dropped, no
  halving/cond2 unblocked, no % bump from this run alone,
  H2 OPEN — in every branch including PASS.
- No commit/push/submit without Jason's fresh approval for
  that specific action; §4's push is his call.
- No successor heavy slot auto-launched on landing: main
  re-reads the queue + this EXIT/log first, one heavy job
  at a time; cap/gate changes are fresh decisions, never
  in-slot edits.
- No silent supersession: every retired gate/cap/run-id/
  next-step clause is named in the fold that retires it.

## Friction footer

Friction: run 50847253259 + local fix 1a789ab exist in main's
briefing but in no repo .md, while the repo still records
paircheck run 50846501482 at headSha 68807b0 as the live
slot — the fold therefore has to reconstruct provenance
(§0/§4) before it can bank anything, and a result can land
testing a script already known locally to need a fix. Rule:
every GHA dispatch gets a one-line repo record at dispatch
time (run id, kind, target, headSha, cap) and every local
fix to a dispatched artefact gets flagged in that same line
as "fix unpushed, run tests pre-fix head" — provenance is
written when it is cheap, not recovered at fold time.
