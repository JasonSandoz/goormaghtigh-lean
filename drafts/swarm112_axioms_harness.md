# swarm112 — axioms harness spec for enlarged bridge Lean slot

Date: 2026-12-21. Light lane only: NO git/Lean/GHA/CAS run here;
this file is the only write. Spec for `drafts/swarm112_dispatch_queue2.md`
item 1 precondition (c): "`file has no #print axioms` — axioms
harness owed after EXIT:0, 4 new t18 theorems minimum, t15/C13
slice theorems too (all 81 if cheap), each ⊆ {propext,
Classical.choice, Quot.sound}".

## Source pin (re-verified this lane, read-only)

- Target body: `drafts/swarm111_h2_stoll_cond2_bridge_enlarged_t18.lean`
- sha256 `afa126388405bcdbc9bcb253f4dd8698e39f162912af2ccbe99466fbce8c6d7e`
  (matches queue2 pin), 5,968 lines, 1,157,405 bytes.
- 81 `theorem`s, namespace `GoormaghtighH2StollCond2`
  (opens :325, `end` :5911; friction comments follow to EOF,
  file ends `-/` + newline). Imports 0. `sorry`/`admit`/`axiom`
  declarations 0; the sole `native_decide` hit is prose at :312
  ("never native_decide"). 87 `decide +kernel` occurrences.
- Enlarged slices are theorems 70–81: C13 (70–73), t15 (74–77),
  t18 (78–81), each `shape/span_gamma/cond1/cond2_*_enlarged`,
  all closed by `decide +kernel`.
- Ceiling unchanged whatever this harness returns: tag
  `im_eq_pi2Gamma_enlarged`, GRH=1, Stage-1, `q_computed=0`,
  `delta_paid=0`, `closes=0`; never bare "cond2=1". Axioms
  cleanliness is a finite-layer hygiene gate, not math progress.

## Decision for main: one slot (A, recommended) vs two (B)

- **A — fold harness into the item-1 slot.** Dispatch a scratch
  copy = pinned body + print block below appended at EOF, as the
  single kind=lean slot (1800/60, `oai=false`, per queue2 item 1).
  Buys EXIT:0 and axioms in one elaboration of the 1.16 MB
  `decide +kernel` body instead of two. Cost: target path/sha
  differ from queue2's pinned plain file, so main must consciously
  substitute (commit state is UNKNOWN anyway — global
  precondition). Risk that a print-block typo reds the whole slot
  is retired by the static preflight below (names machine-derived
  from the theorem grep, count/diff invariants), not by hope.
- **B — queue2-literal.** Dispatch plain `afa12638…` first; on
  EXIT:0, build scratch and dispatch a second identical slot for
  axioms only. Use B only if the plain slot is already dispatched
  or main wants the plain-file EXIT banked separately. Everything
  below (block, acceptance, mutations) is identical either way;
  only the number of slots changes.
- Either way: `#print axioms` never goes in the bridge/submission
  file itself — scratch copy only (phi-card precedent,
  `drafts/apply_phi_axioms_card.md`).

## Construction recipe (main-held; not executed here)

```bash
cd ~/workspace/goormaghtigh-lean
sha256sum drafts/swarm111_h2_stoll_cond2_bridge_enlarged_t18.lean
# expect afa12638…d7e, STOP otherwise
cp drafts/swarm111_h2_stoll_cond2_bridge_enlarged_t18.lean \
   drafts/cond2_enlarged_t18_axioms_scratch.lean
cat >> drafts/cond2_enlarged_t18_axioms_scratch.lean <<'EOF'
<print block below, verbatim>
EOF
# Static preflight, all must hold before commit/dispatch:
grep -c '^#print axioms' drafts/cond2_enlarged_t18_axioms_scratch.lean
# expect 81
diff drafts/swarm111_h2_stoll_cond2_bridge_enlarged_t18.lean \
     drafts/cond2_enlarged_t18_axioms_scratch.lean
# expect: 81 added lines, 0 removed/changed
# Name-set cross-check (both directions, expect no output):
diff <(grep -oP '^theorem \K[A-Za-z0-9_]+' \
        drafts/swarm111_h2_stoll_cond2_bridge_enlarged_t18.lean | sort) \
     <(grep -oP '^#print axioms GoormaghtighH2StollCond2\.\K[A-Za-z0-9_]+' \
        drafts/cond2_enlarged_t18_axioms_scratch.lean | sort)
sha256sum drafts/cond2_enlarged_t18_axioms_scratch.lean
# record this sha in the dispatch note; commit/push on the ref,
# record pushed head (global precondition — GHA sees the ref,
# not the working tree)
```

Placement note: appending after EOF puts the block after
`end GoormaghtighH2StollCond2` (:5911) and the trailing friction
comments; fully-qualified names make that valid (swarm110 scratch
precedent: 8 prints appended the same way). Do not insert inside
the namespace and do not hand-edit the generated body.

## Print block (all 81; copy verbatim)

Minimum viable fallback if main insists on cheap-only: the last
12 lines (theorems 70–81, the three enlarged slices). Queue2's
floor is the last 4 (t18); 12 is the honest floor since t15/C13
binding PASSes quote from this same file, and 81 costs 69 extra
print lines against a full re-elaboration — take all 81.

```lean
#print axioms GoormaghtighH2StollCond2.shape_c7
#print axioms GoormaghtighH2StollCond2.shape_c13
#print axioms GoormaghtighH2StollCond2.shape_t6
#print axioms GoormaghtighH2StollCond2.shape_t8
#print axioms GoormaghtighH2StollCond2.shape_t5
#print axioms GoormaghtighH2StollCond2.shape_c19
#print axioms GoormaghtighH2StollCond2.shape_t12
#print axioms GoormaghtighH2StollCond2.shape_t14
#print axioms GoormaghtighH2StollCond2.shape_t10
#print axioms GoormaghtighH2StollCond2.shape_t11
#print axioms GoormaghtighH2StollCond2.cond1_c7
#print axioms GoormaghtighH2StollCond2.cond1_c13
#print axioms GoormaghtighH2StollCond2.cond1_t6
#print axioms GoormaghtighH2StollCond2.cond1_t8
#print axioms GoormaghtighH2StollCond2.cond1_t5
#print axioms GoormaghtighH2StollCond2.cond1_c19
#print axioms GoormaghtighH2StollCond2.cond1_t12
#print axioms GoormaghtighH2StollCond2.cond1_t14
#print axioms GoormaghtighH2StollCond2.cond1_t10
#print axioms GoormaghtighH2StollCond2.cond1_t11
#print axioms GoormaghtighH2StollCond2.ker_sigma_c7_trivial
#print axioms GoormaghtighH2StollCond2.ker_sigma_c13_trivial
#print axioms GoormaghtighH2StollCond2.ker_sigma_t6_trivial
#print axioms GoormaghtighH2StollCond2.ker_sigma_t8_trivial
#print axioms GoormaghtighH2StollCond2.ker_sigma_t5_trivial
#print axioms GoormaghtighH2StollCond2.ker_sigma_c19_trivial
#print axioms GoormaghtighH2StollCond2.ker_sigma_t12_trivial
#print axioms GoormaghtighH2StollCond2.ker_sigma_t14_trivial
#print axioms GoormaghtighH2StollCond2.ker_sigma_t10_trivial
#print axioms GoormaghtighH2StollCond2.ker_sigma_t11_trivial
#print axioms GoormaghtighH2StollCond2.sigmaD0_c7_eq
#print axioms GoormaghtighH2StollCond2.sigmaD0_c13_eq
#print axioms GoormaghtighH2StollCond2.sigmaD0_t6_eq
#print axioms GoormaghtighH2StollCond2.sigmaD0_t8_eq
#print axioms GoormaghtighH2StollCond2.sigmaD0_t5_eq
#print axioms GoormaghtighH2StollCond2.sigmaD0_c19_eq
#print axioms GoormaghtighH2StollCond2.sigmaD0_t12_eq
#print axioms GoormaghtighH2StollCond2.sigmaD0_t14_eq
#print axioms GoormaghtighH2StollCond2.sigmaD0_t10_eq
#print axioms GoormaghtighH2StollCond2.sigmaD0_t11_eq
#print axioms GoormaghtighH2StollCond2.cond2_c7_im_eq_pi2Gamma
#print axioms GoormaghtighH2StollCond2.cond2_c13
#print axioms GoormaghtighH2StollCond2.cond2_c13_columns_excluded
#print axioms GoormaghtighH2StollCond2.im_sigma_c13_enumeration
#print axioms GoormaghtighH2StollCond2.cond2_t6
#print axioms GoormaghtighH2StollCond2.cond2_t6_excluded
#print axioms GoormaghtighH2StollCond2.im_sigma_t6_enumeration
#print axioms GoormaghtighH2StollCond2.cond2_t8
#print axioms GoormaghtighH2StollCond2.cond2_t8_excluded
#print axioms GoormaghtighH2StollCond2.im_sigma_t8_enumeration
#print axioms GoormaghtighH2StollCond2.cond2_t5
#print axioms GoormaghtighH2StollCond2.cond2_t5_excluded
#print axioms GoormaghtighH2StollCond2.im_sigma_t5_enumeration
#print axioms GoormaghtighH2StollCond2.cond2_c19
#print axioms GoormaghtighH2StollCond2.cond2_c19_excluded
#print axioms GoormaghtighH2StollCond2.im_sigma_c19_enumeration
#print axioms GoormaghtighH2StollCond2.cond2_t12
#print axioms GoormaghtighH2StollCond2.cond2_t12_excluded
#print axioms GoormaghtighH2StollCond2.im_sigma_t12_enumeration
#print axioms GoormaghtighH2StollCond2.cond2_t14
#print axioms GoormaghtighH2StollCond2.cond2_t14_excluded
#print axioms GoormaghtighH2StollCond2.im_sigma_t14_enumeration
#print axioms GoormaghtighH2StollCond2.cond2_t10
#print axioms GoormaghtighH2StollCond2.cond2_t10_excluded
#print axioms GoormaghtighH2StollCond2.im_sigma_t10_enumeration
#print axioms GoormaghtighH2StollCond2.cond2_t11
#print axioms GoormaghtighH2StollCond2.cond2_t11_excluded
#print axioms GoormaghtighH2StollCond2.im_sigma_t11_enumeration
#print axioms GoormaghtighH2StollCond2.cond2_t4_im_eq_pi2Gamma
#print axioms GoormaghtighH2StollCond2.shape_c13_enlarged
#print axioms GoormaghtighH2StollCond2.span_gamma_c13_enlarged_eq_univ
#print axioms GoormaghtighH2StollCond2.cond1_c13_enlarged
#print axioms GoormaghtighH2StollCond2.cond2_c13_im_eq_pi2Gamma_enlarged
#print axioms GoormaghtighH2StollCond2.shape_t15_enlarged
#print axioms GoormaghtighH2StollCond2.span_gamma_t15_enlarged_eq_univ
#print axioms GoormaghtighH2StollCond2.cond1_t15_enlarged
#print axioms GoormaghtighH2StollCond2.cond2_t15_im_eq_pi2Gamma_enlarged
#print axioms GoormaghtighH2StollCond2.shape_t18_enlarged
#print axioms GoormaghtighH2StollCond2.span_gamma_t18_enlarged_eq_univ
#print axioms GoormaghtighH2StollCond2.cond1_t18_enlarged
#print axioms GoormaghtighH2StollCond2.cond2_t18_im_eq_pi2Gamma_enlarged
```

Order is source order (theorem grep order), deliberately: the
slot.log reports then line up 1:1 with the file for eyeball diff
against the banked 69-theorem profile.

## Dispatch (option A; NOT dispatched here)

Cap: queue2 item 1 leaves cap unpinned, 1800/60 is the
enlarged-bridge precedent (swarm110) — main confirms; this spec
does not pin a frozen cap. `--ref` mandatory, wrong-ref vacuous.

```bash
cd ~/workspace/goormaghtigh-lean
gh workflow run heavy-slot.yml \
  --ref Goormaghtigh.goormaghtigh_conjecture.R1.H2 \
  -f kind=lean \
  -f target=drafts/cond2_enlarged_t18_axioms_scratch.lean \
  -f inner_timeout_seconds=1800 \
  -f timeout_minutes=60 \
  -f oai=false
```

Fallback pre-registered (queue2): OOM/timeout ⇒ split
per-theorem/per-row (phi precedent), do not retry same shape,
caps frozen. A split shard carries only its own theorems' print
lines; acceptance counts below scale to the shard's theorem set
and the union over shards must be exactly the 81 names, no gaps,
no duplicates across shards.

## Acceptance (all from the one banked slot.log)

Bank `heavy-slot-log` artefact fresh-dated in drafts/ (suggested
`drafts/banked_20261221_enlarged_t18_axioms_<runid>.log`), with
the three verifier/binding .log/.json pairs (t18 136 mut, t15 33,
C13 37) alongside. kind=lean emits no RESULT of its own — the
acceptance bundle is:

1. `target:` = scratch path above, head sha = pushed head,
   `EXIT:0`, `elapsed_seconds`, peak RSS all present in slot.log.
   Missing any = not banked, whatever the run colour.
2. Exactly 81 axiom reports, one per name in the print block,
   name-set equality (not just count): each report is either
   `'GoormaghtighH2StollCond2.<name>' does not depend on any axioms`
   or `'GoormaghtighH2StollCond2.<name>' depends on axioms: [<list>]`.
3. Every listed axiom ∈ {`propext`, `Classical.choice`,
   `Quot.sound`}. Hard FAIL, no rounding, if any report contains
   `sorryAx` (a sorry/admit leaked), `Lean.ofReduceBool`
   (native_decide leaked), or any other axiom name. On FAIL the
   body returns to the generator; no hand patch of the scratch.
4. Predicted profile (record deviations per theorem, do not
   silently absorb): 63 none / 18 `[propext]` / 0 choice / 0
   Quot.sound. Basis: banked 69-theorem bridge profile was
   51 none / 18 propext (`drafts/axioms_20261220_cond2_bridge69.log`,
   propext exactly on the `cond2_*`/`*_excluded` ∀-forms), and
   the 12 enlarged theorems are pure `decide +kernel` list/Bool
   equalities, predicted none. A standard-axiom deviation from
   prediction (e.g. propext on an enlarged theorem) is **not** a
   failure — subset rule in (3) governs — but it must be named in
   the bank note, since it would mean the proof term is not the
   pure kernel-decide shape the generator claims.
5. Quotation unlock, only on (1)–(3) green: t18/t15/C13 finite
   layers quotable jointly with their verifier RESULTs, wording
   per queue2 item 1 (tag/GRH/Stage-1 ceilings ride; status fold
   retiring t18 halving fork for cond2 is main's same-turn edit).
   Until then: "enlarged bridge emitted, verifier/binding PASS,
   Lean+axioms slot owed" — never PASS, never bare cond2=1.

Parser spec for whoever banks it (regex over slot.log, then
set-compare against the 81 names; emit one RESULT line into the
bank note):

```
^'GoormaghtighH2StollCond2\.([A-Za-z0-9_]+)' (does not depend on any axioms|depends on axioms: \[([^\]]*)\])$
RESULT enlarged_axioms reports=81 none=<n> propext=<n> choice=<n> quot=<n> sorryAx=0 ofReduceBool=0 other=0 head=<sha> EXIT:0 elapsed=<s> rss=<peak>
```

## Mutations (harness must be shown to bite)

Parser mutations — run against a copy of the banked slot.log
before quoting; each must be REJECTED by the acceptance check
above. These are text mutations, no Lean slot spent:

| # | Mutation | Must trip |
|---|----------|-----------|
| M1 | Delete one report line (e.g. `cond2_t18_…_enlarged`) | count 80 ≠ 81 |
| M2 | Duplicate `shape_c7` report, delete `cond1_t18_enlarged` (count stays 81) | name-set mismatch |
| M3 | Rename one report's theorem (`t18`→`t19`) | name-set mismatch |
| M4 | Append `sorryAx` to one depends-list | rule (3) hard FAIL |
| M5 | Replace `[propext]` with `[Lean.ofReduceBool]` | rule (3) hard FAIL |
| M6 | Add unknown axiom `[Foo.bar]` to a none-report (rewrite as depends) | rule (3) hard FAIL |
| M7 | `EXIT:0`→`EXIT:1`, reports untouched | rule (1) |
| M8 | Head sha altered / target line swapped to plain file | rule (1) |
| M9 | Truncate log after report 40 (timeout shape) | count + EXIT missing |
| M10 | `[propext]`→`[propext, Classical.choice]` on one theorem | passes (3), must surface as prediction deviation in (4), not pass silently |

Lean-side mutations — spec only, do NOT spend a slot on these;
they exist so the failure semantics are pre-agreed if a red slot
ever needs diagnosis: (L1) one print name typo'd ⇒ elaboration
error, EXIT≠0, zero reports after that line — proves names
resolve, and is why preflight name-set diff is mandatory rather
than optional; (L2) `sorry` injected into one enlarged proof in
a throwaway copy ⇒ that theorem (and only it) reports
`sorryAx` — the exact signature M4 mimics. If main ever wants
L2 evidenced rather than argued, it rides the next already-paid
split/shard slot, never its own dispatch.

Static preflight mutations (construction time, free): print
count 80 or 82, diff showing any removed/changed body line, or
name-set diff non-empty each STOP the dispatch — these three
checks are the harness's own mutation gate.

RESULT swarm112_axioms_harness source_sha256=afa126388405bcdbc9bcb253f4dd8698e39f162912af2ccbe99466fbce8c6d7e theorems=81 print_block=81 enlarged_min=12 t18_floor=4 predicted_none=63 predicted_propext=18 subset={propext,Classical.choice,Quot.sound} parser_mutations=10 lean_mutations_spec_only=2 recommendation=one_slot_scratch cap=1800/60_unpinned_main_confirms dispatched=0 lean_run=0 gha_run=0 git_run=0 cas_run=0 delta_paid=0 closes=0 EXIT:0

## Friction footer

- Slowed by: queue2 item 1 pins the plain file as target but
  makes axioms a post-EXIT obligation, which read literally
  spends two full elaborations of a 1.16 MB kernel-decide body;
  the one-slot scratch (option A) has to be argued against the
  queue text instead of being the queue's own shape. Rule:
  dispatch sheets for generated Lean bodies state up front
  whether the axioms scratch is the dispatch target or a second
  slot, with the scratch sha pinned alongside the body sha.
- Slowed by: predicted profile (63/18) is assembled from the
  banked 69-theorem log plus a proof-shape argument for the 12
  enlarged theorems; no single artefact states it. Rule: bank
  note for this slot records the realised none/propext split in
  its RESULT line (parser spec above does this) so the next
  enlarged slice inherits a one-line prediction, not a
  reconstruction.
- Measure: if option A dispatches, one slot.log discharges both
  queue2 item-1 gates (EXIT + axioms); count slots spent on
  item 1 — 1 = rule worked, 2 = queue text won.
