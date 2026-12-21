# swarm79 8/10 — Coleman t8 next-step readiness (gate order)

Scope ONLY this file. NO Lean/git/heavy CAS/dispatch; generator not
run, patch not applied, no main pick filled. Source:
`drafts/swarm78_coleman_t8_next.md` (ordered steps §1, owed fills §2,
acceptance §3), re-verified read-only this slot against the tree.

## Verdict: READY for main to start at Gate 1; NOT ready to open slot

State unchanged since swarm78 (checked 2026-12-21, read-only):
- `drafts/gen_t8_promotion.py`: 668 lines, sha256
  `5acbd8f167f03a347460cc616692337ed0614ffda7c101d78a8ab6c6c710117b`
  — matches swarm78 §1.2 pin exactly. No drift; patch hunks still
  applicable as issued (once §1.1 text fixes land).
- `FACTUAL_LABEL_LINES` absent from generator: patch NOT applied.
- All 11 main picks still `None` (MAIN_LABELS L1/L3/S1a/S1b/S1c/shape
  L151–156; MAIN_DECISIONS b1_b2_disposition /
  fused_field_name_statement / p0_gate_field_name / build_mechanism /
  lead_spec_source L159–163); `emit_fused()` refusal intact (L558–559).
- swarm78 §1.1a defect still present at source in BOTH files:
  `kerSigmaDim=0 sigmaD0_nonzero=1` at
  `coleman_t8_gen_labels_patch.md:39` and
  `coleman_t8_labels_fill.md:36`. Nothing has propagated further;
  fixing at source still kills it once.

Ceiling unchanged: "both halves landed, promotion owed"; Stage-1
exports=4 (C7,C13,C19,t8), promotions/true-Ann=0, Coleman-closed=0,
H2 open. Gate=alpha0-unit/c_e discharged on alpha0-unit disjunct only
(c_e not computed/not needed; j0 unused/insufficient; P0
necessary-not-sufficient). Finite layer ba005bcd…23a78 EXIT:0 is
finite-only, not promotion, and self-stales on any header change.

## Gate order (strict; no gate may start before prior exit criteria)

| # | Gate | Owner | Entry | Exit criteria | Ready? |
|---|------|-------|-------|---------------|--------|
| 1 | Fix patch-sheet text at source (swarm78 §1.1a–c, both files) | main | now | verifier clause split/dropped with named sources only; `stage1_kernel_dim=13 (!= Selmer kerDim=3)`; `s=3=kerDim`; gate parenthetical kept adjacent | **YES — start here** |
| 2 | Re-verify target sha, apply corrected diff | main slot | Gate 1 exit | sha re-checked same slot (pin above; drift=STOP, re-issue hunks, never force); `FACTUAL_LABEL_LINES` 22 lines after MAIN_DECISIONS + unpack in `emit_header()` before Input pins; 11 `None` unchanged; refusal intact | Blocked on 1 |
| 3 | Regenerate finite layer + `--check` byte-identical | main | Gate 2 exit | new finite sha recorded; ba005bcd…23a78 quoted only as prior, never emitted | Blocked on 2 |
| 4 | Check A re-owed at NEW sha | main only, serialized Lean | Gate 3 exit | EXIT:0 at new sha; header acceptance met (literal `gate=`, cond2 `tag=q_computed` N=1280/1290 verifier ok=1, provenance whole: bnfcertify=1 unconditional vs cond2-driver GRH=unknown, neither moves the other); factual block never quoted alone as whole label set (gate disks/lead signs/residual Sage-basis pin in pre-existing header L425–447) | Blocked on 3 |
| 5 | Staff 11 main picks in exact text + OBLIGATIONS row per label/field | main | can draft in parallel with 1–4, lands only after 4 | every pick exact (swarm78 §2 glosses are pointers, not text); L2 citation text + C2 `series_tail_bounds` shape confirmed; any label unstatable exactly = STOP + defect-log, not paraphrase | Draftable now; landing blocked on 4 |
| 6 | Step-4 fused emission (`emit_fused()`, drop `--finite-only` refusal) | main | Gate 5 exit | exec 3.3 field + assembly corollary implemented; 18 pins re-verified by hash same slot (incl. cond2 bridge 0bc6d5d3… 69-thm; superseded dd0514a3/f2709ae3/f9bfe6b5 never quoted) | Blocked on 5 |
| 7 | Step-5 checks | main only, serialized Lean | Gate 6 exit | EXIT:0 + axiom gate + pre-registered binding mutations (promotion_exact) all pass | Blocked on 6 |

Only after Gate 7: "true-Ann-on-the-slice" quotable with labels in
same sentence (parts i–v); "curve closed" additionally needs
bridge/LTS wiring. No % bump at Gates 1–4.

## Scheduling notes for main

- Gates 1–3 are one main pass (text fix → apply → regenerate/check);
  Gate 4 is the only serialized-Lean item in that pass — queue it
  behind any in-flight Lean check, do not parallelise.
- Gate 5 drafting is the long pole (11 exact texts, esp. S1a σ
  identification unconditional isoUsed=0 with no GRH/depUsed imported
  from t6/C13, S1b halving completeness which the Q-verifier does not
  prove, S1c Stoll Thm 2.1 exact form). Starting Gate 5 drafts while
  Gates 1–4 execute is the only safe overlap; landing order unchanged.
- Swarm must not fill any pick, apply the patch, or run the generator
  to "pre-check" — each would either paraphrase owed exact text or
  stale the sha pin Gate 2 depends on.

## Stop conditions (any gate)

Target/pin drift; unstatable label; mutation non-binding; axiom red
flag (incl. fused field appearing in axiom list = wrong shape);
build-mechanism block. On stop: counts stay 4/0/0, H2 open, defect
logged, no partial quotability.

## Friction footer

- Trouble: a "readiness" sheet can read as slot-open authorisation.
  Rule applied: verdict splits "ready to start Gate 1" from "ready
  to open slot", every gate carries entry/exit + owner, ceiling
  restated. Measure: 1/7 gates ready, 6 explicitly blocked with named
  predecessors. Expected: main starts Gate 1 without re-deriving
  order; nobody skips to emission.
- Trouble: re-verifying state (sha/None/defect locations) risks
  drifting into running the generator or applying the patch to check.
  Rule: read-only `wc/sha256sum/grep` only, no execution of project
  code. Measure: pin confirmed byte-exact, 11/11 None confirmed,
  defect confirmed in both source files, zero files modified outside
  scope. Expected: Gate 2's drift check remains meaningful.
- Guessed: nothing substantive; gate table is swarm78 §1/§3
  re-cut as entry/exit criteria plus this slot's read-only state
  check. One judgement call: Gate 5 marked draftable-in-parallel —
  flagged as drafting only, landing order strict.
