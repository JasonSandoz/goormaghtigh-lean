# agents.md — working rules for this repo

Branch: `Goormaghtigh.goormaghtigh_conjecture.R1.H2`
Target: step H2 of reduction R1 of the Goormaghtigh conjecture,
`x^2 + x + 1 = R_{2t}(y)` in desk letters (y small base, x large base).
Exact statement: see `README.md`. Current state: see `STATUS.md`
(single source of truth; README/plan.md link there and never contradict it).

## Lane123-1 integration note (2026-12-22)

- Brief state goes stale within one swarm cycle: lane123-1's
  brief said curve_B_small "pending apply" and C19 cap400
  decision-owed after c95ce64 had applied BridgeInputs 7->6
  and solve121_c19iso had discharged iso at cap120. Rule:
  integrators verify field counts / isoUsed / cap state in
  tree+logs before folding, and fold the correction
  explicitly ("superseded") rather than copying the brief;
  measure: next fold quotes no stale pending-apply/cap item.
- Exclusions are by size+scope, named in the integrate
  report: __pycache__, bulk shard/crack logs, shard logs
  whose RESULTs are in a combined log, and other lanes'
  in-progress lane123_* files are never swept by the sole
  committer; stage explicit paths, never `git add -A`.

## Lane129/130 friction rules (2026-12-22)

- set_option doc-comment trap: `set_option ... in` between a
  doc comment and its declaration is a parse error
  (`unexpected token 'set_option'; expected 'lemma'`,
  51197619657 :81:55) even though parser recovery may elaborate
  the proof clean (EXIT:1 + std axioms + sorryAx=0 is neither
  PASS nor math FAIL -- read the sole error). Rule: set_option-in
  goes ABOVE the doc comment; grep generated shards for
  doc-comment/set_option/decl adjacency before dispatch.
  Measure: zero sole-parse-error slots.
- Zombie != FAIL: a run whose steps completed but status stays
  in_progress with no log/artifact (51194952623) is NO-VERDICT,
  never FAIL/PASS and never evidence about its target; identify
  target only from guard-line/steps (e.g. skipped Install-OAI =>
  not assembly), quote nothing, coordinator cancels. Extends
  SIGTERM NO-VERDICT rule below. Measure: no zombie folded as
  an outcome.
- Dedupe slots by target+head: before dispatching, check live/
  recent runs for same target AND same head sha (plus kind/ref);
  a duplicate at same target+head is not dispatched, harvest the
  existing run instead. Same target at a new head, or after a
  fix commit, is a new slot and says so in the lane sheet.
  Measure: zero duplicate target+head dispatches per swarm.
- Harvest via `gh run view <id> --log | grep -E 'RESULT|EXIT|axioms|sorryAx'`
  (or `--log-failed`) FIRST; do not `gh run download` artifacts
  into /tmp (ENOSPC, bulk 100s of files) when the log grep
  settles RESULT+EXIT+axioms. Download only the named slot.log
  extract, TMPDIR under ~/workspace, delete bulk same turn.
  Measure: zero /tmp downloads, zero ENOSPC harvest failures.
- Fold all five docs in one turn from one hunk set (STATUS/
  OBLIGATIONS/plan/README/agents.md), or record which docs were
  deliberately left stale: lane130-9 found four fold generations
  live at once. Verify brief claims against tree+logs before
  folding (moonshot265 UNVERIFIED in the hunk draft was LIVE
  narrow verified by lane130-1 at head 58a1236; bridge
  fields=5 stayed pending). Measure: no doc headline >1 swarm
  generation behind STATUS.

## Focus rule (Jason, 2026-12-19)

- Focus all efforts on closing H2. Critical path only: Branch B
  Selmer computation, bnfcertify, Coleman data (p=3/Sage),
  Branch A curve pipeline, Zone 3/small-t, assembly wiring.
  Peripheral work (LTS packaging polish, D12/Pham, references)
  only when it unblocks a critical-path step.

## Never stop rule (Jason, 2026-12-19)

- Never stop: always have a subagent doing something. When a swarm
  finishes, integrate, run serialized checks, and immediately launch
  the next swarm on the next useful work. Idle time waiting on a
  check/CAS job is filled with swarm work that does not compete for
  the same resource (no Lean by agents, one heavy CAS job at a time).
- Only Jason instruction, a genuine blocker needing his decision,
  or finished walls stop the loop. Report progress as it lands;
  do not wait for a final state that is not coming this session.

## Swarm rule (Jason, 2026-12-19)

- Swarm coding, research, and basically everything besides Lean checks
  with 10 agents each: run non-check work as a swarm of 10 parallel
  agents wherever the work decomposes, instead of doing it serially
  in one agent.
- Each swarm agent gets a disjoint scope: read-only analysis, or edits
  to its own named file(s) only. No two agents edit the same file.
  The main agent integrates, resolves conflicts, and owns the final
  state of shared files (STATUS.md, plan.md, README.md, OBLIGATIONS.md).
- Swarm agents report evidence with file:line references and exact
  proposed patches/statements, not summaries alone. Every report
  ends with a friction footer (self-improving loop below).
- "10 agents" means 10 disjoint scopes, but the main-agent
  CAS/Lean slot counts as the critical path and the swarm fills
  around it, never competing for RAM (2026-12-19).

## Brief checklist (2026-12-19)

Trigger: spawning any swarm agent. Brief must state, in order:
0. Write early: first instruction is create/append the
   owned file's skeleton (headline, scope, section TODOs)
   before any reading/grepping/computing, then update
   incrementally; a no-write timeout is a brief defect
   (swarm31 4/10 no-write; swarm32 0, PASS).
   Edit-in-place scopes have no skeleton to write, so
   write-early means the first named hunk lands before
   any full-file read (read only the brief's named
   lines first). Interrupted-scope detection
   (swarm64 below): at spawn the main agent records
   each owned file's pre-state (absent, or size +
   sha256 + mtime) in the integration list; at
   integration an interrupted/reportless slot whose
   owned file is still absent or sha-identical is a
   no-bytes interruption — scored not-landed, never
   partial, however much reading it did — while a
   changed sha is partial bytes, diff-audited before
   any retry touches it. Retry sizing: never relaunch
   the identical scope after a no-bytes interruption;
   the retry is half scope — the single first write
   (skeleton, or first named hunk) is the whole
   deliverable, write-first, reading capped to the
   brief's named lines — and the remainder re-queues
   as a fresh slot only after those bytes land. A
   second no-bytes on the halved scope halves again
   or moves to the main agent; it never re-runs at
   the same size hoping for a longer life.
1. Disjoint file scope (one named file), no Lean/git/heavy CAS
   unless explicitly the main-agent slot; trust head/scope,
   do not run git status.
2. Exact claim forms: equation form, model/coordinate order,
   known-points pointer, S set + model bad-prime set,
   normalisation (ambient, D0 counting) for any dimension.
3. Provenance labels travelling with every number: GRH,
   isoUsed/kerDimUpper/slack, norm-test audit, certify status
   (full/quotient/none), Stage-1 vs true-Ann; cond1/cond2
   quotes carry preflight `s = sigmaCols = kerDim` (or the
   named vacuous tag), asserted by exporter/verifier/driver.
   A cond1 quote without `s=kerDim` in the same sentence
   (plus `isoUsed`) is void on sight — not weak evidence,
   no evidence: it is listed "cond1 unmeasured", never
   inherited as cond1=1, and staffs no halving/cond2/
   Coleman spend (swarm23 below; t9 s=1 cond1=1 flipped
   to s=4 cond1=0, seven curves still s=1-only). A RESULT
   line lacking `s=` does not self-certify cond1 even
   when its verifier log asserts it — quote both together.
   Preprint ids are venue-tagged (`arXiv:<id>`, journal,
   etc.), never a bare number (swarm108/109). Fold briefs
   pin the current % unconditional / % LTS and every span
   fraction (`x/y` per curve) verbatim as-of spawn, so a
   fold never re-derives or carries a stale headline.
4. Certificate strength assembly consumes (exact gate:
   Branch B A(2) mod 3; Branch A alpha0-unit or c_e Newton
   polygon, j0 sets insufficient; one row gates all unknown
   disks), not just shape.
5. Installed tools/versions/PATH (exact gp
   `~/miniforge3/envs/sage/bin/gp`, never bare PATH `gp`),
   install scope, known API traps inline (GP
   quit;/function-wrap/parse-fail exit-0, sympy factorint,
   K(p)**int not float powers). Every wrapper binary in a
   queued copy-paste command (`timeout`, timing/RSS wrapper,
   gp, python) is `test -x`-checked on this machine before
   the queue entry is written, not at launch: `/usr/bin/time`
   does not exist here (EXIT:127, swarm16 below) — use the
   python RSS wrapper and name it in the queue text.
   Lean/lake are never bare either: every Lean-check
   command/queue sheet pins
   `PATH=$HOME/.elan/bin:$PATH` (or the exact
   `~/.elan/bin/lean`/`lake`) and `test -x`-checks it
   before launch, echoing the resolved path in the log
   header — bare `lean` is not on PATH on this machine
   and the first L1/6a attempt died EXIT:127 and had
   to rerun (swarm47 below; same trap as bare `gp`).
   Integration greps the newest check log for the
   resolved-path token before scoring that measure:
   EXIT:0 with only a version banner is a header
   FAIL (fix the wrapper, do not rerun the proof),
   never a measure PASS (swarm48 below).
   Sage-env python is never bare: every exec/queue sheet
   pins `PATH=$HOME/miniforge3/envs/sage/bin:$PATH` (or
   the exact env python with that PATH exported) before
   any `from sage.all import ...`, because sage shells
   out to bare `gap` at import time and dies
   `FileNotFoundError: 'gap'` EXIT:1 without it
   (swarm18 below); a sheet naming the env python
   without the PATH prepend is incomplete, not copy-paste
   ready. Logged/long python is always `python3 -u`
   (unbuffered: START/heartbeat/RESULT flush live);
   bare `python3` in a queue sheet is a brief defect
   (swarm108/109).
6. Budget: call counts x measured per-call price, cap,
   RESULT/EXIT line, log path, and verifier log path named
   up front; every brief names the exact log file(s) it
   reads and writes (full `drafts/...log` paths, never a
   glob/stem/"latest log" — swarm19 below), so evidence is
   citable without a drafts/ hunt and a missing named log
   is a visible gap, not a search task. Missing RESULT =
   failure regardless of EXIT:0
   (wrapper greps RESULT, not exit code). A verifier PASS
   with no saved log file is unverified (swarm7 below).
   Script docstrings carry the exact RESULT template
   including `u=`, `v=`, `coords=` where those are the
   payload — integration greps the docstring, never
   reverse-engineers fields from a log (swarm108/109).
   Cheap screens precede expensive slots: a logged
   small-prime screen runs before any full search/CAS
   it can filter or kill (unrun/failed = no slot, unless
   the brief states why inapplicable), and enlarged-Γ
   work first passes an arithmetic pre-screen (index,
   generator/coordinate parity, span arithmetic from
   exported data) — infeasible or forced outcome stops
   the slot before staffing. A staging script prints
   its exact copy-paste `--check` command in its
   output/log header; staging without the printed
   check command is incomplete, not staged.
   Star landing-discharge (swarm44 below): every star
   (norm-audit/iso/…) discharge is ONE line in the export
   verify log — `LANDING-DISCHARGE star=<name> curve=<t>
   ref=<file:line or exporter sha> isoUsed=<n>` beside
   VERIFY_EXIT — written the same turn the discharge is
   claimed anywhere; queue sheets cite that line verbatim
   as their launch ref (e.g. `NORM_AUDIT_REF`), never a
   ref composed from OBLIGATIONS/STATUS prose, and a
   missing line means star-owed/abort however the prose
   rows read.
   Log-naming gate (swarm22/24/25 below): before a sheet
   counts as landed evidence, integration greps it with
   `grep -nE '[^ )`]*\*[^ )`]*\.log|log above' <sheet>`
   (bare-basename globs included, e.g. cond2 sheet :75);
   any hit
   blocks landing until fixed in place same turn or the
   sheet is marked superseded — the sole exemption is an
   absence-check glob labelled absent-at-check on the same
   line and carrying no RESULT. Owed-scrub prose without
   this gate is measured not to happen (six cycles).
   `drafts/cond2_rollout_remaining.md` was scrubbed swarm25
   and is gate-clean/citable again (swarm26 below); the
   non-citable clause is pruned, the gate is not. The gate
   applies to every new/updated sheet including shared docs
   (STATUS/plan/README/OBLIGATIONS/status sheet): a hit in
   a carried/historical section of an updated file is
   scrubbed or labelled historical-exempt on the same
   line, never waved through as pre-rule — only this
   log's own historical quotations of the globs are exempt.
   Heavy CAS also states required free memory; main agent
   checks it before launch (log free memory in START header)
   and defers below it — the Lean memory preflight, applied
   to CAS. Gate-ceiling (swarm60/63 below): gates are
   priced against effective RAM, not MemTotal — virtio
   balloon held 6,443,824 kB of 8,189,764 kB (effective
   ≈1.75 GB, MemAvailable normal band 300–480 MiB), but
   effective RAM is host-variable, not a constant: a
   deflation window 2026-12-20 08:04 PST showed
   avail=6275Mi balloon=256Mi, so the earlier max
   observed 1957 MiB / "above 1.9 GiB = permanent
   deferral" ceiling is superseded as a bound (kept as
   the normal-band warning): a gate above the normal
   band is a deflation-window job, labelled with the
   avail it needs, never a routine wait and never
   silently lowered, and gate size comes from measured
   peak RSS, not virtual parisize. Deflation-window
   rule (swarm63 below): windows are transient and
   host-timed, so at every run/swarm start the main
   agent checks avail/balloon BEFORE spawning the swarm
   or folding docs; if the head gated CAS/Lean job's
   memGate passes, it launches immediately, main-held,
   from its pre-staged copy-paste command — no
   re-derivation, re-pricing, or swarm-first detour
   inside the window — highest-gate eligible job first
   (prerequisites excepted), and the swarm fills around
   it with low-memory scopes only until EXIT+RESULT.
   A passed gate not launched in that same check is
   logged with avail/balloon and the reason; "gate
   passed, queued for next swarm" is a missed window,
   scored as such. START logs launch-minute
   `avail=`/`balloon=`/`swapFree=`; every heavy-CAS log
   ends with peak RSS. Every ladder rung (certify cap, precision N,
   timeout) logs START/stage/RESULT before the next rung
   starts; no rung is climbed on an unlogged predecessor.
   Precision rungs price from the per-(rep,depth) loss
   table; a saturated failing loss (loss_from_N >= N-T)
   censors Lmax, so the next N jumps >= ceil10(3/2*N_failed)
   or probes worst reps alone, never Lmax+T+fixed-guard
   (swarm15 below). EXIT:4 saturation overrides driver
   text: when the failing loss is saturated, any driver
   FAIL-message repricing (`N += 40`, fixed guard) is
   void and must not be followed or quoted as the next
   rung; the queue sheet pre-registers the saturated
   jump (or worst-rep probe) before launch so the
   post-EXIT:4 step is mechanical, not a fresh decision
   (swarm45 below: t15 N3460, loss 4024 >= N-T=3392,
   next N >= 5190). Prod-vs-diag Lmax gate is a tolerance,
   never equality: pass iff Lmax_prod <= Lmax_diag + margin
   (the 15 in Np=ceil10(T+Lmax+15)), min_abs_prec >= T,
   and nodes/depth/vec/stable match diag; any delta is
   logged with its explanation, a decrease is benign
   (swarm17 below: C19 91 vs 93). The queue sheet
   pre-registers that tolerance and expected direction
   before launch (margin, benign sign, precedent deltas:
   C19 -2, t5 -3, t12 -7 — swarm41 below); an
   exact-equality loss clause in a queue sheet is a
   queue defect fixed before launch, never a post-run
   reconciliation gate, when precedent already shows
   N-dependent shifts.
   Heavy CAS is main-held in-run, never detached: the
   main agent launches it inside its own cron run
   (foreground / held exec, output to its log) and that
   run stays open until the log carries EXIT (trap,
   signals included) plus RESULT or an explicit failure
   — the run does not end, hand off, or spawn-and-close
   around a live CAS job. Never launch main-held CAS
   near a run's end: launch only when the priced wall
   fits the remaining run with margin, and before
   ending any run verify the CAS process is live and
   its log is growing, or the log already carries
   EXIT+RESULT/failure — a live-but-unverified job at
   run end is deferred/killed-and-logged, never left
   to parent-run death (swarm42 below: t14 prod
   attempt1). Held-to-EXIT extends to held-to-verifier:
   run-fit pricing includes the verifier run, and the
   launching run does not end or quote the RESULT as
   certified until the verifier PASS/FAIL log lands in
   that same run (or a named verifier deferral is
   logged) — EXIT alone leaves an unverified claim for
   the next swarm to inherit (swarm43 below: t14 prod
   retry1, 681s, verifier same run). `setsid`/`nohup`/`&` detachment
   is pruned as a survival mechanism: measured dead
   2/2 at parent run end despite `setsid` (swarm38
   below), so `sid=pid` is not survival evidence and
   no brief may promise a CAS job outlives its parent
   run. If the priced cap cannot fit a held run,
   split/checkpoint the job or defer it before launch;
   never detach-and-hope. Main-held is necessary, not
   sufficient: a runtime restart kills the held run too
   (swarm39 below), so any heavy CAS priced over ~5 min
   checkpoints resumable state or is split before launch
   into chunks each priced under ~5 min with its own
   RESULT/EXIT log. A checkpoint is a named
   `drafts/<job>.ckpt.json` written atomically (tmp +
   rename) after each completed rep/depth/node batch,
   carrying driver sha256, input-artefact sha256, N,
   `s=kerDim`, completed node keys, and the pairing
   vectors / half-cert data resume actually consumes,
   with partial loss maxima labelled partial-not-Lmax;
   flushed NODE log lines alone are evidence, not a
   checkpoint. Resume asserts driver/input sha, N, and
   `s=kerDim` match the checkpoint and skips completed
   nodes — never mixes state across N or driver hash
   (swarm6). No checkpoint support in the driver means
   chunking is mandatory, not optional: restart loss is
   bounded by one chunk, never the whole tree. START
   carries `pid=` + `avail=<n>Mi` with `memGate`
   computed from that avail figure, plus a flushed
   heartbeat (time+stage,
   at least every 60s). Cron/integration
   checks log mtime against that pid: dead pid + no EXIT =
   dead, priced for rerun same turn; live pid + mtime stale
   >2 heartbeat intervals = hung, reported not assumed
   progressing; advancing mtime + pid pattern not found =
   alive, fix the pattern, never restart a duplicate
   (swarm13 below). Generator/exporter changes dry-run
   on the first export per branch in the same turn,
   before emit or downstream consumption, asserting
   provenance fields are non-null (e.g. `grh` boolean)
   and basis fields are in their stated normal form
   (e.g. `imSigmaBasis` in RREF); a defect first found
   at emit is a missed dry-run (swarm14 below).
   Refuse asserts need a positive control, not only
   negative mutations: before a generator/exporter
   takes a main slot, every refuse-to-emit assert (or
   assert group sharing one predicate) passes a cheap
   unit check on a known-good row/input — the real
   pinned row 0 or a synthetic minimal satisfier —
   logged beside the negative-mutation controls; an
   always-refusing assert passes every negative
   control, so mutation-only evidence is void for
   assert correctness. Divisibility/modulo asserts
   are unit-checked in both directions (divides and
   does-not-divide instance each). The main-slot
   brief cites the positive-control log line; no
   line, no slot (swarm61 below: `p % den != 0`
   refused every row, den=1 included).
   Registry expected values are derived from bytes,
   never transcribed: every expected sequence/field
   in a generator registry (p sequence, h degrees,
   RESULT fields, Pmax, slack, S sets, pins) is
   derived mechanically from the pinned
   CERT_JSON/RESULT/export bytes named by sha256
   in the registry, and a design-sheet sequence is
   a claim audited against those pinned bytes
   before the first run, never a source. The
   positive control above therefore includes one
   end-to-end known-good pass of the full
   registry-vs-pinned-bytes comparison, not only
   per-assert units: aggregate registry asserts
   fail only in composition, and a transcribed
   expected value refuses good data in the main
   slot exactly as an inverted assert does
   (swarm62 below: retry1 h-degree row 6 copied
   as 2 from the design sheet, CERT_JSON
   h=[4,1] degree 1; byte-derived fix, retry2
   emitted + `--check` byte-identical — emission
   stage only, Lean-checked stage still owed).
   Driver-version gates are mode-scoped: self-test/toy/
   calibration PASS never authorises tree/prod mode —
   before a prod-N slot, the cheapest real tree-mode
   smoke reaching >=1 halve+verify node passes at the
   same pinned driver sha256, with the production
   call-site callable exercised (no synthetic substitute
   for the function under test); any driver edit changes
   the hash and invalidates all prior gate logs, which
   rerun at the new hash (swarm33 below).
   Reciprocity-forced outcome check (swarm63/64 below):
   before any binary-test CAS slot whose gates combine
   sign, dyadic-line/coordinate, and square-ideal (or
   analogous local-global) conditions, the design sheet
   enumerates every branch on paper and checks, via
   product formula/reciprocity from signs and norms
   alone, whether the gate conditions are already
   mutually inconsistent or force one RESULT branch
   regardless of the computation. A predetermined
   branch is reported in the sheet headline before the
   slot, never discovered by it: the slot is then
   spent only for a named residual datum it can still
   decide (e.g. membership, a narrow-class datum) with
   RESULT semantics relabelled to that datum, or held
   for main adjudication of the gate/line condition.
   The control must discriminate the forced branch or
   be labelled non-discriminating for it; a forced-
   branch RESULT is never quoted as a near-miss, and
   mirror curves inherit the check before inheriting
   the script (swarm63: C13 shave=0 on both G2
   branches, sign(α)<0 forced, G4 unreachable; same
   corollary flagged for the C19 mirror, t odd).
   Dimension-identity-before-duality (swarm67/68
   below): before staffing any duality/profile/
   pairing mechanism or its finite check, the sheet
   writes the dimension identity first — rows vs
   ambient, left kernel vs ker, dim of the allowed-
   profile/dual space, its projection — from the
   exported matrices, and checks whether the
   pre-registered pass reading is already forced by
   that identity (square-matrix identity
   localRows = ambientDim, verifier sanity checks,
   reciprocity vanishing on computed profiles). A
   forced pass is no-information: the kill test is
   replaced before the slot is spent, never run to
   collect the automatic reading as "route alive".
   The sheet also states which side the mechanism
   can see (image/profile control vs kernel), since
   profile data cannot prove a kernel statement, and
   enlarges the space for omitted model-bad primes/
   iso rows (P′) before quoting any dim = s pass on
   the exported S. Brief-claim dead ends with
   reciprocity/duality content get provenance or a
   paper derivation before the next scoping round:
   they may be theorems closing a mechanism family,
   not curve accidents. Canonical instance:
   immunity 4a (`drafts/immunity_4a_audit.md` §0/§3,
   swarm67 1/10) — PT/reciprocity + square identity
   force ψ = 0, q = δ_class, immunity (I1)+(I2)
   ⟺ δ_class = 0 modulo labelled B1/B2a, so 4b's
   dim P = s, proj(P) = im σ_c clean pass
   (`drafts/immunity_4b_c13_profile.md` §0) is the
   automatic reading, its h slot decides at most
   (I2) with the [269] enlargement and never (I1)/
   immunity, and 4c's CT matrix at s = 2 is forced
   zero (`drafts/immunity_4c_cassels_tate.md` §0) —
   none of the three readings is evidence a slot
   should be spent collecting.
7. Superseded draft/patch named; canonical definition owner;
   sibling drafts cited, not redone. Brief-premise
   staleness (swarm65/66 below): a brief's premises are
   checked at spawn against the newest adjudication/
   RESULT, not the flag that commissioned it — if an
   adjudication landed after the brief was drafted, the
   brief is reissued, not annotated (extends swarm3).
   Where an adjudication exists, the brief quotes its
   verdict in its strongest proved form, verbatim, with
   its ceilings — never the weaker flag/redesign form,
   and never narrowed to the local case (a t-odd-only
   quote for a t-odd slot still licenses a t-even
   mirror escape downstream). Canonical instance:
   "`(i)+(iii)` inconsistent for any α at every t
   (P2 principal); Route A dead a priori at every
   field, both branches, all t; solvable/sign<0 =
   defect-stop, never a narrow datum; (★) itself not
   disproved, paying line coord=0, δ_class still
   unbounded" (`drafts/gs_sign_adjudication.md`
   §§2–3) — not "no odd-t GS slot, even-t escape" and
   not "Route A odd obligations", the two swarm65
   brief premises that understated it. Scope the quote
   by its conditions (i)/(iii)/u0, not the bare name:
   "Route A" also names the live iso re-export.
   Artefacts written against the pre-adjudication flag
   (script headers, estimate triggers, queue sheets)
   get a superseded-in-place line in the same fold
   that records the verdict; a header quoting only
   the weaker form is stale on its face however
   sufficient locally.
   Discharged-kill grep (swarm66/67 below): before
   staffing any literature/kill-check/route-revival
   slot, the main agent greps `drafts/` plus
   STATUS/plan/OBLIGATIONS for the route name with
   `KILLED|kill|discharged|dead|do not re-staff`
   and the brief cites every hit file:line, naming
   the residual question the kill on record does
   not answer; no residual, no slot — the kill is
   cited, not re-derived. A queue/alternatives item
   listed open carries its discharged-by grep
   (date + hit or explicit no-hit) on the same
   line, and integration re-greps new queue items
   against the kill list before the next swarm:
   an open item already discharged by an earlier
   sheet is a queue defect, corrected in place,
   however plausible the route still reads
   (finiteness thresholds staffed ≥3×, discharged
   swarm54 yet listed open as alternatives R1.2;
   Route B Shafarevich literature staffed swarm54
   and again swarm66 on the same absence).
   Supersession lands in the superseded sheet
   (swarm68/69 below): a fold superseding a
   sibling sheet's headline is not landed until
   that sheet itself carries a dated superseded
   banner at its headline naming the superseding
   file:line and the canonical replacement
   sentence — folds citing the kill do not
   substitute, because the sheet is what a queue
   reader staffs from. Same write-time check for
   sibling-owed claims (extends swarm46): before
   a fold writes "X still owed / not yet landed",
   it greps drafts/ for X's artefact and sibling
   slots landed this swarm; bytes present means
   fold the number/verdict or label it
   landed-unfolded with path, never "owed".
   Canonical instance: swarm68 folds correctly
   quoted immunity ⟺ δ_class = 0 everywhere, yet
   `drafts/immunity_4b_c13_profile.md` §0 still
   headlines "kill test passes" with no banner,
   and STATUS/plan/README still call rejudge30
   owed at 82/56 after rejudge30 (swarm68 1/10,
   ~81/55 scored) landed in the same swarm.
   Artefact-or-refuse for prep sheets (swarm69/70
   below): before staffing a design/prep/next sheet
   on a route, the brief counts that route's live
   sheets and names the gate artefact the slot
   produces (log RESULT, driver/script sha, checked
   bytes, banner/fold landing). If sheets already
   price/order the route and no gate artefact has
   landed since the last sheet, the slot is refused
   as a sheet and converted to the gate artefact
   itself, its launch-gate check, or another route —
   design depth is not readiness and a further sheet
   is the process defect, however accurate. A sheet
   that does staff opens with dated gate-artefact
   existence (present/absent on disk), the route's
   live-sheet count, and the one quotable sentence
   it supersedes. The rule binds at brief-writing,
   and every refusal/conversion is recorded in the
   swarm's slot list (refused-as-sheet → gate
   artefact / launch-gate check / other route) so
   integration counts conversions, not only sheets
   landed; swarm70 is the pre-rule baseline
   (4 prep / 0 gate artefacts / STATUS+4b landings
   PASS), swarm71 the first true test, measured
   swarm72: prep:gate 3:1 (first gate artefact
   landed) but opening/record clauses FAIL — no
   prep slot opened with live-sheet count + gate
   existence + superseded sentence, and no
   refusal/conversion was recorded in a slot list
   (swarm72 below). Swarm72 measured swarm73:
   prep:gate 4:0 in swarm slots (non-gate:gate
   10:0), regressing swarm71's 3:1 — main-slot
   gate landings after the swarm do not cure the
   swarm allocation ratio. Opening/record clauses
   FAIL a second consecutive swarm, so enforcement
   moves to spawn time: a prep brief whose slot
   text lacks the opening triple (gate existence +
   live-sheet count + superseded sentence) or a
   citable slot-list line is not spawned — it is
   converted to the gate artefact / launch-gate
   check at brief-writing, and the conversion is
   recorded then, not reconstructed at integration
   (swarm73 below). Gap-resume (swarm73 below):
   after a usage-limit/session gap, before any new
   prep the main agent inventories START-without-
   EXIT/RESULT logs, head/push state, and STATUS
   as-of vs newest log; a START-only check log is
   an interrupted slot (no verdict, never PASS by
   silence), its emitted bytes partial and
   sha-audited, and the check re-queues serialized
   ahead of new prep on that artefact. Canonical
   instance: swarm69 staffed five prep sheets
   (Coleman ≥5 sheets deep, t9 sixth sheet over zero
   gate artefacts, LTS refresh diffing five stale
   authorities) and zero RESULTs; its own footers
   name the defect. Fold order (same instance):
   STATUS.md, the single source of truth, folds
   first — a swarm updating plan/README/status
   sheet while STATUS still carries the superseded
   estimate/headline is a fold FAIL, not partial,
   and the next swarm's first fold slot is STATUS
   plus any owed superseded-sheet banner, before
   new prep.
8. Friction footer required: trouble, guess, one rule.
Expected effect: no re-derivation, no stale-header duplicate
work, no blind CAS launches. Measure: rework rounds per swarm.

## Lean check rule (strict)

- Lean checks are serialized locally: only one Lean check at a time
  on this VM, ever. Parallel checks run only on GitHub Actions
  heavy slots, per target (see Heavy-slot rule below).
  No parallel `lean`/`lake` checks, including by swarm agents.
  Swarm agents do not run Lean at all; the main agent runs checks
  one at a time and records command, exit code, and log path.
- Pins: Lean v4.34.1, Mathlib `d13f23b7`, OpenAI modules
  openai/math `d8a83e95f278` where imported. Minimal imports only
  (see Minimal imports rule below).
- Bridge/local-dep olean prebuild (swarm7): a check importing a
  local bridge/dep module first builds that module's olean in
  the same serialized slot, topo order, `-R . -o <mod>.olean`,
  logging source hash + command + EXIT; the dependent check
  then imports the olean, never recompiles/re-derives it.
  Source-hash mismatch = stale olean, rebuild before use;
  briefs for dependent work name the olean path and its hash.
  (Extends the import-closure-lint and smallest-first rules;
  no separate olean rule elsewhere.)
- Claim discipline: never write proved/closed/green without a check
  log from this branch. Labelled hypotheses stay labelled in README,
  plan.md, STATUS.md, OBLIGATIONS.md, and Lean structures.
  Conditional results are never absorbed into unconditional claims.
  GRH-conditional or otherwise conditional computations are
  hypotheses, never silently discharged.
- Mutation controls are binding by construction, pre-registered
  in the queue sheet before the serialized slot: name the exact
  datum mutated, the theorem expected to fail, and why it must
  (e.g. flip a bit in a `sigmaCols` column selected by
  `d0Coords`, so `sigmaD0_*_eq` breaks — an unselected column
  can flip and every theorem still hold). Quote mutations
  per-mutation with binding/non-binding labels, never as a bare
  count; a mutation EXIT:0 is a non-binding control to rechoose,
  neither a bridge failure nor coverage (swarm49 below).

## Heavy-slot rule (GitHub Actions)

**Heavy slots run on GitHub Actions, in parallel per target.**
- Venue: `.github/workflows/heavy-slot.yml`, manual dispatch only,
  kinds `lean|gp|python`, pins Lean v4.34.1 / Mathlib d13f23b7.
  Workflow file must exist on BOTH the working branch and the
  default branch (dispatch requirement); default-branch copy is
  workflow-file-only, never work product.
- Parallelism: concurrency group is per kind+target. Independent
  targets run simultaneously on separate runners; same target
  serializes. Local rule unchanged: Lean serialized main-only and
  one heavy CAS locally (memory), parallel only on GHA.
- Caps travel: inner timeout (`inner_timeout_seconds`) enforces the
  authorised cap; job `timeout_minutes` is headroom only, never a
  cap extension. Env via `env` input (`KEY=VAL` pairs). Caps/gates
  are never extended/lowered in-slot, on either venue.
- Acceptance = artefact bundle, never run colour alone: download
  `heavy-slot-log`, quote `slot.log` EXIT/elapsed/peak RSS/head sha
  plus RESULT line. GP exits 0 on syntax error — missing RESULT is
  failure. Generated GP ships per-row assignments (multi-line
  top-level literals parse-fail) + definitions-load toy RESULT
  before dispatch.
- Provenance rides the log: runner GP is apt's version (≠ local
  Sage-env 2.17.4), runner RAM/head sha logged per run; GRH/Stage-1
  labels quoted whole with every number.
- Scripts must be venue-portable before dispatch: no hardcoded
  `~/miniforge3/...` paths (use `GP_BIN` env / `shutil.which`
  fallback), no local-only gate floors that protect nothing on a
  runner without a logged main/Jason decision, outputs copied into
  `slot-out/` so the artifact contains the evidence.
- Dispatch requires the target committed/pushed on the working
  branch; that push needs Jason approval for that action (defaults
  authorisation ≠ push approval). One reduction at a time order
  (R1.H2.R1.H1 Branch A first) governs queue priority; parallel
  dispatch does not reorder acceptance/fold-in.
- Fold results into STATUS/plan/OBLIGATIONS/README/status sheet
  same turn as the artefact lands; a failed/killed run (e.g.
  exit 143 SIGTERM) is recorded as inconclusive, never as a check
  result, and requeued only with the differing discipline stated.

## Documentation rule

- Update all relevant .md files with plans, status, and obligations
  on every material change: `STATUS.md` (state, last verified check,
  open obligations, next action), `plan.md` (done/open landscape,
  order of attack), `README.md` (exact statement, what is closed
  vs open, layout, conventions), `OBLIGATIONS.md` (one row per
  labelled hypothesis; closing a row requires an evidence link:
  check log, computation output, or proof file), and this file
  when working rules change.
- Stale claims are corrected in place, with the superseding evidence
  named. Do not leave a brief, README, or plan claim standing when
  the repo at the current head does not support it.
- One live status sheet max; the main agent folds it into
  STATUS.md/plan.md/README.md the same turn it lands and marks
  the sheet superseded in place. A sheet unapplied after one
  swarm expires: supersede, never stack. Same for agents.md
  apply sheets; friction footers cite the rule they amend so
  duplicates merge at write time, not integration time.
- Same-swarm sibling-state claims expire at swarm close
  (swarm46 below): a fold-in citing a sibling slot's
  completeness (DRAFT/in-progress/unpriced/estimate
  carried) labels it as-of-fold, and integration greps
  the files touched that swarm for
  `DRAFT|in progress|skeleton|unpriced` re same-swarm
  slots, refreshing or labelling every hit before the
  next swarm launches; an unrefreshed sibling-state
  claim is stale on its face, however true at fold time.
- STATUS.md header carries `as-of: <time>` + newest drafts/
  RESULT log reflected. Briefing/integration first lists logs
  newer than that; any such log makes STATUS stale on its
  face — fold it or list it unfolded in that report, and cite
  the log, not STATUS, meanwhile (swarm9/10/11 below).

## Left-to-Solve (LTS) constraints for submission files

- Single self-contained file per PR; external repos cannot be imported.
- Forbidden in submission files: `sorry`, `admit`, `axiom`,
  `native_decide`, `macro`, `syntax`, `elab`, `attribute`,
  #-commands, and any double-quote character.
- CI budget: 30 min wall time, about 7 GB RAM.
  Max 3 reductions per problem.
- No `sorry`/`axiom`/`native_decide` anywhere in repo proof files;
  conditionality is expressed as labelled hypothesis structures.
- Standard axioms only: propext, Classical.choice, Quot.sound.
  Verify with a separate scratch check; do not add #-commands
  to submission-bound files.

## Self-improving loop (Jason, 2026-12-19)

This file is a self-improving loop, not a static rulebook. Every
swarm, every Lean check, and every session runs the loop:

1. **Observe.** Note friction as it happens: wrong or unverifiable
   output, wasted work, duplicated effort, slow checks, memory
   pressure, stale docs, a brief that made an agent guess.
2. **Log.** Record the trouble in the trouble log below in the same
   turn, with date and concrete evidence (file, command, exit code,
   elapsed time). No silent workarounds.
3. **Rule.** Write the smallest rule that fixes the issue or makes
   the work faster. A rule names its trigger, the required action,
   and the expected effect. No rule without observed evidence;
   no vague rule ("be careful") that cannot be followed or checked.
4. **Apply.** Follow the new rule immediately and put it in the
   briefs of the next swarm. Swarm briefs cite the rules that apply
   to their scope; agents do not need to rediscover them.
5. **Measure.** At the next swarm/check/session, compare against the
   expected effect: check elapsed time, errors on first check,
   rework rounds, duplicated findings, report length vs evidence.
   Record the outcome next to the rule.
6. **Keep, revise, or prune.** Rules that measurably help stay.
   Rules that do nothing, conflict, or slow work down are revised
   or deleted, with the reason logged. Stale rules are a bug.
7. **Review cadence.** Main agent reviews this file after every
   swarm and at the start of every session: merge duplicates,
   promote proven rules into the sections above the log, prune the
   rest. The log is history; the sections above are current law.

Every swarm agent report ends with a friction footer: what slowed
it down, what it had to guess, and one rule that would have helped.
Main agent reads every footer and runs steps 2-4 on anything real.
Speed is a metric, not a vibe: prefer rules that cut check time,
agent rounds, or integration rework, and say by how much when known.

## Status-fold and slot-outcome rule (2026-12-22, lane115/116/117 friction)

- A status-fold patch states up front whether it supersedes or
  stacks on any unapplied predecessor fold at the same anchor;
  main applies-or-kills fold drafts same-turn. Three live fold
  drafts at one anchor (lane115/116/117_status) each went stale
  within a lane; the 2026-12-22 fold applied the cumulative
  text once and superseded all three.
- "Dispatched" is not an outcome: before folding any slot,
  record run id + target + conclusion from the run itself
  (guard-line target, slot.log RESULT/EXIT). SIGTERM 143 with
  no RESULT/EXIT and no Lean error is NO VERDICT, never a math
  FAIL and never a PASS (t17 bridge/axioms, t18 nodup_pi x8).
  Protected pilot/bridge slots are not cancelled ~90-150s in;
  a canceller leaves run id/target/reason in the lane sheet.
- Fold numbers at their measured strength with units inline
  (half-lanes vs cells, GP-exact vs python-exact, margin vs
  paid, span vs closed, summary-level vs record-level);
  interpolated/priced figures are labelled as such or not
  folded. Bank shard/record logs same turn as margin claims.

## Lane121 friction rule (2026-12-22: /tmp, decide size, head churn)

- Every lane sets `TMPDIR=~/workspace` (or a workspace subdir)
  before downloads/builds and fetches slot logs via
  `gh run view --log` first; /tmp at 99% full broke artifact
  download (ENOSPC) in lane121. Measure: zero ENOSPC lane
  failures.
- No `decide` over >100-entry lists/tables in a dispatched
  slot without `set_option maxRecDepth` raised in-file and a
  split/pilot first; lane121 Poitou (790 entries) and delta
  t11/C13 slots died EXIT:1 maxRecDepth exactly this way.
- Briefs pin head + target blob sha, and lanes re-check
  `git rev-parse HEAD` against the brief before dispatching
  or folding; head moved twice mid-lane121 and staled
  `lane121_status.patch` (regenerated, never applied).
  A fold patch whose base head is not current is regenerated
  from facts, not rebased/applied.

## Minimal imports rule (Jason, 2026-12-19)

- When writing Lean, import only what is needed from Mathlib.
  Never wholesale `import Mathlib`, never `Mathlib.Tactic` as a
  bundle, when specific modules suffice. Same for OAI and local
  modules: import the exact modules used, nothing speculative.
- New file from scratch: start with the specific modules for the
  identifiers and tactics actually used. If an identifier is
  unknown at check time, add the one module that defines it
  (find it by grep in the Mathlib source), not a bundle.
- Adapted/copied file: copy the source import list verbatim in the
  first draft (trouble log, 2026-12-19), get a green serialized
  check, then minimize: remove imports one at a time or in small
  groups, re-checking serially after each removal batch. The
  minimized list is the one that lands; the verbatim list is only
  scaffolding to reach first green.
- Before a file is called done, its import list is audited:
  every import justified by an identifier/tactic in the file, no
  unused-import or unused-variable warnings in the check log.
  Smaller imports mean faster checks, less memory, and a file
  that can actually be embedded in a single-file submission.
- Submission-bound files additionally obey the LTS constraints
  below; minimal imports are necessary but not sufficient there.

## Subagent trouble rule (Jason, 2026-12-19)

- Whenever trouble with a subagent occurs (wrong output, wasted work,
  conflict, slowness, unverifiable draft), the main agent must, in the
  same turn: (1) write a rule into this file that fixes the issue or
  makes the work faster, (2) log the trouble and rule below, and
  (3) follow that rule from then on, including in the briefs of the
  next swarm. Do not just work around the trouble silently.

Trouble log:

- 2026-12-19: swarm agents repeatedly ran git status, re-verified the
  head commit, and reported sibling agents untracked drafts as noise.
  Rule: main agent states head and scope once in the brief; agents
  trust it, do not re-verify, do not run git status, and report only
  their own file. Sibling untracked drafts are expected, never news.
- 2026-12-19: a coding draft contained bridge fields that were
  probably false as quantified (missing integrality hypotheses,
  conclusion not tied to the data). Rule: every bridge/hypothesis
  field must pass a false-quantification counterexample check at
  hypothesis creation and at every repair, before delivery:
  hypotheses must constrain every variable the conclusion
  mentions, and shape placeholders are labelled as such in the
  report headline, never presented as obligations ready to discharge.
- 2026-12-19: a coding draft trimmed imports relative to the source
  it adapted, creating avoidable check-failure risk. Rule: copy the
  import list of the adapted source verbatim in the first draft;
  import minimization happens only after a green serialized check.
- 2026-12-19: coding drafts are unverified by construction (swarm
  never runs Lean), so the serialized check is the bottleneck.
  Rule: coding agents keep drafts small and Mathlib-only where
  possible, state the exact check command and the most likely
  failure points in their report, and main agent checks smallest
  and cheapest files first.
- 2026-12-19: memory available was about 1.3 GiB while the swarm
  ran, too low for a safe Lean check. Rule: quiesce the swarm and
  pre-flight free memory before every Lean check; a check started
  under memory pressure proves nothing.
- 2026-12-19: a background Mathlib setup fetched a short SHA as a
  remote ref, failed, and would have run cache get at the wrong
  toolchain. Rule: resolve full SHAs and verify lean-toolchain
  matches the pin before any cache/build command; never background
  pin-sensitive setup without echoing rev and toolchain first.
- 2026-12-19: a check plan listed wrong expected byte counts for
  fetched upstream files. Rule: provenance is verified against the
  source API size/blob SHA at fetch time, never against
  agent-reported counts; agents state how each number was obtained.
- 2026-12-19: check script assumed /usr/bin/time exists; it does
  not here, wasting a check slot. Rule: verify every external
  binary a script calls exists on this machine before first use.
- 2026-12-19: coding agent had to guess Mathlib lemma names/forms
  (sum_range_succ', sum_eq_single) with no Lean allowed. Rule:
  swarm coding briefs name exact lemma signatures already green in
  this pin, or point to a checked repo file using each non-trivial
  lemma, so drafts do not guess lemma shapes.
- 2026-12-19: bridge design inventory was slowed by obligations
  recorded per-structure, not per-field. Rule: every new labelled
  structure gets per-field OBLIGATIONS.md rows at creation time,
  not in a later extraction pass.
- 2026-12-19: computation agents planned around absent CAS and
  did not know install scope. Rule: swarm briefs state installed
  tools (CAS, versions) and whether installing is in scope;
  main agent installs shared tooling before spawning, not during.
- 2026-12-19: full-tree Mathlib greps backgrounded (blob clone).
  Rule: briefs name candidate Mathlib directories; grep targeted
  paths only; maintain a standing Mathlib-API inventory note in
  drafts/ updated when a relevant module is found.
- 2026-12-19: brief fake-Selmer dims arrived without provenance,
  costing an audit cycle to quarantine. Rule: external computation
  claims ship with tool, version, parameters, GRH/heuristic flag,
  and artefact path, or they are labelled unverified on arrival.
- 2026-12-19: fake/psi undefined in repo; literature fake means
  something else. Rule: dimension claims arrive with normalisation
  declaration (model, ambient, D0/torsion counting, S set, local
  conditions); a bare integer dim is not importable data.
- 2026-12-19: computation agent grepped cert file to map numbers.
  Rule: computation briefs name exact cert/structure fields the
  numbers must map to, with file:line.
- 2026-12-19: external remark symbols undefined, primary text not
  in repo. Rule: briefs citing external remarks include primary
  locators for undefined symbols or assign extraction as step 1;
  constants labelled exact/float/inferred, primary/secondary.
- 2026-12-19: gp script printed all results then hung (no quit).
  Rule: every PARI script ends with quit; and runs under timeout
  with log tee; check log before assuming still computing.
- 2026-12-19: import minimization grep-inferred, transitive traps.
  Rule: check logs must surface unused-import linter warnings;
  minimization measured by serialized recheck, not grep alone.
- 2026-12-19: Mathlib API inventory now drafts/mathlib_api_inventory.md.
  Rule: briefs cite it; agents append finds in own drafts; main
  merges single-writer.
- 2026-12-19: STATUS lagged CAS logs. Rule: CAS logs self-describe
  tool/version/command/flags/times in header; STATUS cites log+flag;
  update STATUS same turn log lands.
- 2026-12-19: overlapping bridge shapes, incomplete CAS log.
  Rules: design superseding a cert shape includes field mapping
  table; computation logs end with explicit RESULT/EXIT line.
- 2026-12-19: Coleman draft found design congruence too weak.
  Rule: design docs state exact assembly-consumed form/strength
  of each finite certificate, not just its shape.
- 2026-12-19: missing local module would fail check late; K1
  error was normalization. Rules: check script import-closure
  lint before Lean; kill-criterion reruns state normalization of
  every constant before comparing.
- 2026-12-19: design/draft divergence no changelog; packaging
  estimates uncalibrated. Rules: coding drafts list header
  deviations from design; briefs name calibration baseline and
  measured-vs-estimated numbers, sibling drafts, final filenames.
- 2026-12-19: sympy factorint timeout trap hit twice. Rule:
  computation briefs list known API traps inline (factorint no
  timeout kwarg sympy1.12, Integer bit_length, gp quit;).
- 2026-12-19: C13 269 bad for model, unramified in K, omitted
  from S. Rule: pipeline briefs state S and model bad-prime set,
  justify deliberate omissions.
- 2026-12-19: Zone 3 name collision; check script untestable by
  swarm. Rules: one name per slice, briefs cite defining file:line;
  script changes ship lint-only/dry-run mode.
- 2026-12-19: overlapping audits duplicated findings across agents.
  Rule: swarm briefs name disjoint files and questions, and agents
  cite rather than redo a sibling draft when one exists.

- 2026-12-19: status sheets stacked (status_1805/1850/2040/2150)
  while STATUS.md lagged; agents re-derived state from sheets.
  Rule: one live status sheet max; main agent folds it into
  STATUS.md/plan.md/README.md same turn it lands and marks the
  sheet superseded in place. A sheet unapplied after one swarm
  expires: supersede, never stack.
- 2026-12-19: certify expiry logs stageless (C13 full+quotient,
  t9-t12 @900s improvised caps); rerun/quotient/give-up decided
  blind. Rule: certify runs use the one parametrised
  certify_one.gp (drafts/certify_ladder_scripts.md) with
  pre-registered cap, START/stage/RESULT lines, gp version,
  clgp/#fu provenance assert before certifying; brief states
  field size, slack vs threshold, target (full=class+units,
  quotient=class half only), cap, debug stage prints. Expiry =
  record and move up the ladder, never silently extend.
- 2026-12-19: GRH quoted as binary while slack absorbs defect.
  Rule: GRH claims state delta accounting: ambient defect
  (class half + unit 2-part) vs slack (t-3-kerDim); t6 slack 0
  needed delta=0 exactly (now certify=1). Quotient-certify pays
  class half only; never upgrade it to unconditional ambient.
- 2026-12-19: isoUsed>0 (C19=1,t16=2,t17=2, all v=2) carried as
  critical-path blocker though kerDimUpper=kerDim+isoUsed
  (7/5/7) is >=7 under threshold and sigma never reads M rows.
  Rule: RESULT/STATUS lines ship kerDimUpper + slack alongside
  kerDim; iso replacement staffed only for a named exactness
  consumer (parity/CT/generator search). Lean certs omit iso
  rows. When uncertifiedIndependent >= shortfall, strengthen
  the square certificate before widening the candidate pool.
- 2026-12-19: Stage-1 D0 Coleman rows ([1,0,...,0], A(2)=1)
  read as closure in two drafts; cond1 boolean quoted without
  kernel basis; iso-row curves' cond1 quoted as settled.
  Rule: every Ann claim states route (Stoll/generator), named
  row, per-disk gate, provenance (GRH/iso/norm-test) in the
  same sentence. RESULT booleans are reports, never
  certificates; only verifier-recomputed matrices certify.
  Dimension counting never yields a gate row.
- 2026-12-19: cond2 status scattered; C7 vacuity (rank sigma=1,
  sigmaD0!=0, im sigma = pi2(Gamma)) required reading JSON
  export directly; C13 halving blocked on un-emitted
  JSON/verifier so testCoeffs cannot be pinned. Rule: cond2
  briefs state s, kerSigmaDim, rank sigma, sigmaD0!=0 and
  justification tag (ImEqPi2Gamma | QSetInclusion) up front;
  run the vacuity screen before staffing halving; no halving
  slot before that curve's JSON+verifier exist. Degenerate-case
  evidence gets a sum-type constructor at design time, never a
  placeholder qSet.
- 2026-12-19: two assembly patches hours apart (curve_A <=21 vs
  <=19), three pronic19 copies, three equation forms (RawSol
  multiplied / repunit / adapter Sol), closed_small quoted
  DISCHARGED-ELSEWHERE while undischargable as stated.
  Rule: wiring briefs state input equation form, superseded
  patch, canonical definition owner, interim resting point;
  fields shrink to smallest open range (curve_A t<=19, proved
  t20/21/22 never re-labelled as hypothesis); undischargable
  fields restated same turn; repo-field shrink is free, R3
  leaf re-cut is a Jason decision (R3 is last slot, keep
  H1-H4).
- 2026-12-19: stale headers scheduled duplicate work (R3
  UNCHECKED after EXIT:0, p5 bridge t21 in scope after closure,
  GateCert placeholder row after Stage-1 exports existed).
  Rule: on check EXIT:0 or RESULT landing, update file header
  same turn (checked date/log, scope deletions); extraction
  sheets re-read export JSONs same turn, never ship placeholder
  when a named row exists, never upgrade provenance in
  transcription. Packaging plans carry a dated superseding
  update at top whenever a RESULT changes a leaf's data status.
- 2026-12-19: LTS lint found code-clean but text-dirty files
  (spectral #print axioms + header prose naming forbidden
  tokens; R3 16 copied imports, 6 zero-use). Rule: lint is
  textual on exact submission bytes, comments included;
  spectral stays a labelled leaf (OAI imports never inlined);
  import minimisation in serialized rechecked batches adding
  exact defining modules, never bundles; submission header +
  minimal imports land same turn as the green check.
- 2026-12-19: norm-test sets hand-copied wrong at t15/t18
  (least nonsquares printed but 2s used); spans still full,
  isoUsed=0, but audit flag owed. Rule: exporter generation
  asserts norm tests are least nonsquares programmatically
  (kronecker check in make_exporter), never hand-transcribed;
  per-place sets span Q_v*/squares ({-1,2,5} v=2, {least
  nonsquare,p} odd); fixed cross-place sets are a review flag.
- 2026-12-19: brief/expected dimensions and outcome asserts
  aborted valid runs (t9 clgp order 2 vs assert clgp==1;
  make_exporter amb wrong for t6). Rule: delete
  outcome-encoding template asserts on port; nontrivial clgp
  is a measurement inside ambient, not an abort; verify
  amb=t+|S_K| and targets programmatically before launch;
  expected dims are reports, never hard asserts.
- 2026-12-19: CAS cost surprises (C13 v=2 Gram nfhilbert
  3600s EXIT:124; t16/t18 P46-class places minutes each).
  Rule: CAS briefs state finite space factored through,
  call-count formula, measured per-call price at target
  degree/ramification before launch; over-cap estimate means
  redesign, not launch. Norm-image Gram mandatory at e>=13,
  nfhilbert at P2 banned there; cubic nonsquare family from
  start at residue degree f>=6; outlier fields get a staged
  probe (nfinit/idealprimedec/c3/subfields, timeboxed
  bnfinit with checkpoint) before the export slot.
- 2026-12-19: agents.md apply sheets stacked unapplied
  (agents_md_apply_1130/agents_apply_1305, then
  drafts/agents_md_next.md reconciling 10+ friction footers
  restating the same rules). Rule: agents.md apply sheets
  expire like status sheets — one live sheet, folded same
  turn, superseded in place; friction footers cite the rule
  they amend so duplicates merge at write time, not
  integration time.
- 2026-12-19 (swarm3): exporter EXIT:0 read as certificate
  success before verifier ran. Rule (extends RESULT-boolean
  rule above): exporter EXIT:0 means only "artefact written";
  no STATUS/brief/report may quote its numbers as certified
  until the independent verifier prints PASS on that exact
  artefact, cited by log path. Missing verifier PASS =
  unverified, however clean the exporter log.
- 2026-12-19 (swarm3): status briefs lagged CAS results, so
  agents were briefed from pre-RESULT state (extends STATUS-
  lag and status-sheet rules above, not a new sheet). Rule:
  every swarm brief cites the newest CAS log/RESULT it
  reflects (path + time); main agent re-checks drafts/ logs
  immediately before spawning, and a brief older than the
  latest RESULT is reissued, not annotated.
- 2026-12-19 (swarm3): c=4 annotations asserted facts that
  were false as written, and downstream drafts inherited
  them. Rule: an annotation/comment is a claim — any
  load-bearing annotation (constant value, case split,
  bound) ships with its derivation or check/log citation in
  place, or is labelled UNVERIFIED; reviewers grep
  annotations, not just code, and a false annotation is
  corrected in place same turn with superseding evidence
  named (Documentation rule).

- 2026-12-19 (swarm5): pairing cost cliff — t4 pairing 24ms vs
  C13 >600s; small-degree timing gave no warning before the
  expensive tree was launched (extends CAS-cost rule above).
  Rule: calibrate pairing (and any degree-sensitive CAS call)
  at the target degree/field before committing to the full
  tree/enumeration; a cheap small-case timing is not a cost
  estimate. Brief states measured per-call price at target
  degree, call count, and cap; over-cap means redesign
  (factor through smaller space / norm-image Gram), not launch.
- 2026-12-19 (swarm5): exports consumed without a pinned
  schema, so fields/provenance had to be re-derived by readers.
  Rule: all computation exports are schema-v1: explicit
  `schema: "v1"` (or versioned equivalent) in the artefact,
  with named fields for model/equation form, S set, GRH/
  isoUsed/kerDimUpper/slack, certify status, tool+version,
  and RESULT/verifier status. Consumers assert the schema
  version and fail loudly on mismatch; a schema change bumps
  the version, never silently redefines v1 fields.
- 2026-12-19 (swarm5): briefs said "Sage-env gp" without the
  path, costing lookup/guessing (extends Brief checklist
  item 5). Rule: briefs and scripts use the exact gp path
  `~/miniforge3/envs/sage/bin/gp`; do not assume `gp` on PATH
  is that build. Verify the binary exists before first use
  (existing external-binary rule).
- 2026-12-19 (swarm6): GP syntax error again exited 0 with no
  RESULT, and bare-PATH `gp` ambiguity recurred despite the
  swarm5/Brief-5/6 rules — brief text alone did not enforce
  them. Rule (tightens those, no new rule): every GP wrapper
  hardcodes/asserts the exact gp path above and greps the log
  for its RESULT line, failing the run if absent whatever
  EXIT says; a run reported on EXIT:0 alone is unverified.
  Measure: zero EXIT-only GP reports next swarm.
- 2026-12-19 (swarm6): trust-floor ladder worked as designed:
  C13 halving refused before pairing consumption
  (`drafts/stoll_q_c13_20261219.log`: min_abs_prec=57 <
  T=2e+10=60, N=130) instead of silently consuming low-
  precision classes. Rule (keep/promote): precision budgets
  state trust floor T and loss budget L separately
  (N >= T+L); assert min_abs_prec >= T at the pairing call
  site for every consumed class/half; below T abort the
  whole tree and rerun at N += 40, max 2 reruns, then
  reprice from logged per-depth loss — never widen
  tolerance, never resume/mix pairing vectors across N.
- 2026-12-19 (swarm6): fast Gram reuse worked: exported
  `localRowsFast` gram+coordGens+betaCoords recompute local
  rows over F2 (row = coordGens^T G betaCoord) without fresh
  per-row nfhilbert/pairing calls (extends CAS-cost and
  norm-image-Gram rules). Rule: consumers reuse the exported
  Gram/coords and the verifier recomputes rows from them;
  recalibrate/re-export the Gram only when model, S set, or
  ambient basis changes, with that change named in
  provenance — never re-derive rows by fresh pairing when a
  schema-valid Gram for the same model/S/basis exists.
- 2026-12-19 (swarm7): bridge-wiring check needed the bridge
  olean prebuilt (`-R . -o`, hash-logged) before any dependent
  scratch/assembly import; without it the slot is spent
  rediscovering build order. Rule: promoted into the Lean
  check rule above (olean prebuild bullet) — cited here only,
  not restated as a second rule.
- 2026-12-19 (swarm7): export carried
  `modelBadPrimes=[-1,2,23,282809]`,
  `omittedModelBadPrimes=[-1]` (t4 v2): `-1` is the
  sign/infinity place, not a prime, so the omitted-prime
  audit fired on a non-prime (extends the C13-269 / S-set
  rules above). Rule: prime lists contain primes only;
  exporter and verifier assert every `modelBadPrimes` /
  `omittedModelBadPrimes` entry is a prime > 0, and the
  sign place is encoded separately (e.g. `norm_sign` row /
  `signPlace` field), never as a `-1` sentinel in a prime
  list. An omitted list containing `-1` is a schema bug to
  fix at the exporter, not an S-set omission to justify.
- 2026-12-19 (swarm7): verifier PASSes were reported without
  the verifier output saved to a log, so the PASS could not
  be cited or re-checked (tightens the swarm3 verifier-PASS
  rule and Brief checklist item 6, no new rule). Rule: every
  verifier run is tee'd to its pre-named
  `drafts/*verify*.log` with command, artefact path+hash,
  and PASS/FAIL + EXIT lines; no saved log = unverified,
  and the fix is rerunning the (cheap) verifier into a log,
  never rerunning the exporter or quoting the unsaved PASS.
  Measure: zero log-less verifier PASS citations next swarm.
- 2026-12-19 (swarm8): cond2 bridge check
  (`drafts/check_20261219_cond2_bridge.log`, EXIT:1) failed
  first at `drafts/h2_stoll_cond2_bridge.lean:86` (`OfNat ℕ 0`
  not synthesised, no imports beyond Init), then every
  `∀ c ∈ allCoeffs s, ... := by decide` failed as stuck
  `List.decidableBAll` — a cascade from the unelaborated
  enumeration def, not evidence about `decide` cost or the
  finite claims. Rule (extends minimal-imports and
  lemma-signature rules, no new decide rule): finite-`decide`
  drafts name the import providing their notation/numeral
  instances and state that each enumeration def they quantify
  over must elaborate and reduce before any `decide` is
  diagnosed; on check failure the first error is the root —
  fix it and recheck before switching `decide` to
  `decide +kernel`, splitting forall guards, or repricing
  kernel cost. Measure: zero decide-cost conclusions drawn
  from a log whose first error is upstream elaboration.
- 2026-12-19 (swarm8): Branch A Selmer "done" in status sheets
  meant RESULT lines only; the t{t} scripts never wrote JSON,
  so cond2's true head was eleven export reruns, invisible
  until scripts were grepped for `writefile`
  (`drafts/branchA_cond2_rollout.md` friction footer). Rule
  (extends cond2 JSON+verifier gate, schema-v1, and
  exporter-EXIT rules above): a Selmer curve is "done" only
  with RESULT + JSON artefact + verifier PASS log + sha256
  quoted together; anything less is written "log only, JSON
  owed" in STATUS/briefs, and queue pricing greps the
  exporter for its JSON writer before staffing downstream
  (halving/Lean) slots. Measure: no downstream slot briefed
  against a curve whose JSON debt is unlisted.
- 2026-12-19 (swarm8): five files asserted the false
  implication `y % 36 = 20 ⇒ y % 8 = 4` (counterexample
  `y = 56`; lifts mod 72 are 20 on-disk, 56 off-disk) against
  two runbooks already flagging it false
  (`drafts/y36_dispatch_source.md` §3, friction footer).
  Rule (extends false-quantification and annotation-claim
  rules above): every congruence claim states its hypothesis
  set explicitly ("from h8 alone" / "from h8 + heq" / "from
  leaf h18 + h8") with the smallest counterexample for each
  omitted hypothesis, and any "slice lands in disk X" claim
  carries the residue-class check mod
  lcm(slice modulus, disk modulus) inline (mod 72 here).
  y36 alone never licenses cond2 disk coverage. Measure:
  zero slice-in-disk claims without the lcm check next swarm.
- 2026-12-19 (swarm9): C19 exporter died silently with no
  RESULT/EXIT when its parent run ended; absence of EXIT was
  indistinguishable from still-running (extends RESULT/EXIT
  and missing-RESULT rules above, which cover finished runs
  only). Rule: heavy CAS/exporter jobs are owned by the main
  agent in a detached background session that outlives any
  swarm agent, never as a swarm child's subprocess; wrapper
  flushes a START line (pid, command, log path, time) before
  computing and writes EXIT via trap. START with no
  RESULT/EXIT and no live pid = dead, priced for rerun in
  STATUS same turn, never assumed running. Measure: zero
  CAS logs in limbo (no EXIT, no live pid, unlisted) at
  swarm integration.
- 2026-12-19 (swarm9): cond2 run finished in ~1s EXIT:0,
  too fast to distinguish a real halving check from a
  vacuous one (empty coeff set / kerSigmaDim=0 / trivial
  disk) (extends cond2 vacuity-screen and RESULT-grep
  rules above). Rule: every cond2 RESULT line prints s,
  kerSigmaDim, rank sigma, #coeffs actually tested, and
  justification tag (ImEqPi2Gamma | QSetInclusion |
  HalvingTested); a run testing 0 coeffs, or finishing
  implausibly fast for its stated #coeffs, is reported
  VACUOUS/UNVERIFIED, never cond2-done, until the tag and
  counts explain it. Measure: zero cond2-done claims
  without tested-count + tag next swarm.
- 2026-12-19 (swarm9): status lag recurred despite the
  STATUS-lag, status-sheet, and swarm3 brief-cites-newest-
  log rules above — same-turn updating alone is not
  self-checking. Rule (tightens those, no new sheet):
  STATUS.md header carries `as-of: <time>` plus the newest
  drafts/ RESULT log it reflects; if any drafts/ log is
  newer than that, STATUS is stale on its face and briefs
  cite the log, not STATUS, until main agent re-folds.
  Measure: zero briefs citing a STATUS whose as-of predates
  the latest RESULT log.
- 2026-12-19 (swarm10): exporter silent death recurred as
  SIGTERM-killed runs rerun without a recorded cause, so the
  rerun could hit the same cap/parent-death/OOM again
  (tightens the swarm9 detached-owner/START/EXIT-trap rule,
  no second ownership rule). Rule: the wrapper traps
  TERM/INT as well as EXIT and writes
  `EXIT:<128+sig> SIGNAL=<name> stage=<last stage>` before
  dying; a rerun brief names the kill cause if known
  (timeout cap, parent end, memory) or `cause=unknown`, and
  what changes this time (cap, detachment, checkpoint,
  cheaper route) — an identical rerun of a signal-killed
  job is not queued. No signal line + no live pid remains
  swarm9 silent-dead, priced for rerun, never still-running.
  Measure: zero signal-killed exporters rerun with no
  SIGNAL line and no stated change next swarm.
- 2026-12-19 (swarm10): status lag vs landed logs recurred
  at report time, not just brief time: a RESULT log landed
  mid-swarm and reports still quoted pre-landing STATUS
  (tightens the swarm9 as-of/newest-log rule and the
  Documentation rule, no new sheet). Rule: integration and
  any status report first list drafts/ logs newer than
  STATUS `as-of:`; each such log is folded into
  STATUS/plan/README/OBLIGATIONS or explicitly listed as
  unfolded in that same report, and no number from a
  superseded STATUS line is quoted without naming the
  newer log that supersedes it. Measure: zero reports
  quoting STATUS while a newer RESULT log sits unfolded
  and unlisted.
- 2026-12-19 (swarm10): queue filename drift — queue named
  `t6_selmer_export` while the landed artefact/script was
  the `fast_v2` name, so the next slot hunted/guessed at
  near-match filenames (extends Brief checklist items 6-7
  log-path/superseded naming and the final-filenames rule).
  Rule: a queue entry cites the exact existing path,
  verified present (`test -f`) when queued, never a stem,
  pattern, or remembered name; renaming/version-bumping an
  artefact updates every queue/brief entry naming it in
  the same turn and leaves the old name in Superseded /
  do-not-use below. A consumer whose named file is absent
  stops and reports drift; it never silently substitutes
  the nearest-matching filename. Measure: zero queue
  entries naming a non-existent file at swarm integration.
- 2026-12-20 (swarm10): v2 exporters t4/t5/t6/t8 shipped
  `Bmat=<d0>`, `s=1` and passed the generic verifier, which
  never asserted `sigmaCols=kerDim`; status then quoted
  `cond1=1` off a one-column B, and only halving preflight
  (`s=1`) exposed it (extends the RESULT-boolean,
  verifier-PASS, schema-v1, and cond2 vacuity-screen
  rules above — a PASS that does not check shape is not a
  certificate). Rule: exporter, verifier, and halving
  driver all assert `s = sigmaCols = kerDim` before any
  cond1/cond2 claim, the sole exception being an explicit
  vacuous tag (kerDim=1, justification tag named, per the
  cond2 rule); `Bmat=<d0>` alone with kerDim>1 fails
  verification, never passes generically. Every RESULT
  quote in STATUS/briefs/reports carries preflight `s`
  alongside kerDim/sigmaCols/cond1 — a cond1 quoted
  without `s` is unverified on its face. Measure: zero
  cond1 quotes without `s=kerDim` (or vacuous tag) and
  zero verifier PASSes on shape-unasserted exports next
  swarm.
- 2026-12-20 (swarm10): driver bare-`gp` default recurred
  despite Brief checklist item 5 and the swarm5/swarm6
  exact-path rules — the default argument, not the brief,
  carried the bug (tightens swarm6, no new gp rule).
  Rule: no driver/wrapper defaults to bare `gp`
  (`gp="gp"`, `shutil.which("gp")`, PATH lookup); the
  default is the exact `~/miniforge3/envs/sage/bin/gp`,
  asserted to exist and echoed resolved in the START/log
  header before computing, and preflight greps the driver
  for a bare-`gp` default and fails the launch if found.
  Measure: zero launches whose log header does not show
  the exact gp path next swarm.
- 2026-12-20 (swarm11, swarm10 measure): sigma-width rule
  (`s = sigmaCols = kerDim`, swarm10 above) was implemented
  the same cycle it was written, before the next cond1 quote
  could repeat the `Bmat=<d0>` pass. Measure outcome: keep
  and promote — now Brief checklist item 3, cited here only,
  not restated as a second rule. Same-cycle implementation
  is the target for shape/assert rules: exporter, verifier,
  and driver change together, or the rule is not yet applied.
- 2026-12-20 (swarm11): ladder climbed without logging —
  a rung change (cap/precision/timeout escalation) was not
  recorded with its predecessor's stage/RESULT, so the
  current rung's provenance had to be reconstructed
  (extends the certify-ladder and swarm6 trust-floor rules
  above, no new ladder). Rule: promoted into Brief
  checklist item 6 — every rung logs START/stage/RESULT
  before the next starts; an unlogged rung does not count
  as attempted and is rerun logged, not silently climbed
  past. Measure: zero ladder escalations whose predecessor
  rung has no log line next swarm.
- 2026-12-20 (swarm11): docs stale ~40 min — STATUS lagged
  landed logs by ~40 minutes despite the swarm9 as-of and
  swarm10 fold-or-list rules; same-turn intent had no
  clock on it (tightens those, no new sheet). Rule:
  promoted into the Documentation rule above (as-of +
  newest-log header, stale-on-its-face, fold-or-list);
  staleness is measured in minutes from newest unfolded
  RESULT log to fold, and reported at integration when
  nonzero. Measure: max STATUS staleness < one swarm cycle
  and zero briefs citing stale STATUS next swarm.
- 2026-12-20 (swarm11): heavy CAS launched with no memory
  gate — free-memory preflight existed for Lean checks
  only, so a CAS slot could start under the same memory
  pressure that rule already bans for Lean (extends the
  Lean memory-preflight and one-heavy-CAS rules above).
  Rule: promoted into Brief checklist item 6 — brief
  states required free memory, main agent checks before
  launch, START header logs free memory, below-threshold
  defers the slot (swarm fills around it) rather than
  launching and risking a signal/OOM kill (swarm10).
  Measure: zero heavy CAS START lines without a logged
  free-memory figure meeting the brief threshold next swarm.
- 2026-12-20 (swarm12, swarm11 measure): swarm11's three new
  measures (ladder predecessor logging, STATUS staleness
  < one cycle, heavy-CAS free-memory in START) cannot be
  scored from agents.md alone — no counts, staleness minutes,
  or START headers are recorded here, so they are UNMEASURED,
  not passed; absence of a new trouble entry is not evidence
  of zero violations. Keep all three rules (already promoted
  to Brief items 6 / Documentation rule, cited not restated
  in the log — no duplication to prune). Rule (tightens the
  Measure step, no new rule): the integration report that
  closes a swarm must paste the three numbers (unlogged-rung
  count, max STATUS staleness minutes, CAS START lines
  missing free-memory) into this log same turn; a swarm
  closed without them leaves the prior measures UNMEASURED
  and they carry over, never silently expire as kept.
  Measure: next swarm log entry contains all three numbers
  or explicitly repeats UNMEASURED with the missing source.
- 2026-12-20 (swarm13, swarm12 measure): the three numbers,
  sampled from drafts/ at 09:20Z. (1) Unlogged-rung count:
  0 in the sampled t6/t8 halving ladder — t6 diag
  N260/300/400/500/600 + prod N610 and t8 diag
  N600/600b/800/1000/1200/1400 each carry START+RESULT+EXIT
  before the next rung/prod launch; ladder rule PASS on
  this sample, keep. (2) Max STATUS staleness: >=44 min
  and FAIL — STATUS.md state line is 00:32 PST (08:32Z),
  mtime 08:42Z, no `as-of:` header present (grep: none),
  while RESULT logs landed 09:01Z (t6 prod) and 09:16Z
  (t8 diag N1400) unfolded; the swarm9/11 as-of header is
  still unimplemented in STATUS itself, so staleness is
  not self-evident from the file. Keep rule; owed fix is
  the header, not another sheet. (3) CAS START lines
  missing free-memory: 11 of 13 sampled halving STARTs —
  both prod logs (t6 N610, t8 N1280) log the Mem table,
  all 11 diag logs (t6 N260-600, t8 N600/600b-1400) log START
  with no free-memory figure; PARTIAL/FAIL. Tighten (no
  new rule): diag rungs are heavy CAS too — the
  free-memory line goes in every START header, prod and
  diag alike, or the rung does not launch. Measure next
  swarm: same three numbers; targets 0 unlogged rungs,
  STATUS as-of present with staleness < one cycle, 0/13
  (or stated sample) STARTs missing free-memory.
- 2026-12-20 (swarm13): t8 prod first attempt
  (`drafts/halving_t8_prod_v6_n1280_20261220.log`, START
  09:16:59Z) truncated at 82 lines with no RESULT, no
  EXIT, and no live proc; nothing in the run itself
  reported the death — only the 01:18 PST cron check
  caught it, and the 09:19Z RESTART was appended to the
  same log (extends swarm9 detached-owner/START/EXIT-trap
  and swarm10 SIGNAL rules, which the wrapper evidently
  did not implement: no pid in START, no heartbeat, no
  trap-written EXIT). Rule (smallest fix, promoted into
  Brief checklist item 6): every background CAS wrapper
  writes `START pid=<pid> ...`, a flushed heartbeat line
  (time+stage) at least every 60s, and EXIT via trap
  including signals; the cron/integration check compares
  log mtime with that pid — dead pid + no EXIT = dead,
  priced for rerun same turn; live pid + mtime stale
  >2 heartbeat intervals = hung, reported, not assumed
  progressing; advancing mtime + pid pattern not found =
  alive, fix the pattern, never restart a duplicate. A
  restart appends a `RESTART pid=<pid> prior=<truncated|
  EXIT:n>` line (or takes a new log) so attempts stay
  separable in one file. Measure: zero background CAS
  STARTs without pid/heartbeat and zero limbo logs
  (no EXIT, no live pid) undetected past one 5-min cron
  cycle next swarm.
- 2026-12-20 (swarm14, swarm13 measure): swarm13's
  measures (unlogged rungs, STATUS staleness, CAS START
  free-memory, background pid/heartbeat + limbo logs)
  are UNMEASURED from this brief — no counts supplied,
  so per the swarm12 rule they carry over, not pass.
  Integration owes the numbers or an explicit repeat of
  UNMEASURED with the missing source.
- 2026-12-20 (swarm14): generator defects found only at
  emit — A1 shipped `grh=null` (provenance field null,
  extends schema-v1/provenance rules above) and A2's
  RREF requirement on `imSigmaBasis` was discovered at
  emit, not at generation; both should have failed
  before any artefact/downstream slot consumed them.
  Rule (promoted into Brief checklist item 6): dry-run
  the generator on the first export per branch in the
  same turn it changes, before emit, asserting
  provenance fields non-null (`grh` boolean) and basis
  fields in stated normal form (`imSigmaBasis` RREF).
  Measure: zero generator defects first discovered at
  emit next swarm; every generator change names its
  dry-run export + assertions in the report.
- 2026-12-20 (swarm15, swarm14 measure): generator dry-run
  rule not yet effective — audit of the same A1/A2 generator
  (`drafts/gen_cond2_bridge_patch_audit.md`) still finds
  emit-time holes the dry-run assertions missed: `grh` key
  deleted, `certifyResult=true` (bool), and quotient-certify
  mode all emit as GRH-free. Positive-case dry-run (valid
  export passes) does not measure this rule; keep it and
  tighten: the dry-run includes negative cases (null/missing/
  wrong-type provenance, non-RREF basis) each asserted to
  refuse. Swarm13 carryover, sampled on t5 diag logs
  09:28-09:29Z: unlogged rungs 0/3 (N460/500/590 each
  START+EXIT, rerun formula in header) PASS; CAS START
  free-memory 3/3 diag logs carry the Mem table (was 2/13)
  PASS on logging; pid= in 3/3 STARTs, heartbeat untested
  (runs <60s), no limbo logs PASS-so-far; STATUS staleness
  still FAIL — no `as-of:` header (grep: none), state line
  01:25 PST predates the 01:28-01:29 PST t5 EXIT logs
  unfolded. Header fix still owed, not another sheet.
- 2026-12-20 (swarm15): t5 diag ladder formula undershot
  twice and exhausted its reruns — N460 EXIT:4 (depth1
  rep16), rerun1 N=ceil10(404+28+60)=500 EXIT:4 (same node,
  loss_from_N=499 of N=500: saturated), rerun2
  N=ceil10(499+28+60)=590 EXIT:4 (binding rep moved to
  depth1 rep32, loss 405) (`drafts/halving_t5_diag_v6_
  n{460,500,590}_20261220.log`). Loss is rep/depth-
  concentrated (per-rep max at N590: reps 4/12/20/28 <=58,
  rep8/24 ~202, rep16 499, rep32 405), so Lmax read off a
  truncated EXIT:4 tree is a censored lower bound: the
  unreached reps/depths hold the binding loss, and a
  saturated failing loss (~N) carries no size information
  for a fixed +60 guard to add to. Rule (extends swarm6
  trust-floor ladder, no new ladder): price the next rung
  from the per-(rep,depth) loss table, never global
  Lmax+T+fixed-guard; if the failing loss is saturated
  (loss_from_N >= N-T), that rung's Lmax is labelled
  censored and the next diag N jumps multiplicatively
  (>= ceil10(3/2 * N_failed)) or probes the worst reps
  alone first — fixed-guard increments off a censored
  Lmax are banned, since they spend the max-2-rerun budget
  re-measuring truncation. Measure: zero diag ladders
  exhausting reruns on fixed-guard increments after a
  saturated EXIT:4 next swarm.

- 2026-12-20 (swarm16, swarm15 measure): t5 censored-loss
  rule applied in planning — `drafts/t5_diag_reprice.md`
  prices next diag from the per-(rep,depth) table at
  N=1400 (>= ceil10(3/2*590)=890), no fixed-guard rung
  launched, rerun budget intact: PASS-so-far, keep (run
  itself unmeasured). Generator negative-case dry-run:
  no negative-case run in drafts/ since swarm15, so
  UNMEASURED, not passed; owed before next emit. Carryover
  sampled on C19 logs 09:31-09:47Z: unlogged rungs 0/4
  (toy/calib/diag/prod each START-logged, diag RESULT
  before prod) PASS; CAS START free-memory 4/4 carry the
  Mem table PASS; but `pid=` in 0/4 STARTs and no
  heartbeat lines — swarm13 pid/heartbeat rule FAIL on
  this sample (prod still running at sample time, so no
  limbo verdict yet). STATUS staleness still FAIL: no
  `as-of:` header (grep: none), state line 01:30 PST
  says C19 halving not yet run while diag RESULT landed
  01:46 PST unfolded (>=16 min stale at landing).
  Header + pid fixes still owed, not another sheet.
- 2026-12-20 (swarm16): `/usr/bin/time` absent recurred —
  the 2026-12-19 external-binary rule existed, but C19
  queue/runbook text (`drafts/c19_toy_queue.md:128`,
  `drafts/c19_halving_reprice.md:149,155,185`) prescribed
  `timeout ... /usr/bin/time -v python3 ...` unchecked,
  so the toy launch died `EXIT:127` with no CAS run
  (`drafts/stoll_q_c19_toy_20261220.log:10-12`) and was
  restarted under a python RSS wrapper. Rule (tightens
  the external-binary rule + Brief checklist item 5,
  promoted there, no new rule): a queued copy-paste
  command is a script — every wrapper binary in it
  (`timeout`, timing/RSS wrapper, gp, python) is
  `test -x`-checked before the queue entry is written;
  an absent wrapper is substituted in the queue text
  same turn (here: python RSS wrapper, never
  `/usr/bin/time`), and integration greps live queue
  drafts for `/usr/bin/time` before any launch.
  Measure: zero EXIT:127 wrapper deaths and zero live
  queue commands naming an unchecked wrapper next swarm.
- 2026-12-20 (swarm17, swarm16 measure): no new EXIT:127
  since the C19 toy death — calib/diag/prod C19 and t5
  N1400 all launched under the python RSS wrapper and
  reached RESULT+EXIT:0: PASS on launches. But the
  queue-text half FAILS: `/usr/bin/time -v` copy-paste
  commands still stand unsubstituted in
  `drafts/c19_halving_reprice.md:149,155,185`,
  `drafts/c19_toy_queue.md:128`, and
  `drafts/check_env_plan.md:205-288` (Lean checks too),
  so the next agent copying one re-dies at 127; swarm16's
  same-turn substitution was applied to the launch, not
  the texts. Keep rule; owed fix is scrubbing/superseding
  those texts, not another rule. Carryover: t5 N1400
  START carries `pid=` + Mem table (swarm13/11 PASS on
  this sample; C19 prod START still pid-less, pre-rule
  launch); STATUS still has no `as-of:` header (grep:
  none) while C19 prod + t5 N1400 RESULTs landed —
  staleness FAIL persists, header fix still owed.
- 2026-12-20 (swarm17): Lmax-equality gate false strictness
  — pricing sheets (`drafts/c19_halving_reprice.md:221-223`,
  `drafts/c13_prod_pricing_v6.md:238-240`) gate prod on
  "NODE Lmax at prod equals diag Lmax; a changed Lmax =
  stop, precision story broken", but C19 prod measured
  LMAX 91 (`drafts/halving_c19_prod_v6_n200_20261220.log`,
  N=200/210, min_abs_prec 109/119) vs diag 93
  (`drafts/halving_c19_diag_v6_n500_20261220.log`,
  N=500/510, min_abs_prec 407/417), with identical vec,
  nodes=94, depth=1, stable=1, cond2=1, EXIT:0 both.
  Explanation: `loss_from_N = N - min_abs_prec` is not
  N-invariant to the digit — the absolute-precision floor
  the pairing accounting reports shifts by a few digits
  with working precision (here -2 over delta-N=300), so
  exact equality tests the accounting, not the precision
  story; and a decrease is the safe direction (more
  headroom: prod budget Np-T=116, used 91). Equality would
  have stopped a clean, verifier-PASSing prod run.
  Rule (promoted into Brief checklist item 6, extends
  swarm6 trust-floor / swarm15 censored-loss rules): the
  prod gate is tolerance + shape, never equality — pass
  iff Lmax_prod <= Lmax_diag + margin (15, the margin
  already priced into Np), min_abs_prec >= T at every
  consumed node, and nodes/depth/vec/stable match diag;
  stop only on Lmax_prod exceeding diag+margin, a
  below-T node, or a shape change. Every prod log tail
  records Lmax_prod, Lmax_diag, delta, and a one-line
  explanation of any nonzero delta (N-dependence,
  deeper tree, changed reps) — unexplained delta =
  unmeasured, not passed. Pricing sheets stating the
  equality gate are corrected/superseded same turn, not
  left for the next curve (C13 sheet included).
  Measure: zero prod runs stopped or flagged broken on
  |delta| <= margin with shape matching, and zero prod
  logs without delta+explanation, next swarm.

- 2026-12-20 (swarm18, swarm17 measure): Lmax-tolerance
  gate PASS on t5 — prod LMAX 851
  (`drafts/halving_t5_prod_v6_n900_20261220.log`, N=900/910,
  nodes=280, RESULT cond2=1 EXIT:0) vs diag LMAX 854
  (`drafts/halving_t5_diag_v6_n1400_20261220.log`,
  N=1400/1410, nodes=280): delta=-3 within margin 15,
  shape matches, so tolerance passes where the old
  equality gate would have stopped a clean prod run,
  same benign-decrease pattern as C19 91 vs 93; keep.
  But prod log tail still lacks the required
  delta+explanation line (LMAX printed bare after EXIT),
  so that half is FAIL/unmeasured, not passed. Carryover
  FAILs persist: `/usr/bin/time -v` copy-paste commands
  still stand in `drafts/c19_halving_reprice.md:149,155,185`,
  `drafts/c19_toy_queue.md:128`, `drafts/check_env_plan.md`
  (swarm16/17 scrub still owed), and STATUS.md still has
  no `as-of:` header (grep: none). No new rule; owed fixes
  are those scrubs/header, not another sheet.
- 2026-12-20 (swarm18): Coleman launch died at import,
  02:06 PST — sage-env python run without the env bin on
  PATH: `from sage.all import ...` ->
  `sage/interfaces/gap.py` -> subprocess bare `gap` ->
  `FileNotFoundError: [Errno 2] No such file or directory:
  'gap'`, EXIT:1, no RESULT
  (`drafts/coleman_t8_p3_export_20261220_gap_path_fail.log`);
  rerun with PATH prepended succeeded (RESULT exit=0,
  gate=alpha0_hol_mod3=1, EXIT:0,
  `drafts/coleman_t8_p3_export_20261220.log`). Exact-binary
  rules (Brief item 5, swarm5/6/10/16) pinned gp/python
  themselves but not the PATH their subprocesses inherit,
  so a correct interpreter still failed on a bare child.
  Rule (promoted into Brief checklist item 5, tightens
  those, no new rule): every exec/queue sheet launching
  sage-env python pins
  `PATH=$HOME/miniforge3/envs/sage/bin:$PATH` in the
  copy-paste command itself (exported, before python),
  and the START/log header echoes the resolved `gap`
  (and gp) path; a sheet naming only the env python is
  not launch-ready. Same for any tool that shells out to
  bare children (sage->gap/gp, gp->...): pin PATH, not
  just argv[0]. Measure: zero sage launches dying
  FileNotFound on a bare child and zero exec sheets
  naming sage python without the PATH prepend next swarm.
- 2026-12-20 (swarm19, swarm18 measure): PATH rule PASS
  on launches and sampled sheet — the only
  `FileNotFoundError: 'gap'` log in drafts/ remains the
  original `coleman_t8_p3_export_20261220_gap_path_fail.log`
  (EXIT:1); the PATH-prepended rerun reached RESULT
  exit=0 gate=alpha0_hol_mod3=1 EXIT:0
  (`coleman_t8_p3_export_20261220.log`), with validate
  and selftest also EXIT:0, and the next Coleman sheet
  pins the prepend in its copy-paste command
  (`drafts/coleman_t6_exporter_spec.md:66`,
  `PATH=$HOME/miniforge3/envs/sage/bin:$PATH timeout 1800`,
  env python line 67). Keep rule (Brief checklist item 5,
  cited not restated). Caveat: the t8 logs do not echo
  resolved `gap`/gp paths in a START header, so that
  sub-clause is unmeasured, not passed; next sage launch
  header owes the echo.
- 2026-12-20 (swarm20, swarm19 measure): PATH rule PASS
  again — still exactly one `FileNotFoundError: 'gap'`
  log in drafts/ (the original swarm18 failure), no new
  bare-child death. `/usr/bin/time`: no new copy-paste
  command — swarm19 mentions are warnings
  (`drafts/t10_v3_launch_sheet.md:80,328`,
  `drafts/branchB_cond2_closeout.md:79`), but the three
  pre-rule texts (`c19_halving_reprice.md`,
  `c19_toy_queue.md`, `check_env_plan.md`) still stand
  unscrubbed: launch PASS, scrub FAIL persists.
  STATUS staleness PARTIAL: state line advanced to
  ~02:10 PST folding t9/t10 v3 logs, but still no
  `as-of:` header (grep: none), so staleness is still
  not self-evident from the file. Background-CAS
  pid/Mem FAIL on the swarm19/20 sample: `pid=` in 0/5
  STARTs (t9/t10 v3 exports, t10 toy/calib/diag) and
  Mem table in only 1/5 (t10 diag) — swarm13/11 rules
  still not in the wrappers, however clean the RESULTs.
  Lmax delta+explanation line and generator negative-
  case dry-run: no new prod/generator run, UNMEASURED,
  carry over. Keep all rules; owed fixes are wrapper
  pid/Mem, STATUS header, `/usr/bin/time` scrub — not
  new sheets.
- 2026-12-20 (swarm19): log-file naming was the
  difference between citable and hunted evidence.
  Sheets that pre-named exact logs landed cleanly:
  `drafts/t10_halving_diag_pricing.md:125-167` named
  toy/calib/diag logs before launch and exactly those
  files landed (START 10:12:57-10:13:03Z, toy/calib
  RESULT+EXIT:0); `drafts/t11_export_queue.md:125`
  pre-names `drafts/pari_20261220_t11_selmer_v3.log`;
  t9/t10 v3 verifier PASSes cite saved
  `drafts/t{9,10}_v3_verify.log`. Against that,
  `drafts/cond2_rollout_remaining.md:7,12,75` cites
  evidence by glob (`halving_{t5,t6,t8,c19}_prod_v6_*`,
  `pari_20261219_t*_selmer_fast*.log`), so the reader
  must re-derive which files/RESULTs are meant and a
  missing log hides inside the pattern (extends Brief
  items 6-7 log-path/queue-filename rules, swarm10
  filename drift). Rule (promoted into Brief checklist
  item 6): every brief names the exact log file(s) it
  reads and writes, full `drafts/...log` paths, before
  work starts — never a glob, stem, or "latest log";
  a report quoting a RESULT/PASS names its log path in
  the same sentence, and a named-but-absent log is
  reported as a gap, never silently replaced by the
  nearest match. Measure: zero swarm briefs/reports
  citing evidence by glob or unnamed log next swarm.
- 2026-12-20 (swarm21, swarm19/20 log-naming measure):
  PASS on new sheets, scrub still owed on the old one.
  Swarm20 sample (`drafts/t12_export_queue.md` swarm20
  8/10, `drafts/t9_halving_diag_pricing.md`,
  `drafts/grh_delta_t9t10_next.md`,
  `drafts/bridge_t5c19_patch_audit.md`): every evidence
  RESULT/PASS cites an exact `drafts/...log` (15/4/9/2
  exact-log citations respectively), future logs are
  pre-named before launch with `test ! -e` guards
  (t9 pricing:173-176 toy/calib/diag; t12 queue:154
  `pari_20261220_t12_selmer_v3.log`), and the only globs
  are labelled absence checks (`halving_t9*` /
  `stoll_q_t9*` "existed at check" negated, t9:21;
  `pari_20261220_t12*` absent, t12:16) — zero evidence
  cited by glob. Two residues: (1) t12:21 quotes its v1
  RESULT as "(log above)" — named 13 lines up
  (`pari_20261219_t12_selmer_fast1.log`, t12:9), not in
  the same sentence; (2) the pre-rule glob citations in
  `drafts/cond2_rollout_remaining.md:7,12,75` still stand
  unscrubbed, same pattern as the `/usr/bin/time` texts
  (swarm17/18/20). Tighten (no new rule): absence-check
  globs are allowed only when labelled absent-at-check
  and never carry a RESULT; "log above" does not satisfy
  same-sentence naming. Keep rule (Brief item 6, cited
  not restated); owed fix is scrubbing
  cond2_rollout_remaining's three glob citations to exact
  logs. Measure next swarm: zero evidence-by-glob and
  zero "log above" RESULT quotes; cond2 sheet scrubbed
  or explicitly superseded.
- 2026-12-20 (swarm22, swarm21 measure): log-naming
  target missed — PARTIAL, not PASS. Swarm21 sheets:
  `drafts/t9_cond1_adjudication.md` (3 exact-log
  citations) and `drafts/t9_enlarged_gamma_plan.md` (1)
  are clean, zero globs, zero "log above" anywhere in
  the sample; but `drafts/status_2217.md` (71 exact)
  still carries one evidence glob at :965
  (`drafts/pari_20261219_*_selmer_fast*.log` backing the
  cond1=1/kerDim RESULT quote), and
  `drafts/estimate_rejudge3_20261220.md` cites every
  RESULT/PASS by bare basename only (:38-89, 0 full
  `drafts/...log` paths) — findable, but not the
  full-path form Brief item 6 requires, and ambiguous
  the day a same-named log lands elsewhere. The owed
  scrub also did not happen: `drafts/cond2_rollout_
  remaining.md:7,12,75` glob citations stand unchanged,
  neither scrubbed nor superseded. Keep rule; tighten
  enforcement, no new rule: integration greps new
  sheets for `drafts/[^ ]*\*` and for RESULT/PASS
  sentences whose only log cite lacks the `drafts/`
  prefix, and a hit blocks the sheet counting as
  landed evidence until fixed in place — three
  measure cycles of "scrub still owed" (swarm17/18/20
  `/usr/bin/time`, swarm21/22 globs) show owed-scrubs
  without a gate do not happen. Carryover sampled
  same turn: t10 prod landed clean
  (`drafts/halving_t10_prod_v6_n1340_20261220.log`:
  RESULT cond2=1 s=2 GRH=1 EXIT:0) but its START has
  no `pid=` and no Mem table and the tail prints no
  LMAX/delta+explanation line (diag Lmax=1271 in
  START only), so swarm13/11/17 wrapper halves FAIL/
  UNMEASURED again; t11 v3 START
  (`drafts/pari_20261220_t11_selmer_v3.log`, no RESULT
  yet at sample) likewise pid-less/Mem-less. STATUS.md
  still has no `as-of:` header (grep: none) while
  status_2217 + t10 prod RESULT landed — staleness
  FAIL persists. PATH rule PASS (still exactly one
  `FileNotFoundError: 'gap'` log, the swarm18 original).
  Measure next swarm: zero evidence globs and zero
  bare-basename RESULT cites in new sheets, cond2
  sheet scrubbed/superseded, and pid/Mem/LMAX-delta
  present in the next prod START/tail or the wrapper
  fix is staffed as its own slot, not re-owed.

- 2026-12-20 (swarm23, swarm22 measure): PARTIAL again.
  Log-naming: bridge/t11 sheets clean (8/16/15 exact
  `drafts/...log` cites, t11 pricing globs labelled
  absence checks), but `drafts/cond1_hazard_screen.md:11`
  still cites evidence by glob
  (`drafts/pari_20261219_t*_selmer_fast*.log`),
  `drafts/t14_export_queue.md:23` says "log above", and
  `drafts/cond2_rollout_remaining.md:7,12` globs stand
  unscrubbed a fourth cycle — swarm22's grep-gate was
  not applied at integration, so keep rule, gate still
  owed, no new rule. Wrapper: t11 diag START
  (`drafts/halving_t11_diag_v6_n2100_20261220.log`)
  carries Mem table (259Mi free — launched anyway,
  threshold unstated) but no `pid=`; toy/calib/v3
  STARTs pid-less/Mem-less; no prod yet so LMAX-delta
  UNMEASURED. STATUS still no `as-of:` header.
  PATH rule PASS (one gap log, swarm18 original).
- 2026-12-20 (swarm23): cond1-without-s is void, not
  merely unverified — `drafts/cond1_hazard_screen.md`
  (swarm22 9/10): seven curves have no full-basis
  cond1 measurement, their `cond1=1` RESULTs are the
  s=1 form asserting only sigma(d0)!=0; t9 is the
  observed flip (s=1 cond1=1 -> s=4 cond1=0,
  kerSigmaDim=1), and sigma_rank full predicts
  nothing about cond1. Yet status sheets long quoted
  "cond1=1 everywhere" off those lines, laundering
  void quotes into rollout order. Even a genuine
  pass can arrive void-shaped: t11 v3 RESULT
  (`drafts/pari_20261220_t11_selmer_v3.log`: kerDim=4
  cond1=1 EXIT:0) carries no `s=`; only its verifier
  (`drafts/t11_v3_verify.log`: sigmaCols=4 kerDim=4
  s=4, PASS) makes it quotable. Rule (promoted into
  Brief checklist item 3, tightens swarm10): cond1
  quoted without `s=kerDim` (+isoUsed) in the same
  sentence is void on sight — written "cond1
  unmeasured", never cond1=1, and staffs no
  halving/cond2/Coleman spend; RESULT+verifier
  quoted together when RESULT lacks `s=`. Measure:
  zero cond1 quotes without s=kerDim next swarm, and
  the seven s=1 curves listed unmeasured wherever
  cond1 status is summarised.

- 2026-12-20 (swarm24, swarm23 measure): cond1-void
  rule PASS on new sheets, carryovers FAIL. Sample
  (`drafts/t12_launch_audit.md`, `drafts/t15_export_queue.md`,
  `drafts/t9_paircheck_sheet.md`,
  `drafts/estimate_rejudge4_20261220.md`, STATUS.md:32-96):
  every quotable cond1 carries s=kerDim (t10 s=2, t11 s=4,
  t9 s=4 cond1=0, t9 paircheck s=4=kerDim), v1 s=1 quotes
  are labelled void/not-canonical in place (t12 audit:27-28
  "cond1 unmeasured", t15 queue:34-37), and unmeasured
  curves are named as such (estimate:171 t12/t14-t18;
  STATUS quotable-only list s-tagged). Zero void cond1
  laundered as cond1=1 in sample — keep rule (Brief
  item 3). Residue: STATUS still never enumerates the
  unmeasured set as a list (implied by quotable-only);
  next docs fold adds the explicit unmeasured line.
  Log-naming FAIL a fifth cycle: `drafts/t15_export_
  queue.md:24` "log above" in a new sheet, and
  `drafts/cond2_rollout_remaining.md:7,12` globs still
  unscrubbed/unsuperseded — swarm22 grep-gate still not
  run at integration. Wrapper FAIL: t12 v3 START
  (`drafts/pari_20261220_t12_selmer_v3.log`) has no
  `pid=` and no Mem table. STATUS still no `as-of:`
  header. PATH PASS (exactly one gap-fail log, swarm18
  original). Tighten (no new rule): the grep-gate and
  wrapper pid/Mem fix are now staffed slots with named
  owners in the next swarm brief, not re-owed prose —
  five cycles of owed-scrub without a gate is the
  measured failure mode. Measure next swarm: zero
  evidence globs / "log above" in new sheets, cond2
  sheet scrubbed or superseded, pid+Mem in next CAS
  START, STATUS `as-of:` present.
- 2026-12-20 (swarm25, swarm24 measure): cond1-void
  PASS, log-naming FAIL a sixth cycle, wrapper PARTIAL.
  Sample (swarm24 sheets `drafts/t11_diag_reprice.md`,
  `drafts/t16_export_queue.md`, `drafts/t17_export_queue.md`,
  `drafts/t9_d1_search_exec.md`, `drafts/status_2217.md`,
  STATUS.md/plan.md): quotable cond1 all s-tagged
  (t11 s=kerDim=4, t9 s=4 cond1=0, t12 s=7 in status
  headline), and t16:27-41 / t17:25-38 quote v1
  `cond1=1` only to label it not canonical (s=3 / s=5,
  kernel basis `<d0>` only, do-not-quote downstream) —
  zero void cond1 laundered; keep rule (Brief item 3).
  But those same two new sheets say "log above"
  (t16:27, t17:25), `drafts/cond2_rollout_remaining.md:
  7,12,75` globs stand unscrubbed/unsuperseded, and
  evidence globs persist in updated docs
  (`drafts/status_2217.md:1164`, plan.md:88,
  STATUS.md:250) — swarm22's grep-gate was again not
  run, so the failure is enforcement, not the rule.
  Wrapper: t11 diag N4200 START
  (`drafts/halving_t11_diag_v6_n4200_20261220.log`)
  carries the Mem table (211Mi free) but no `pid=`;
  t12 v3 START (`drafts/pari_20261220_t12_selmer_v3.log`)
  has neither pid nor Mem — Mem half improving on
  halving launches, pid 0/2. STATUS still no `as-of:`
  header and still no explicit cond1-unmeasured list
  (both grep: none) despite the ~02:30 PST state line.
  PATH PASS (exactly one gap-fail log, swarm18
  original). Rule (promoted into Brief checklist
  item 6, tightens swarm19/21/22/24, no new rule):
  the log-naming grep-gate is blocking, with the exact
  grep and the cond2_rollout_remaining non-citable-
  until-scrubbed clause (exact replacement prod logs
  named there) now in Brief item 6; the scrub itself
  is a named slot for that file's owner next swarm,
  not re-owed prose, and no brief cites that sheet
  for evidence/order meanwhile. Measure next swarm:
  gate grep run and reported at integration, zero
  hits in new sheets, cond2 sheet scrubbed (gate
  grep clean) or superseded, pid= in next CAS START,
  STATUS `as-of:` + unmeasured list present.

- 2026-12-20 (swarm26, swarm25 measure): gate worked
  where staffed, PARTIAL overall. Cond2 scrub PASS at
  last: `drafts/cond2_rollout_remaining.md` (swarm25
  10/10) is gate-grep CLEAN, exact prod logs named :6-10
  — first owed scrub to land in seven cycles, and only
  once it was a named slot under a blocking gate; keep
  gate, prune the now-stale non-citable clause (Brief
  item 6). But zero-hits FAIL: new swarm25 sheet
  `drafts/t18_export_queue.md:27` still says "log above"
  (its v1 cond1 correctly labelled void s=11 :22-41),
  and updated shared docs still hit — status_2217:1235,
  plan.md:95, STATUS.md:264 (same Selmer glob; status
  :1233-1234 also blanket "cond1=1" without s in a
  carried section), OBLIGATIONS.md:242 — integration
  evidently gated the cond2 sheet, not every updated
  file. Tighten (Brief item 6, no new rule): gate runs
  on shared docs too, carried-section hits scrubbed or
  labelled historical-exempt same line. Cond1-void PASS
  on new sheets (t12 pricing s=kerDim=7, estimate5
  t12 s=7, t18 void-labelled; t14 START even pre-labels
  "cond1 unmeasured s=6",
  `drafts/pari_20261220_t14_selmer_v3.log`). Wrapper
  FAIL: that t14 START (10:34:37Z, newest CAS) has no
  `pid=` and no Mem table; t11 diag N4200 Mem-only —
  pid 0/2 again, Mem 1/2. STATUS FAIL: still no
  `as-of:` header and no explicit cond1-unmeasured list
  (grep: none) at ~02:30 PST state line. PATH PASS
  (only gap-fail log is swarm18 original; other hits
  are spec/fix prose). Measure next swarm: gate grep
  reported for every updated file incl. shared docs
  with zero unlabelled hits, pid+Mem in next CAS START,
  STATUS `as-of:` + unmeasured list present — all three
  are staffed-slot items, not re-owed prose.
- 2026-12-20 (swarm27, swarm26 measure): new-sheet gate
  PASS first time, shared-doc/wrapper/STATUS FAIL again.
  Gate grep (Brief item 6) clean on all 8 new swarm26
  sheets (`drafts/t14_halving_diag_pricing.md`,
  `drafts/t11_conditioning_diagnosis.md`,
  `drafts/t12_diag_reprice2.md`,
  `drafts/halving_conditioning_survey.md`,
  `drafts/rollout_t9_t18.md`, `drafts/grh_delta_next.md`,
  `drafts/coleman_assembly_next.md`,
  `drafts/pronic_small_next.md`) and README.md — keep
  gate. But updated shared docs still hit unlabelled
  (historical-exempt/absent-at-check count 0 in each):
  STATUS.md:294,512,651, plan.md:106,
  OBLIGATIONS.md:262, `drafts/status_2217.md:1303`;
  integration gated new sheets, not the fold. Cond1-void
  PASS bar one: quotable cond1 s-tagged (t11 s=4, t12
  s=7, t14 gate s=kerDim=6; rollout table s column with
  t15-t18 v1 cond1 labelled s=1 void), except
  `drafts/grh_delta_next.md:58` t12 "v3 cond1=1" with
  no s in the row — void on sight per Brief item 3,
  fix in place at fold. Wrapper FAIL worsening: newest
  CAS STARTs t14 (`drafts/pari_20261220_t14_selmer_v3.log`,
  RESULT cond1=1, verifier `drafts/t14_v3_verify.log`
  sigmaCols=6=kerDim) and t15
  (`drafts/pari_20261220_t15_selmer_v3.log`, pre-labelled
  cond1 unmeasured s=5) both lack `pid=` and Mem table
  — pid 0/2, Mem 0/2 (was 0/2, 1/2). STATUS FAIL:
  still no `as-of:` header, no cond1-unmeasured list
  (grep: none), state line ~02:35 PST. PATH PASS (sole
  gap-fail log remains swarm18 original). Tighten (no
  new rule): brief prose has failed pid/Mem and the
  STATUS header for 3+ cycles, so both move into the
  artefact — the CAS wrapper template itself prints
  `pid=`+Mem in START (dry-run START line quoted in
  the launch report; a launch whose START lacks either
  is killed and relaunched, not annotated), and the
  docs-fold slot's first edit is the STATUS `as-of:` +
  unmeasured-list header, gate grep over every file it
  touches pasted in its report. Measure next swarm:
  pid+Mem in next CAS START (2/2), STATUS header
  present, zero unlabelled gate hits in files the fold
  touched, grh_delta:58 s-tagged.

- 2026-12-20 (swarm28, swarm27 measure): artefact-move
  worked where it landed — wrapper and STATUS header
  PASS first time; shared-doc gate and grh_delta FAIL
  unchanged. Wrapper: newest CAS START t16
  (`drafts/pari_20261220_t16_selmer_v3.log`:
  `pid=426628` + Mem table, 352Mi free) is the first
  pid+Mem START after five pid-less cycles; keep
  template rule. Residue: no required-free threshold
  stated or checked against that 352Mi, so Mem is
  logged, not gated — START line also prints
  `reqFree=<Mi> memGate=PASS|FAIL`, else the swarm11
  defer-below-threshold half stays unmeasured. t15
  (launched pre-tighten, pid/Mem-less START) landed
  RESULT cond1=1 with no `s=` in the RESULT line
  (`drafts/pari_20261220_t15_selmer_v3.log:168`);
  quotable only paired with verifier
  `drafts/t15_v3_verify.log` (sigmaCols=5=kerDim s=5,
  VERIFY_EXIT:0), GRH-conditional — Brief item 3
  handling PASS. STATUS header PASS as implemented:
  `As of 2026-12-20 ~02:41 PST` + explicit cond1-
  unmeasured list (t15/t16/t17/t18) at STATUS.md:8-13,
  ending the swarm9-27 header absence; but it is
  already stale on its face ~7 min later — t15
  RESULT+verifier landed 02:48 PST and t15 still sits
  on the unmeasured list, and the header names no
  newest RESULT log reflected. Header made staleness
  measurable; the fold (t15 off the list, s=5 paired
  quote, newest-log name in header) is owed same turn,
  not a new sheet. Gate: new swarm27 sheets clean
  4/4 (`drafts/halving_verify_fix_spec.md`,
  `drafts/t15_halving_diag_pricing.md`,
  `drafts/coleman_t11_t12_next.md`,
  `drafts/estimate_rejudge6_20261220.md`) and README;
  shared docs still 6 unlabelled hits, count
  unchanged (STATUS.md:321,539,678, plan.md:113,
  OBLIGATIONS.md:285, `drafts/status_2217.md:1359`;
  historical-exempt/absent-at-check labels 0 in each)
  — fold still not gated. `drafts/grh_delta_next.md:58`
  t12 "v3 cond1=1" still carries no s: FAIL, one-line
  fix still unowned. Cond1-void PASS on new sheets
  (t11 s=4, t12 s=7, t14 s=6, t15 gate s=kerDim=5;
  v1 cond1 labelled not canonical). PATH PASS (sole
  gap-fail log remains swarm18 original). Tighten
  (no new rule): same artefact-move as wrapper/header
  — docs-fold slot's report pastes the gate grep
  output for every file it touched (zero hits or
  same-line historical-exempt), and the grh_delta:58
  s-tag is a named one-line slot in that fold, not
  re-owed prose. Measure next swarm: pid+Mem+memGate
  in next CAS START, STATUS header naming newest log
  with t15 folded, zero unlabelled gate hits in
  fold-touched files, grh_delta:58 s-tagged.
- 2026-12-20 (swarm29, swarm28 measure): pid+Mem and
  t15 fold PASS; memGate, header completeness, gate,
  grh_delta FAIL — PARTIAL. Wrapper: next CAS START
  t17 (`drafts/pari_20261220_t17_selmer_v3.log`:
  `pid=599891` + Mem table, 876Mi free, cond1
  unmeasured s=5 pre-labelled) repeats t16's pid+Mem,
  so the template half holds 2/2; but `reqFree`/
  `memGate` appear nowhere outside this file's
  prescription (grep: agents.md only) — Mem still
  logged, not gated, threshold half UNMEASURED a
  second cycle. STATUS fold PASS in substance:
  header `As of 2026-12-20 ~02:48 PST`, t15 off the
  unmeasured list (now t16/t17/t18), paired quote at
  STATUS.md:101-110 (s=5=kerDim, RESULT
  `drafts/pari_20261220_t15_selmer_v3.log` + verifier
  `drafts/t15_v3_verify.log` sigmaCols=5). Two header
  defects: it names no newest RESULT log reflected,
  and its own sentence quotes "t15 v3 full-basis
  cond1=1" with no s=5 (STATUS.md:8-9) — void-shaped
  shorthand per Brief item 3 in the one line every
  reader sees first, s-tagged only below. Already
  stale again: t16 RESULT+EXIT:0 landed
  (`drafts/pari_20261220_t16_selmer_v3.log`, cond1=1
  no s in RESULT, isoUsed=2) with verifier PASS
  (`drafts/t16_v3_verify.log`: sigmaCols=3=kerDim
  s=3, VERIFY_EXIT:0, GRH-conditional), yet t16 sits
  on the header unmeasured list — header lags exactly
  one RESULT per cycle. Gate: new swarm28 sheets
  clean (`drafts/estimate_rejudge7_20261220.md`
  s-tagged cond1, `drafts/bridge_patch_staged_exec.md`,
  `drafts/t16_halving_diag_pricing.md:33-34` absence
  globs labelled "existed at check", v1 cond1
  void-labelled :50-51) and OBLIGATIONS.md/README.md
  now gate-clean; but fold-touched shared docs still
  carry unlabelled evidence globs (STATUS.md:336,554,
  693, plan.md:120, `drafts/status_2217.md:1415`;
  inventory globs STATUS.md:600,811; historical-
  exempt labels 0) — gate output still not pasted by
  the fold. `drafts/grh_delta_next.md:58` t12 "v3
  cond1=1" still s-less: FAIL, third cycle. PATH
  PASS (sole gap-fail log remains
  `drafts/coleman_t8_p3_export_20261220_gap_path_fail.log`,
  swarm18 original). Tighten (no new rule): memGate
  goes into the wrapper template itself (named owner,
  dry-run START quoted), not launch prose; the fold
  slot bumps the STATUS header in the same edit as
  any RESULT fold — s=kerDim in the header sentence
  and newest log named, or the RESULT does not count
  as folded; evidence globs scrubbed to exact logs
  and inventory globs labelled historical-exempt in
  that same fold, gate grep pasted. grh_delta:58
  s-tag rides that fold; if it survives a fourth
  cycle the sheet is marked non-citable for cond1
  (the cond2 clause that finally worked, swarm26).
  Measure next swarm: pid+Mem+memGate in next CAS
  START, STATUS header with t16 folded (s=3 paired
  quote) + newest log named, zero unlabelled
  evidence globs in fold-touched files, grh_delta:58
  s-tagged or sheet non-citable-labelled.

- 2026-12-20 (swarm30, swarm29 measure): wrapper
  pid+Mem PASS second cycle, memGate/STATUS-fold/
  shared-doc gate/grh_delta FAIL unchanged (the
  swarm29 entry below landed concurrently and agrees;
  main agent merges/reorders at integration). Wrapper: newest CAS START t17
  (`drafts/pari_20261220_t17_selmer_v3.log`:
  `pid=599891` + Mem table, 876Mi free, pre-labelled
  cond1 unmeasured s=5) repeats t16's pid+Mem START —
  template rule keep. But neither START prints
  `reqFree=`/`memGate=` (grep: none in t16/t17 logs),
  so free memory is still logged, not gated against a
  stated threshold; swarm11 defer half unmeasured a
  second cycle. STATUS fold PARTIAL: header now
  `As of 2026-12-20 ~02:48 PST` with t15 folded
  (cond1=1 s=5, GRH) and unmeasured list t16/t17/t18
  (STATUS.md:8-13), but header still names no newest
  RESULT log reflected, and it is stale on its face
  again — t16 RESULT (`drafts/pari_20261220_t16_
  selmer_v3.log:223` cond1=1, no `s=` in RESULT,
  isoUsed=2) + verifier (`drafts/t16_v3_verify.log`:
  sigmaCols=3=kerDim s=3, PASS, GRH-conditional,
  kerDimUpper=5) landed after 02:48 while t16 still
  sits on the unmeasured list; status sheet headline
  (`drafts/status_2217.md:1`, 03:02 PST) likewise
  says t16 unverified/unfolded, no claim — correct
  caution, owed fold is t16 off the list with the
  s=3 paired quote + isoUsed=2, newest-log name in
  header. Cond1-void PASS on new sheets: status
  headline s-tags t15 s=5/t14 s=6/t11 s=4/t12 s=7 and
  makes no t16 claim; estimate7 and t16 pricing
  s-tag or void-label every cond1. Gate: new sheets
  clean 3/3 (`drafts/t16_halving_diag_pricing.md`,
  `drafts/bridge_patch_staged_exec.md`,
  `drafts/estimate_rejudge7_20261220.md`) and README;
  shared docs still 6 unlabelled hits, count
  unchanged a third cycle (STATUS.md:336,554,693,
  plan.md:120, OBLIGATIONS.md:314,
  `drafts/status_2217.md:1466`; historical-exempt/
  absent-at-check labels 0 in each) — fold still not
  gated, and line numbers shifting without count
  dropping is the signature. `drafts/grh_delta_
  next.md:58` t12 "v3 cond1=1" still no s: FAIL,
  third cycle unowned. PATH PASS (sole gap-fail log
  remains `drafts/coleman_t8_p3_export_20261220_gap_
  path_fail.log`, swarm18 original). Tighten (no new
  rule): the three recurring FAILs (memGate, gate
  grep in fold, grh_delta:58) plus the t16 fold are
  named slots with the artefact pasted in-report —
  START line showing reqFree/memGate, gate-grep
  output per touched file, s-tagged grh_delta row —
  because prose re-owing has now failed 3 cycles on
  each. Measure next swarm: reqFree+memGate in next
  CAS START, STATUS header naming newest log with
  t16 folded, zero unlabelled gate hits in
  fold-touched files, grh_delta:58 s-tagged.
- 2026-12-20 (swarm31, swarm30 measure): 4/10 agents
  timed out with no write at all (plan, t18 pricing,
  v7 regression, iso Route A) — 40% of the swarm
  produced no artefact to integrate, resume, or even
  price the remainder from; and the t17 CAS died with
  its parent agent, then its retry died EXIT:127
  (`gp` not on PATH) before computing. Both are
  recurrences, not new failure modes: detached
  main-agent CAS ownership is swarm9/10, exact gp
  `~/miniforge3/envs/sage/bin/gp` (never bare PATH
  `gp`, wrapper hardcodes/asserts it, START echoes it)
  is Brief item 5 / swarm5/6/10 — brief text alone
  again did not enforce either. Rule (smallest fix,
  tightens those, no new ownership/gp rule): (1)
  write-early briefs — every swarm brief's first
  instruction is to create/append the owned file's
  skeleton (headline, scope, section TODOs) before
  any reading/grepping/computing, then update it
  incrementally as findings land, so a timeout leaves
  a partial citable artefact and integration re-queues
  only the missing sections, never the whole scope;
  a no-write timeout is a brief defect, reported as
  such. (2) The fix lives in the artefact, not the
  brief: CAS wrapper template defaults to the absolute
  gp path above, `test -x`-asserts and echoes it in
  START, and preflight greps the wrapper for bare
  `gp` and fails the launch if found (swarm10
  preflight, now applied to retries too); CAS runs
  detached under the main agent, so parent death
  cannot kill it (swarm9). Measure next swarm:
  0/10 no-write timeouts (partial skeleton counts as
  written), zero EXIT:127 wrapper deaths, next CAS
  START shows the exact gp path.

- 2026-12-20 (swarm32, swarm31 measure): write-early
  PASS, gp-absolute PASS. Write-early: 0 no-write
  timeouts this swarm (was 4/10 swarm31), and all four
  swarm31 no-write scopes now have landed artefacts —
  `drafts/iso_routeA_t16t17_plan.md`,
  `drafts/t11_v7_diag_pricing.md`,
  `drafts/v7_regression_plan.md`,
  `drafts/t18_halving_diag_pricing.md` (all 11:09Z) —
  so a timeout now leaves a partial citable file to
  resume from, not a blank scope. Keep; promoted into
  Brief checklist item 0 so it is brief law, not log
  history. Gp-absolute: t17 retry1 died EXIT:127 bare
  `gp` (`drafts/pari_20261220_t17_selmer_v3_retry.log`);
  retry2 START echoes
  `gp=/home/hatch/miniforge3/envs/sage/bin/gp`
  + `pid=603551 reqFree=300Mi memGate=PASS_if_avail_
  ge_300Mi` and landed RESULT+EXIT:0 (kerDim=5,
  cond1=1 quotable only paired s=5=kerDim + verifier,
  isoUsed=2, GRH-conditional;
  `drafts/pari_20261220_t17_selmer_v3_retry2.log`);
  t18 START likewise echoes the absolute gp path +
  `reqFree=300Mi` (`drafts/pari_20261220_t18_selmer_
  v3.log`, cond1 unmeasured s=11 pre-labelled) — zero
  EXIT:127 wrapper deaths since the artefact fix.
  Residue, not gp: t18 START has no `pid=` and
  `memGate=check_free_below` is not a PASS/FAIL gate
  verdict, so pid/memGate (swarm28-30) stay PARTIAL
  even as gp-absolute passes; next wrapper START
  carries pid + memGate=PASS|FAIL or it is killed and
  relaunched (swarm27 rule). Measure next swarm:
  0/10 no-write timeouts again, zero EXIT:127, next
  CAS START absolute gp + pid + memGate verdict.

- 2026-12-20 (swarm33, swarm32 measure): gp-absolute
  PASS, pid PASS on v7 STARTs, memGate verdict FAIL,
  write-early UNMEASURED for swarm33 (in progress).
  EXIT:127: zero new since the artefact fix — the only
  EXIT:127 logs are pre-fix (t17 retry1 11:07Z,
  `drafts/pari_20261220_t17_selmer_v3_retry.log`; C19
  toy 09:31Z, `drafts/stoll_q_c19_toy_20261220.log`).
  STARTs since swarm32: t18 (`drafts/pari_20261220_
  t18_selmer_v3.log`) absolute gp + `reqFree=300Mi`
  but no `pid=` and `memGate=check_free_below` (not a
  verdict); the four v7 STARTs 11:41-11:42Z
  (`drafts/halving_v7_selftest_20261220.log`,
  `drafts/halving_t6_toy_v7_20261220.log`,
  `drafts/halving_t6_calib_v7_20261220.log`,
  `drafts/halving_t6_prod_v7_n610_20261220.log`) all
  absolute gp + `pid=` + Mem table, `reqFree=` on
  2/4, `memGate=PASS|FAIL` verdict on 0/4 — available
  ~1.9-2.1Gi vs reqFree 300Mi would pass, but the
  wrapper still does not print the verdict, so the
  swarm11 defer half stays ungated a further cycle;
  fix is in the wrapper template, not launch prose
  (swarm29/30, still unowned). Write-early partial
  evidence only: swarm33 skeletons landed early
  (`drafts/cond2_queue_after_t18.md`,
  `drafts/t18_halving_diag_update.md`, both 11:42Z
  TODO/verdict-to-fill), but 0/10 no-write is scored
  at integration, not claimed here. t18 landed
  RESULT+EXIT:0 cond1=1 quotable only paired s=11=
  kerDim + verifier (`drafts/t18_v3_verify.log`:
  sigmaCols=11, VERIFY_EXIT:0), isoUsed=0,
  GRH-conditional — Brief item 3 handling PASS.
- 2026-12-20 (swarm33): v7 tree mode was untested —
  every gate passed a mode that cannot hit the bug,
  then the first real tree run died at its first
  halve node. Evidence at pinned driver sha256
  `93922266...a74816`: gate 1 self-test 17/17
  RESULT+EXIT:0 (`drafts/halving_v7_selftest_
  20261220.log`, `gp=not-run synthetic_oracles=
  labelled`), t6 toy RESULT pass=1 s=3 EXIT:0
  (`drafts/halving_t6_toy_v7_20261220.log`), t6
  calib RESULT calib=1 s=3 EXIT:0
  (`drafts/halving_t6_calib_v7_20261220.log`), then
  t6 prod-N tree regression N=610 EXIT:4
  (`drafts/halving_t6_prod_v7_n610_20261220.log`):
  FAIL stage=halve rep=4 depth=0, `halve_fn must
  return (half, HalfCert), got un-unpackable result
  (cannot unpack non-iterable Mumford object)`.
  Root cause at that hash: the production `run_tree`
  call sites passed `halve` (Mumford-only wrapper;
  its own docstring says tree/production uses
  `halve_certified`) where `run_tree` requires the
  `(half, HalfCert)` tuple. Self-tests never caught
  it because they fed `run_tree` a synthetic_halve
  returning `(P4, real_cert)` and tested
  `halve_certified` only in isolation; toy/calib
  never reach a tree halve node. The synthetic label
  was in the log all along — the failure was reading
  mode-scoped PASSes as driver-ready (extends the
  swarm14 dry-run / swarm15 negative-case rules:
  positive synthetic cases do not measure production
  wiring). Rule (promoted into Brief checklist
  item 6): driver gates are mode-scoped and named
  as such (self-test/toy/calib PASS, never "v7
  passes"); the self-test exercises the exact
  callable the CLI tree path passes (synthetic
  substitutes allowed for the pairing oracle, never
  for the function under test), and the cheapest
  real tree-mode smoke reaching >=1 halve+verify
  NODE (diag/low N, one rep if the driver allows)
  is a gate before any prod-N regression slot. Any
  driver edit invalidates prior gate logs: the file
  already changed during this swarm (sha256
  `b96ab52f...` at 11:43Z vs pinned `93922266...`),
  so gate 1 + toy/calib + tree smoke all rerun at
  the new pinned hash before the t6 N=610 slot is
  re-queued; v6 rows remain the only quotable cond2
  rows meanwhile. Measure next swarm: all v7 gate
  logs carry one identical driver sha256, tree
  smoke RESULT/EXIT with halve+verify NODE lines
  logged before any prod-N log at that hash, zero
  prod-N slots staffed on self-test/toy/calib alone,
  memGate verdict in the next CAS START.

- 2026-12-20 (swarm34, swarm33 measure): memGate
  verdict PASS (finally), mode-scoped gate PARTIAL.
  memGate: t8 START 11:44:16Z and t10 START
  11:45:25Z both carry absolute gp + `pid=` +
  `reqFree=300Mi memGate=PASS` + Mem table
  (`drafts/halving_t8_prod_v7_n1280_20261220.log`,
  `drafts/halving_t10_prod_v7_n1340_20261220.log`;
  avail 1.4Gi/1.2Gi) — first PASS/FAIL verdicts
  after swarm28-33 FAIL/PARTIAL; keep rule, the
  wrapper template now prints it. Residue: the
  immediately preceding t6 retry START 11:43:42Z
  (`drafts/halving_t6_prod_v7_n610_retry_
  20261220.log`) still has pid+Mem but no
  reqFree/memGate, so the fix landed mid-sequence,
  not at its head. Gate sequence: self-test-fix
  17/17 RESULT+EXIT:0 11:43:19Z with halve+verify
  NODEs (`drafts/halving_v7_selftest_fix_
  20261220.log`, synthetic_oracles=labelled) but
  no driver sha256 line in that log; t6 prod-N
  retry launched 23s later with no distinct real
  tree-smoke log, driver sha256 `5aacec3d...`
  (same in t8/t10 STARTs) — prod succeeded
  (RESULT t=6 s=3=kerDim cond2=1 EXIT:0; t8
  likewise s=3 cond2=1 EXIT:0; t10 in flight, no
  RESULT at sample), but success does not
  retroactively satisfy the swarm33 gate: identical
  hash across gate+prod logs UNMEASURED (self-test
  log hashless), tree-smoke-before-prod FAIL as
  logged. Tighten (no new rule): gate logs print
  driver sha256 in START like prod logs do, and
  the tree smoke is its own named log or the prod
  launch is recorded as gate-skipped with reason —
  never silently absorbed by a green RESULT.
  Write-early swarm33: UNMEASURED here (scored at
  integration). Measure next swarm: memGate
  verdict on every CAS START (target all, was
  2/3 this sequence), gate+prod logs one identical
  sha256, named tree-smoke log before next prod-N
  at any new hash.

- 2026-12-20 (swarm35, swarm34 measure): memGate
  PASS 5/5 new STARTs, gate-sha/tree-smoke still
  FAIL, verifier-ok FAIL 0/4 (known mismatch).
  memGate: every START after the swarm34 sample
  carries absolute gp + `pid=` + `reqFree=300Mi
  memGate=PASS` — t10 prod 11:45:25Z
  (`drafts/halving_t10_prod_v7_n1340_20261220.log`,
  RESULT s=2=kerDim cond2=1 EXIT:0, GRH) and t11
  toy/calib/diag 11:47:46-56Z
  (`drafts/halving_t11_toy_v7_20261220.log`,
  `drafts/halving_t11_calib_v7_20261220.log`,
  `drafts/halving_t11_diag_v7_n4200_20261220.log`,
  diag RESULT s=4 cond2=1 EXIT:0, GRH, diag-not-
  prod); with t8 that is 5/5 since the template
  fix, t6 retry the sole pre-fix residue. Keep.
  Gate-sha: prod/diag logs t8/t10/t11 all pin
  driver sha256 `5aacec3d...a7f9` (line 5), but
  the self-test-fix gate log still has no sha256
  and no named tree-smoke log exists (glob: none)
  — swarm34's tighten is unimplemented, so
  identical gate+prod hash remains UNMEASURED and
  tree-smoke-before-prod FAIL as logged, however
  green t6/t8/t10 prod RESULTs are. Verifier:
  all four v7 exports fail the Q-verifier
  (`drafts/stoll_q_t6_v7_verify.log`,
  `drafts/stoll_q_t8_v7_verify.log`,
  `drafts/stoll_q_t10_v7_verify.log`,
  `drafts/stoll_q_t11_diag_v7_verify.log`: each
  30 FAIL `non-root node not doubling-verified`,
  RESULT cond2=1 consistent=0 ok=0,
  VERIFY_EXIT:1) — the known field mismatch (v7
  exports `doubling_verified=false` by cert
  design, old verifier requires doubling-verified
  nodes; fix spec `drafts/halving_verify_fix_
  spec.md`), not a cond2 failure, but per the
  swarm3/7 verifier rules no v7 cond2 row is
  quotable as verified until the fixed verifier
  PASSes into a saved log; RESULT cond2=1 +
  EXIT:0 alone stays unverified. Tighten (no new
  rule): the verifier fix lands with its own
  negative cases (swarm15) and reruns on the four
  existing exports — no exporter/prod rerun — and
  gate logs print driver sha256 in START.
  Measure next swarm: memGate 100% again, gate
  log sha256 = prod sha256, named tree-smoke log
  before next prod-N at any new hash, verifier
  ok=1 VERIFY_EXIT:0 logs for t6/t8/t10/t11 or
  explicit still-FAIL with cause.

- 2026-12-20 (swarm36, swarm35 measure): verifier
  PASS 4/4, memGate verdict present 3/3 but correct
  2/3, gate-sha/tree-smoke still FAIL as logged.
  Verifier: swarm35's tighten worked — fixed
  verifier reran on the four existing exports, no
  exporter/prod rerun, all ok=1 VERIFY_EXIT:0
  (`drafts/stoll_q_t6_v7_verify2.log` s=3,
  `drafts/stoll_q_t8_v7_verify2.log` s=3,
  `drafts/stoll_q_t10_v7_verify2.log` s=2,
  `drafts/stoll_q_t11_diag_v7_verify2.log` s=4;
  each RESULT cond2=1 consistent=1, export sha256
  in log), with negative cases in
  `drafts/stoll_q_verifier_selftest_v7_verify2.log`
  (38 PASS incl. v7 residual/method/flag/trust-floor
  refusals, RESULT self_test=PASS EXIT:0) — v7
  cond2 rows t6/t8/t10 prod + t11 diag are now
  quotable as verified (GRH, s=kerDim each);
  STATUS top fold (as-of 03:56 PST, "verifier
  BLOCKED") is superseded by these 11:59Z logs and
  owes a same-turn refold. Residue: t8/t10 verify2
  logs lack the CMD line t6/t11 carry, and none
  pins the verifier's own sha256 — provenance is
  citable but not uniform. memGate: t12 toy/calib/
  diag STARTs 11:59:32-48Z all carry absolute gp +
  `pid=` + `reqFree=300Mi memGate=PASS` + driver
  sha256 `5aacec3d...a7f9` (same as t8/t10/t11
  prod/diag), BUT the diag START Mem table shows
  available 277Mi < reqFree 300Mi under a PASS
  verdict (toy 338Mi, calib 390Mi genuinely pass)
  — the verdict is printed, not computed from the
  table it prints, so swarm11's defer half is
  still not actually gated. Tighten (no new rule):
  wrapper computes memGate from the same available
  figure it logs (`memGate=PASS avail=<n>Mi` iff
  avail>=reqFree, else FAIL + defer, never launch);
  a PASS contradicted by its own Mem table is a
  failed gate, and integration spot-checks the
  arithmetic, not just the token. Gate-sha/tree-
  smoke: unchanged FAIL — self-test-fix gate log
  still hashless, no named tree-smoke log exists,
  even though t12 diag (tree, N=5700, in flight at
  sample, no RESULT yet) launched at the prod
  hash after same-hash toy/calib; functional
  evidence keeps accumulating, formal gate does
  not. Either log the smoke or record gate-skipped
  with reason (swarm34), not a third cycle of
  silent absorption. Measure next swarm: verifier
  logs uniform (CMD + export sha + verifier sha),
  memGate PASS arithmetically consistent with its
  Mem table on every START, STATUS refolded past
  the verify2 logs, gate log sha256 = prod sha256
  or explicit gate-skipped record.

- 2026-12-20 (swarm37, swarm36 measure): STATUS
  refold PASS, memGate arithmetic PASS on retry only,
  verifier-uniform FAIL, gate-sha/tree-smoke FAIL.
  STATUS top fold (as-of ~04:00 PST) now reflects the
  verify2 ok=1 logs and supersedes "verifier BLOCKED"
  — swarm36's refold owed is paid (but see t12 death
  below: its "t12 diag RUNNING" line is already stale
  re the original pid). memGate: original t12 diag
  START 11:59:48Z (`drafts/halving_t12_diag_v7_n5700_
  20261220.log`) still the swarm36 counterexample
  (`reqFree=300Mi memGate=PASS`, Mem available 277Mi);
  retry1 START 12:07:55Z (`drafts/halving_t12_diag_
  v7_n5700_retry1_20261220.log`) is the first
  avail-computed verdict: `avail=339Mi memGate=PASS`
  (339>=300, Mem table 341Mi) — tighten works where
  applied, one launch late. Verifier-uniform: unchanged
  FAIL — CMD line 2/4 verify2 logs (t6/t11 only),
  verifier sha256 0/4. Gate-sha/tree-smoke: unchanged
  FAIL — self-test-fix gate log still hashless, no
  named tree-smoke log, no gate-skipped record; third
  cycle silent absorption (swarm34/35/36). Keep all
  four measures; the two FAILs are now wrapper/log-
  template edits, not prose re-owing.
- 2026-12-20 (swarm37): heavy CAS died at parent run
  end despite the detached rule (swarm9/10/13/31) —
  t12 diag v7 N5700 pid=857206 START 11:59:48Z, last
  write 12:06:38Z, no RESULT, no EXIT, process absent
  12:07Z, `cause=parent_run_end_or_unknown` (retry1
  log PRIOR_ATTEMPT line above); ~7 min of depth-1
  tree work lost, STATUS left claiming RUNNING.
  "Detached" as brief prose / backgrounded exec did
  not survive parent teardown: the job was still in
  the parent's session/process group, and no trap
  wrote EXIT either. Retry1 fixes both halves in the
  artefact: launched `setsid` + avail-computed
  memGate (above), PRIOR_ATTEMPT line naming prior
  pid/log/cause (swarm10 rerun rule, PASS) — but its
  START does not print `sid=`, so detachment is again
  asserted, not evidenced in the log. Rule (smallest
  fix, promoted into Brief checklist item 6):
  heavy CAS launches via `setsid` with stdin
  `/dev/null` and output to its log; START prints
  `pid=` + `sid=` with sid=pid proving the new
  session, and `avail=<n>Mi` with memGate computed
  from it; a START lacking `sid=pid` is killed and
  relaunched setsid before computing. Backgrounded
  (`&`/exec-background) alone never counts as
  detached again. Measure next swarm: every heavy
  CAS START shows sid=pid + avail-computed memGate,
  zero CAS deaths at parent run end, STATUS t12 line
  refolded to retry1 pid, verifier CMD+sha uniform
  4/4, gate sha = prod sha or gate-skipped recorded.
- 2026-12-20 (swarm38, swarm37 measure): detached-CAS
  rule FAIL, 2/2 — heavy CAS died at parent run end
  both times despite the swarm37 `setsid` fix, so
  `sid=pid` detachment does not survive parent
  teardown on this harness and the swarm37 rule is
  superseded, not tightened a third time (extends
  swarm9/10/13/31/37: every prose/backgrounding
  variant of "detached" has now died at parent end).
  The other swarm37 measures (STATUS t12 refold to
  retry1 pid, verifier CMD+sha uniform 4/4, gate
  sha = prod sha or gate-skipped) are UNMEASURED
  from this brief — no evidence supplied, they carry
  over per the swarm12 rule, not pass. Rule
  (smallest fix, promoted into Brief checklist
  item 6, contradictory detached/`setsid` rule
  pruned there): heavy CAS is main-held in-run —
  main agent launches it in its own cron run and
  that run stays open until EXIT + RESULT/failure
  is in the log; no ending, handing off, or
  spawn-and-close around a live CAS job, and no
  `setsid`/`nohup`/`&` survival claim in any brief.
  A job whose priced cap cannot fit a held run is
  split/checkpointed or deferred before launch.
  START `pid=` + avail-computed `memGate` +
  heartbeat and trap-written EXIT are kept (they
  diagnose death; they never prevented it).
  Measure next swarm: zero heavy CAS launched
  detached, every heavy CAS EXIT observed by the
  same main run that launched it (log EXIT before
  run end), zero CAS deaths at parent run end;
  plus the carried swarm37 measures above.

- 2026-12-20 (swarm39, swarm38 measure): main-held
  in-run PASS against parent-end death, FAIL against
  runtime restart — the swarm38 rule is necessary, not
  sufficient, and is kept with a checkpointing rule
  added, not replaced. Evidence: t12 diag v7 N5700
  retry2 launched explicitly IN-RUN main-held
  12:11:32Z (`drafts/halving_t12_diag_v7_n5700_retry2_20261220.log`
  START, naming attempt1 pid857206 / retry1 pid858373
  detached parent-end deaths), ran ~17 min past where
  detached attempts died, then was killed by a runtime
  restart ~12:29Z (last write 12:28:53Z, no RESULT, no
  EXIT; retry3 START records `retry2 IN-RUN killed by
  runtime restart ~12:29Z mid-stability-tree depth1
  no_RESULT_no_EXIT, first tree depth4
  loss_max_seen1896 partial-not-Lmax`). The held run
  died with the runtime, so no trap wrote EXIT and
  ~17 min of tree work was lost as resumable state:
  retry3 (START 12:29:53Z IN-RUN main-held,
  `drafts/halving_t12_diag_v7_n5700_retry3_20261220.log`,
  in flight at sample, no RESULT/EXIT yet) restarts
  from calibration/depth 0, re-deriving nodes retry2
  had already flushed. Flushed NODE lines salvaged
  evidence (pairing vecs, per-node loss, partial
  loss_max_seen=1896 labelled partial-not-Lmax, never
  Lmax) but not state: halves/certs were not
  serialised in a form resume consumes, so evidence
  and resumability are different artefacts. Retry3's
  START naming the kill cause + what changed is the
  swarm10 rerun rule PASS; what did not change is
  checkpointing, so a second restart loses the tree
  again. Carried swarm37 measures: STATUS t12 refold
  PASS (STATUS.md:9,38-80 now supersedes the retry2
  IN-RUN line, records retry3, no cond2 row/export);
  verifier CMD+sha uniform still FAIL (CMD 2/4
  verify2 logs t6/t11 only, sha256 0/4, unchanged
  since swarm36); gate sha = prod sha / gate-skipped
  still FAIL (self-test-fix gate log hashless, no
  named tree-smoke log, no gate-skipped record —
  fourth cycle). Rule (checkpointing candidate,
  promoted into Brief checklist item 6): heavy CAS
  priced over ~5 min either checkpoints resumable
  state to a named `drafts/<job>.ckpt.json`
  (atomic tmp+rename after each completed
  rep/depth/node batch; driver sha256, input sha256,
  N, `s=kerDim`, completed node keys, pairing
  vectors / half-cert data resume consumes, partial
  loss maxima labelled partial-not-Lmax) with a
  resume mode asserting sha/N/`s=kerDim` match and
  skipping completed nodes, never mixing across N or
  driver hash; or, if the driver cannot checkpoint,
  is split before launch into chunks each priced
  under ~5 min with its own RESULT/EXIT log for an
  aggregator. Main-held in-run stays mandatory
  (detached remains pruned, swarm38); checkpoint/
  chunk bounds restart loss to one batch/chunk.
  Measure next swarm: retry3 outcome (RESULT/EXIT
  observed by its launching run or named kill cause),
  next heavy CAS over ~5 min shows a checkpoint file
  advancing during the run or chunk logs each with
  RESULT/EXIT, zero full-tree restarts from depth 0
  after a kill, verifier CMD+sha 4/4, gate sha or
  gate-skipped recorded.

- 2026-12-20 (swarm40, swarm39 measure): swarm39 landed
  9/10 with the plan.md slot blocked, and main-held
  retry3 then succeeded — main-held PASS, checkpoint
  rule still unapplied, plan fold still owed. Swarm39
  9/10: STATUS/README/OBLIGATIONS folds landed
  (mtimes 12:31Z; STATUS as-of ~04:30 PST swarm39)
  but plan.md did not (mtime 12:12Z, header still
  swarm38 ~04:11 PST fold), so the Documentation
  rule's update-all-relevant-md same turn failed for
  exactly the blocked slot and plan now lags two
  material landings (verifier ok=1, t12 retry3 below)
  while STATUS/status sheet carry them — a blocked
  shared-doc slot is not absorbed by the other nine
  landing. Retry3 (`drafts/halving_t12_diag_v7_n5700_
  retry3_20261220.log`): START 12:29:53Z IN-RUN
  main-held, RESULT t=12 s=7 cond2=1 depth=4 |Y|=4
  N=5700/5710 stable=1 constancy=mod4 calib=1 GRH=1
  isoUsed=0, EXIT:0, export written; verifier
  (`drafts/stoll_q_t12_diag_v7_n5700_retry3_verify.log`,
  12:49:54Z) ok=1 consistent=1 VERIFY_EXIT:0 with
  CMD + verifier sha256 + export sha256 all present
  — the uniform verifier template swarm36/37/39
  measured FAIL on the verify2 logs is now
  demonstrated on a new log (old 4 logs still
  non-uniform; rerun-into-log remains the cheap fix,
  not re-owed as prose). So swarm38 main-held is
  measured working end-to-end (EXIT+RESULT+verifier
  observed, no parent-end death) when no runtime
  restart intervenes, and swarm39's retry3-outcome
  measure PASSes; diag-not-prod/GRH labels unchanged,
  Lmax=1896 now completed-tree, prod Np=1970 priced
  not run. But retry3 ran ~20 min (>~5 min) with no
  checkpoint file (absent-at-check in drafts/;
  START also lacks `pid=`/`avail=`/`memGate` tokens, Mem
  table only) — success by no-restart luck, not
  compliance with swarm39's checkpoint/chunk rule;
  `drafts/stoll_checkpoint_design.md` (swarm40) is
  design-only, driver unedited, so the next >~5 min
  CAS is still held-and-hope until implementation
  lands. Do not let a green retry3 retire the
  checkpoint rule: restart loss was measured
  (retry2), one unrestarted success does not refute
  it. Gate-sha/tree-smoke: still FAIL, fifth cycle
  (no named tree-smoke log, no gate-skipped record
  supplied). Rule (smallest fix, tightens
  Documentation + swarm39 checkpoint measures, no
  new rule): a blocked shared-doc slot is named in
  the integration report with the file's stale as-of
  and is the first slot of the next swarm (main-held
  if the block was contention), never silently
  carried while sibling docs advance; and the next
  heavy CAS priced >~5 min does not launch until
  checkpoint implementation (per
  `drafts/stoll_checkpoint_design.md`) or chunking
  is in the driver, with START carrying `pid=` +
  `avail=` + computed `memGate` — retry3's shape is
  grandfathered evidence, not the template. Measure
  next swarm: plan.md header >= swarm40 state
  (retry3 + verifier) or blocked-cause named again,
  checkpoint file advancing during next >~5 min CAS
  or chunk RESULT/EXIT logs, START pid/avail/memGate
  tokens present, verifier CMD+sha uniform incl.
  verify2 reruns or explicit waiver, gate sha or
  gate-skipped recorded.

- 2026-12-20 (swarm41, swarm40 measure): swarm40's
  plan-first-slot rule PASSed — plan.md header is
  ~04:50 PST swarm40 fold (retry3+verifier), STATUS
  as-of ~04:50 PST swarm40 2/10 — but both predate
  t12 prod, so that fold is already stale for prod
  (fold-or-list owed again, not a swarm40 failure).
  Main order-flip L1->t12prod: recorded in the prod
  START token itself
  (`drafts/halving_t12_prod_v7_n1970_20261220.log`
  12:54:32Z: `order-flip=L1-deferred-one-slot-
  generator-patch-not-cheap`, pid=4438 avail=464Mi
  memGate=PASS, driver/gp/Selmer shas present) —
  swarm40 START-token measure PASS, and the flip
  reason travelled with the run instead of living
  only in chat; L1 deferral cost is unmeasured
  (no L1 slot yet, pin-drift risk from
  `drafts/next_serial_slot_order.md` still open).
  Prod RESULT t=12 s=7 cond2=1 depth=4 |Y|=4
  N=1970/1980 stable=1 GRH=1 isoUsed=0 EXIT:0,
  verifier ok=1 consistent=1 VERIFY_EXIT:0 with
  CMD+shas (`drafts/stoll_q_t12_prod_v7_verify_
  20261220.log` 12:59:38Z) — verifier-template
  measure PASS on new log. Checkpoint/chunk:
  UNMEASURED, not PASS — no checkpoint file named
  in prod log/queue; ~5 min START-to-verifier does
  not prove the >~5 min rule was inapplicable or
  complied with. Gate-sha/tree-smoke: still no
  named tree-smoke log or gate-skipped record in
  the prod artefacts (sixth cycle, carried).
  Loss-gate friction (the real defect): prod
  per-depth {0:115,1:873,2:1460,3:1869,4:1889}
  vs diag {0:116,1:875,2:1464,3:1876,4:1896},
  Lmax delta -7, every depth a benign decrease,
  Y_equal=True, cert_min=100 >= T=56, verifier
  ok=1 — passes Brief item 6 tolerance
  (1889 <= 1896+15) outright. But swarm40's own
  queue sheet `drafts/t12_prod_queue_exact.md`
  §3.2 gated on exact per-depth loss equality
  ("any change = precision story broken"),
  regressing swarm17/Brief-6 law despite two
  precedents already in this log (C19 -2, t5 -3,
  both benign decreases). Cost: clean prod claim
  held pending swarm41 reconciliation, t14 launch
  blocked on it (main NOTE 13:00Z in prod log) —
  a full reconciliation slot bought by a gate the
  rulebook had already pruned. Rule (smallest fix,
  promoted into Brief checklist item 6, tightens
  swarm17, no new gate): prod queue sheets
  pre-register loss tolerance + expected direction
  before launch (margin 15, benign-decrease sign,
  precedent deltas cited); an exact-equality loss
  clause is a queue defect caught at queue review
  and fixed before launch, never honoured as a
  post-run hold when precedent shows N-dependent
  shifts. Post-run, only delta > margin, below-T
  node, or shape/Y change holds the claim.
  Measure next swarm: zero prod queues with
  exact-equality loss clauses, zero claims held on
  benign in-margin deltas, t12 claim wording +
  STATUS/plan prod fold landed or listed unfolded,
  L1 slot run or deferral re-priced, checkpoint
  evidence or <=~5 min pricing shown for next
  heavy CAS, gate sha or gate-skipped recorded.

- 2026-12-20 (swarm42, swarm41 measure + t14 prod
  attempt1 parent-run death): swarm41 loss-tolerance
  rule PASSed at first use — t14 prod START
  (`drafts/halving_t14_prod_v7_n2510_20261220.log`
  13:52:46Z) pre-registers
  `loss-gate=benign-tolerance-Lmax_prod<=Lmax_diag+15-
  minprec>=64-Yequal`, no exact-equality clause, no
  claim held on a benign delta; t12 wording+STATUS
  fold PASS (STATUS as-of ~05:56 PST swarm42 2/10:
  t12 prod claim ALLOWED, GRH-conditional), but
  plan.md still carries swarm41 HELD wording —
  plan fold PARTIAL/owed. L1 slot: no run or
  re-priced deferral evidenced (carried, pin-drift
  risk open). Checkpoint/<=~5min pricing: FAIL —
  no `drafts/*.ckpt.json` at check, t14 prod cap1800
  with no checkpoint/chunk or <=~5min pricing shown.
  Gate-sha/tree-smoke: FAIL, seventh cycle (no gate
  sha or gate-skipped record in t14 prod logs).
  Friction (the defect): t14 prod attempt1 was
  labelled `IN-RUN main-held` yet died with its
  parent run — log stopped 13:53:20Z (~34s in) mid
  depth0 rep4 halve, no RESULT/export/EXIT, no
  process at 13:54Z check (main NOTE 13:56Z in same
  log); START also lacks `pid=` (avail/memGate
  present), so liveness was not checkable from the
  log. The `main-held` label did not hold it: the
  launching run ended (or restarted) around a live
  job, exactly what Brief item 6 already forbade in
  prose — enforcement, not wording, was missing.
  Retry1 relaunched 13:56:41Z same N2510/caps
  (`drafts/halving_t14_prod_v7_n2510_retry1_
  20261220.log`, caps not extended, diag retry1
  cond2=1 EXIT:0 verifier ok=1 stands, prod claim
  none until retry1 lands). Rule (smallest fix,
  promoted into Brief checklist item 6, tightens
  swarm38/39 main-held, no new mechanism): main-held
  CAS must be held to EXIT in the same run — never
  launch near run end (priced wall must fit the
  remaining run with margin; otherwise defer the
  launch whole to the next run), and before ending
  any run verify process-live + log-growing or
  EXIT+RESULT/failure already in the log; START
  carries `pid=` so that check is mechanical.
  Measure next swarm: retry1 EXIT+RESULT observed
  by its launching run or named kill cause, zero
  main-held CAS launched without run-fit margin,
  zero runs ended with live-unverified CAS, START
  pid= present, plan.md t12-ALLOWED/t14 fold landed,
  L1 run or deferral re-priced, checkpoint or
  <=~5min pricing for next heavy CAS, gate sha or
  gate-skipped recorded.

- 2026-12-20 (swarm43, swarm42 measure): held-to-EXIT
  rule PASS at first use — t14 prod retry1 was held
  to EXIT by its launching run (681s wall) with the
  verifier run in that same run, so no parent-run
  death (attempt1's failure mode, swarm42), no
  live-unverified job at run end, and no unverified
  RESULT left for the next swarm to inherit or
  re-derive. Keep the rule as promoted in Brief
  checklist item 6. One success does not retire the
  carried measures: 681s is >~5 min, so checkpoint/
  chunk compliance is still not evidenced by a held
  success (swarm39/40: restart loss is the measured
  risk, an unrestarted run does not refute it);
  plan.md t12-ALLOWED/t14 fold, L1 run-or-repriced
  deferral, START `pid=` on retry1, and gate-sha/
  gate-skipped are UNMEASURED from this brief — no
  evidence supplied, they carry over per swarm12,
  not pass. Rule (smallest fix, promoted into Brief
  checklist item 6, extends held-to-EXIT, no new
  mechanism): held-to-verifier — run-fit pricing
  for a main-held launch includes verifier time,
  and the launching run ends/quotes certified only
  after the verifier PASS/FAIL log lands in that
  same run, or a named verifier deferral is logged;
  retry1's shape (EXIT + verifier, same run) is the
  template, EXIT alone is not completion. Measure
  next swarm: zero main-held CAS ending at EXIT
  with verifier owed unlisted, zero certified quotes
  whose verifier log postdates the launching run
  without a named deferral, plus carried plan fold,
  L1, START `pid=`, checkpoint-or-<=~5min pricing,
  gate sha or gate-skipped.

- 2026-12-20 (swarm44, swarm43 measure + norm-audit
  ref split): held-to-verifier PASS/no counterexample —
  no swarm43 main-held CAS ended at EXIT with verifier
  owed unlisted, no certified quote postdates its
  verifier (t14 retry1 EXIT+Q-verifier same run remains
  the template); plan fold PASS (plan.md now carries
  t12 benign-reconciled + t14 retry1 landed Lmax=2425,
  queue t15→L1→t11). Carried FAILs unchanged: START
  `pid=` absent on t14 retry1 and again on t15 toy
  START 14:11:34Z (also no avail/memGate, reqFree only);
  no `drafts/*.ckpt.json` and t15 diag cap1800 (>~5 min)
  queued unchunked; gate sha/gate-skipped still
  unrecorded; L1 ordered after t15, not run. Friction
  (the defect): t15 norm-audit discharge lives in
  OBLIGATIONS row 48 (`:730`, corrected normTest
  `drafts/t15_selmer_fast_v3.gp:706`, isoUsed=0) but
  `drafts/t15_diag_queue_exact.md` §0/§2 says the
  landing discharge is recorded nowhere and §3 aborts
  on unset `NORM_AUDIT_REF`; `drafts/t15_v3_verify.log`
  (PASS, VERIFY_EXIT:0) carries no discharge line. Two
  sources disagreed on "discharged", so main had to
  compose the launch ref from row-48 prose into the
  toy START header — grep-fragile, and exactly the
  abort-or-invent fork the queue sheet flagged in its
  friction footer. Rule (smallest fix, promoted into
  Brief checklist item 6, no new mechanism): single
  `LANDING-DISCHARGE` line in the export verify log
  (format there), cited verbatim by queue sheets;
  prose-row discharge alone is not a launch ref.
  Measure next swarm: t15 line recorded (dated, not
  backdated) or star re-labelled owed, zero queue
  aborts/composed refs on stars, every star quote
  cites its LANDING-DISCHARGE line, t15 chain held
  toy→calib→diag→verify in one run, plus carried
  START `pid=`/avail, checkpoint-or-chunk, gate sha
  or gate-skipped, L1 run-or-repriced.

- 2026-12-20 (swarm45, swarm44 measure + t15 restart
  death + EXIT:4 saturation): swarm44 measures FAIL
  across the board — no `LANDING-DISCHARGE` line in
  `drafts/t15_v3_verify.log` (PASS/VERIFY_EXIT:0 only)
  and the composed OBLIGATIONS-row48 ref was reused
  verbatim in every t15 START header incl. retry1,
  exactly the abort-or-invent fork swarm44 banned;
  START `pid=`/`avail=`/`memGate` absent on all six
  t15 logs (reqFree + Mem table only); no
  `drafts/*.ckpt.json`; gate sha/gate-skipped still
  unrecorded; L1 still not run. Runtime-restart death
  recurred as swarm39 predicted: t15 diag attempt1
  (`drafts/halving_t15_diag_v7_n3460_20261220.log`,
  START 14:12:55Z IN-RUN main-held, cap1800 unchunked,
  no checkpoint) died mid-depth0 rep8 halve, no
  RESULT/EXIT; retry chain (START 14:15:32Z) named the
  cause in its START token (swarm10 PASS) but re-ran
  toy+calib (~80s) whose EXIT:0 logs already existed,
  then diag retry1 from depth 0 — restart loss was
  the whole chain, not one chunk, because the
  swarm39/40 checkpoint-or-chunk rule is still
  unimplemented in the driver. Held-to-verifier is
  moot here (no RESULT to verify); do not score it
  PASS on a dead run. EXIT:4 saturation: diag retry1
  (`drafts/halving_t15_diag_v7_n3460_retry1_20261220.log`)
  failed rep32 depth1 halve, min_abs_prec=-564 < T=68,
  loss_from_N=4024 >= N-T=3392 — saturated, Lmax
  censored, partial losses (2717 at the failing node)
  are not Lmax. Friction: the driver FAIL text itself
  prescribes `N += 40, max 2 reruns`, contradicting
  Brief item 6 / swarm15 saturated-jump law at the
  exact moment of decision; following the log's own
  advice would burn two rungs (3500/3540) still under
  the censored loss. Rule (smallest fix, promoted into
  Brief checklist item 6, tightens swarm15, no new
  mechanism): saturated EXIT:4 voids driver-text
  repricing; queue pre-registers next N >=
  ceil10(3/2*N_failed) (=5190 for t15) or worst-rep
  probe before launch. Checkpoint/LANDING/pid rules
  are kept unchanged — they were violated, not
  refuted; no new wording for them. Measure next
  swarm: t15 next rung is N>=5190 or worst-rep probe
  (never 3500), zero driver-text repricing quoted as
  authority, LANDING-DISCHARGE line recorded or star
  re-labelled owed before any t15 relaunch, START
  pid/avail/memGate present, checkpoint advancing or
  chunk RESULT/EXIT logs on the >~5min rung, gate sha
  or gate-skipped, L1 run-or-repriced.

- 2026-12-20 (swarm46, swarm45 measure): swarm45 landed
  10/10 files, no no-write slot — explicitly numbered
  2 STATUS top fold, 7 `drafts/t15_exit4_fork.md`,
  8 `drafts/cond2_rows_landed_v5.md`,
  9 `drafts/estimate_rejudge19_20261220.md` (~82%/~55%
  judgement), 10 `drafts/cas_wallclock_ledger.md` §7;
  remaining five are the 14:24–14:25Z shared-doc folds
  (status_2217/plan/README/OBLIGATIONS/agents.md swarm45
  entry), inferred by mtime+content because those files
  record no slot number — landing audit should not need
  inference. Swarm45's own EXIT:4 rule PASS: fork sheet
  prices N>=5190/worst-reps/structural, no 3500/driver
  `N+=40` quoted as authority, cap call left to Jason,
  and shows N=5190/cap1800 doubly marginal (wall
  ~1750–2400s, success <50% judgement). Carried FAILs
  unchanged, no new CAS to score them on: no
  LANDING-DISCHARGE line, no `drafts/*.ckpt.json`, no
  START `pid=` in t15 logs, gate sha/gate-skipped and
  L1 still unrecorded/not run — kept, not reworded.
  Friction themes: (1) racing fold-ins — plan.md:291/
  :2128 and OBLIGATIONS.md:671 still call the landed
  fork sheet DRAFT/in-progress/unpriced, status/plan
  still carry pre-rejudge19 estimate, status sheet
  says docs fold both applied and still owed; write-
  early skeletons are being cited as state and never
  refreshed. (2) Absence archaeology — no GATES/END
  tail on EXIT:4/dead t15 logs, so cond2-v5/ledger
  proved not-landed and walls by absence greps and
  START→mtime forensics; death-retry also re-paid
  landed toy/calib (~81s of 681.1s burned). (3)
  Unpriced adverse branch — rejudge18 priced only the
  t15 success token though the queue sheet named the
  saturated scenario; fork analogues likewise had to
  be rebuilt. Rule (smallest fix, promoted into
  Documentation rule above, no new mechanism):
  same-swarm sibling-state claims are as-of-fold and
  integration-swept before the next swarm launches.
  Themes (2)/(3) get no new wording this cycle — their
  fixes (GATES/END tail, prior toy/calib gate credit,
  queue-taxonomy pricing) are recorded in the swarm45
  footers for the driver/queue/estimate slots that own
  them. Measure next swarm: zero unlabelled stale
  sibling-state claims in touched shared docs, every
  slot file carries its swarm N/10 in title/header,
  plus carried LANDING/pid/checkpoint/gate/L1 and
  t15 fork decision recorded before any relaunch.

- 2026-12-20 (swarm47, swarm46 measure + L1 execution):
  swarm46 landed 10/10 files, no no-write slot (per
  integration brief; write-early rule keeps passing).
  Its other measures are UNMEASURED from this slot's
  evidence, not passed: zero-unlabelled-stale-sibling-
  state and slot-number-in-header were not re-grepped
  here, and carried LANDING-DISCHARGE / START `pid=` /
  checkpoint / gate-sha / t15-fork-decision remain
  unrecorded in this log — they carry over, never
  silently expire as kept (swarm12 rule). One carried
  item did move: L1 finally executed, but its first
  6a attempt died EXIT:127 because bare `lean` is not
  on PATH on this machine (`~/.elan/bin/lean` exists,
  PATH has no elan entry — verified this slot), so
  the slot was spent on a rerun before any checking
  happened; the rerun's outcome is not quoted here
  and no L1 result is claimed from this entry. This
  is the bare-`gp` / `/usr/bin/time` wrapper trap
  (Brief item 5, swarm5/6/16) recurring on the Lean
  binary, which item 5 named only for CAS wrappers.
  Rule (smallest fix, promoted into Brief item 5
  above, no new mechanism): Lean/lake join the
  never-bare list — pin `PATH=$HOME/.elan/bin:$PATH`
  or the exact path, `test -x` before launch, echo
  resolved path in the check log header. Measure
  next swarm: zero EXIT:127 Lean launches, every
  check log header shows the resolved lean path,
  plus carried sibling-state/LANDING/pid/checkpoint/
  gate/t15-fork measures above.

- 2026-12-20 (swarm48, swarm47 measure + t11 main-held
  PASS): swarm47 Lean-path measure PARTIAL — newest
  check logs (`drafts/check_20261220_cond2_bridge_
  t5c19.log` 14:36:08Z, axioms twin) are EXIT:0 with
  no EXIT:127, so the never-bare fix held in effect,
  but neither header shows the resolved
  `~/.elan/bin/lean` path (version banner only), so
  compliance is inferred, not evidenced — the exact
  absence-archaeology swarm46 flagged. t11 main-held
  PASS, template-grade: START 14:38:24Z
  (`drafts/halving_t11_prod_v7_n4030_20261220.log`)
  carries exact gp path, `pid=4798 avail=1843Mi
  memGate=PASS`, cap, benign loss-gate pre-registered
  (swarm41 rule), queue+price refs — first START in
  this log scoring pid/avail/memGate PASS after
  swarm42-45 FAILs; held to EXIT:0 + verifier in the
  same run (`drafts/stoll_q_t11_prod_v7_verify_
  20261220.log`: s=4 rankSigma=4 cond2=1 ok=1
  VERIFY_EXIT:0, CMD+shas; RESULT s=4 cond2=1
  GRH=1 isoUsed=0, Lmax=3957 cert_min=90>=T=52,
  Y_equal=True). Keep held-to-EXIT/verifier and the
  t11 START token set as the copy-verbatim template.
  Carried FAILs unchanged, not refuted by t11: no
  `drafts/*.ckpt.json` though t11 wall ~7 min >~5 min
  cap1800 unchunked (restart loss still whole-tree);
  gate sha/gate-skipped unrecorded; LANDING-DISCHARGE
  still absent from `drafts/t15_v3_verify.log`;
  sibling-state/slot-header and t15-fork measures
  UNMEASURED from this slot (swarm12: carry, not pass).
  Rule (smallest fix, promoted into Brief item 5
  above, no new mechanism): integration greps the
  newest check log for the resolved-path token;
  EXIT:0 + version-only header = header FAIL, fix
  wrapper next slot, never rerun the proof for it.
  Measure next swarm: every new check log header
  carries resolved lean path, zero EXIT:127, next
  heavy CAS START matches t11 token set verbatim,
  plus carried checkpoint/gate/LANDING/sibling/t15.

- 2026-12-20 (swarm49, swarm48 measure + bridge54
  mutation col-choice): swarm48 Lean-header measure PASS —
  bridge54 check log
  (`drafts/check_20261220_cond2_bridge_t12t14.log`,
  2026-12-20T14:47:57Z) and axioms twin both carry
  `lean_path: /home/hatch/.elan/bin/lean`, EXIT:0, 36s, no
  EXIT:127; header compliance now evidenced, not inferred,
  so the swarm48 grep rule is kept as-is. No new heavy CAS
  START in this slot's evidence, so the t11-token-set measure
  is UNMEASURED (not passed); carried checkpoint/gate-sha/
  LANDING-DISCHARGE/sibling-state/t15-fork likewise carry
  (swarm12). Bridge54 landed: 54 thm, sha `c4ce0180…`,
  axioms 40 none/14 propext, GRH-conditional, neither t12
  nor t14 closed (status_2217 swarm49 head). Mutation
  friction: t12 col4 flip EXIT:1 + t14 qSet append EXIT:1
  (binding), but col1 flip EXIT:0 non-binding — queue sheet
  (`drafts/bridge_t12t14_queue_exact.md` §5) said only "flip
  a `sigmaCols12` bit", and col choice decides bindingness:
  `d0Coords` for t12 is `[false,false,false,true,false,
  true,false]` (`h2_stoll_cond2_bridge.lean:954`), so col4
  is selected and its flip breaks `sigmaD0_t12_eq`, while
  col1 is unselected and its flip can leave ker/sigmaD0/
  cond2 all true of the mutated data. A bare "mutations
  EXIT:1" quote would overclaim coverage. Rule (smallest
  fix, promoted into Lean check rule above, no new
  mechanism): mutation controls pre-register exact datum +
  expected failing theorem + why binding (selected column),
  and are quoted per-mutation binding/non-binding; EXIT:0
  mutation = rechoose, not failure/coverage. Measure next
  swarm: every mutation in queue sheets/logs names its
  column/selector and expected failure, zero bare mutation
  counts, plus carried CAS-token/checkpoint/gate/LANDING/
  sibling/t15 measures.

- 2026-12-20 (swarm50 6/10, swarm49 measure): mutation
  pre-registration measure FAIL on its first test — the
  very next queue sheet, swarm49 9/10
  `drafts/bridge_t10t11_queue_exact.md:240`, still says
  bare "flip a `sigmaCols10` bit ⇒ `ker_sigma_t10_trivial`
  or `sigmaD0_t10_eq` fails": no column, no `d0Coords`
  selector, and an either/or expected failure, i.e.
  exactly the wording that produced the non-binding
  col1 EXIT:0. (Sheet and rule landed same swarm, so
  this is non-application, not refutation; rule kept
  as-is.) Per-mutation quoting PASS where applied:
  status_2217 head + `drafts/estimate_rejudge22_
  20261220.md:68-85` quote t12 col4 / t14 qSet EXIT:1
  binding, col1 EXIT:0 non-binding, bare "mutations
  EXIT:1" explicitly refused. But mutation evidence is
  status-recorded only — no `drafts/*mutation*` log
  exists (rejudge22:84), one rung below check/axiom
  logs, so bindingness rests on prose. Friction: a
  rule promoted into agents.md does not retro-edit the
  queue sheet written in parallel in the same swarm;
  integration must grep live queue sheets, not just
  new ones. Rule (smallest fix, tightens swarm49, no
  new mechanism): before a serialized Lean slot runs,
  integration greps its queue sheet for bare mutation
  wording (`flip a .* bit`, `mutations EXIT`) and
  main fills column/selector/expected theorem in the
  check log header pre-run; mutation EXITs are logged
  to a `drafts/*mutation*.log`, not status prose only.
  Carried measures unchanged/UNMEASURED, not passed
  (swarm12): no new heavy CAS START in this slot's
  evidence (t11 token set unmeasured), no
  `drafts/*.ckpt.json`, no LANDING-DISCHARGE line,
  gate-sha/gate-skipped, sibling-state and t15-fork
  decision still unrecorded here. Measure next swarm:
  t10/t11 queue/log names selected column + single
  expected failing theorem before any mutation runs,
  mutation log file exists, zero bare mutation counts
  in touched sheets, plus carried CAS-token/
  checkpoint/gate/LANDING/sibling/t15 measures.

- 2026-12-20 (swarm51 6/10, swarm50 measure): mutation
  pre-registration PASS on first application of the
  swarm50 mechanism — check log header
  (`drafts/check_20261220_cond2_bridge_t10t11.log`,
  EXIT:0 35s, resolved lean_path) carries
  `mutations_pre_registered: t10 sigmaCols10 col1 flip
  (selected, d0Coords=[1,1]) expect sigmaD0_t10_eq fail;
  t11 qSet11 append sigmaCols11 col1 expect cond2_t11
  fail`, and mutation log now exists
  (`drafts/check_20261220_cond2_t10t11_mutations.log`:
  both MUT_EXIT 1, decide-fail) — bridge68 landed,
  finite-layer only, GRH-conditional, closes no curve
  (STATUS swarm51 fold). Literal zero-bare FAIL: queue
  sheet `drafts/bridge_t10t11_queue_exact.md:240` still
  says bare "flip a `sigmaCols10` bit" and STATUS:16
  headlines "mutations EXIT:1 as pre-registered"
  (per-mutation detail follows at :24-27, so not a bare
  count alone, but the headline is quotable bare).
  Mutation log itself names datum+exit but no expected
  theorem, binding label, or file sha — bindingness
  still assembled from header+STATUS prose. Rule
  (smallest fix, tightens swarm49/50, no new mechanism):
  mutation log opens by copying the pre-registration
  line verbatim and each MUT_EXIT line ends
  `binding=<theorem>`; at fold-in the queue sheet's
  mutation line is marked superseded by the check-log
  header ref (historical-exempt thereafter, as the
  log-naming gate), and STATUS headlines quote
  per-mutation or not at all. Carried: t15 moved —
  decision brief landed (`drafts/t15_decision_brief.md`,
  swarm50 4/10, options A/A'/B/C/D priced) but Jason
  fork decision still unrecorded, so no relaunch;
  C13 verifier logs landed 15:00Z
  (`drafts/stoll_q_c13_verify_20261220.log`: s=2
  rankSigma=2 cond2=1 ok=1 VERIFY_EXIT:0, shas,
  GRH-conditional) but that is a cheap verifier, not a
  heavy-CAS START, so t11-token measure stays
  UNMEASURED; no `drafts/*.ckpt.json`, no
  LANDING-DISCHARGE line, gate-sha/gate-skipped and
  sibling-state sweep still unrecorded (swarm12:
  carry, not pass). Friction: racing siblings —
  swarm51 estimate slot priced bridge68 by scenario
  ("if bridge68 is what its name suggests",
  `drafts/estimate_rejudge23_20261220.md`) while the
  check/axioms/mutation logs it needed had already
  landed; briefs for estimate/status slots must cite
  the newest check log path, not just the artefact
  name (swarm3 brief-cites-newest-log, applied to
  check logs). Measure next swarm: mutation log
  template above on next mutation run, zero bare
  mutation wording in live (non-superseded) sheets,
  estimate sheets cite newest check log, plus carried
  CAS-token/checkpoint/gate/LANDING/sibling measures
  and t15 fork decision recorded before any relaunch.

- 2026-12-20 (swarm52 6/10, swarm51 measure + phi sweep):
  mutation pre-registration template UNMEASURED — no new
  mutation run since swarm51 (only
  `drafts/check_20261220_cond2_t10t11_mutations.log`
  exists), so the verbatim-copy + `binding=<theorem>`
  template is carried, not passed (swarm12). Literal
  zero-bare still FAIL, unchanged: queue sheet
  `drafts/bridge_t10t11_queue_exact.md:240` bare "flip a
  `sigmaCols10` bit" and STATUS.md:16 headline "mutations
  EXIT:1 as pre-registered" — neither superseded/per-
  mutation at fold-in as swarm51 required; integration
  owes both edits (not this slot's scope), rule kept
  as-is. Precomputed-shadow-then-code-lookup PASS on
  first application: `drafts/t8_basis_code_audit.md`
  decided raw c=19980 vs shadows 49707/11880 by lookup
  against `t8_exact_lift.md` §5 precomputed residues, one
  read-only slot, no re-export/hand-patch; keep the order
  for every basis/convention audit (enumerate shadows
  first, then read code; fourth residue = STOP, never
  fit), and `basis_factor_applied_to` export field stays
  owed at next exporter touch so double-folding is
  unrepresentable, not audit-caught. Phi loader pinning
  PASS on outcome: 11 production fields (C13/C19/t9-t18
  less t13, `drafts/delta_unit_legendre_*_20261220.log`)
  all rank=t, dunit_hi=0, EXIT:0, provenance asserts
  before rows, honest slack = thr-kerDimUpper quoted
  (t16 8 not nominal 10, t17 7 not 9, C19 9), schema
  drift absorbed per field (C19 no fu/clgp, t9 clgp=2,
  t15 dens {1,2,3,6}) — unit half only, GRH_class=open
  in every RESULT, no GRH label moves. Friction: pinning
  was paid as duplication — 13 `elif` loaders, script now
  1353 lines, ~35 near-identical assert lines per field
  generated from the very export they check (drift
  detection vs future edits, not independent provenance),
  and script sha changes per field added, so "the phi
  script" is unversioned across logs (each log's header
  sha is the only pin). Rule (smallest fix): one PINNED
  table {field: file,t,index,fieldDisc,S_fin,thr,kerDim,
  kerDimUpper,honest_slack,fu/clgp-or-absent,ngens,dens}
  + one generic loader; adding a field is one table row,
  never a new code branch, and table values are checked
  against the queue sheet (independent source) where it
  states them, not only against the export. Measure next
  phi touch: loader branches collapse to generic +
  calibration specials, one field rerun reproduces its
  RESULT rows byte-identical, plus carried mutation-
  template/zero-bare, CAS-token/checkpoint/gate/LANDING/
  sibling measures and t15 fork decision.

- 2026-12-20 (swarm53 6/10, swarm52 measure): phi
  PINNED-table rule UNMEASURED — no phi touch since
  swarm52 wrote it: `drafts/delta_unit_legendre.py`
  still 1353 lines, 13 `elif self.name` loaders, no
  PINNED table, newest phi logs still the swarm52
  sweep itself. Carried, not passed (swarm12); measure
  at next phi touch exactly as swarm52 stated
  (generic loader + calibration specials, one field
  rerun RESULT rows byte-identical). Ceiling quote
  forms PASS where applied: status_2217 swarm52
  headline and STATUS.md:41-42 both carry the ceiling
  in the headline sentence itself ("δ_unit^hi=0 on
  every GRH-conditional curve, δ_class still open,
  GRH labels unchanged" / "closes no curve"), and
  STATUS:68-70 restates route+δ_class+slack-same-
  sentence as the rule; t8 likewise never bare
  ("audit PASS … promotion still owed, not
  true-Ann/closed" in both headlines). No bare
  "δ=0/GRH removed/t8 promoted" found in the live
  top folds. Header-gate fold PASS first application:
  C13 gates folded via generator only, header-only
  diff, 68 thm unchanged, bridge sha f2709ae3…84f4,
  --check PASS, serialized Lean EXIT:0 34s
  (`drafts/check_20261220_cond2_bridge_c13gate.log`),
  axioms EXIT:0 50 none/18 propext/0 other, gate 1
  split C13-discharged/C7-open and gate 2 adjudicated
  with [269] debt surviving in the header text itself,
  mutations explicitly not re-owed (bodies
  byte-identical) — i.e. a discharged gate is recorded
  by rewriting its header text with the surviving
  ceilings, never by deleting the gate. Friction:
  racing siblings again — status_2217 title already
  carries the swarm53 bridge-gate landing while its
  body still opens "Updated in place 07:06 PST
  (swarm52)" and "fold-in for swarm13–52 still owed",
  so title and body disagree inside one file until
  integration; a reader quoting the body understates,
  quoting the title alone misses ceilings below.
  Rule (smallest fix): a status fold updates title,
  updated-in-place line, and fold-owed line in the
  same edit, and integration greps the touched file
  for the previous swarm number before quoting it.
  Carried UNMEASURED, not passed: mutation template/
  zero-bare (no new mutation run; bridge_t10t11 queue
  sheet:240 and STATUS headline still as swarm52
  recorded), CAS-token/checkpoint/gate/LANDING/
  sibling measures, t15 fork decision (brief landed,
  Jason decision unrecorded, no relaunch). Measure
  next swarm: PINNED table at next phi touch,
  ceiling-in-headline on next landing, header-gate
  rewrite-with-ceilings on next gate discharge,
  title/body swarm-number agreement in touched
  status files, plus carried measures above.

- 2026-12-20 (swarm55 6/10, swarm54 measure + GP
  friction): header-gate rewrite-with-ceilings PASS
  second application — C7 half discharged the same way
  as C13 (generator only, header-only diff, 68 thm,
  bridge sha f9bfe6b5…0d38, Lean EXIT:0, axioms
  50/18/0), gate text rewritten with validation-only /
  vacuity-route ceilings, not deleted; rule kept.
  Mutation pre-registration PASS first non-Lean
  application: C7 M1–M4 pre-registered in
  `c7_verifier_next.md` with binding=<field> labels
  (sigmaMatrix/sigmaD0/testLabels/selmerSha256), all
  EXIT:1, quoted per-mutation in
  `stoll_q_c7_mutations_20261220.log`, Y-flip correctly
  excluded as non-binding at s=1; Lean verbatim-copy
  template itself still UNMEASURED (no new Lean
  mutation run), literal zero-bare carried. Title/body
  swarm-number agreement PASS at swarm53 fold
  (status_2217 title, updated-in-place, fold-owed all
  swarm53); swarm54/55 landings not yet folded there,
  measure again at that fold. Phi PINNED-table still
  UNMEASURED (no phi touch), ceiling-in-headline
  carried. GP script friction (C13 Slot V,
  `c13_sgen_valuations.gp`): five attempts for a 15ms
  computation — pathfail EXIT:127 bare `gp` not on
  PATH; attempt1 EXIT:124, `strsearch` is not a GP
  function, error skipped the file and gp then hung on
  stdin burning the full 300s cap; retry1 string slice
  `sha[1][1..64]` incorrect type t_STR; retry2
  `strleft` also not a GP function; retry3 fix missed
  on spacing; retry4 PASS rankV=32 kerVdim=13
  permBlock=1 unitValsZero=1. Retries 1–3 also exited
  EXIT:0 with no RESULT — missing-RESULT=failure rule
  is what kept them from reading as passes. Rule
  (smallest fix): every gp invocation in a brief/log
  header is verbatim
  `timeout N ~/miniforge3/envs/sage/bin/gp -q <script>
  < /dev/null` (exact path, stdin closed so a script
  error exits instead of hanging to cap), and GP string
  asserts use only `externstr("... | cut -c1-64")`
  whole-string equality — no `strsearch`/`strleft`/
  string slicing, which do not exist in GP; new .gp
  scripts grep an existing working .gp for every
  non-arithmetic function name before first run.
  Measure next gp slot: first attempt reaches RESULT
  or a stage FAIL, no EXIT:127/124 plumbing deaths.
  Carried UNMEASURED: phi PINNED, Lean mutation
  template/zero-bare, CAS-token/checkpoint/gate/
  LANDING/sibling, t15 fork decision. Friction
  footer: trouble was five plumbing deaths masking a
  trivial computation and EXIT:0-without-RESULT
  retries; rule above; expected effect first-attempt
  RESULT/stage-FAIL and cap spent on mathematics,
  not on stdin.

- 2026-12-20 (swarm56 9/10, swarm55 measure): GP
  invocation rule PASS at script-writing stage,
  UNMEASURED at run stage — `c13_slot_gs.gp` header
  run commands are verbatim exact-path
  `timeout 600 ~/miniforge3/envs/sage/bin/gp -q …
  </dev/null` for both modes, sha asserts via
  `externstr("sha256sum … | cut -c1-64")` whole-string
  equality, and `strsearch`/`strleft` occur only in a
  comment naming the ban; but the script has not run
  (C7-control fill-ins block both modes by design),
  so first-attempt RESULT/stage-FAIL is still the
  measure, at the control run. Ceiling-in-headline
  PASS again: swarm55 status title carries "δ_class
  still unbounded" and "GS bounds stay conditional
  on unproved 2-tower finiteness" in the headline
  itself; no bare "Slot V done/gate closed/δ_class
  ≤8" in live top folds. Title/body swarm-number
  agreement PASS at swarm55 fold (title,
  updated-in-place, fold-owed all swarm55) but
  already racing again at measure time: title
  bumped to swarm56 while body still reads
  "Updated in place 07:19 PST (swarm55)" /
  "fold-in for swarm13–55 still owed" — the rule
  works per-edit, siblings re-break it between
  folds; integration grep-before-quote stays owed.
  Estimate-brief new-since-prior rule FAIL at brief
  level second time (rejudge25 friction: brief
  again did not mark new-vs-cumulative; artefact
  verification was the backstop, C13 φ not
  double-counted) — rule now: estimate briefs list
  landings as "new since rejudgeN:" verbatim, or
  the agent records the omission as friction (as
  rejudge24/25 both did). Phi PINNED-table still
  UNMEASURED (1353 lines, 13 elif loaders, no phi
  touch; transcription design is not a phi-script
  touch). Header-gate/mutation-template: no new
  discharge or Lean mutation run in swarm55,
  carried UNMEASURED, not passed. Carried:
  CAS-token/checkpoint/gate/LANDING/sibling, t15
  fork decision. Measure next: GP rule at C7
  control first run, title/body at swarm56 fold
  completion, PINNED at next phi touch, estimate
  brief marking at rejudge26. Friction footer:
  trouble — measures keep scoring PASS on
  writing-stage compliance while run-stage evidence
  lags a swarm behind, and racing siblings make
  title/body agreement a snapshot, not a state;
  rule — every measure entry labels stage
  (writing/run/fold) and re-measures at the next
  stage instead of carrying PASS forward; expected
  effect no rule graduates on paperwork alone.

- 2026-12-20 (swarm57 7/10, swarm56 measure, stage-
  labelled per swarm56 rule): GP invocation FAIL at
  run stage, PASS only at writing stage — first C7
  control attempt died on embedded braces ("sorry,
  embedded braces (in parser) is not yet implemented",
  347 syntax errors, 1258-line log, EXIT:0, no RESULT,
  `drafts/pari_20261220_c7_gs_control.log`), retry1 on
  `Matrix([[..]])` "not a function in function call"
  (EXIT:0, no RESULT), retry2 RESULT shave=0
  reason=u0-not-in-span EXIT:0 after rows2mat fix.
  Plumbing half held: no EXIT:127/124, stdin-closed
  exits were seconds not cap-burns, missing-RESULT=
  failure kept both defects from reading as passes;
  but the grep-a-working-.gp rule missed two GP
  language constructs (embedded `{ }`, `Matrix()`
  constructor) because it covered function names, not
  syntax/constructors, and the gs logs' `command=`
  echo is bare `gp -q` with no gp_path/avail/memGate
  in START (contrast c7_sgen log same hour: gp_path=
  + verbatim command PASS, first-attempt RESULT).
  Rule (smallest fix): GP ban list gains embedded
  braces and `Matrix()` (rows2mat/matconcat instead),
  and a new .gp's first run is its cheapest mode as
  parse/control smoke — first-attempt RESULT is only
  ever claimed for a script whose control/toy mode
  already parsed. Silent CAS death, live instance:
  `drafts/pari_20261220_c13_gs_shaving.log` stops
  after G0 (15 lines, total_ms=1587), no RESULT, no
  EXIT, no pid/heartbeat/avail/memGate in START,
  stack 1907MB — at measure time indistinguishable
  from still-computing inside its 600s cap, exactly
  the swarm9/10 limbo Brief item 6 already bans on
  paper. Rule (smallest fix, enforcement not prose):
  every CAS launch uses the one verbatim wrapper —
  START line with pid=, avail=<Mi>, memGate=<Mi>
  (launch refused below gate, stack size counted),
  trap/echo so an `EXIT:<n>` line lands in the log
  on success, error, timeout, and signal alike, and
  stage/heartbeat flush at least every 60s; a log
  with START and no EXIT past cap is dead-and-priced
  for rerun same turn, never quoted or assumed
  running. Measure next CAS slot: START carries
  pid/avail/memGate and the log ends EXIT, whatever
  the outcome. Title/body FAIL at fold stage again:
  status_2217 title swarm57 07:32 while body still
  "Updated in place 07:22 (swarm56)" / "fold-in for
  swarm13–56" — third consecutive racing snapshot;
  ceiling-in-headline PASS in that same title
  (no RESULT/EXIT = failure/undecided, δ_class
  unbounded, finiteness conditional same sentence).
  Estimate-brief marking UNMEASURED at brief stage:
  no rejudge26 exists; rejudge25 artefact itself
  PASSes at writing stage ("New since rejudge24:"
  in its header) while its brief FAILed — measure
  the brief, not the artefact, at rejudge26.
  Carried UNMEASURED: phi PINNED, Lean mutation
  template/zero-bare, CAS-token/checkpoint/gate/
  LANDING/sibling, t15 fork decision. Friction
  footer: trouble — rules written as prose (Brief
  item 6 pid/avail/heartbeat) are complied with by
  the careful slot (c7_sgen) and skipped by the
  rushed one (gs) in the same hour; rule — verbatim
  wrapper/ban-list templates copied, never
  paraphrased from the rule text; expected effect
  first-attempt parse and no silent-death limbo.

- 2026-12-20 (swarm58 9/10, swarm57 measure, stage-
  labelled): GP ban-list/parse-smoke PASS at writing
  stage, UNMEASURED at run stage — `c13_slot_gs.gp`
  has no `Matrix(`/embedded-brace construct (rows2mat
  x7), header run commands verbatim exact-path
  `timeout 600 ~/miniforge3/envs/sage/bin/gp -q …
  </dev/null`; but no gp run since control retry2
  (15:24Z), newest drafts log is still the dead
  `pari_20261220_c13_gs_shaving.log`, so first-attempt
  RESULT on an edited script is unproven — diagnosis
  correctly re-gates C13 behind control retry3 on the
  re-pinned script bytes. Verbatim CAS wrapper PASS
  at design stage, UNMEASURED at run stage:
  `c13_gs_death_diagnosis.md` §4 is the copy-paste
  template swarm57 asked for (START pid=/avail=/
  memGate=/gp_path=/retryOf=/cause=unknown/change=,
  TERM/INT/EXIT trap, `test ! -e` guard, per-call
  `calib j/k` heartbeat, cap600 unchanged), and it
  prices the silent G1a window (42 nfhilbert at e=25,
  banned-regime call) with a single-call probe/chunk
  fallback instead of a cap raise; no launch yet, so
  START-tokens/EXIT-landing stay unmeasured, not
  passed. Mem-gate deferral = rule application, PASS
  at launch-decision stage: diagnosis avail ≈348 MiB
  vs hard gate MemAvailable ≥2560 MiB (parisize
  1907 MiB counted), retry1 correctly NOT launched,
  swarm58 filled with non-CAS design/audit slots —
  a deferred slot with gate stated is the rule
  working, not a stall, and it scores neither wrapper
  run-PASS nor CAS progress; re-read avail at launch
  and log it in START, defer again below gate however
  long the queue waits. Title/body PASS at swarm57
  fold completion (status_2217 title, updated-in-
  place, fold-owed all swarm57, lines 1/31-32 — the
  swarm57 FAIL was the mid-fold snapshot, now
  resolved); swarm58 fold not yet landed, re-measure
  there, snapshot rule unchanged. Ceiling-in-headline
  PASS in that title (no RESULT/EXIT = undecided,
  δ_class unbounded, finiteness conditional, same
  sentence). Estimate-brief marking UNMEASURED at
  brief stage (no rejudge26). Carried UNMEASURED:
  phi PINNED (13 elif loaders, no PINNED table, no
  phi touch), Lean mutation template/zero-bare,
  CAS-token/checkpoint/gate/LANDING/sibling, t15
  fork decision. Measure next: wrapper+memGate at
  retry1 launch (or deferral re-logged with fresh
  avail), GP parse at control retry3, title/body at
  swarm58 fold, estimate marking at rejudge26.
  Friction footer: trouble — the correct outcome
  this cycle was a non-launch, which reads as idle
  in every progress metric while being the only
  rule-compliant move; rule — score deferrals
  explicitly as launch-decision PASS with avail vs
  gate quoted, never as missing CAS progress;
  expected effect no pressure to launch under gate
  to look busy.

- 2026-12-20 (swarm59 10/10, swarm58 measure, stage-
  labelled): mem-gate deferral PASS at launch-decision
  stage, second cycle — status_2217 swarm58 title
  re-logs fresh avail ~0.47 GiB vs 2.5 GiB gate at
  07:36 PST, C13 GS rerun deferred not launched, swarm
  filled non-CAS; deferral-as-PASS scoring (swarm58
  rule) applied in the title itself, kept. Verbatim
  CAS wrapper still UNMEASURED at run stage: no
  `pari_20261220_c13_gs_shaving_retry1.log` exists,
  newest CAS log still the dead shaving log, so
  START pid/avail/memGate + trap EXIT remain design-
  stage only — correctly not passed. GP ban-list/
  parse-smoke likewise UNMEASURED at run stage: no
  control retry3 log, no gp run since retry2; swarm58
  instead adjudicated script identity at writing
  stage (`gs_script_sha_diff_adjudication.md`):
  control `a9318c66…` vs C13 `ab0a6975…` diff is
  exactly the two CONTROL_LOG/_SHA pin literals
  (lines 86–87), hash-verified by preimage revert,
  so retry2 covers the C13 bytes; heartbeat edit
  still supersedes both hashes, retry3 owed before
  retry1 if that edit is taken. Rule (from its
  friction footer, smallest fix): whenever a script
  hash changes between control and gated run solely
  to pin the control log, fold the preimage check
  (revert pin literals, sha256, compare to control
  header, record "diff = pin literals only, hash-
  verified") into the gated launch/fold-in same turn;
  any mismatch = not pin-only, adjudicate before
  quoting the control. Expected effect: script-
  identity caveat never regenerates per control/C13
  pair. Title/body PASS at swarm58 fold completion
  (title/updated-in-place/fold-owed all swarm58,
  07:36) and ceiling-in-headline PASS in that title
  (cause=unknown, NOT a shave result, δ_class
  unbounded, finiteness conditional, mem-gate
  deferral, same sentence); already racing at
  measure time (updated-in-place bumped swarm59
  07:44, title still swarm58) — snapshot rule
  unchanged, grep-before-quote still owed. Minor
  stale citation in that title: estimate quoted as
  rejudge25 though rejudge26 landed swarm58 (same
  ~85%/~57%, so numbers unaffected; cite newest
  rejudge at fold). Estimate-brief marking PASS at
  brief stage, first time: rejudge26 friction footer
  records the brief did mark new-since-rejudge25
  explicitly, artefact header "New since rejudge25"
  matches — rule adopted, keep; re-measure brief at
  rejudge27. Carried UNMEASURED: phi PINNED (13 elif
  loaders, no PINNED table; prototype sheets note
  the debt, no phi-script touch), Lean mutation
  template/zero-bare (no new Lean mutation run),
  CAS-token/checkpoint/gate/LANDING/sibling, t15
  fork decision. Measure next: wrapper+memGate at
  retry1 launch (or deferral re-logged fresh avail),
  GP parse at control retry3, pin-literal preimage
  check at retry3/retry1 fold, title/body at swarm59
  fold, estimate marking at rejudge27. Friction
  footer: trouble — run-stage measures (wrapper, GP
  parse) have now been UNMEASURED three cycles while
  writing/design-stage PASSes accumulate around a
  mem-gated slot, risking paperwork graduation by
  sheer repetition; rule — stage label stays attached
  in every quote (design-PASS never shortens to PASS)
  and the gated slot's queue entry names the exact
  log whose existence flips it to run stage; expected
  effect no rule graduates until its named log lands.

- 2026-12-20 (swarm60 4/10, swarm59 measure, stage-
  labelled): mem-gate deferral PASS at launch-decision
  stage, third cycle, but reclassified by swarm59's
  own audit — status_2217 swarm59 title (07:44 PST)
  re-logs avail ~299 MiB, gate FAIL vs both W1 300 MiB
  and C13 GS 2.5 GiB, GS rerun + W1 Lean deferred not
  launched, swarm filled non-CAS; deferral-as-PASS
  scoring kept. `drafts/mem_pressure_audit.md`
  (swarm59 9/10) then showed the 2.5 GiB gate is not
  a workload condition at all: virtio balloon holds
  6,443,824 kB (79%) of MemTotal 8,189,764 kB,
  effective guest RAM ≈1.75 GB, idle avail 180–480 MiB
  with nothing running, zero-process ceiling ≈1.5 GB,
  max avail ever recorded in drafts logs 1957 MiB —
  the gate has never been passable by any repo-side
  action (quiesce/cache-drop/swap tuning), only by
  host balloon deflation ≳2.3 GiB from idle, no ETA.
  Same trap as the 4 GiB gate `c19_toy_queue.md`
  documented ~7 h earlier; it recurred because the
  balloon fact lived in a queue sheet, not here.
  Rule (promoted into Brief checklist item 6 above):
  mem gates are priced against effective RAM
  (MemTotal − Balloon), never MemTotal; on this VM
  no memGate above 1.9 GiB (observed window ceiling)
  may be written as a routine wait — above-ceiling
  gates are labelled permanent-deferral/platform
  decisions in the queue entry itself; gate size is
  priced from measured peak RSS + margin, never from
  virtual parisize (a stack cap, resident only as
  touched); every CAS START header logs launch-minute
  `avail=`/`balloon=`/`swapFree=` (avail moved
  470→~200 MiB in ~9 min pre-audit, so inherited
  figures are void) and every heavy-CAS log ends
  with peak RSS so the next gate is priced from a
  measurement. This rule does NOT itself lower the
  standing 2.5 GiB C13 GS gate: audit option B
  (MemAvailable ≥1024 MiB + SwapFree ≥512 MiB,
  protocol/cap600/parisize unchanged, peak-RSS
  recording added) vs A keep/D platform fix is a
  Jason/main decision, recorded as a gate amendment
  if taken, never a silent reinterpretation.
  Expected effect: no future slot queues behind a
  gate the machine cannot pass while reading as
  caution-with-ETA. Measure next: first new/amended
  gate cites effective RAM + observed ceiling +
  peak-RSS basis, and first CAS START carries
  avail/balloon/swapFree. Verbatim CAS wrapper +
  GP ban-list/parse-smoke still UNMEASURED at run
  stage, fourth cycle: no
  `pari_20261220_c13_gs_shaving_retry1.log`, no
  control retry3 log, newest CAS log still the dead
  shaving log; swarm59 heartbeat edit (script sha
  `4fd8181d…`, per-call G1a/G1b/G3 prints only)
  supersedes both pin-literal hashes, so control
  retry3 + CONTROL_LOG_SHA re-pin are re-owed before
  any GS_MODE=c13 and the pin-literal preimage check
  is UNMEASURED until that fold — stage labels stay
  attached, design-PASS never shortens to PASS
  (swarm59 rule, applied here). Title/body PASS at
  swarm59 fold completion (title/updated-in-place/
  fold-owed all swarm59, 07:44) and ceiling-in-
  headline PASS (no new RESULT, φ/Slot V written-not-
  run, δ_class unbounded, finiteness conditional,
  mem-gate deferral, same sentence); stale-rejudge
  citation fixed (rejudge26 quoted, ~85%/~57%).
  Estimate-brief marking UNMEASURED at brief stage
  (no rejudge27). Carried UNMEASURED: phi PINNED,
  Lean mutation template/zero-bare, CAS-token/
  checkpoint/gate/LANDING/sibling, t15 fork decision.
  Measure next: gate-ceiling citation at first
  amended/new gate, avail/balloon/swapFree at first
  CAS START, wrapper+memGate at retry1 launch (or
  deferral re-logged fresh avail/balloon), GP parse
  + pin-literal preimage at control retry3 fold,
  title/body at swarm60 fold, estimate marking at
  rejudge27. Friction footer: trouble — three cycles
  scored the 2.5 GiB deferral as the rule working
  before anyone checked whether the gate could ever
  pass; a deferral PASS certifies the decision, not
  the gate; rule — every mem gate carries its
  ceiling arithmetic (effective RAM, observed max
  avail) at writing time, and a gate above the
  observed ceiling is flagged permanent at birth;
  expected effect unreachable gates surface as
  decisions in one cycle, not three.

- 2026-12-20 (swarm61 3/10, swarm60 measure, stage-
  labelled): gate-ceiling PASS at writing/decision
  stage, UNMEASURED at amended-gate stage —
  `drafts/mem_gate_decision_brief.md` (swarm60 3/10)
  and `drafts/control_retry3_launch_card.md` §1
  (swarm60 8/10) both cite balloon 6,443,824 kB /
  effective ≈1.75 GB / max observed 1957 MiB, label
  variant A (2.5 GiB) indefinite deferral not
  caution-with-ETA, price B (≥1024 MiB + SwapFree
  ≥512 MiB) as a Jason/main amendment, and lower
  nothing silently; no amendment taken yet, so the
  swarm60 measure (first amended gate cites ceiling
  + peak-RSS basis) is still owed, not passed.
  Wrapper/GP-parse/pin-preimage still UNMEASURED at
  run stage, fifth cycle: no control retry3 log, no
  C13 GS retry1 log; the launch card is design-stage
  PASS only (sha-pinned script, wrapper reads
  avail/swapFree/balloon and refuses before creating
  the log, `test ! -e` guard, pin-literal re-pin
  sequenced after retry3 PASS) — stage label stays
  attached, design-PASS never shortens to PASS.
  Title/body PASS at swarm60 fold completion
  (status_2217 title/updated-in-place/fold-owed all
  swarm60, 07:51 PST) and ceiling-in-headline PASS
  (gate NOT lowered, generator NOT run at fold,
  δ_class unbounded, finiteness conditional, same
  sentence; rejudge26 cited). Estimate-brief marking
  UNMEASURED (no rejudge27). New friction, generator
  refuse asserts: first main-slot run of
  `drafts/gen_phi_bridge.py` refused instantly —
  `drafts/gen_phi_t10_20261220.log` (one line, no
  RESULT/EXIT): `REFUSE row 0: p=5 divides a
  coefficient denominator`. The assert was inverted:
  `all(p % den != 0 ...)` (gen_phi_bridge.py:552-555)
  is false for every p when den=1 (p % 1 = 0), so it
  refuses all rows unconditionally; correct form is
  `den % p != 0`. It survived two static passes —
  exec §3.3 specified p ∤ denominators and the
  swarm59 audit scored that item "Pass, stricter" —
  because every planned control was negative
  (mutate a bit, expect refusal), and an
  always-refusing assert passes all negative
  controls. Rule (promoted into Brief checklist
  item 6 above): generator refuse asserts need a
  positive-control unit check — a known-good row
  (real pinned row 0 or synthetic minimal satisfier)
  passes each refuse assert/assert group in
  isolation, logged before the main slot is taken;
  divisibility asserts get both-directions instances;
  the slot brief cites the positive-control log
  line, no line no slot. Expected effect: inverted/
  always-false asserts die in a seconds-long unit
  check, never in the serialized main slot, and
  static-audit Pass on an assert is quoted as
  writing-stage only until its positive control
  runs. Carried UNMEASURED: phi PINNED, Lean
  mutation template/zero-bare, CAS-token/checkpoint/
  gate/LANDING/sibling, t15 fork decision, gate
  amendment decision. Measure next: positive-control
  log line at next generator slot (and zero
  always-refuse first runs), amended-gate ceiling
  citation if B taken, avail/balloon/swapFree at
  first CAS START, wrapper + GP parse + pin-literal
  preimage at control retry3 fold, title/body at
  swarm61 fold, estimate marking at rejudge27.
  Friction footer: trouble — the audit verified the
  assert existed and matched the spec's words, not
  that it could ever pass; negative controls cannot
  distinguish a correct guard from a brick wall;
  rule — every refuse assert ships with one
  known-good input it lets through, run before the
  slot it guards; expected effect first-run refusals
  mean bad data, not bad assert arithmetic.

- 2026-12-20 (swarm62 5/10, swarm61 measure, stage-
  labelled): positive-control rule FAIL at brief/
  launch stage, registry-derived-from-bytes rule
  PASS at emission stage, UNMEASURED at Lean-
  checked stage. No positive-control log line
  preceded the next generator slot, and the slot
  burned a second false refusal on a different
  assert class: `drafts/gen_phi_t10_retry1_20261220.log`
  REFUSE h degrees `[2,2,1,1,17,3,1,2,2,1] !=
  expected [...,2,2,2,1]` — registry row 6 degree
  2 transcribed from the design sheet, while
  pinned CERT_JSON row 6 is h=[4,1], degree 1
  (`drafts/gen_phi_bridge.py:117-130,1465-1478`
  swarm61b addendum). Refuse semantics again
  fail-safe (out untouched, no false emit), so
  the cost is slot burn, not correctness — the
  exact cost the swarm61 positive-control rule
  exists to prevent, evaded because no such
  control ran and per-assert units alone would
  not exercise the aggregate registry comparison.
  Fix derived every registry expected value from
  the pinned CERT_JSON/RESULT/export bytes
  (log sha256 `6f83fec2…`, selmer sha256
  `339fa5af…`; p sequence, RESULT fields, Pmax,
  slack, S_fin, certifyMode, denominators, pins
  re-audited, h row 6 sole mismatch), and
  `drafts/gen_phi_t10_retry2_20261220.log`
  EMITTED `drafts/h2_phi_t10_bridge.lean`
  21247B/600 lines sha256 `9d857cb2…` with
  `drafts/gen_phi_t10_check_20261220.log` CHECK OK
  byte-identical — registry rule PASS at
  emission/`--check` stage only: serialized Lean
  check deferred behind the 300Mi gate
  (MemAvailable ~209MiB, status_2217 swarm62
  title 07:58 PST), zero checked bytes, so
  emitted never shortens to checked/landed and
  no φ/t10/δ_class/GRH claim moves. Residual:
  registry values remain hand-typed literals
  audit-derived from bytes, not code-generated;
  the runtime registry-vs-pinned comparison
  makes a future transcription error refuse
  rather than false-pass, but only the promoted
  end-to-end positive control (Brief item 6
  above) keeps it out of the main slot.
  Gate-ceiling/amended-gate UNMEASURED (no B
  amendment taken, 2.5 GiB gate not lowered;
  the 300Mi Lean gate likewise held, deferral
  re-logged fresh, not a lowering). Wrapper/GP-
  parse/pin-preimage + avail/balloon/swapFree
  START still UNMEASURED at run stage, sixth
  cycle: no control retry3 log, no C13 GS retry1
  log, launch card design-stage PASS only.
  Title/body PASS at status-sheet stage
  (status_2217 swarm61 title 07:55 superseded
  in place by swarm62 07:58, ceiling-in-headline:
  emitted≠checked, δ_class unbounded, finiteness
  conditional, estimate rejudge26 ~85%/~57%);
  STATUS.md fold still at swarm61 07:56 as-of,
  swarm62 fold in flight/owed, not scored.
  Estimate-brief marking UNMEASURED (no
  rejudge27). Carried UNMEASURED: phi PINNED,
  Lean mutation template/zero-bare, CAS-token/
  checkpoint/gate/LANDING/sibling, t15 fork
  decision, gate amendment decision. Measure
  next: positive-control log line (per-assert +
  end-to-end registry-vs-pinned) at next
  generator slot and zero false-refusal main
  slots, Lean EXIT/axioms at φ check when the
  300Mi gate passes on the `9d857cb2…` bytes,
  amended-gate ceiling citation if B taken,
  avail/balloon/swapFree at first CAS START,
  wrapper + GP parse + pin-literal preimage at
  control retry3 fold, title/body at swarm62
  fold completion, estimate marking at
  rejudge27. Friction footer: trouble — two
  consecutive main-slot false refusals from two
  assert classes (inverted divisibility, then
  transcribed registry) while the rule written
  after the first was never actually run before
  the second; a rule in this file is writing-
  stage only until its named log line exists;
  rule — registry expected values derive from
  pinned bytes and the positive control runs the
  full registry-vs-pinned comparison end-to-end
  before the slot, cited by log line in the
  brief; expected effect false refusals die in
  the control, main slots refuse only bad data.

- 2026-12-20 (swarm63 6/10, swarm62 measure, stage-
  labelled): balloon deflated and the "unreachable"
  gate passed unamended — gate-ceiling premise
  REVISED, deflation-window rule promoted (Brief
  item 6 above). Evidence: control retry3 START
  2026-12-20T16:04:26Z avail=6275Mi balloon=256Mi
  swapFree=480Mi memGate=pass(>=2560Mi), RESULT
  shave=0 reason=u0-not-in-span EXIT:0
  (`drafts/pari_20261220_c7_gs_control_retry3.log`);
  C13 GS retry1 launched 26s later avail=6146Mi
  balloon=384Mi, control_log_sha256 re-pinned in
  START, but EXIT:124 at cap600 after G0
  (clgpOrder=1 fu=6), no RESULT — δ_class still
  unbounded, window spent ≠ bound landed
  (`drafts/pari_20261220_c13_gs_shaving_retry1.log`).
  So swarm62 measures: avail/balloon/swapFree START
  PASS (both logs, exact gp path + script sha256 in
  header); wrapper/GP-parse PASS at run stage for
  control (six-cycle UNMEASURED ends), pin-literal
  preimage PASS as re-pin (control_log_sha256 in C13
  START; script sha changed 4fd8181d…→dd825554…
  between control and C13, so control PASS covers
  the control bytes, C13 bytes carry their own pin);
  amended-gate/B UNMEASURED-and-moot this cycle (no
  amendment taken, none needed — gate passed as
  written; B decision stays Jason's if the normal
  band returns); title/body PASS at swarm62 fold
  (STATUS as-of 07:58 PST swarm62, sheet title
  swarm62) but STATUS/sheet are stale on their face
  again vs the 08:03–08:14 PST logs above, fold owed
  not scored; estimate marking PASS
  (`drafts/estimate_rejudge27_20261220.md`, swarm62
  10/10, judgement-labelled ~84%/~57%); positive-
  control log line UNMEASURED (no generator slot
  since retry2, zero false refusals vacuously);
  φ Lean gate FAIL-at-run-stage: 300Mi gate passed
  (avail_kb 349824) and the check launched on the
  pinned 9d857cb2… bytes, but EXIT:-9 wall 73.04s
  peak_rss_kb 6014260
  (`drafts/check_20261220_phi_t10_bridge.log`) —
  gate ≪ measured peak, so a
  passed gate certified launchability it did not
  have; axioms/mutations still owed, emitted≠checked
  stands, and the 300Mi gate needs repricing from
  this peak before the next φ slot (main/Jason call,
  not lowered/raised here). Friction: three cycles
  priced 2.5 GiB as permanently unreachable from a
  balloon snapshot, then the host deflated the
  balloon to 256Mi and the whole queue was suddenly
  launchable — a gate treated as a platform decision
  had no launch-on-pass reflex attached, and only
  luck/timing put control+C13 inside the window
  before cap expiry; conversely the φ check shows a
  barely-passed low gate launching into a 5.7 GiB
  peak. Rule (promoted, Brief item 6): check
  avail/balloon first at every run/swarm start; a
  passed memGate launches its pre-staged gated job
  immediately, main-held, before swarm/docs,
  highest-gate eligible first, swarm low-memory
  around it; a passed-but-unlaunched gate is logged
  as a missed window with avail/balloon; gate size
  itself comes from measured peak RSS (φ: 300Mi vs
  6014260 kB peak is a mispriced gate, not bad
  luck). Expected effect: deflation windows convert
  to RESULTs instead of expiring during swarm
  spawn/doc folds, and no check launches on a gate
  its own peak already falsified. Measure next:
  avail/balloon check + launch-or-missed-window log
  at next run start, C13 GS rerun cap/stage pricing
  from retry1 EXIT:124 (post-G0 stall) before any
  re-launch in the next window, φ gate repriced
  from peak RSS before its next slot, STATUS fold
  of control/C13/φ-check logs, positive-control log
  line at next generator slot. Friction footer:
  trouble — the ceiling arithmetic was right about
  the snapshot and wrong as a constant, and the
  file had deferral language but no window reflex;
  guess — whether deflation recurs on any usable
  cadence is unknown (one window observed), so the
  rule prices readiness, not recurrence; rule —
  when the gate passes, launch before swarm.
  Carried UNMEASURED: phi PINNED/checked, Lean
  mutation template/zero-bare, CAS-token/checkpoint/
  LANDING/sibling, t15 fork, gate amendment B.

- 2026-12-20 (swarm64 7/10, swarm63 measure, stage-
  labelled): deflation-window launch reflex PASS,
  START-token logging FAIL. C19 Slot V retry1 was
  launched and decided inside the window
  (`drafts/pari_20261220_c19_sgen_valuations_retry1.log`
  RESULT rankV=33 kerVdim=19 permBlock=1 EXIT:0), so
  no passed gate sat queued through swarm63; but its
  START carries only `memavailable=1737900 kB` — no
  `avail=`/`balloon=`/`swapFree=`/`memGate=` tokens
  the swarm63 rule requires, and no missed-window
  log line exists either way. Launching is not
  logging: the next START is scored on tokens, not
  on the RESULT. C13 repricing PASS at design stage,
  superseded in part before any spend:
  `drafts/gs_g1a_redesign.md` (swarm63 2/10) replaces
  the banned nfhilbert-at-P2 G1a (first call >600s at
  e=25, EXIT:124 cap600) with zero-nfhilbert norm-
  image/ideallog/reciprocity legs at ~32s expected,
  and `drafts/next_slots_after_c13timeout.md` prices
  the serial order — but the redesign's own
  reciprocity leg proves the slot as specified was
  predetermined: sign(α)<0 forced, shave=0 on both
  G2 branches (unsolvable ⇒ u0-not-in-span, solvable
  ⇒ reason=sign, G4 unreachable), C7 control non-
  discriminating for the sign branch, same corollary
  for the C19 mirror. No rerun launched = correct
  hold; main adjudication of sign/line semantics
  (residual-datum run vs re-derived condition vs
  Route A dead) is owed before the redesigned slot
  is spent, and δ_class remains unbounded, any GS
  bound conditional on unproved 2-tower finiteness.
  Rule promoted into Brief item 6 above
  (reciprocity-forced outcome check); the pricing-
  analogy half of that footer is already law
  (calibrate at target degree/e, swarm5) and is not
  restated. φ gate repricing FAIL-as-written,
  deliberately superseded at design stage:
  `drafts/phi_lean_oom_redesign.md` (swarm63 3/10)
  declines to raise the 300Mi gate against the
  6014260 kB peak and targets measured peak <2 GiB
  after a rows_ok split — sound, but the gate on
  the books is still the falsified 300Mi, so no φ
  slot launches on it until redesign peak is
  measured and the gate rewritten from that peak;
  emitted≠checked stands, zero checked bytes.
  Title/body PASS at sheet stage (status_2217
  swarm63 title 08:15 PST, ceiling-in-headline:
  C13 undecided not shave, φ OOM, δ_class
  unbounded, rejudge27 ~84%/~57% judgement) but
  STATUS.md fold still owed (sheet itself: fold-in
  swarm13–63 owed) and the sheet is stale on its
  face vs the C19 retry1 RESULT and gs_g1a
  corollary landed after 08:15 — fold owed, not
  scored. Positive-control log line UNMEASURED
  (no generator slot in swarm63, zero false
  refusals vacuously). Carried UNMEASURED: phi
  PINNED/checked, Lean mutation template/zero-bare,
  CAS-token/checkpoint/LANDING/sibling, t15 fork,
  gate amendment B. Measure next: START tokens
  avail/balloon/swapFree/memGate at next CAS launch
  (or missed-window log), main adjudication +
  relabelled RESULT semantics before any C13/C19
  GS spend, φ gate rewritten from measured redesign
  peak before its slot, STATUS/sheet fold of C19
  retry1 + reciprocity corollary, positive-control
  log line at next generator slot. Friction
  footer: trouble — swarm63's most valuable output
  was a proof its own repriced slot could not
  decide the question it was priced for, found by
  the independent reciprocity leg, not by the
  pricing audit; cost/mode gates were all checked
  while outcome-forcing was nobody's checklist
  item, and the 600s cap was spent inside a
  predetermined experiment's calibration stage;
  guess — whether other queued binary tests
  (C19 mirror first) hide forced branches is
  unmeasured until each gets the paper check;
  rule — reciprocity-forced outcome check before
  the slot (Brief item 6), predetermined branch
  in the headline, spend only on a named residual
  datum; expected effect no main slot burns
  discovering its RESULT was forced on paper.

- 2026-12-20 (swarm65 9/10, swarm64 measure, stage-
  labelled): swarm64 landed 9/10; the tenth, the φ
  edit, was interrupted with no bytes — owned φ
  files still carry their 07:58 PST emit mtimes
  (`drafts/gen_phi_bridge.py`,
  `drafts/h2_phi_t10_bridge.lean`), predating the
  swarm, so nothing partial exists to salvage or
  audit. Detection was by mtime archaeology after
  the fact, not by a pre-state record: no spawn-time
  sha/size was on file to compare against, and the
  write-early rule (Brief item 0) as written only
  covers create/append scopes — an edit-in-place
  agent can read a large file first, be interrupted,
  and leave exactly the pre-swarm bytes while
  looking merely slow. Rule promoted into Brief
  item 0 above (pre-state record at spawn, sha-
  identical = no-bytes not-landed, halved write-first
  retry, never identical relaunch). Swarm64 measures
  proper: sign adjudication PASS and stronger than
  the flag it judged — `drafts/gs_sign_adjudication.md`
  (swarm64 1/10) proves (i)+(iii) inconsistent at t
  odd for any α, so G2 is predetermined unsolvable
  and the sign branch unreachable, landed before any
  redesigned GS spend as required; relabelled RESULT
  semantics still owed at the writer slot. STATUS/
  sheet fold PASS at 08:24 PST (swarm64 title,
  ceiling-in-headline) but stale on its face vs the
  adjudication landed after the fold — fold owed,
  not scored. START-token measure UNMEASURED (no CAS
  launch in swarm64 to score); φ gate-rewrite
  UNMEASURED (no φ slot launched, and the interrupted
  edit means the redesign still has zero landed
  bytes); positive-control log line UNMEASURED (no
  generator slot). Carried UNMEASURED: phi PINNED/
  checked, Lean mutation template/zero-bare, CAS-
  token/checkpoint/LANDING/sibling, t15 fork, gate
  amendment B. Measure next: pre-state lines in the
  swarm65 integration list and a halved write-first
  φ retry landing bytes, START tokens at next CAS
  launch, adjudication semantics in the GS writer
  brief, STATUS fold of the adjudication. Friction
  footer: trouble — the one swarm64 failure left no
  artefact at all, so it was the hardest to detect
  and the easiest to misread as in-progress; nine
  landed scopes masked it in the headline count;
  guess — interruption was runtime/session death,
  not scope difficulty, but with no pre-state record
  and no partial bytes that is unprovable either way;
  rule — record pre-state at spawn, score sha-
  identical interruptions as no-bytes, retry at half
  scope write-first (Brief item 0); expected effect
  a dead slot is visible at integration in one
  comparison and its retry is sized to land bytes
  before it can die the same way.

- 2026-12-20 (swarm66 10/10, swarm65 measure, stage-
  labelled): brief-premise staleness is the swarm65
  finding, caught by its own slots, not prevented by
  its briefs. The adjudication on record
  (`drafts/gs_sign_adjudication.md` §§2–3, swarm64
  1/10) proves the strongest form — (i)+(iii)
  inconsistent for any α at every t because P2 is
  principal, Route A dead a priori at every field,
  both branches, all t, solvable/sign<0 defect-stop,
  Cl⁺=Cl at r1=1, (★) not disproved with paying line
  coord=0 — but swarm65 briefs still carried the
  weaker pre-adjudication flag: plan brief "no odd-t
  GS slot… even-t/certify/alternatives" (implying an
  even-t escape already killed) and OBLIGATIONS brief
  "Route A odd obligations" (`plan.md` friction
  swarm65 6/10; `OBLIGATIONS.md` friction swarm65
  7/10). Both slots spent part of their scope
  correcting their own premise instead of executing
  it, and the lag propagated into artefacts: the GS
  script header (`drafts/c13_slot_gs.gp`:32) quotes
  only the t-odd form — sufficient for its TT=7/13
  modes, mirror-unsafe as a quoted premise — and
  rejudge28 triggers predate the verdict. Rule
  promoted into Brief item 7 above (premise checked
  at spawn vs newest adjudication, reissue not
  annotate, quote strongest form verbatim with
  ceilings, scope by conditions not homonym,
  superseded-in-place same fold). Swarm65 measures
  proper: φ retry bytes PASS, checked bytes still
  zero — `drafts/gen_phi_bridge.py` grew past the
  08:32 fold's 1476 lines with the swarm65 rows_ok
  per-row split addendum (py_compile only, generator
  and Lean unrun by that agent), so the no-bytes
  interruption is answered with landed bytes, but
  emitted≠checked and the φ gate rewrite from
  measured redesign peak remains owed; pre-state
  lines UNMEASURED (no spawn-time pre-state record
  found in the folded docs — main-held integration
  list, if any, was not citable from the repo).
  Adjudication semantics in GS writer PASS as
  defect-stop conversion (swarm65 3/10: solvable and
  sign<0 are stage FAIL + error, NO RESULT, defence-
  in-depth past G2), FAIL on premise strength per
  the t-odd-only header above; script written not
  run, no RESULT, control retry4 + re-pin re-owed.
  STATUS/sheet fold PASS at 08:32–08:33 PST (swarm65
  title, strongest-form headline, ceiling-in-
  headline) but stale on its face vs swarm65's own
  late slots (`drafts/route_a_death_consequences.md`
  1/10, `drafts/delta_class_alternatives_after_routeA.md`
  10/10) landed after the fold — fold owed, not
  scored, same pattern as swarm64/65. START-token
  measure UNMEASURED (no CAS launch in swarm65);
  positive-control log line UNMEASURED (φ generator
  edited, not run). Carried UNMEASURED: phi PINNED/
  checked, Lean mutation template/zero-bare, CAS-
  token/checkpoint/LANDING/sibling, t15 fork, gate
  amendment B. Measure next: swarm66 briefs quoting
  adjudications in strongest form (grep briefs/
  headers for t-odd-only Route A language), φ
  serialized check + gate rewritten from measured
  peak, STATUS fold of swarm65 late slots, START
  tokens at next CAS launch, pre-state record
  citable at integration. Friction footer: trouble
  — the strongest result in the repo was quoted at
  three weaker strengths in one swarm (brief, brief,
  script header), each locally defensible and each
  licensing a downstream escape the proof had
  closed; guess — premise lag is structural when
  adjudications land mid-swarm and briefs are drafted
  from the previous fold, so it recurs until spawn-
  time checking is mechanical; rule — Brief item 7
  premise-staleness check, strongest-form verbatim
  quote with ceilings; expected effect no slot spends
  scope re-deriving what its brief understated, and
  no mirror inherits a dead escape.

- 2026-12-20 (swarm67 10/10, swarm66 measure, stage-
  labelled): discharged kills were re-staffed in
  swarm66 because no grep stood between a queue
  item and a slot. Finiteness thresholds
  (`drafts/finiteness_thresholds_odlyzko.md` 3/10)
  confirm the expected kill at all 11 fields, GRH
  version included — but its own friction records
  the check staffed ≥3× (GS sheets §3.1, queue v3
  §3, alternatives R1.2), with R1.2 still listing
  it open one swarm after
  `drafts/finiteness_threshold_lit.md` (swarm54)
  discharged it; the swarm66 slot's residual value
  is the per-field citable table, not the verdict.
  Same shape at C13: `drafts/c13_shafarevich_c2_lit.md`
  (2/10) is Route B literature's second slot
  (swarm54, swarm66) on the same absence of
  mechanism — no theorem proves c≥2, none c≥1 —
  its residual being the G_S/G_S^T guards. Rule
  promoted into Brief item 7 above (discharged-
  kill grep before staffing, residual named in
  brief or no slot, open queue items carry their
  discharged-by grep). Swarm66 measures proper:
  strongest-form quoting PASS at artefact stage —
  status title/body, rejudge29, and plan fold all
  carry s=0 every t/both parities/no even-t escape
  with ceilings, grep hits for t-odd-only language
  being negations or quoted swarm65 history only;
  brief-level PASS unmeasured (briefs not in repo,
  rejudge29 friction attests its own brief said
  "every t"). φ check/gate FAIL-as-owed, not
  regressed: swarm66 7/10 is a static audit only,
  generator unrun, bridge still the monolith
  `rows_ok` decide, newest φ check log still the
  pre-split EXIT:-9 OOM, gate not rewritten from a
  measured redesign peak (no peak exists yet);
  emitted≠checked, zero checked bytes stands.
  STATUS fold partial: status sheet + plan folded
  swarm65 at 08:37 PST, but STATUS.md still
  as-of 08:33 swarm65 and stale vs swarm66's own
  late slots (rejudge29 ~82.5/~55.75 scored,
  judgement; immunity/hecke/slotv-t16 sheets) —
  fold owed, not scored, fourth swarm running.
  START-token measure UNMEASURED (no CAS launch
  in swarm66, all paper/static); pre-state record
  still UNMEASURED (no citable spawn-time record
  in folded docs). Carried UNMEASURED: phi PINNED/
  checked, Lean mutation template/zero-bare, CAS-
  token/checkpoint/LANDING/sibling, t15 fork, gate
  amendment B. Measure next: discharged-kill grep
  lines in swarm67 briefs/queue items (any lit
  slot without a cited hit + residual = FAIL),
  φ emit + serialized check + gate from measured
  peak, STATUS.md fold past 08:33, START tokens
  at next CAS launch, pre-state record citable.
  Friction footer: trouble — the repo's kills are
  well recorded and still re-staffed, because
  recording a kill and checking for it at staffing
  time are different acts and only the first was
  rule-bound; a queue item reading "open" outranked
  a discharged sheet one directory away; guess —
  plausible-range language ("within range of known
  thresholds", "one shave from paying") is what
  re-opens dead routes in readers, so the grep
  must run at queue-write time, not only at spawn;
  rule — discharged-kill grep (Brief item 7),
  residual-or-no-slot; expected effect literature
  slots stop re-deriving recorded kills and spend
  only on the question the kill left open.

- 2026-12-20 (swarm68 10/10, swarm67 measure, stage-
  labelled): immunity's three mechanisms were priced
  before the dimension identity that decides them.
  4a (`drafts/immunity_4a_audit.md` 1/10) is the
  strongest swarm67 result: PT/reciprocity + the
  square-matrix identity in every export force
  ψ = 0, q = δ_class, immunity (I1)+(I2) ⟺
  δ_class = 0 modulo labelled B1/B2a (either branch
  of the caveat kills 4a as stated; [269]/iso
  ceilings named) — there is no weakening to
  collect. But 4b (`drafts/immunity_4b_c13_profile.md`
  2/10, landed minutes earlier) headlines its
  pre-registered kill test PASSED on exported S_fin
  (dim P = 2 = s, proj(P) = im σ_c) with route-alive
  pending the [269] h datum: by 4a §3 that pass is
  automatic, so the headline reading is inverted —
  h decides at most (I2) on S_fin ∪ {269}, never
  (I1) (ker-of-profile, invisible to P by 4b's own
  §5) and never immunity. The two sheets stand
  unreconciled in drafts/; fold must supersede 4b's
  alive reading in place, not stack a third sheet.
  4c (`drafts/immunity_4c_cassels_tate.md` 3/10)
  kills CT three independent ways (wrong quotient,
  countermodels, circularity + forced-zero at
  s = 2): PASS as a kill, and its residual was
  named (CT vs σ), so no discharged-kill re-staff.
  Rule promoted into Brief item 6 above
  (dimension-identity-before-duality, beside the
  reciprocity-forced check it generalises).
  Swarm67 measures proper: discharged-kill grep
  PASS at artefact stage (no finiteness/Shafarevich/
  Hecke re-staff in swarm67; 4c is a new residual,
  not a re-derivation), brief-level UNMEASURED
  (briefs not in repo). φ FAIL-as-owed, not
  regressed: mutation card updated for the per-row
  split (`drafts/phi_m1_m6_mutation_card.md` 5/10,
  three-site literals, assembly-vs-binding defect
  class) but emit + serialized check still unrun,
  zero checked bytes, gate not rewritten from a
  measured peak. STATUS fold partial PASS: past
  08:33 to 08:44 PST (swarm67 7/10, R1 kills +
  rejudge29 folded, rejudge30 owed) but by its own
  header not folding immunity/t16/φ-split, and
  stale vs 4a/4b/4c landed after — fifth swarm
  running, fold owed not scored. t8 prep2 (9/10)
  PASS as prep (B2 = B2a+B2b+B3 decomposition
  priced, main pick still owed, no counts move).
  START-token UNMEASURED (no CAS launch in
  swarm67); pre-state record still UNMEASURED.
  Carried UNMEASURED: phi PINNED/checked, Lean
  mutation template/zero-bare, CAS-token/
  checkpoint/LANDING/sibling, t15 fork, gate
  amendment B. Measure next: 4b headline superseded
  in place + STATUS fold of 4a/4c kills (any
  immunity-alive/h-slot quote without the 4a
  ceiling = FAIL), φ emit + serialized check +
  gate from measured peak, START tokens at next
  CAS launch, pre-state record citable. Friction
  footer: trouble — a clean pass and its refutation
  landed in the same swarm minutes apart, and the
  pass sheet's headline is the one a queue reader
  will staff from; also this slot's first exec ran
  `git status` against its own no-git brief
  (existing trust-scope rule, violated not absent);
  guess — parallel slots cannot sequence identity-
  before-mechanism, so the identity must be in the
  scoping sheet/brief, not a sibling slot; rule —
  dimension-identity-before-duality (Brief item 6);
  expected effect forced readings are recognised
  at scoping time and no slot collects them as
  route-alive evidence.

- 2026-12-20 (swarm69 10/10, swarm68 measure, stage-
  labelled): supersession was folded everywhere
  except into the superseded sheet. Swarm68
  measures: immunity fold PASS at fold stage —
  STATUS (3/10, as-of 08:56 PST), plan (4/10),
  OBLIGATIONS (5/10), README (6/10) and status
  sheet (2/10, 08:55) all quote immunity only as
  ⟺ δ_class = 0 modulo B1/B2a with [269]/iso
  ceilings, no alive/h-slot quote without the 4a
  ceiling, no immunity re-scope (discharged-kill
  PASS); but 4b in-place FAIL — its §0 headline
  still reads "kill test passes on exported
  S_fin" with no superseded banner (only the
  generic line-11 promise), so the sheet a queue
  reader opens still staffs the forced pass.
  Sibling-owed FAIL, same shape: rejudge30
  (1/10) landed ~81%/~55% judgement, scored
  81.25/55.0, coupling priced and dead up-clause
  deleted (PASS as a sheet), yet STATUS/plan/
  README/status folds of the same swarm still
  carry rejudge29 82/56 and "rejudge30 still
  owed" — swarm46 sibling-state rule violated
  again at fold write time, sixth swarm of fold
  lag. Prep sheets PASS: w1_assembly_prep2 (7/10,
  mem-fit join, 313MiB≥300Mi gate ≠ launch
  licence for Class-M), cond2_queue_t15_t18
  (8/10, caps frozen, t18 leapfrogs iso-gated
  t16/t17, t15 Jason fork, cond1 quoted only
  with s=kerDim + isoUsed same sentence),
  jason_decisions_brief (9/10, four priced forks,
  defaults + reply token, nothing authorised);
  log-naming gate PASS on all four new sheets
  (sole hit w1's absence-checked glob, exempt).
  φ FAIL-as-owed, not regressed: generator sha
  08e48119… and bridge 9d857cb2… unchanged,
  newest φ check log still the pre-split OOM,
  emit + serialized check + gate-from-peak all
  unrun, zero checked bytes. START-token
  UNMEASURED (no CAS launch in swarm68);
  pre-state record still UNMEASURED. Carried
  UNMEASURED: phi PINNED/checked, Lean mutation
  template/zero-bare, CAS-token/checkpoint/
  LANDING/sibling, t15 fork, gate amendment B.
  Rule promoted into Brief item 7 above
  (supersession lands in the superseded sheet;
  sibling-owed grep at fold write time).
  Measure next: 4b §0 banner + STATUS/plan/
  README estimate folded to rejudge30 81/55
  (any "rejudge30 owed" or bare 82/56 = FAIL),
  φ emit + serialized check + gate from measured
  peak, START tokens at next CAS launch,
  pre-state record citable, decision-box/
  mem-fit/anchor headers on next fork/exec/
  queue sheets. Friction footer: trouble —
  every fold did the reconciliation correctly
  and the two places a reader actually lands
  (4b's headline, the estimate in STATUS) are
  the two places it did not reach; correctness
  in the citing docs does not propagate into
  the cited sheet or the sibling slot; guess —
  fold slots write from brief-time state and
  never re-grep drafts/ at write time, so
  same-swarm landings are invisible to them;
  rule — superseded-in-place banner +
  sibling-owed grep (Brief item 7); expected
  effect no dead headline outlives its kill by
  a swarm, and no landed sibling is carried as
  owed.

- 2026-12-20 (swarm70 10/10, swarm69 measure, stage-
  labelled): prep sheets saturated while gate
  artefacts and the STATUS fold starved. Swarm69
  measures: estimate fold partial-to-FAIL — plan
  (9/10, 08:58 PST) and status sheet (08:59) fold
  rejudge30 ~81%/~55% judgement (scored 81.25/55.0)
  with 82/56 labelled superseded ceiling, README
  carries the same 81/55 delta, but STATUS.md —
  the single source of truth — still as-of 08:56
  swarm68 quoting rejudge29 82/56 and "rejudge30
  still owed": seventh swarm of fold lag, and the
  doc readers are told to trust is the stale one.
  4b banner FAIL second swarm: §0 still headlines
  "kill test passes on exported S_fin", no
  superseded banner; supersession-in-place rule
  (swarm69) unmeasured-to-failed at first test —
  no slot was staffed to land it. Prep sheets PASS
  as sheets, FAIL as allocation: Coleman next
  (1/10, counts 4 Stage-1/0 promotions, t8 P₀ gate
  first), t9 repair (2/10, cond1=0 quoted whole at
  s=4=kerDim, paircheck Gate 1, mem gate 0.25 GiB
  vs 2 GiB named), S1 wiring (3/10, t4 vacuity
  already passed swarm13, regressed-to-owed in
  later sheets, bridge fold-in only), LTS next2
  (4/10, no theory field discharged), R5 kills
  (5/10, six candidates paper-killed, revival
  criteria) — all log-naming gate-clean, friction
  footers present, no cond1 quote without s=kerDim
  in its quotable sentence (bare cond1 mentions
  are route labels, not quotes) — but zero new
  RESULT, and three footers self-indict: t9 sixth
  sheet over zero gate artefacts, Coleman ≥5
  overlapping sheets, LTS refresh diffing five
  authorities against its ≤2 ask. Slot V scripts
  t10/t15 written-not-run PASS as prep (expected
  rankV/kerVdim pre-registered as GS-kill shape,
  not near-miss — reciprocity check working);
  no log/RESULT, launch still main-held/gated.
  φ FAIL-as-owed, not regressed: bridge
  9d857cb2… unchanged, newest φ check log still
  pre-split EXIT:-9 OOM, emit/check/gate-from-peak
  unrun, zero checked bytes. START-token
  UNMEASURED (no CAS launch in swarm69);
  pre-state record still UNMEASURED. Carried
  UNMEASURED: phi PINNED/checked, Lean mutation
  template/zero-bare, CAS-token/checkpoint/
  LANDING/sibling, t15 fork, gate amendment B.
  Rule promoted into Brief item 7 above
  (artefact-or-refuse for prep sheets; STATUS
  folds first, satellite-only fold = FAIL).
  Measure next: STATUS as-of past 08:56 at 81/55
  + 4b §0 banner landed before any new prep slot
  (either missing = FAIL), next prep brief naming
  gate artefact + live-sheet count or refused,
  φ emit + serialized check + gate from measured
  peak, START tokens at next CAS launch,
  pre-state record citable. Friction footer:
  trouble — swarm69's sheets are individually
  excellent and collectively the bottleneck: each
  re-prices a route whose next step is a gated
  artefact nobody staffed, while the two owed
  one-paragraph landings (STATUS estimate, 4b
  banner) got no slot at all; guess — prep sheets
  are staffable at any memory level and folds/
  banners look like bookkeeping, so under memory
  pressure the swarm fills with sheets and calls
  it progress; rule — artefact-or-refuse +
  STATUS-first fold (Brief item 7); expected
  effect slots convert to gate artefacts or
  launch-gate checks, and no superseded headline
  outlives a second swarm for want of a slot.

- 2026-12-20 (swarm71 10/10, swarm70 measure,
  artefact-or-refuse): the two owed landings
  finally got slots, the prep habit did not yet
  break. Swarm70 measures: STATUS-first PASS —
  STATUS top fold as-of ~09:07 PST (7/10) quotes
  rejudge30 ~81%/~55% judgement (scored
  81.25/55.0), 82/56 only as superseded ceiling,
  "rejudge30 owed" gone, no new RESULT claimed;
  plan (8/10, 09:05) and README (9/10) fold the
  same estimate/R5-kills in chain, so satellite-
  only fold is cured this swarm, eighth-swarm
  fold lag closed. 4b banner PASS — §0 now opens
  under a dated SUPERSEDED banner (3/10) naming
  immunity ⟺ δ_class = 0 modulo B1/B2a and
  withdrawing "kill test passes" as staffable;
  supersession-in-place lands at second test.
  Artefact-or-refuse baseline, not yet a verdict:
  four of ten slots were again design/prep sheets
  (B2a 1/10, B2b/B3 2/10, t4 emit design 4/10, t8
  promotion audit-prep 5/10) and zero gate
  artefacts landed — no new RESULT log (newest
  drafts log still pre-swarm70), no driver/script
  sha, no checked bytes, φ emit/check still owed;
  none of the four opens with live-sheet count +
  named gate artefact (t8 closest: Stage-1 4/0
  counts and promotion artefact absent on disk,
  but no sheet count). Not scored FAIL: the rule
  was authored in swarm70 itself (10/10), so its
  briefs predated it — swarm70 is the pre-rule
  baseline (4 prep / 0 gate / 2 owed landings),
  and swarm71 is the first true test. B2a/B2b are
  first designs for their fields (not saturated
  routes); t8-prep over t8 exec/next_exec and
  t4-design over s1/cond2-rollout/t5-queue are
  the saturated cases the rule exists to refuse
  or convert. Rule tightened in Brief item 7
  reading: artefact-or-refuse binds at
  brief-writing, and a refusal/conversion is
  recorded in the swarm's slot list (refused-as-
  sheet → gate artefact / launch-gate check /
  other route), so integration can count
  conversions, not only sheets landed; an
  unrecorded conversion is indistinguishable
  from a dropped slot. Measure next (swarm71,
  first true test): every prep/design sheet
  opens with dated gate-artefact existence +
  live-sheet count + superseded sentence, or the
  slot list records its refusal/conversion —
  any prep sheet without that opening = FAIL;
  prep:gate ratio vs swarm70 baseline 4:0;
  STATUS as-of stays newest-fold-first; φ emit +
  serialized check + gate from measured peak;
  START tokens at next CAS launch; pre-state
  record citable. Friction footer: trouble —
  measuring a rule in the swarm that authored it
  invites scoring pre-rule briefs as violations
  or, worse, as compliance; guess — without a
  recorded baseline and a conversion count, the
  rule will be "measured" by sheet quality again
  (the swarm69 failure) instead of allocation;
  rule — baseline + brief-time binding +
  recorded refusals (Brief item 7); expected
  effect artefact-or-refuse is scored on slots
  converted/refused, not sheets praised.

- 2026-12-20 (swarm72 10/10, swarm71 measure,
  artefact ratio): ratio improved, record clauses
  failed. Swarm71 measures (snapshot ~09:21 PST;
  swarm72 siblings already editing, t8 generator
  mtime moving): prep:gate 3:1 vs swarm70 baseline
  4:0 — gate artefact 1, the t4 cond2 emit
  (1/10 in effect): `drafts/gen_cond2_bridge.py`
  sha b31c30b4…, bridge
  `drafts/h2_stoll_cond2_bridge.lean` 69 theorems
  incl. `cond2_t4_im_eq_pi2Gamma` (:1435), sha
  0bc6d5d3…, `drafts/gen_cond2_t4_check_20261220.log`
  RESULT check PASS byte-identical, t4 s=1
  vacuous — generator-checked bytes, NOT
  Lean-checked (serialized check still owed, no
  closed claim). Prep 3: t8 promotion generator
  skeleton (2/10, author did not run it, no
  emitted t8 promotion file on disk — script sha
  alone is not a gate artefact), phi generator
  addendum (3/10, py_compile only, phi bridge
  unchanged 9d857cb2…, emit/check still owed),
  t4 disposition prep (8/10, decision form, main
  pick owed). Remaining 6 slots folds/bookkeeping
  (STATUS 4/10, status sheet, plan 6/10,
  OBLIGATIONS 7/10, README 9/10, agents 10/10),
  so non-gate:gate is 9:1 — quote both ratios,
  never the flattering one alone. Opening clause
  FAIL: none of the three prep slots opens with
  dated gate-artefact existence + live-sheet count
  + superseded sentence (t4 prep opens ceiling/
  sources; t8/phi open skeleton/addendum scope).
  Record clause FAIL: no slot list records a
  refused-as-sheet conversion, though two
  conversions happened in effect (t4 design→emit,
  t8 audit-prep→generator skeleton) — unrecorded,
  so integration still cannot count conversions
  without archaeology, the exact swarm71-predicted
  failure. STATUS-first partial: STATUS as-of
  09:13 PST was newest fold, but the 09:18 t4 emit
  already falsifies its "bridge still 68 theorems,
  designed not landed" lines — fold lag in
  miniature, next fold lands bridge69 + check log
  before any new prep. START-token UNMEASURED (no
  CAS launch); pre-state record still UNMEASURED.
  Carried UNMEASURED: phi emit/check, Lean
  mutation template/zero-bare, CAS-token/
  checkpoint/LANDING/sibling, t15 fork, gate
  amendment B. Rule tightened in Brief item 7
  reading: an unrun generator skeleton counts
  prep, not gate, however complete its asserts —
  gate requires the RESULT/check log or emitted
  bytes; and the slot list with conversions is a
  named artefact the integrating fold cites, not
  reconstructs. Measure next (swarm72): prep:gate
  vs 3:1 with both ratios quoted, every prep
  opening clause present or slot refused, slot
  list recording conversions citable, STATUS fold
  of bridge69 before new prep, t8/phi generators
  run to RESULT or still counted prep, serialized
  Lean check of bridge69. Friction footer:
  trouble — the first gate artefact landed after
  the folds that describe it, so every fold is
  stale on the swarm's best news, and slot
  identities for 1/3/5 had to be reconstructed
  from mtimes/headers because no slot list
  exists; guess — folds are staffed in parallel
  with gate slots and cannot cite same-swarm
  landings they cannot see, so fold lag is
  structural, not careless; rule — skeleton=prep
  until run, conversions recorded in a citable
  slot list, gate landings get a same-swarm
  STATUS delta or are labelled landed-unfolded
  with path (Brief item 7); expected effect
  ratio is counted at integration in minutes,
  and the best news is never the stalest line.

- 2026-12-21 (swarm73 6/10, swarm72 measure +
  Dec20–21 gap): artefact ratio regressed,
  gap left an interrupted check. Swarm72 slots:
  prep 4 — t8 generator re-pin skeleton 1/10
  (`drafts/gen_t8_promotion.py` head, author did
  not run it; skeleton=prep per swarm72 rule),
  C1 design 2/10 (`drafts/c1_field_design.md:3`,
  "design sheet only"), C2 design 3/10
  (`drafts/c2_field_design.md:3`, same), Lean
  slot queue 9/10 (`drafts/lean_slot_queue.md:1`,
  queues, authorises nothing); folds/bookkeeping
  6 (STATUS 4/10, status sheet, plan 6/10,
  OBLIGATIONS 7/10, README 8/10, agents 10/10);
  gate artefacts from swarm slots 0. Prep:gate
  4:0, non-gate:gate 10:0 — worse than swarm71
  3:1 / 9:1 and back at the swarm70 baseline
  shape. Opening clause FAIL again (none of the
  four prep slots opens with gate existence +
  live-sheet count + superseded sentence) and
  record clause FAIL again (no citable slot list
  of refusals/conversions; slot identities again
  reconstructed from file heads/mtimes). The
  gate work happened in the main slot after the
  swarm, 2026-12-20 ~09:26–09:30 PST: bridge69
  Lean check EXIT:0
  (`drafts/check_20261220_cond2_bridge_t4gate.log`),
  axioms EXIT:0
  (`drafts/axioms_20261220_cond2_bridge69.log`),
  t8 finite EXIT:0
  (`drafts/check_20261220_t8_finite.log`), both
  t4 mutations EXIT:1 binding
  (`drafts/mutation_20261220_bridge69_t4_cols4.log`,
  `drafts/mutation_20261220_bridge69_t4_d0.log`),
  phi t10 split emit CHECK OK byte-identical
  sha e98d6cac… (`drafts/gen_phi_t10_split_20261220.log`)
  — real gate artefacts, but main-held, so they
  do not retroactively fix swarm72 allocation.
  Dec20–21 gap: usage limit stopped scheduled
  work after Dec20; Jason's instructed push
  landed as d273821 (head on resume, superseding
  the "push pending / head 14cc796" state);
  STATUS as-of still 2026-12-20 ~09:20 PST
  (swarm72 4/10), i.e. stale against the
  09:26–09:30 main-slot logs above — fold owed
  before quoting STATUS. Interrupted-slot
  detection applied to the phi check:
  `drafts/check_20261220_phi_t10_split.log` is
  START 2026-12-20T17:30:41Z + sha e98d6cac… +
  MemAvailable only, no EXIT/RESULT — scored
  interrupted, no Lean verdict (never PASS by
  silence, never partial credit for the check);
  the emitted phi bytes are the partial artefact,
  sha-audited via the gen log, and the serialized
  phi Lean check re-queues ahead of new phi prep.
  Rule (Brief item 7, tightened): enforcement at
  spawn, not integration — prep brief lacking the
  opening triple or slot-list line is not spawned,
  converted at brief-writing with the conversion
  recorded then; plus gap-resume inventory
  (START-without-EXIT logs, head/push, STATUS
  as-of vs newest log) before new prep after any
  usage-limit/session gap. Measure next
  (swarm73): prep:gate vs 4:0 with both ratios,
  every prep opening present at spawn or slot
  converted-and-recorded, STATUS fold of the
  09:26–09:30 logs + d273821, phi serialized
  check EXIT landed or still interrupted-labelled.
  Friction footer: trouble — the artefact rule
  has now been measured FAIL on its record
  clauses twice while ratio regressed, i.e. a
  rule scored only at integration changes no
  allocation; and the gap froze STATUS mid-fold
  with a START-only log as the newest evidence;
  guess — briefs are written faster than the
  opening triple can be composed, so without a
  spawn-time refusal the triple will keep being
  skipped; rule — spawn-time enforcement +
  gap-resume inventory (Brief item 7); expected
  effect conversions are counted when decided,
  and no resumed session staffs prep on stale
  STATUS or a silent log.

## Superseded / do not use (prune list, 2026-12-19)

- Per-t exporter hand-copies: superseded by make_exporter.py +
  asserts. Legacy nfhilbert exporters: do not run.
- Placeholder-row GateCert drafts: superseded by Stage-1 exports.
- Detached/`setsid` heavy CAS (swarm9/37 rule): dead 2/2 at
  parent run end (swarm38); superseded by main-held in-run CAS
  (Brief checklist item 6). Do not launch CAS to outlive a run.
  Main-held alone is not restart-proof (swarm39): over ~5 min,
  checkpoint or chunk per Brief item 6, never held-and-hope.
- BHV-conditional labels: BHV is false as quantified and the
  sequence kill is unconditional; a label names the owed lemma
  instead (e.g. pronic_large_t).

## Credits and approvals

- Credit convention: theorem guidance by Gemini (Google) Neon High
  is credited in every submission derived from this work. The
  spectral-tail material additionally credits OpenAI (formalized
  cyclic spectral inequality, openai/math `d8a83e95f278`) and
  Tariolle (arXiv:2612.26449).
- Nothing committed, pushed, submitted, or posted to
  Left-to-Solve without Jason approval. Fetch first before any push; no force-push,
  no clobbering another agent work.
- Dead ends recorded in STATUS.md, plan.md, `dead_end.md`, and the
  task brief are not retried without a new idea, stated explicitly.


