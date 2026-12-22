# swarm116 — retire banners A/B/C (verbatim, ready for main to apply)

Date: 2026-12-21. Light audit only: read-only except this note.
NO edits elsewhere, NO git/Lean/GHA/dispatch in this lane.
Source (sole authority for text below):
`drafts/swarm116_canonical_bridge_retire.md` §"Exact retire
banners for main to add" (A/B/C) + §"Acceptance check".
H2 OPEN, closes=0, delta_paid=0. Ceiling unchanged:
`tag=im_eq_pi2Gamma_enlarged, GRH=1, Stage-1, q_computed=0`
(+`[269]` at C13); never bare "cond2=1".

This file is a paste-ready extract only. Nothing below has
been applied by this lane: as of writing, no `RETIRED` banner
exists in any target sheet (per source grep), and the 77
`.lean` pair must NOT be bannered in-file (source §D: both are
generated/sha-pinned; an in-file banner breaks the generator
`--check` pin `de60d0e1…6389`, the scratch diff pin
`a8e75ebe…be08`, and the GHA 50894385955 EXIT:0 attribution).

## Banner A — top-of-sheet, four 77-sheets

Insert immediately after the `# …` title line (before the
`Date:` line) in each of:

- `drafts/swarm107_enlarged_generator_result.md`
- `drafts/swarm108_enlarged_promotion_preflight.md`
- `drafts/swarm110_enlarged_axioms_prep.md`
- `drafts/swarm116_enlarged_axioms_prep.md`

Verbatim:

```markdown
> **RETIRED 2026-12-21 — DO NOT DISPATCH / DO NOT PROMOTE.**
> This sheet's 77-theorem enlarged bridge
> (`drafts/swarm107_h2_stoll_cond2_bridge_enlarged.lean`,
> sha256 `de60d0e1…6389`) and its axioms scratch
> (`drafts/cond2_enlarged_axioms_scratch.lean`, sha256
> `a8e75ebe…be08`, 8 prints) are superseded by the canonical
> 81-theorem body
> `drafts/swarm111_h2_stoll_cond2_bridge_enlarged_t18.lean`
> (sha256 `afa12638…d7e`; first 77 theorems identical, +t18
> quartet). Canonical dispatch/axioms spec:
> `drafts/swarm116_t18_axioms_spec.md` (+
> `drafts/swarm112_axioms_harness.md`). Keep this sheet and
> the 77 pair on disk as provenance only. Ceiling unchanged:
> `tag=im_eq_pi2Gamma_enlarged, GRH=1, Stage-1, q_computed=0`.
```

## Banner B — section banner, `swarm116_next_critical.md` §6

That sheet is a live 10-lane list, so banner the section, not
the sheet. Insert immediately after the
`### 6. Enlarged-Γ bridge — axioms gate, then promotion (C13+t15)`
heading (`drafts/swarm116_next_critical.md:96` at source
writing), verbatim:

```markdown
> **RETIRED 2026-12-21 — lane superseded, do not staff.**
> The 77-theorem C13+t15 pair below is superseded by the
> canonical 81-theorem body
> `drafts/swarm111_h2_stoll_cond2_bridge_enlarged_t18.lean`
> (sha256 `afa12638…d7e`); see
> `drafts/swarm116_canonical_bridge_retire.md` and
> `drafts/swarm116_t18_axioms_spec.md`. The enlarged-bridge
> slot is the 81 body / its t18 axioms scratch, not the
> 8-print 77 scratch.
```

## Banner C — canonical-target line, live dispatch queue

Add one line to whichever queue sheet main treats as live
(`drafts/swarm113_dispatch_next.md` is the latest of
queue/queue2/113), at the enlarged-bridge item, recording the
plain-body-XOR-scratch pick — fill exactly one target, delete
the other clause. Verbatim template:

```markdown
> **Canonical enlarged bridge (2026-12-21): exactly one target —
> `drafts/cond2_enlarged_t18_axioms_scratch.lean` (81 body
> `afa12638…d7e` + 81 prints, option A) [OR:
> `drafts/swarm111_h2_stoll_cond2_bridge_enlarged_t18.lean`
> plain body]. The 77 pair (`de60d0e1…6389` / `a8e75ebe…be08`)
> is RETIRED: do not dispatch, do not promote, provenance only.
> Generator emits must include the t18 enlarged flags.**
```

## Acceptance grep commands (main, after applying A–C)

Run from repo root `~/workspace/goormaghtigh-lean`. Each block
states its expected result; any deviation = banners not (or
not only) applied as specified.

```bash
# 1. All five bannered sheets carry the retirement mark.
#    Expect: exactly the five paths, one per line (count 5).
grep -l "RETIRED 2026-12-21" \
  drafts/swarm107_enlarged_generator_result.md \
  drafts/swarm108_enlarged_promotion_preflight.md \
  drafts/swarm110_enlarged_axioms_prep.md \
  drafts/swarm116_enlarged_axioms_prep.md \
  drafts/swarm116_next_critical.md
# count check, expect: 5
grep -l "RETIRED 2026-12-21" \
  drafts/swarm107_enlarged_generator_result.md \
  drafts/swarm108_enlarged_promotion_preflight.md \
  drafts/swarm110_enlarged_axioms_prep.md \
  drafts/swarm116_enlarged_axioms_prep.md \
  drafts/swarm116_next_critical.md | wc -l

# 2. Placement: banner A sits above the Date: line on the four
#    A-sheets; banner B sits directly under the §6 heading.
#    Expect per A-sheet: RETIRED line number < Date: line number.
for f in drafts/swarm107_enlarged_generator_result.md \
         drafts/swarm108_enlarged_promotion_preflight.md \
         drafts/swarm110_enlarged_axioms_prep.md \
         drafts/swarm116_enlarged_axioms_prep.md; do
  echo "$f"; grep -n -m1 "RETIRED 2026-12-21\|^Date:" "$f"
  grep -n "^Date:" "$f" | head -1
done
# Expect: §6 heading line, then RETIRED on the next nonblank line.
grep -n -A2 "### 6\. Enlarged-Γ bridge" drafts/swarm116_next_critical.md

# 3. Canonical-target line present in the live queue, exactly
#    one target clause surviving (no leftover "[OR:" template).
#    Expect: one match; second grep prints nothing (exit 1).
grep -n "Canonical enlarged bridge (2026-12-21): exactly one target" \
  drafts/swarm113_dispatch_next.md
grep -n "\[OR:" drafts/swarm113_dispatch_next.md

# 4. Sheets only: the three .lean bodies are byte-identical.
#    Expect sha256, in order:
#    de60d0e1b47f36d5e0e2cf54e51209023de502da88dafd7fc3c71f03b06d6389
#    a8e75ebeb2146bdff474297b9058b0708453e5f20109090b348d791d7b57be08
#    afa126388405bcdbc9bcb253f4dd8698e39f162912af2ccbe99466fbce8c6d7e
sha256sum \
  drafts/swarm107_h2_stoll_cond2_bridge_enlarged.lean \
  drafts/cond2_enlarged_axioms_scratch.lean \
  drafts/swarm111_h2_stoll_cond2_bridge_enlarged_t18.lean

# 5. No in-file banner leaked into the retired .lean pair (§D).
#    Expect: no output, grep exit 1.
grep -n "RETIRED" \
  drafts/swarm107_h2_stoll_cond2_bridge_enlarged.lean \
  drafts/cond2_enlarged_axioms_scratch.lean
```

Beyond the greps (source acceptance 3–4, main-held): the next
dispatch note names exactly one enlarged target (81 body XOR
its t18 scratch), with zero dispatches of
`cond2_enlarged_axioms_scratch.lean` after 2026-12-21; and
promotion, when it happens, promotes the 81 body over the
landed 69 (`0bc6d5d3…279a`), never the 77 — escalate to Jason
only if that promotion is contested.

RESULT swarm116_retire_banners_draft source=drafts/swarm116_canonical_bridge_retire.md banners_verbatim=3 bannerA_sheets=4 bannerB_section=swarm116_next_critical.md#6 bannerC_queue=swarm113_dispatch_next.md acceptance_grep_blocks=5 banners_applied_by_this_lane=0 lean_infile_banner=0 edits_elsewhere=0 git_run=0 lean_run=0 gha_run=0 delta_paid=0 closes=0 EXIT:0

## Friction footer

- Slowed by: banner text and acceptance checks already existed
  in `swarm116_canonical_bridge_retire.md`, but interleaved
  with the full inventory/audit, so applying them still meant
  hunting through that sheet; this extract exists so main can
  paste A/B/C and run the greps without re-reading the audit.
  Residual ambiguity main must still resolve when applying C:
  plain 81 body XOR t18 axioms scratch (option A = scratch,
  recommended in source), and which queue sheet is live.
- Rule that would help: when a retire/supersede decision is
  made, the deciding sheet ends with a paste-ready banner
  block + acceptance greps as its final section (as the source
  in fact did), and the applying turn runs those greps in the
  same turn it applies the banners; generated `.lean` bodies
  are never bannered in-file (sha/`--check` pins), sheets carry
  the retirement.
- Measure: acceptance grep 1 returns all five sheets (count 5),
  grep 3 shows one canonical target with no `[OR:` residue,
  sha256sum block 4 unchanged; zero 77-scratch dispatches
  after 2026-12-21.
