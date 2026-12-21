# swarm90 7/10 — unknown run 50854840015 identity hunt

## Verdict: IDENTIFIED (sheets/logs only, no gh/Lean/git/heavy/dispatch)

Run `50854840015` = **t9 bnfcertify diag, cap1800 (R4c)**, dispatched
after Jason 09:11 PST 2026-12-21 "Ok so do it". Expected slot shape
(from wrapper dispatch recipe, not yet artefact-verified):
kind=python, target=`drafts/delta_t9_r4c_wrapper.py`,
env=`R4C_AUTHORIZED=1`, inner_timeout=1900, GP cap frozen 1800,
running `T=9 MODE=diag gp -q drafts/certify_one.gp`
(full `bnfcertify(bnf)` + debug=1; cert=1 ⇒ delta_class=delta_unit=0
at t9 only, GRH removed at t9, slack B=2 paid; does NOT repair
cond1=0 or close any leaf). Head `6076f52e` (swarm86/89).

**Still fold NO result:** in_progress >16min at 17:28Z check
(swarm89_latest4), no banked log `drafts/*50854840015*` exists at
17:31Z, no RESULT/EXIT. Identity ≠ outcome. Acceptance unchanged:
artefact slot.log EXIT + GP `RESULT t9_certify mode=diag cert=...`
verbatim; wrapper RESULT alone / missing GP RESULT = failure/expiry.

## Evidence chain

1. **Dispatch ledger (the missed sheet):** `drafts/status_0920_fold.py:28-30`
   BLOCK: "Jason 09:11 PST 'Ok so do it' executed: t9 bnfcertify
   cap1800 dispatched 50854840015 (R4C_AUTHORIZED=1, GP cap frozen
   1800) and t12 diag cap600 50854910017, both still in progress at
   fold, no RESULT yet, do not fold as progress."
2. **Sibling validates the ledger:** same sentence's `50854910017`
   banked log `drafts/banked_20261221_t12diag_50854910017.log` head:
   `kind: gp / target: drafts/certify_one.gp / head: 6076f52e5650... /
   env: T=12 / env: MODE=diag / START certify t=12 mode=diag` —
   exactly "t12 diag" at the same head swarm86/89 recorded for both
   runs. Ledger's other mapping is log-confirmed, so its
   50854840015 mapping is credible, not a guess.
3. **Wrapper recipe matches every observed fact:**
   `drafts/delta_t9_r4c_wrapper.py` header: cap1800 frozen,
   refuses unless `R4C_AUTHORIZED=1`, dispatch kind=python
   target=itself env=`R4C_AUTHORIZED=1` inner_timeout=1900.
   kind=python + PARI/GP install + Lean/Sage/OAI skipped = swarm89's
   "gp or python" observation. Prior R4b cap600 diag (50850919084)
   expired EXIT:124 at passing p=37131307/47685028 (77.87%),
   Phase-1 floor ~771s, Phase-2 unmeasured — priced in
   `drafts/status_0911_fold.py` / STATUS.md:29 (Route 1).
4. **Duration is expected, not a hang signal:** `Run slot` since
   17:11:56Z (swarm89; swarm86 said in_progress since 17:11:28Z —
   28s discrepancy, immaterial). GP cap 1800s ⇒ earliest cap expiry
   ~17:41:56Z, inner 1900s ⇒ ~17:43:36Z. At >16min (17:28Z) it is
   inside cap with Phase-2 unpriced. Do not cancel/extend/redispatch
   on duration alone; re-check after ~17:44Z for EXIT+RESULT.
   cert!=1/ABORT/EXIT:124 = record verbatim, no rerun, no cap raise.

## Why it was "unknown" for 4 sweeps (swarm86/87/88/89)

- Sweeps identified runs via `gh` log lines only; in-progress
  heavy-slot runs expose no log/target via API (true), so target
  was declared unknown — but nobody grepped `drafts/` for the run id.
  One grep finds `status_0920_fold.py:28` immediately (all other
  hits are the swarm86–89 "unknown" rows themselves + numeric
  substrings in stoll_q JSON exports).
- The ledger existed but was buried: mapping lives only inside the
  BLOCK string of an **unapplied** fold script — `STATUS.md` has no
  `50854840015`/`R4C_AUTHORIZED` (its "09:20 PST" hit is
  2026-12-20, line 407). swarm86 (17:17Z) predates the fold script
  (17:20Z); swarm87/88/89 postdate it and still missed it.

## FOLD:
50854840015@6076f52e IDENTIFIED as t9 R4c bnfcertify diag cap1800
(kind=python target=drafts/delta_t9_r4c_wrapper.py
env=R4C_AUTHORIZED=1 inner1900, T=9 MODE=diag certify_one.gp) per
drafts/status_0920_fold.py:28, sibling 50854910017 log-validated;
still in_progress >16min at 17:28Z, inside cap (expiry ~17:42–17:44Z),
no RESULT/EXIT, fold no outcome; acceptance = artefact EXIT + GP
RESULT t9_certify verbatim. H2 open; delta_paid=0 until cert=1 lands.

Friction: FOLD: (1) run-id→target ledger rule was "unapplied" only
in form — it existed in an unapplied fold script's BLOCK, invisible
to gh-only sweeps and absent from STATUS.md; smallest fix: before
any sweep declares "target unknown", grep drafts/+STATUS.md for the
run id, and dispatchers append run-id→kind/target/env/cap to a
single drafts ledger file at dispatch (not only into a pending
status fold). Measure: next sweep 0 "target unknown" rows that a
drafts grep resolves. (2) status_0920_fold.py still unapplied at
17:31Z while later sweeps work around its absence — apply-or-supersede
pending folds same-sweep, else every reader re-derives state.
