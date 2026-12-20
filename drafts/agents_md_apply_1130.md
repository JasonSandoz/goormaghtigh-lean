# agents.md apply sheet — 2026-12-19 11:30 PST

Exact additions for main agent to apply to `agents.md` only.
Nothing here is applied yet. Source: `drafts/agents_rules_update_1121.md`
(27 rules, deduplicated against the current trouble log) plus
11:21–11:30 evidence: σ-patched exporters + t=3 toy validation,
Sage 10.10 working, Coleman lead gate FAIL at P* with ramified-disk
route (`drafts/coleman_ramified_disk_route.md`), pronic orientation
134 patterns classified, idealstar cross-check design, CAS queue
plan with certify timeout expiry, Magma unavailable (Jason, 11:22).

Apply order: §1 insertion, §2 insertion, §3 trouble-log append,
§4 prune edits. Verify after applying: headings unique, no rule
duplicated verbatim from the existing log, line count grows by
roughly the inserted blocks and nothing else changes.

## 1. Insert after Swarm rule, before `## Lean check rule (strict)` (line 42)

```markdown
## Brief checklist rule (2026-12-19)

- A trouble-log rule is not applied until it appears as a checklist
  line in the brief template for its task type. Main agent copies
  the checklist below into every swarm brief of that type verbatim;
  agents do not rediscover logged rules. A friction footer
  re-proposing an already-logged rule is logged as a brief-template
  defect, not as a new rule. Footers tag each proposed rule `new`
  or `repeat-of-logged` at writing time.
- Every brief, all types: disjoint named file(s) only; head/scope
  trusted, no git status; installed tools + versions and install
  scope; exact consumer signatures and, per hypothesis, whether it
  is an input (and whose) or discharged inside the draft;
  prerequisite module renames; sibling drafts to cite, not redo;
  friction footer required.
- Named theorem/pairing/bypass briefs: exact theorem form, actual
  conclusion strength (e.g. Stoll = saturation, not disk-empty),
  radical/kernel of any pairing, one calibration case with known
  answer. Sign/direction errors are caught at design time.
- Search briefs: s, r range, parity constraint, full count-outcome
  table (classes found k -> what is certified about r and about
  finite index; they differ), GRH/certify status, height budget.
- Wiring briefs: canonical definition owner for every shared
  list/structure, interim resting point (fields-kept vs fully
  discharged) named before patch design.
- Status briefs: last STATUS section already integrated named;
  draft purely additive from there, with do-not-write list for
  in-flight results. Superseded drafts get a one-line
  superseded-by pointer the same turn a log supersedes them;
  critical obligations rows update the same turn a check/CAS log
  lands.
- Field-data briefs: checklist verbatim — disc (factored or
  explicitly partial), index, basis, signature, ramified primes,
  splitting types at ALL ramified primes regardless of size,
  norms, threshold, template sibling, sibling t already computed
  (import, do not recompute). Degree bands + per-step timeboxes:
  deg>=31 closed-form discriminant, Newton irreducibility,
  h-derivative signature, tame-2 index deduction, ECM odd part;
  forbid SymPy discriminant/count_roots/integral_basis/plain
  factorint above proven bands; python -u always. Disc cofactor
  unsplit = named ECM gate in the brief; Pollard failure triggers
  ECM in the same brief, not a later swarm.
- Pipeline briefs: field-draft completeness or missing pieces,
  queue position + CAS timebox, gate-0 before spend (composite
  degree -> subfields/quotient), 3|t c3 symbolic-or-pinned and
  which earlier 3|t curve prices v=3, S + model bad-prime set
  with omissions justified, dim = t + |S_K| and threshold stated,
  anchor valuations as sum f_i v_i = v_p(N) with residue degrees
  named, general formula behind every target number.
- Exporter/CAS briefs: pre-run gates (e.g. Stoll sigma matrix)
  land in the script the same swarm or are named in every
  consumer brief — a serialized run never silently forfeits a
  test needing a missing matrix. GP scripts ship a
  definitions-load syntax check + extracted helper toy-tests
  before being called ready (top-level multi-line statements and
  multi-line unbraced defs syntax-error in gp -q file; nested
  defs, trailing comments, reserved theta are known traps; PARI
  return shapes pinned from toy runs, never assumed; gp exits 0
  on syntax error, missing RESULT line is the signal). Pairing
  matrices state spanning side, rank gate, and spanning
  certificate (augmented columns; ambient-only 2t+1 gate is
  unattainable); incomplete/G0-fail exported as flags, never
  abort an expensive run. Zero-slack t exports the matrix with
  PASS/FAIL in RESULT, or exploratory threshold=99 then canonical
  rerun; S pinned explicitly. One export schema verbatim, flag
  vocabulary CERTIFIED / CERTIFIED-QUOTIENT / GRH-CONDITIONAL;
  schema mismatch fails loudly. Export coefficients, not counts.
  Every export schema ships with its Lean consumer template
  written before the exporter runs. Script headers state hard
  timeout + review point + expiry fallback; long certify launches
  record timeout/expiry in STATUS at launch. One heavy CAS job
  at a time; verifier runs inside the same slot.
- Coleman briefs: model + coordinate order (desk (y,x) vs Sage
  (X,y)), transformation in file header, known-points pointer
  (drafts/known_points_table.md), endgame slice explicitly
  (Branch A y%12=0 gives no mod-p restriction). Claimed known
  points ship substitution checks. Per disk: gate type
  (known-point c1-unit vs other-disk c0-unit), centre/parameter,
  lead condition in valuation form, exact tail factor consumed,
  subgroup log rows come from + finite-index certificate +
  p-part saturation status. Sage specifics: Coleman methods live
  on HyperellipticCurve_padic_field via change_ring(Qp(p,prec)),
  not the QQ curve; Sage refuses non-monic f and h!=0, use the
  scaled monic model (u=4X, W=4^t V) with point/differential
  conversion recorded; polynomial variable must be 'x';
  basis length is 2g, annihilator rows length 2g; endpoint disk
  type stated up front (Weierstrass-residue centre breaks both
  Frobenius and Teichmuller algorithms — split via a rational
  Weierstrass point in the disk, tiny + Coleman, or subdisk
  refinement; never silently move the centre). Lead-gate failure
  is reported as failure with valuations, never rounded to a pass.
- Lean wiring/generated briefs: counterexample re-tested itself
  at every repair of a labelled hypothesis, plus degenerate
  values for every variable (Q=0 class); concatenated *_check
  copies declare regeneration command in header and every source
  patch lists copies as hunks; module-rename briefs list all
  importers with line numbers, namespace-open traps, and whether
  the harness can build local deps at all; whole-file replacement
  patches ship mechanical extraction + content asserts, never
  hand-copy; generated headers state named-theorem vs
  generic-family counts separately with partition arithmetic;
  omitted-field drafts name the replacement structure slot.
  Certificate briefs state the exact Lean predicate each exported
  field discharges; do not formalise a class group when a
  two-generator fragment (ClassEq chains) carries the kill.
- External snippets/statements: audit before paste, however
  authoritative. Check it computes the object the design requires
  (valuation rows alone are not local square-class characters),
  conventions are the repo's (theta vs z, D0 anchor, torsion
  counting), degenerate cases excluded as quantified, named
  conditions match the existing consumer theorem, and toy-calibrate
  on a known case (t=3/C7) before C13/C19. Discrepancies reported
  to Jason with the audit, not silently patched or adopted.
  Tool-availability briefs state probe scope and environment pins
  before an install command is chosen. Escalation gates naming
  external tools state access status (have/asked/no) in the gate;
  Magma: asked 2026-12-19, no licence — gates pruned, do not
  re-propose without new access evidence.
```

## 2. Insert after Documentation rule, before `## Left-to-Solve` (line 72)

```markdown
## CAS queue rule (2026-12-19)

- Serialized CAS queue is planned in drafts/cas_queue_plan.md:
  one heavy job, pre-flight free memory + script sha256 + env in
  log, timeout + RESULT/EXIT, verifier in the same slot, certify
  separable from Selmer exports, no silent flag upgrades, no
  parameter-free rerun of an expired slot. Expiry of a timebox is
  a decision point recorded in STATUS the same turn (e.g.
  bnfcertify C13 timeout 3600 expires ~11:52 PST 2026-12-19:
  quotient certify vs longer rerun is an explicit decision, not a
  default). Marginal ker = t-2 outcomes follow
  drafts/branchA_marginal_ker_fallback.md ordering; per-t
  pipelines point there in one line.
```

## 3. Append to trouble log, before `## Credits and approvals` (line 266)

```markdown
- 2026-12-19: rules re-proposed in footers because briefs never
  carried them (splitting-at-all-ramified x4, API traps, S+bad
  primes, CAS-log discipline). Rule: brief checklist rule above;
  repeat footer = brief-template defect, tagged repeat-of-logged.
- 2026-12-19: BHV hypothesis false as quantified (Q=0), hole
  survived a repair; three competing pronic19 definitions;
  concatenated _check copy stranded a second home. Rules:
  counterexample re-test at repair, canonical owner + resting
  point, regeneration headers (checklist above). Pronic19 needs
  no BHV: non-Wieferich sequence kill + orientation bridge;
  134 patterns classified, u-order kills need ClassEq-chain
  certificates, not Cl(O_y) formalisation.
- 2026-12-19: sigma matrix designed after exporters written;
  GP top-level multi-line parse trap in all four exporters;
  ambient rank gate unattainable (toy 4/7, augmented 7/7);
  zero-slack exporter asserted threshold before export. Rules:
  pre-run gates same swarm, definitions-load syntax check,
  spanning certificate, exploratory export (checklist above).
  General exporter toy-validated t=3: kerDim=1, sigma_rank=7/7,
  cond1=1, g0ok=1; five real bugs caught there, not in CAS slot.
- 2026-12-19: false known point (2,90) on C7; coordinate-order
  and slice-transfer confusion; CT formula backwards and naive
  matrix identically zero; Stoll conclusion is saturation.
  Rules: substitution checks, model/slice in brief, named
  theorem exact form + calibration (checklist above).
- 2026-12-19: Sage install failed on python=3.14 pin, then gap
  missing from PATH; Coleman methods empty on QQ curve (live on
  padic field after change_ring), non-monic and h!=0 models
  refused, ring variable name trap, basis length 2g not g.
  Rule: Coleman brief checklist above; probe constructs HK and
  lists methods there before any integral is promised.
- 2026-12-19: Coleman lead gate v3(c0)=0 FAILS at C7 P*
  (primitive rows v3(c0) in {1,2}); P* in ramified residue disk
  breaks Sage Frobenius and Teichmuller. Working route: split
  via Q3-rational Weierstrass point in disk, tiny + Coleman,
  algorithms agree. Subdisk refinement is the fallback:
  valuation tables first (odd v3(f) kills a class outright),
  then dominance gate per surviving class; slice congruence
  cycles through residue classes (y=20 mod 36 hits 20,2,11
  mod 27), so a class kill is never a slice kill until CRT
  compatibility is checked. Rule: endpoint disk type + exact
  Sage model in every Coleman brief; gate failure reported with
  valuations same turn.
- 2026-12-19: external copy-paste snippets carried foreign
  conventions (sigma valuation-only rows, theta/z conflation,
  Phi_19 exponent confusion: 19 is base count, not exponent).
  Rule: audit-before-paste with toy calibration (checklist
  above); idealstar coordinates are cross-check only, gated on
  C7 timing, cycmod does not quotient by squares, alarm
  interrupts are not catchable by iferr so no internal timeout.
- 2026-12-19: status draft 11:17 never applied, superseded by
  11:26 sheet; three drifting obligation ledgers. Rules: status
  briefs name last integrated section, apply or explicitly defer
  same turn; one obligations ledger, draft row files carry
  expiry lines, merge per drafts/obligations_merge_plan.md.
```

## 4. Prune / merge edits (exact, optional at same apply)

- In trouble log, entries fully promoted above (minimal imports,
  false quantification) shrink to one-line pointers at next
  review per loop step 7; do not delete history in this apply.
- Overlapping CAS-log/API-trap entries merge into the brief
  checklist; log remains history only. No other deletions.
- Do-not-add list: anything in the already-covered list of
  `drafts/agents_rules_update_1121.md` — enforce via checklist,
  do not re-log.

## Friction footer

- Slowed by: 27-rule draft plus nine post-11:21 evidence items
  (lead-gate failure, ramified-disk route, Magma-no, certify
  expiry) needing folding into checklist lines rather than new
  sections; anchors re-verified against current headings.
- Guessed: main agent applies §1–§3 verbatim and defers §4
  prune to next review; checklist length is long but copy-paste
  is the point.
- Rule that would help: apply sheets state anchor line + heading
  for every insertion and a post-apply verification line, so
  integration is mechanical and drift stops the apply.
