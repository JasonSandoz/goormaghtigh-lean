# agents.md apply sheet — 2026-12-19 13:05 PST (agent 4/10)

Exact additions for main agent to apply to `agents.md` only.
Nothing here is applied yet; `agents.md` untouched by this agent.
No Lean/git/heavy CAS run.

State verified at writing: `agents.md` is 277 lines, trouble log
ends with the overlapping-audits entry, and the 11:30 apply sheet
(`drafts/agents_md_apply_1130.md`, Brief checklist + CAS queue +
8 trouble entries) has **not** been applied — no Brief checklist
heading exists. STATUS.md ends at the 11:52 update; append sheets
11:37/11:42/12:13/12:50 are likewise unapplied. This sheet does
not re-derive the 11:30 sheet; it orders it first, then adds
post-11:37 evidence (Coleman reconciliation, sweep certificate
green, C7 Selmer beta/nfhilbert failures, certify expiry,
runtime-restart PATH loss). Apply order: §1, §2, §3, §4 verify.

## 1. Apply the 11:30 sheet first, verbatim

`drafts/agents_md_apply_1130.md` §1 (Brief checklist before Lean
check rule), §2 (CAS queue rule), §3 (8 trouble entries), §4
(prune/merge). Two amendments from later evidence, applied while
inserting, not as separate edits:

- Coleman checklist line gains: headline block states polynomial
  symbol pin (repo `f_t = R_{2t}-1`, `g_t = 4R_{2t}-3`; external
  `f_t` has meant `g_t` three times — repeat footer, template
  defect), centre, local parameter (uniformizer `w=W` vs
  `x-x0`), primitive row normalisation, and whether a gate
  functional was evaluated on the actual lattice or only
  dimension-bounded (`dim Ann` large does not imply a row
  outside `ker(A(2) mod 3)`).
- Exporter/CAS checklist gains §2 items below (call-count budget,
  per-family span prediction, square-filter toy test). Do not
  insert the 11:30 exporter lines without them; the C7 run is
  the counterexample.

## 2. Insert after CAS queue rule (from 11:30 §2): CAS budget rule

```markdown
## CAS budget rule (2026-12-19)

- Before any serialized CAS run, the brief/script header states
  the call-count formula for every expensive primitive
  (candidates x ambient dim, pool^2, places) multiplied by a
  per-call price measured at the target degree/ramification,
  not extrapolated from a toy degree. Unmeasured per-call price
  at target size = timing probe first, in the same slot, with
  its own timeout. (Evidence: C7 beta stage, nfhilbert at
  deg 13 wild-ramified e=13 evidently 10^2-10^3 ms/call vs
  ~1 ms deg-5 toy; two 1800s timeouts at span 2/6,
  drafts/nfhilbert_speed.md.)
- Pairing stages factor through the finite F2 space they live
  in: coordinates once per generator/candidate, Gram/pairing
  matrix once per place, rows/isotropy/span by F2 dot product.
  Per-candidate nfhilbert (or any per-pair local-structure
  rebuild) needs explicit justification in the brief.
  (drafts/selmer_local_rows_fast.md: idealstar coords + Gram
  once per prime replaces up to ~10^5-10^6 calls at C19.)
- Exporter briefs state, per place, the valuation slice each
  candidate family searches and its predicted span contribution,
  and print per-family pass/span counts before any span assert.
  A generic filter that can silently negate a designed fallback
  family (valuation filter vs infinity disk, C7 v=2 span 2/6)
  is a named pre-run check, with a toy test of every square/
  residue filter on rational (non-integer) inputs.
- CAS scripts record tool version and full command in the log
  header, use getwalltime() accumulation (gettime() resets per
  call; negative stage times hid C7 stage costs), and end every
  exit path with RESULT + EXIT. A log without RESULT/EXIT is
  orphaned: not quotable, and the next slot does not start
  until its state (killed/timeout/restart) is recorded.
- Tool paths are absolute or PATH is set in the command itself
  (export PATH=$HOME/miniforge3/envs/sage/bin:$PATH for gp/Sage).
  Runtime restart drops PATH; `gp: No such file or directory`
  burned a relaunch. Version recorded is the binary that ran
  (Sage-env GP 2.17.4 vs production 2.15.4 discrepancy flagged
  in drafts/nfhilbert_speed.md — timings do not transfer
  across versions silently).
- Timebox expiry is a recorded decision point, pre-registered
  before launch: expiry branch, next slot, and what label the
  result keeps (C13 bnfcertify EXIT:124 at 3600s, GRH label
  stands, quotient after export — worked as designed; keep).
```

## 3. Trouble-log append (before `## Credits and approvals`)

```markdown
- 2026-12-19: two Coleman probes appeared to conflict (S-centred
  exact valuation vs subdisk survivor x=364 mod 729); survivor
  centres (3^k-1)/2 converge 3-adically to S itself, min
  v3(c0)=m exactly. Rules: Coleman headlines state centre,
  local parameter, row normalisation, symbol pin (f_t vs g_t);
  "surviving class" distinguishes test-silent from zero-proved
  and names the nested limit point; failed strict gate at
  equality is inconclusive, not zero evidence. Centre tables
  tabulate v3(W(centre)) beside v3(c0).
- 2026-12-19: sweep bounds circulated rounded (1.7e6/1.3e4) and
  a sweep ran to the smallest; exact corollary is y<1800000 /
  y<12800 (constA=202/100, bridge_full EXIT:0). Rules: height
  corollaries state exact integer bound; sweep/certificate
  briefs quote it verbatim and derive k_max from it; rounded
  bounds are budgeting-only. Sweep-as-closure briefs state
  F(t) sign first: F(t)<=0 (t<=18) puts sweep closure out of
  scope before candidate counting. Forcing primes enumerated
  fully (q=41 at t=20, 2460|y, missed in first count).
- 2026-12-19: generated finite certificate failed three checks
  before green (EXIT:0, 101s): filter decide over List.range
  732/1067 exceeded maxRecDepth 512, literal \n in generator
  HEADER ate the Ring import, k=0 survivor omitted from filter
  list (decide proved statement false), rcases on list
  membership failed (fin_cases works). Rules: generator briefs
  compare range length against maxRecDepth and emit scoped
  set_option or chunking; generator lint scans emitted text for
  literal escapes and forbidden tokens; survivor enumeration
  includes boundary k=0/y=0 explicitly (excluded by hypothesis
  in the check predicate, not by omission); membership-case
  tactic named from a checked sibling, not guessed. Regenerate,
  never hand-edit generated Lean.
- 2026-12-19: C7 Selmer export failed three ways in sequence:
  beta span 2/6 (valuation filter negated infinity-disk
  fallback; even-integer family thin, 1+m^15 slice), then
  nfhilbert call volume timed out twice at 1800s. Rules: CAS
  budget rule above (call-count x measured per-call price,
  factor through finite F2 space, per-family span prediction,
  square-filter toy test on rational inputs). FAIL messages
  name families searched and filter applied, not just range.
- 2026-12-19: runtime restart killed a CAS run mid-stage and
  dropped PATH (gp not found on relaunch); v2/v3 logs orphaned
  without RESULT/EXIT, d0 coordinate change unexplained.
  Rules: absolute tool paths or PATH set in-command; orphan
  log state recorded before next slot; unexplained coordinate/
  basis change between reruns is a stop-and-explain item, not
  a footnote (basis non-determinism must be stated in export
  provenance).
- 2026-12-19: STATUS/agents apply sheets stacked unapplied
  (11:30, 11:37, 11:42, 12:13, 12:50) until append order itself
  was ambiguous and sheets were stale on arrival. Rule: an
  apply sheet is applied or explicitly superseded the same
  swarm it is written; sheets state the exact line/section
  they sync to; main agent does not commission a new status
  sheet while a prior one is unapplied. Gate results update
  STATUS same turn, naming centre/parameter/row or exact bound
  provenance.
- 2026-12-19: valuation-kill draft burned serialized checks on
  tactic/import guessing (ring/linarith absent, linarith atom
  mismatch on unexpanded powers, dot-notation constant).
  Rules: Lean drafts state per tactic the import providing it;
  linarith on unexpanded powers banned (linear_combination or
  ring_nf first); namespaced theorem applied as
  Prime.dvd_of_dvd_pow Int.prime_three, parenthesised or
  explicit. (Green EXIT:0 after fixes; keep as calibration.)
```

## 4. Prune / verify after applying

- Merge the CAS-budget items into the 11:30 exporter checklist
  rather than duplicating: one checklist, §2 is the law,
  checklist lines are pointers.
- Delete nothing from the existing log this pass; the 11:30 §4
  prune list still governs.
- Verify: headings unique (Brief checklist, CAS queue, CAS
  budget each once); grep agents.md for `nfhilbert`, `maxRecDepth`,
  `fin_cases`, `F(t)` — each exactly in §2/§3 above; line count
  grows by 11:30 insertions + ~90 lines here and nothing else;
  STATUS append sheets applied in timestamp order or marked
  superseded-by in place, STATUS ends past 12:50 state
  (t20/t21 finite EXIT:0, C7 nfhilbert bottleneck).
- Measure next swarm: repeat footers on f_t/g_t, call-count
  budgeting, or unapplied sheets = brief-template defect per
  Rule 0, logged as such, not as new rules.

## Friction footer

- Trouble: this sheet exists because the 11:30 sheet sat
  unapplied through two more swarms while friction accumulated
  faster than integration; writing another sheet risks the
  same fate. Mitigation in §4 (apply-or-supersede same swarm,
  no new status sheet while one is pending) is the actual fix;
  this file is only its carrier.
- Guessed: anchor line numbers from current 277-line agents.md
  and 11:30 sheet headings; if main applies 11:30 §1-§2 first,
  §2 here anchors after CAS queue rule by heading, not line.
- Rule that would have helped: apply sheets carry an expiry —
  unapplied after one swarm, they are superseded in place by
  the next sheet with a pointer, never stacked silently.
