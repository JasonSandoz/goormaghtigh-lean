# agents.md rules update draft — 2026-12-19 11:21 PST

Status: DRAFT for main-agent integration. This file does not edit
`agents.md`. Source: friction footers in `drafts/` through the
11:17–11:21 swarms, deduplicated against the current `agents.md`
trouble log. Nothing here is a mathematical claim; every rule is a
working rule with trigger, action, expected effect, and a measure,
per the self-improving loop already in `agents.md`.

## Headline finding: repetition means briefs, not the log, are failing

Several rules already in the trouble log were re-derived in later
footers because they never reached the swarm briefs:

- Splitting types at **all** ramified primes: proposed at t8,
  repeated at t12, t14, t18 (`branchA_t8_selmer_pipeline.md`,
  `branchA_t12_pipeline.md`, `branchA_t14_pipeline.md`,
  `branchA_t18_pipeline.md`). Three pipelines in a row blocked on it.
- Tool API traps inline in briefs: already logged; hit again
  (`branchA_t10_t11_field_data.md` factorint timeout kwarg).
- S + model bad primes with omissions justified: already logged;
  repeated in `c13_selmer_export.gp` footer.
- CAS log self-description / STATUS same turn: already logged;
  repeated in `obligations_h2_critical_rows.md`,
  `wall1_bnfcertify_semantics.md`.

Rule 0 (promote above the log): **a trouble-log rule is not applied
until it appears as a checklist line in the brief template for its
task type.** Main agent maintains per-type brief checklists
(field-data, pipeline, exporter, Coleman, wiring, status) inside
`agents.md`; spawning a swarm of that type copies the checklist
into every brief verbatim. Measure: count of footers re-proposing
an already-logged rule per swarm; target zero. A repeat is logged
as a brief-template defect, not as a new rule.

## Already covered — do not re-add, only enforce via Rule 0

False-quantification sanity check; copy adapted imports verbatim to
first green; small Mathlib-only drafts with exact check command;
quiesce swarm / memory pre-flight before Lean; full SHAs +
toolchain verify; provenance from source API; verify external
binaries; briefs name green lemma signatures; per-field OBLIGATIONS
rows at structure creation; briefs state installed tools / install
scope; targeted Mathlib greps + API inventory; external computation
claims ship tool/version/params/GRH flag; dimension claims need
normalisation declaration; computation briefs name cert fields;
primary locators for undefined symbols; gp scripts end `quit;`;
CAS logs self-describe, STATUS same turn; design docs state
assembly-consumed certificate strength; import-closure lint;
normalisation before constant comparison; API traps inline
(sympy `factorint` no timeout kwarg, filter p>0, `integral_basis`
unreliable deg>=35 / odd index); one name per slice; script changes
ship dry-run mode; S + model bad-prime set in pipeline briefs;
disjoint scopes; agents trust brief head/scope, no git status.

## New rules — briefs in general

1. **Inputs vs discharged, per hypothesis.** Trigger: any
   bridge/design brief naming a target theorem to instantiate.
   Action: brief lists, per hypothesis of the target, whether it
   is an input to be supplied (and by whom) or discharged inside
   the draft; exact consumer theorem signatures are copied into
   the brief, plus prerequisite module renames.
   Evidence: `pronic_bridge_design.md` (orientation inputs hidden
   by "instantiate collapse"), `pronic_general_k_bridge.lean.txt`.
   Effect/measure: no draft returns with a silently-labelled field
   the brief thought was proved; count labelled fields not named
   in the brief, target zero.

2. **Named theorem = exact form + conclusion strength + radical.**
   Trigger: brief invokes a named theorem/pairing/bypass (Stoll,
   Cassels–Tate, BHV). Action: state the exact theorem form,
   what the conclusion actually is (e.g. saturation, not
   disk-empty), the radical/kernel of any pairing, and one
   calibration case with known answer.
   Evidence: `stoll_bypass_design.md`, `cassels_tate_target.md`
   (naive CT matrix identically zero; rank formula backwards;
   C7 `[0]` calibration), `mw_generators_rank_gt1.md`.
   Effect/measure: sign/direction errors caught at design time;
   count design corrections of the form "formula was backwards".

3. **Count-outcome table for search briefs.** Trigger: generator /
   point / divisor search. Action: brief states s, r range,
   parity constraint, and the full table: classes found k ->
   what is certified about r and about finite index (they differ:
   C19 k=4 forces r=6 but rank-5 subgroup is still infinite
   index), plus GRH/certify status of the field data and height
   budget, up front.
   Evidence: `c13_generator_search_design.md`,
   `c19_generator_search_design.md`.
   Effect/measure: no search launched against a target count that
   cannot feed the consumer; no parity trap discovered post-hoc.

4. **Canonical owner + interim resting point for wiring.**
   Trigger: wiring/assembly patch brief. Action: name the
   canonical definition owner for every shared list/structure
   (three competing `pronic19` definitions slowed
   `assembly_wiring_patch.md`) and the interim resting point
   (fields-kept vs fully discharged) before patch design.
   Effect/measure: patch applies without a mid-swarm definitional
   decision; count competing definitions found per wiring draft.

5. **Status briefs name last integrated section.** Trigger:
   STATUS/plan/README update draft. Action: brief states the last
   STATUS section already integrated; draft is purely additive
   from there, with a do-not-write list for in-flight results
   (no Selmer dims as computed, no unconditional h_K, no lead-gate
   pass before logs exist).
   Evidence: `status_update_1117.md`.
   Effect/measure: no re-diffing integrated text, no stale
   in-flight claim; count status lines corrected after integration.

6. **Superseded pointer same turn.** Trigger: a CAS log or check
   supersedes a draft's feasibility/claim. Action: main agent adds
   a one-line superseded-by pointer at the top of the old draft
   in the same turn; critical-path obligations rows update same
   turn a check/CAS log lands (STATUS alone is not the ledger).
   Evidence: `wall1_c19_selmer_pipeline.md`,
   `obligations_h2_critical_rows.md`.
   Effect/measure: agents stop re-deriving settled facts from
   stale prose; count footers citing a superseded draft.

## New rules — field data and pipelines

7. **Field-data checklist is mandatory and complete.** Trigger:
   any field-data brief. Action: brief carries the checklist
   verbatim: disc (factored or explicitly partial), index, basis,
   signature, ramified primes, **splitting types at all ramified
   primes regardless of size** (mod-p factorisation at p~1e13 took
   1.6s; P~3e16 took 0.37s), norms, threshold, sibling draft to
   template from, and which sibling t is already computed
   (t13=C13: import, do not recompute).
   Evidence: `branchA_t6_field_data.md` (checklist worked, keep),
   t8/t12/t14/t18 repeats, `branchA_t12_t13_field_data.md`.
   Effect/measure: pipeline agents never block on missing
   splitting; count pipelines with symbolic |S_K| for this reason.

8. **Degree cutoffs and timeboxes stated in the brief.**
   Trigger: field-data brief deg>=25. Action: brief prescribes
   the method per degree band and a per-step time budget:
   deg>=31 closed-form discriminant, Newton irreducibility,
   h-derivative signature, tame-2 index deduction, ECM for the
   odd part; forbid SymPy `discriminant`/`count_roots`/
   `integral_basis`/plain `factorint` above their proven bands
   (integral_basis works <=21, dead at 35); deg>=35 partial
   factorisation + index-unknown is an acceptable deliverable
   with Pollard/ECM timebox stated; `python -u` always.
   Evidence: `branchA_t16_t17_field_data.md`,
   `branchA_t18_t19_field_data.md`, `branchA_t20_t21_field_data.md`,
   `branchA_t14_t15_field_data.md`.
   Effect/measure: no agent burns a slot on a stalled CAS call;
   count killed/timed-out light computations per swarm.

9. **Pipeline brief states completeness, queue, gate-0.**
   Trigger: per-t pipeline brief. Action: state whether the field
   draft is complete or which pieces are missing; queue position
   and any pre-registered CAS timebox (outlier fields: smallest S
   vs largest disc); gate-0 checks before spend (composite degree
   -> subfields/quotient check, t14); for 3|t, whether c3 is
   symbolic until `idealprimedec` and which earlier 3|t curve
   prices the v=3 treatment; anchor valuation equations written
   as sum f_i v_i = v_p(N) with residue degrees named (e/f
   confusion is silent and flips pinning, t9); matrix-size formula
   dim = t + |S_K| and threshold in the brief, not re-derived.
   Evidence: `branchA_t14/15/16/17/9_pipeline.md`,
   `branchA_pipeline_generalization.md`, `branchA_t6_pipeline.md`.
   Effect/measure: pipeline draft contains no symbolic dimension
   the brief could have pinned; count guessed numbers per footer.

10. **General formula behind every target number.** Trigger:
    per-t pipeline/export draft. Action: every target (beta span,
    matrix size, rank) ships with the general formula it came
    from, so the general script and sibling t drafts reuse it
    instead of reverse-engineering.
    Evidence: `selmer_export_general.gp` footer,
    `wall1_c7_selmer_pipeline.md` (expected dimension table).
    Effect/measure: generalisation drafts stop reconciling three
    divergent conventions by hand.

## New rules — exporters and CAS scripts

11. **Pre-run gates land in the script same swarm, or are named
    in every consumer brief.** Trigger: a design doc adds a
    required export component (Stoll sigma matrix). Action: either
    the exporter patch is in the same swarm, or every per-t
    pipeline brief lists it as a named pre-run gate; a serialized
    run must never silently forfeit a test that needs the matrix,
    because retrofitting reruns the whole pipeline.
    Evidence: `branchA_t10_pipeline.md`, `branchA_t11_pipeline.md`,
    `stoll_bypass_design.md`, `sigma_export_patch.md`.
    Effect/measure: zero expensive runs missing a required matrix.

12. **GP scripts: syntax-check (definitions-load) before "ready".**
    Trigger: any `.gp` exporter delivered. Action: light
    definitions-load / main()-removed syntax pass plus extracted
    helper toy-tests (F2 solver, JSON helpers) run and reported;
    top-level multi-line statements syntax-error in `gp -q file`
    (multi-line parses only inside function bodies), nested
    braces / trailing comments / reserved `theta` are known traps
    listed in the brief; PARI return shapes pinned from toy runs
    (`bnfisunit` order, `bnfisprincipal` generator coords,
    `nfhilbert` convention), never assumed.
    Evidence: `sigma_export_patch.md`, `c7/c13/c19_selmer_export.gp`
    footers.
    Effect/measure: first serialized CAS run reaches mathematics,
    not parse errors; count parse failures in CAS logs, target zero.

13. **Pairing matrices state spanning side and certificate.**
    Trigger: any pairing/sigma matrix design. Action: state which
    side (rows/columns) must span, the rank gate, and how spanning
    is certified in the export (augmented columns; ambient-only
    rank gate 2t+1 is unattainable in general — toy rank stuck
    4/7, augmented 7/7). Incomplete/G0-fail exported as flags,
    never abort an expensive Selmer run.
    Evidence: `sigma_export_patch.md` §1.
    Effect/measure: no unattainable acceptance gate in a run brief.

14. **Zero-slack t: exploratory export before threshold assertion.**
    Trigger: exporter run where ker above threshold is a live
    outcome. Action: script exports the matrix with PASS/FAIL in
    the RESULT line, or the run pattern is exploratory
    (`SELMER_THRESHOLD=99`) then canonical strict rerun; a failing
    t must not export nothing. General-script header states the
    pattern; S pinned explicitly so a wrong index prediction
    surfaces as mismatch, not silent ambient change.
    Evidence: `zone3_t4_t5_export_design.md`,
    `branchA_t11_pipeline.md`, `branchA_t10_pipeline.md`.
    Effect/measure: every expensive run yields a verifiable matrix
    regardless of outcome.

15. **One export schema, verbatim.** Trigger: any Selmer exporter
    or verifier. Action: schema version + flag vocabulary
    (CERTIFIED / CERTIFIED-QUOTIENT / GRH-CONDITIONAL) stated in
    one place; per-t scripts adopt schema v2 verbatim (key names,
    witness counts pinned before the exporter is written);
    verifier spec states which conditions are canonical-only vs
    always-on; schema mismatch fails loudly, never guessed at.
    Evidence: `generic_selmer_verifier.py`,
    `c7_selmer_export_verifier.py`, `zone3_t4_t5_export_design.md`.
    Effect/measure: verifier runs on first real export without a
    schema-reconciliation round.

16. **Export coefficients, not counts.** Trigger: computation
    feeding Lean instantiation. Action: logs/exports dump fu / zk
    coefficients in Lean-ready rows at computation time, plus
    downstream-needed evaluations (alpha element evaluations /
    denominator data for sieves), so instantiation is
    transcription.
    Evidence: `branchB_instantiation_skeleton.lean.txt`,
    `c13_generator_search_design.md`.
    Effect/measure: no CAS rerun solely to recover coefficients.

## New rules — Coleman and known points

17. **Model, coordinate order, known-points pointer in every
    brief.** Trigger: Coleman/Selmer/sieve brief. Action: state
    model + coordinate order (desk (y,x) vs Sage (X,y) vs Cantor
    (u,v)), transformation to desk letters in the file header,
    known-points pointer (`known_points_table.md`), and endgame
    congruence slice explicitly (Branch A y%12=0 gives no mod-p
    restriction; Branch B single-disk intuition does not transfer).
    Evidence: `known_points_table.md`, `coleman_alt_prime_3divt.md`,
    `zone3_t4_t5_pipeline.md`, `t3_small_curve_pipeline.md`.
    Effect/measure: no disk/gate design built on the wrong slice
    or coordinate order.

18. **Claimed known points ship substitution checks.** Trigger:
    any draft naming a rational point / verification point.
    Action: both sides evaluated in the draft; fallback sketches
    verify named points lie on the curve before use. `(2,90)` on
    C7 was false and voided its verification use.
    Evidence: `known_points_table.md`, `coleman_p3_redesign.md`.
    Effect/measure: one-line check kills false points at writing
    time; count false points found by later audits, target zero.

19. **Gate type and tail factor per disk.** Trigger: Coleman
    bridge brief/draft. Action: state per disk the gate type
    (known-point c1-unit vs other-disk c0-unit), centre/parameter,
    lead condition in valuation form `v_p(c_m)=...`, and the exact
    tail factor each gate consumes — tail shape is where a
    false-as-stated field hides (uniform u^2 tail false on
    other disks; uniform 5K makes the c1 gate prove nothing).
    Also state which subgroup log rows come from, its finite-index
    certificate and p-part saturation status; rows are only as
    honest as that certificate.
    Evidence: `coleman_p5_bridge_draft.lean.txt`,
    `coleman_p3_redesign.md`, `mw_generators_rank_gt1.md`.
    Effect/measure: bridge fields pass false-quantification audit
    first time; count tail/gate restatements after check.

## New rules — Lean wiring and generated files

20. **Counterexample re-test at every repair.** Trigger: repair
    of a labelled hypothesis. Action: re-test the recorded
    counterexample itself, not just its shape, plus degenerate
    values for every variable (Q=0, R=0); the BHV Q=0 hole
    survived a repair round that targeted the shape. Quantifier
    audit at creation and at every repair.
    Evidence: `bhv_pronic_audit.md`, `bhv_q_repair_patch.md`.
    Effect/measure: no false hypothesis survives a repair;
    count labelled fields found false after first use.

21. **Concatenated check copies declare regeneration.** Trigger:
    `*_check.lean` or any concatenated copy of a source file.
    Action: header states the regeneration command; a source
    patch lists every copy as a hunk or regenerates it; stale
    copies and logs with `sorryAx` are never cited.
    Evidence: `bhv_q_repair_patch.md`.
    Effect/measure: no patch silently strands a second home for a
    false statement.

22. **Module-rename briefs state importers, namespace traps,
    harness capability.** Trigger: rename/import fix. Action:
    brief lists all importers with line numbers, namespace-open
    traps one level deeper (Qadic/QAdic), whether the check
    harness can build local deps at all (rename correctness is not
    checkability), and lint covers `open <Namespace>` resolution,
    not just module existence; skeleton files are not importable
    under the canonical module name.
    Evidence: `hensel_split_fix_patch.md`, `hensel_module_fix.md`.
    Effect/measure: rename lands checkable in one serialized pass.

23. **Whole-file replacement patches ship mechanical extraction.**
    Trigger: patch replacing a whole file (check script). Action:
    extraction command + content asserts, never hand-copy
    instructions; apply doc names the single source of truth and
    does not duplicate the payload; lint-only/dry-run tests with
    exact expected exit codes before any Lean.
    Evidence: `h2_check_extension_apply.md`,
    `h2_check_extension_patch.md`.
    Effect/measure: apply is mechanical and drift stops the apply,
    not the check.

24. **Generated headers state count decomposition.** Trigger:
    generated Lean/coverage file. Action: header states
    named-theorem count and generic-family count separately
    (863 vs 538 frontier discrepancy), partition arithmetic
    printed by the generator, so coverage never needs
    re-derivation by parsing.
    Evidence: `closed_small_assembly_script.py`.
    Effect/measure: coverage claims auditable from the header.

25. **Omitted-field drafts name the replacement slot.** Trigger:
    generalisation draft deliberately omitting a structure field.
    Action: header names the intended replacement structure, so
    the next agent designs into a named slot instead of
    rediscovering the omission.
    Evidence: `rank_lower_bound_c7.md`.
    Effect/measure: no orphaned obligation with no home structure.

## New rules — externally supplied snippets and statements

26. **Audit before paste, however authoritative the source.**
    Trigger: externally supplied code/statement offered as
    copy-paste (sigma-matrix GP snippet, pronic non-Wieferich
    bridge suggestion, 2026-12-19 11:19/11:21). Action: before it
    enters an exporter or Lean file, check against the repo's own
    design and consumer signatures: does it compute the object
    the design requires (valuation rows alone are not local
    square-class characters; unit characters / precision at the
    ramified prime must be present and priced), are
    sign/normalisation conventions the repo's (theta vs z, D0
    anchor, torsion counting), are degenerate cases excluded by
    the statement as quantified (Q=0 class), and does any named
    divisibility condition match the existing consumer theorem
    rather than a new invented one. Toy-calibrate on a known case
    (C7 / t=3) before C13/C19. Discrepancies are reported to Jason
    with the audit, not silently patched or silently adopted.
    Effect/measure: external help accelerates without importing a
    second, incompatible convention; count convention collisions
    found after integration, target zero.

27. **Tool-availability briefs state probe scope.** Trigger:
    brief asking whether a tool is available/installable. Action:
    state whether read-only probes (`which`, `apt-cache`, `free`,
    `df`) are in scope and whether the answer may recommend an
    install for main-agent/Jason approval; installs that pin
    shared environment (python version) are stated as constraints
    before the install command is chosen.
    Evidence: `sage_availability.md`; Sage install failed on
    python=3.14 pin, retry in python=3.12 env.
    Effect/measure: no install attempt fails on a discoverable pin.

## Proposed trouble-log entries (condensed, for main agent)

- 2026-12-19: rules re-proposed in footers because briefs never
  carried them (splitting-at-all-ramified x4). Rule 0: per-type
  brief checklists in agents.md, copied verbatim into briefs;
  repeat footer = brief-template defect.
- 2026-12-19: BHV Q=0 hole survived a repair; three pronic19
  definitions; concatenated _check copy stranded. Rules 20, 4, 21.
- 2026-12-19: sigma matrix designed after exporters written;
  GP top-level multi-line parse trap; ambient rank gate
  unattainable. Rules 11, 12, 13.
- 2026-12-19: zero-slack exporter asserts threshold before export,
  failing t exports nothing. Rule 14.
- 2026-12-19: false known point (2,90); coordinate-order and
  slice-transfer confusion. Rules 17, 18.
- 2026-12-19: CT formula backwards, naive matrix zero; Stoll
  conclusion is saturation. Rule 2.
- 2026-12-19: deg>=31 SymPy stalls; integral_basis dead at 35.
  Rule 8 degree bands + timeboxes in brief.
- 2026-12-19: external copy-paste snippets carry foreign
  conventions. Rule 26 audit-before-paste with toy calibration.

## Prune / merge candidates in current agents.md

- Trouble-log entries now fully promoted into sections above the
  log (minimal imports, false quantification) can shrink to
  one-line pointers at next review, per loop step 7.
- Overlapping entries (CAS log self-description appears twice in
  substance; API traps twice) merge into the brief checklists of
  Rule 0 and leave the log as history only.

## Friction footer

- Slowed by: ~60 friction footers across drafts with heavy
  duplication against the existing trouble log; separating
  genuinely new rules from repeats required reading both. Several
  pipeline drafts (t20/t21) were still landing during writing, so
  their footers may add rules not captured here.
- Guessed: which rules main agent will promote vs log-only;
  ordering by task type rather than by observed cost.
- Rule that would help: friction footers tag each proposed rule
  `new` vs `repeat-of-logged` at writing time, so the rules-update
  pass is deduplication by tag, not by re-reading every footer —
  and a repeat tag automatically flags the brief template (Rule 0).
</content>
