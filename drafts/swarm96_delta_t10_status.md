# swarm96 delta t10 pairing/scoring status (light, 2026-12-21 ~10:53 PST)

DELTA ONLY. No git/Lean/heavy/GHA dispatch/downloads; `gh run list`
read-only only. Sources: `drafts/` listing + headers, banked logs,
`delta_t11_t13_certified.md`, `delta_t12_certified.md`.

## Verdict: emitted, NOT run/scored — exact gap

- Producer exists: `drafts/bddf_t10_pairing.py` (17:50 UTC) +
  `drafts/bddf_t10_pairing.gp` (17:51 UTC, 127900 B), header verbatim:
  `\\ BDDF t10 pairing/principal B0=100000 generated bddf_t10_pairing.py UNRUN`
- Params (py docstring): t10 n=19 B=5 d=64 index512 clgp=1 fu=9,
  S=[2,3,3253,346501,17594986063,58665747109], plateau A=10.5 Bt=27.5.
  Computed Cl trivial => pairing degenerates principal e=[]; every
  candidate alpha witness (alpha)=p. Dispatch spec in docstring:
  parent kind=gp target=drafts/bddf_t10_pairing.gp cap1800 --ref R1.H2.
- **No t10 pairing RESULT/EXIT exists in drafts/**: no
  `banked_*t10pairing*.log`, no `delta_t10_certified.md`, no .md/log
  mentioning `bddf_t10_pairing` (grep empty). Contrast t11/C13 scored
  (`delta_t11_t13_certified.md`, runs 50862580735/50863239138 EXIT:0,
  margins +3.777349/+8.647360 excl-S) and t12 certified numeric gate.
  t11/t13 sheet explicitly lists t10 as future: "t10/t12/t14+ pairing
  scores same shape" — not yet done for t10.
- Only banked t10 logs are unrelated: `banked_20261221_delta_t10_50851706711.log`
  (`RESULT t10_valuations rankV=29 kerVdim=10 permBlock=1 unitValsZero=1 decPinned=1`, `EXIT:0`)
  and `banked_20261221_coleman_t10_50855146595.log`. Neither is pairing/scoring.
- Scoring also owed even after a run: certified scorer still t9/t12-only
  per t11/t13 sheet (PAIRED extension owed); exact alpha verification
  (resultant+charpoly, per t11/t13 friction rule) + W_paired vs ceiling
  margin not computed for t10. No margin claimed here.

## GHA (gh run list, read-only, ~18:53 UTC)

Latest heavy-slot runs (target not shown by list; cannot attribute to
t10 without download/view — not done per brief):
50874082522 in_progress (18:52:59Z); 50872509654 failure 2m9s;
50870307454 failure; 50870250381 failure; 50868817544 success 1m51s;
50865512304/50865247375/50864304229 failure; then t13 50863239138
success, t11 50862580735 success. **Gap: whether any post-17:51Z run
was the t10 pairing dispatch is unverifiable from list alone; no
banked t10 pairing log corroborates a completed run.**

## delta_paid ceiling (honest)

`delta_paid=0 grh=1` whole. t10 delta_class<=5 NOT paid; no pairing
records, no verified alphas, no margin. Even a future numeric close
owes Poitou-in-Lean + quotient/H_known accounting + scorer PAIRED
extension before it is a proof (same ceiling as t11/C13/t12).
Next artefact: dispatch bddf_t10_pairing.gp (cap1800, parent), bank
slot.log, exact-verify alphas, score W_paired vs ceiling excl-S.

Friction footer: t10 producer sat UNRUN ~1h while t11/C13 (emitted
same batch) were dispatched+scored — rule: pairing batch dispatch
checklist must name every emitted .gp with run id or explicit defer;
measure next delta sheet by banked-log RESULT per emitted producer,
0 UNRUN headers older than one swarm.
