# swarm81 1/10 — paircheck run 50848701579 fold text (draft for main)

FOLD: paircheck run 50848701579 is PASS-shaped — `RESULT
t9_cond1_paircheck v_all_plus=1 d0_pattern_ok=1 calls=38`, EXIT:0,
elapsed 3s, headSha `832c958e58fd7d58674bfa9cc044cea94506be76`,
kind=gp, target=`drafts/t9_paircheck_ready.gp` (per
`drafts/swarm80_gha_new_runs.md`). Fold text + verifier/banking
checklist below; NOT banked by author. Labels whole, every quote:
v3 + GRH-conditional + kerDim 4/threshold 6/slack 2 +
kerDimUpper=4 + s=4=kerDim + cond1=0/kerSigmaDim=1 + isoUsed=0 +
depUsed=0 + clgp order 2 + verifier PASS. Pays pairing values only:
no cond1→1, no GRH drop, no halving/cond2, H2 OPEN, % unchanged.

Date: 2026-12-21. Scope ONLY this file. NO Lean/git commit/heavy
CAS/dispatch by author; light gh OK (none needed — source sheet
already carries GHA-reported facts). Nothing committed/pushed/
submitted. Main folds STATUS→plan→README→OBLIGATIONS→agents in
that order, same turn as acceptance, only after checklist §3.

## 1. What landed (quote exactly, labels attached)

- Run 50848701579, workflow `heavy-slot`, `workflow_dispatch`,
  branch `Goormaghtigh.goormaghtigh_conjecture.R1.H2`, created
  2026-12-21T16:40:33Z, completed 16:41:11Z, conclusion success.
  URL https://github.com/JasonSandoz/goormaghtigh-lean/actions/runs/50848701579
- headSha `832c958e58fd7d58674bfa9cc044cea94506be76` — NOT the
  swarm79 §0-expected `68807b0`; §0's "local fix `1a789ab`
  unpushed / push question" is superseded by events ONLY if main
  confirms `832c958` contains the fix (checklist item V1).
- Log header: `kind: gp`, `target: drafts/t9_paircheck_ready.gp`,
  `args:` empty, runner 15Gi/14Gi avail.
- `RESULT t9_cond1_paircheck v_all_plus=1 d0_pattern_ok=1 calls=38`;
  vsigns all +1 (19), dsigns pattern with −1 at j=12,13,17,19,
  `vbad=[] dbad=[]`; `elapsed_seconds: 3`, `EXIT:0`, peak RSS
  18000 KB. Artifact `heavy-slot-log` 1290 B, not expired (at
  swarm80 check ~16:46Z).
- Meaning, with labels whole (v3 + GRH-conditional + kerDim
  4/threshold 6/slack 2 + kerDimUpper=4 + s=4=kerDim +
  cond1=0/kerSigmaDim=1 + isoUsed=0 + depUsed=0 + clgp order 2 +
  verifier PASS): σ pairing values confirmed as predicted —
  v_all_plus=1 and d0_pattern_ok=1 over calls=38 — so t9 cond1=0
  is genuine, not an exporter artefact. This pays pairing values
  ONLY. It does not move cond1 to 1, does not drop GRH, does not
  unlock halving or cond2 for t9, and does not change % done.
  H2 remains OPEN.

## 2. Paste-ready fold text (main inserts; keep labels in-sentence)

> t9 paircheck PASS (run 50848701579, gp,
> `drafts/t9_paircheck_ready.gp`, headSha `832c958…`, EXIT:0, 3s):
> `RESULT t9_cond1_paircheck v_all_plus=1 d0_pattern_ok=1
> calls=38`, vsigns all +1 (19), dsigns −1 at j=12,13,17,19,
> `vbad=[] dbad=[]`. Labels whole: v3 + GRH-conditional + kerDim
> 4/threshold 6/slack 2 + kerDimUpper=4 + s=4=kerDim +
> cond1=0/kerSigmaDim=1 + isoUsed=0 + depUsed=0 + clgp order 2 +
> verifier PASS. σ pairing confirmed; t9 cond1=0 genuine. Pays
> pairing values only — no cond1→1, no GRH drop, no halving/cond2,
> H2 OPEN, % unchanged. Authoritative run is 50848701579; earlier
> 50846501482 (head `68807b0`, gp top-level error in dsigns print,
> no RESULT) is superseded/void — its EXIT:0 is never quoted as a
> pass. Banked log + verifier: [main fills fresh-dated names].

Variants by file (same facts, do not shorten labels away):
- STATUS: full paragraph above + checklist outcomes (§3) with
  banked filenames and verifier verdict.
- plan: one line — "t9 paircheck done (50848701579, PASS-shaped,
  labels as STATUS); t9 next gate unchanged: cond1=0/kerSigmaDim=1
  blocks halving; no re-dispatch."
- README: only if t9 status is summarised there — same one line,
  labels intact; never "t9 cond1 verified" without cond1=0.
- OBLIGATIONS: close the paircheck obligation only when §3 fully
  ticks; until then mark "RESULT in, banking/verifier owed".
- agents.md: friction rule from §4 (dispatch record + slot-free
  listing), if not already folded by swarm80's sheet.

## 3. Verifier / banking checklist (main, before quoting as done)

Identity gates (RESULT alone is not done):
- [ ] V1 Head: state what `832c958e58fd7d58674bfa9cc044cea94506be76`
      contains — does it carry fix `1a789ab`? By whose approval was
      it pushed? Record the one-line dispatch record (run id/kind/
      target/headSha/cap) owed for 50848701579.
- [ ] V2 Script pin: verify run script sha256 vs pin `9641f542…68b54`
      or its successor pin. Local `drafts/t9_paircheck_ready.gp`
      sha256 is now
      `a479298bd4dc54ca4c910884281b65f097d0ced563494c5d680f5f8a3bed5885`
      (≠ old pin) — confirm the `832c958` blob equals this local
      file (pushed-head check; not verified by swarm80/author).
- [ ] V3 Authoritative-run naming in every fold: 50848701579
      authoritative; 50846501482 superseded/void, EXIT:0 never a
      pass. Do not re-dispatch the paircheck — if V1 confirms the
      fix is in `832c958`, §0.3's push question and the conditional
      paircheck-rerun insert are both discharged by this run.

Banking (same slot, same turn as acceptance):
- [ ] B1 Download artifact `heavy-slot-log` (1290 B) from run
      50848701579; bank `slot.log` fresh-dated under the repo's
      log convention, never overwriting an existing file; record
      banked filename + sha256 in the fold.
- [ ] B2 Verifier run in the same slot against the banked log:
      re-check RESULT line verbatim (`v_all_plus=1
      d0_pattern_ok=1 calls=38`), vsigns count 19 all +1, dsigns
      −1 exactly at j=12,13,17,19, `vbad=[] dbad=[]`, EXIT:0,
      elapsed 3s. Any mismatch = STOP, fold as mismatch first.
- [ ] B3 Labels audit on the folded text: v3 + GRH-conditional +
      kerDim 4/threshold 6/slack 2 + kerDimUpper=4 + s=4=kerDim +
      cond1=0/kerSigmaDim=1 + isoUsed=0 + depUsed=0 + clgp order 2
      + verifier PASS present wherever the RESULT is quoted; no
      cond1→1 / GRH-drop / halving / cond2 / %-movement claim.
- [ ] B4 Fold order STATUS→plan→README→OBLIGATIONS→agents, same
      turn; % unchanged stated explicitly; H2 OPEN stated.
- [ ] B5 Concurrency breach noted in fold (per swarm80): this run
      was dispatched 2s before t3 run 50848709075 and ran
      concurrently with it and with lean run 50847253259 still
      in_progress — three heavy-slot runs live at once vs
      one-at-a-time rule. Fold the breach; do not let the PASS
      launder it.

Open items this sheet does NOT close: t9 cond1=0 defect itself
(kerSigmaDim=1 still blocks halving), GRH removal, t9 cond2,
50847253259 identity/void fold, t3 disc_ok=0 branch — all per
`drafts/swarm80_gha_new_runs.md` queue consequences.

## 4. Friction footer

- Trouble: the PASS arrived at an unrecorded head (`832c958…`)
  with no dispatch record, concurrently with two other heavy-slot
  runs, while swarm79 §0 still expected `68807b0` + an unpushed
  fix — so a clean RESULT still cannot be quoted as done until
  identity (V1/V2) and banking (B1/B2) close. Result-first
  folding would have banked the wrong head's authority.
- Rule: fold order is identity → banking → verifier → labels →
  prose, every time; a PASS-shaped RESULT at an unexpected
  headSha is "PASS-shaped, identity owed", never "PASS", until
  V1/V2 tick. Dispatch record written by dispatcher in the same
  command sequence as dispatch (swarm80 rule, restated).
- Measure: this fold closes with V1–V3 + B1–B5 all ticked in one
  turn and banked filenames quoted; next three dispatches each
  carry same-minute records; zero folds quote a RESULT without
  run id + kind + target + headSha + EXIT + labels whole.
- Guessed: nothing about the run (all facts from swarm80 sheet);
  banked-log filename left to main's fresh-dated convention;
  whether `832c958` contains fix `1a789ab` explicitly left to V1.
