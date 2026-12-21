# go_t15 — t15 cond2 lane: execute-or-STOP trigger (swarm9 7/10)

Scope: ONLY this file. NO Lean/git/heavy CAS run by author; nothing
committed/pushed/submitted. Leaf: R1.H2.R1.H1 (Branch A, y≡0 mod 6),
first in Jason's one-reduction-at-a-time order. H2 OPEN, ~81%
unconditional / ~55% LTS-submittable (judgement, unchanged). Nothing
solved, nothing uploadable to Left to Solve.

## State, quoted whole

t15 Branch A: GRH-conditional (certifyMode=0/certifyResult=0, certify
unattempted, past certify cliff), cond1=1, s=kerDim=5, kerSigmaDim=0,
isoUsed=0, kerDimUpper=5, slack B=7, δ_unit=0, δ_class≤7 still open
and unbounded by any Slot V result. Stage-1/halving only, not
true-annihilator; Coleman Stage-1 export absent; promotions=0.
e=29, g=14, T=68, full reps 4,8,12,16,20,24,28,32 (y≡0 mod 4).

Gate artefact landed: t15 B subset diag, GHA run 50850926820 —
toy PASS, calib (y0=16) PASS, tree reps 16,32 at N=6200 (Jason-delegated
ceiling, cap1800 frozen) **EXIT:4 precision exhaustion** at rep32
depth2, loss_from_N=6306 censored above the ceiling, export DISCARD,
no verifier, no cond2 claim. EXIT:4 is not a cond2 failure.
Pre-registered reading stands: EXIT:4 at 6200 authorises **no rerun
and no higher N**; C1 dedup is moot until structural loss work or a
fresh Jason cap decision. C1 audit on record: dedup UNSOUND as
standalone proof-carrying dedup, SOUND-WITH-VERIFY only in
split-tree/per-class-N form (own decision, after B — B has now
returned EXIT:4, so that decision is not yet spendable).

## Go order (main-held, in sequence)

1. **Fold the EXIT:4 artefact same turn** (if not already folded):
   STATUS.md / drafts/status_2217.md supersede-in-place, plan.md,
   OBLIGATIONS.md, README.md where superseded; stale-phrase grep
   (no "t15 B pending/queued/awaiting" surviving); record run id,
   toy/calib PASS RESULTs verbatim, tree EXIT:4, loss 6306 censored,
   DISCARD export name, labels whole. Fold is part of the slot.
2. **Leapfrog, do not stall the leaf on t15**: cond2 close order
   proceeds t18 ungated diag (own N fixed from t15 B outcome per its
   card, band 6500–7500, stale 8660 banned, caps toy/calib 600,
   tree 1800 frozen) → t16 iso Route-A discharge → t17, in parallel
   on GHA per-target. t15 stays parked at EXIT:4; no slot in this
   lane is spent without step 3.
3. **Jason decision, priced, before any t15 spend** (defaults were
   B+C, N ceiling delegated and spent): exactly one of
   (a) structural loss work first (why loss ≥6306 at depth2 rep32;
       split-tree/per-class-N C1 form only with its own approval),
   (b) raise N ceiling above 6200 with a named new ceiling + cap
       (cap1800 does not auto-extend with N), or
   (c) defer t15 behind t18/t16/t17 + Coleman/δ lanes.
   Default if unanswered: (c) then (a). No silent cap/N extension,
   no tolerance widening, no resume across N, no verifier on DISCARD.
4. On a Jason pick: write the exact launch card (wrapper, reps, N,
   caps, DISCARD-vs-prod export, acceptance bundle) in the same
   commit as the dispatch; acceptance = slot.log EXIT + RESULT +
   export sha + verifier where prod, missing RESULT = failure,
   labels quoted whole in every number.
5. After any t15 cond2 PASS: still owed δ_class≤7, Coleman
   true-Ann promotion, Lean row, LTS packaging — cond2 alone
   closes no curve and no leaf.

## Do-not list

- No rerun at N>6200, no cap raise, no in-slot extension on EXIT:4/124.
- No cond2/constancy claim from subset reps or DISCARD export.
- No quoting s=5/slack 7 without GRH-conditional + Stage-1 labels.
- No bare "H1" — fully-qualified R1.H2.R1.H1 only.
- No further t15 prep sheet after this one until a gate log or a
  dated Jason decision lands; next t15 artefact must be one of those.

## Friction footer

Trouble: t15 lane accumulated prep/fold sheets around a single gate
artefact, and the artefact returned EXIT:4 at the delegated ceiling —
the exact branch pre-registered as "no rerun authorised", yet the
lane keeps getting staffed as if a next slot were implied.
Rule (smallest fix): a lane whose gate artefact lands on a
pre-registered stop branch gets exactly one execute-or-decision
trigger sheet naming the priced options and the leapfrog order, then
is returned unstaffed until the decision or a new gate log exists;
swarm slots freed by the stop go to the leapfrog lanes (t18/t16/t17)
in the same swarm. Expected effect: prep:gate ratio stops growing on
parked lanes and parallel capacity moves to spendable gates.
Measure next swarm by artefact kind: target ≥1 gate log in
t18/t16/t17 lanes, 0 new t15 prep sheets. Keep/revise/prune by that
count.
