# swarm116 — canonical enlarged bridge (81) vs retired (77): retire banners

Date: 2026-12-21. Light audit only: read-only except this note.
NO edits elsewhere, NO git/Lean/GHA/dispatch in this lane.
H2 OPEN, closes=0, delta_paid=0. Ceiling unchanged whatever is
dispatched: `tag=im_eq_pi2Gamma_enlarged, GRH=1, Stage-1,
q_computed=0` (+`[269]` at C13); never bare "cond2=1".
Adopts the canonical decision already made in
`drafts/swarm116_t18_axioms_spec.md` (81 wins, 77 retired from
queue); this note is the inventory + exact banner text so main
can apply retirement in one pass instead of re-adjudicating.

## Verified this run (read-only, EXIT:0)

Only three `.lean` files in the repo carry `enlarged-Gamma rows`
in their header. Re-hashed / re-counted this run:

| Artefact | sha256 | Lines / bytes | `^theorem` | `#print axioms` | Status |
|---|---|---|---|---|---|
| `drafts/swarm111_h2_stoll_cond2_bridge_enlarged_t18.lean` | `afa126388405bcdbc9bcb253f4dd8698e39f162912af2ccbe99466fbce8c6d7e` | 5968 / 1157405 | **81** | 0 | **CANONICAL** (C13+t15+t18 enlarged) |
| `drafts/swarm107_h2_stoll_cond2_bridge_enlarged.lean` | `de60d0e1b47f36d5e0e2cf54e51209023de502da88dafd7fc3c71f03b06d6389` | 1748 / 95229 | **77** | 0 | **RETIRED** (C13+t15 enlarged only) |
| `drafts/cond2_enlarged_axioms_scratch.lean` | `a8e75ebeb2146bdff474297b9058b0708453e5f20109090b348d791d7b57be08` | 1756 / 95749 | **77** | 8 (C13+t15 quartets, :1749–1756) | **RETIRED** (77 body + 8 prints) |
| `drafts/h2_stoll_cond2_bridge.lean` (landed, not enlarged) | `0bc6d5d3301e2249be89bfe5f67d83b640273588199d528ea82171f6b778279a` | 1497 / 70686 | 69 | 0 | Promotion target only; NOT an enlarged dispatch candidate |
| `drafts/cond2_enlarged_t18_axioms_scratch.lean` | — | — | — | — | **Does not exist yet**; to be built by main from the 81 body (predicted sha256 `badac5ae77b47a88027fed5141223e2cce41943b65aeb755c77cb7dee9f7a32a`, 6049 lines / 1161963 B / 81 prints, per `drafts/swarm112_scratch_prep.md` — prediction, not re-derived here) |

- Strict extension, re-verified: `diff` of the `^theorem` lines,
  77-file vs 81-file, is exactly 4 added lines and 0 removed —
  theorems 78–81 `shape_t18_enlarged`,
  `span_gamma_t18_enlarged_eq_univ`, `cond1_t18_enlarged`,
  `cond2_t18_im_eq_pi2Gamma_enlarged`. The 77-scratch's 8 prints
  are a strict subset of the 81-harness's 12 enlarged prints
  (81 recommended). Dispatching both re-elaborates C13/t15 twice
  and banks two competing enlarged bridges.
- No `RETIRED` / `SUPERSEDED` / `DO NOT DISPATCH` banner exists
  yet in any 77-file or 77-sheet (grep this run; the only
  "retired" hits are the unrelated t15 halving-fork wording).
  Retirement currently lives only as a recommendation inside
  `swarm116_t18_axioms_spec.md` + a warning in
  `swarm116_t18_next.md:79` — a dispatcher opening any 77-sheet
  first sees a live dispatch command, not a retirement.
- Taken on trust, NOT re-verified (no GHA this lane): 77 body
  already elaborated GHA run 50894385955 `EXIT:0` (per
  swarm110/116 sheets); generator `--check` byte-identical and
  mutations 51/51 (swarm108). Dispatch state of the 81 body /
  its scratch is UNKNOWN to this lane — main dedupes with
  `gh run list` (same kind+target) before dispatch either way.

## All dispatch-ready enlarged-bridge artefacts

### Canonical (81) — dispatch these, exactly one slot preferred

1. Body: `drafts/swarm111_h2_stoll_cond2_bridge_enlarged_t18.lean`
   (sha above). Dispatch-ready as-is: plain-body slot
   `kind=lean, inner_timeout_seconds=1800, timeout_minutes=60,
   oai=false`, `--ref Goormaghtigh.goormaghtigh_conjecture.R1.H2`
   (wrong-ref runs are vacuous).
2. Scratch (preferred single slot, EXIT:0 + axioms in one
   elaboration): `drafts/cond2_enlarged_t18_axioms_scratch.lean`
   — NOT YET BUILT. Build recipe + 81-line print block:
   `drafts/swarm112_axioms_harness.md`,
   `drafts/swarm112_scratch_prep.md`,
   `drafts/swarm116_t18_axioms_spec.md`. Floors: 4 (t18 only) /
   12 (honest: +C13/t15) / 81 (recommended). Same caps/ref as (1).
   Pick (1) XOR (2) as the item-1 slot (option A = scratch,
   recommended); (1)-then-(2) only if the plain EXIT is already
   dispatched or main records why it wants both.
3. Sheets quoting the canonical dispatch (no banner needed;
   they already name the 81 target):
   `drafts/swarm112_dispatch_queue.md:69`,
   `drafts/swarm112_dispatch_queue2.md:117`,
   `drafts/swarm113_dispatch_next.md:97`,
   `drafts/swarm112_axioms_harness.md:191` (scratch),
   `drafts/swarm112_scratch_prep.md:112` (scratch),
   `drafts/swarm116_t18_axioms_spec.md:112` (scratch),
   `drafts/swarm116_t18_next.md:47`.
   Note the residual ambiguity main should close when it picks:
   queue/queue2/113 dispatch the plain body, harness/scratch/
   axioms-spec dispatch the scratch — both are "the" enlarged
   slot in different sheets. One canonical target line in the
   live queue (see banner C below) ends that.

### Retired (77) — keep on disk as provenance, do NOT dispatch

4. Body: `drafts/swarm107_h2_stoll_cond2_bridge_enlarged.lean`
   (`de60d0e1…6389`, 77 thm). Already has its GHA EXIT:0 on
   record (50894385955, trust-noted above); a re-dispatch banks
   nothing the 81 slot does not strictly contain.
5. Scratch: `drafts/cond2_enlarged_axioms_scratch.lean`
   (`a8e75ebe…be08`, 77 thm + 8 prints). Its 8 axiom reports are
   a subset of the 81-harness's 12/81; dispatching it spends a
   slot to re-prove a subset and creates a second quotable
   enlarged bridge missing t18.
6. Sheets quoting a live 77 dispatch/promotion command — these
   are the banner targets (exact text below):
   - `drafts/swarm107_enlarged_generator_result.md` (promotion
     block :106–117 rebuilds + runs the 77 scratch)
   - `drafts/swarm108_enlarged_promotion_preflight.md` (exact
     serialized promotion command :79–122, 77 scratch)
   - `drafts/swarm110_enlarged_axioms_prep.md` (dispatch command
     :51, target = 77 scratch, inner 1800)
   - `drafts/swarm116_enlarged_axioms_prep.md` (dispatch command
     :55, target = 77 scratch, inner 1800-or-600)
   - `drafts/swarm116_next_critical.md` §6 (:96–115, lane
     "axioms gate, then promotion (C13+t15)" on the 77 pair)
   Historical/audit mentions that need NO banner (they already
   treat 77 as superseded or as a diff base, and quote no live
   dispatch): `swarm111_t18_cond2_lean_spec.md:271`,
   `swarm112_t17_cond2_spec.md:366`, `swarm112_c13_binding_audit.md:109`,
   `swarm112_t15_verifier_audit.md:75`.

### Generator caveat

`drafts/gen_cond2_bridge.py` can still emit either body
depending on flags (77 = C13/t15 enlarged flags only; 81 = +
t18 enlarged flags). It is not itself a dispatch target, but
any future emit must use the t18 flag set; a 77 emit from here
on is a regression, not a variant. No banner in the generator
(main-held code); the queue banner (C) covers it.

## Exact retire banners for main to add

### A. Top-of-sheet banner — the five 77-sheets in item 6

Insert immediately after the `# …` title line (before the
`Date:` line) in `swarm107_enlarged_generator_result.md`,
`swarm108_enlarged_promotion_preflight.md`,
`swarm110_enlarged_axioms_prep.md`, and
`swarm116_enlarged_axioms_prep.md`, verbatim:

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

### B. Section banner — `swarm116_next_critical.md` §6

That sheet is a live 10-lane list, so banner the section, not
the sheet. Insert immediately after the
`### 6. Enlarged-Γ bridge — axioms gate, then promotion (C13+t15)`
heading (:96), verbatim:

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

### C. Canonical-target line — the live dispatch queue

Add one line to whichever queue sheet main treats as live
(`swarm113_dispatch_next.md` is the latest of queue/queue2/113),
at the enlarged-bridge item, recording the (1)-XOR-(2) pick —
fill exactly one target, delete the other clause:

```markdown
> **Canonical enlarged bridge (2026-12-21): exactly one target —
> `drafts/cond2_enlarged_t18_axioms_scratch.lean` (81 body
> `afa12638…d7e` + 81 prints, option A) [OR:
> `drafts/swarm111_h2_stoll_cond2_bridge_enlarged_t18.lean`
> plain body]. The 77 pair (`de60d0e1…6389` / `a8e75ebe…be08`)
> is RETIRED: do not dispatch, do not promote, provenance only.
> Generator emits must include the t18 enlarged flags.**
```

### D. The 77 `.lean` files themselves — do NOT banner in-file

Do not insert a banner into
`swarm107_h2_stoll_cond2_bridge_enlarged.lean` or
`cond2_enlarged_axioms_scratch.lean`. Both are generated /
sha-pinned artefacts: any in-file banner changes the sha256,
breaks the generator `--check` byte-identical pin
(`de60d0e1…6389`) and the scratch diff pin (`a8e75ebe…be08`,
staging + exactly 8 lines), and detaches the files from the
GHA 50894385955 EXIT:0 attribution. Retirement of the bodies
is effected by banners A–C plus never naming them as a
`target=` again; the files stay byte-identical as provenance.
If main ever insists on an in-file mark, it must in the same
turn record both new sha256s, void the `--check`/diff pins
above in every sheet quoting them, and re-attribute
50894385955 to the pre-banner sha — i.e. pay full re-pinning
for a comment. Not recommended.

## Acceptance check for main after applying A–C

1. `grep -l "RETIRED 2026-12-21" drafts/swarm107_enlarged_generator_result.md drafts/swarm108_enlarged_promotion_preflight.md drafts/swarm110_enlarged_axioms_prep.md drafts/swarm116_enlarged_axioms_prep.md drafts/swarm116_next_critical.md` → all five.
2. `sha256sum drafts/swarm107_h2_stoll_cond2_bridge_enlarged.lean drafts/cond2_enlarged_axioms_scratch.lean drafts/swarm111_h2_stoll_cond2_bridge_enlarged_t18.lean` → unchanged `de60d0e1…6389` / `a8e75ebe…be08` / `afa12638…d7e` (banners touched sheets only).
3. Next dispatch note names exactly one enlarged target (81 body XOR its scratch); zero dispatches of `cond2_enlarged_axioms_scratch.lean` after 2026-12-21.
4. Promotion, when it happens, promotes the 81 body over the landed 69 (`0bc6d5d3…279a`), never the 77; escalate to Jason only if that promotion is contested.

RESULT swarm116_canonical_bridge_retire canonical81=swarm111_h2_stoll_cond2_bridge_enlarged_t18.lean sha256=afa126388405bcdbc9bcb253f4dd8698e39f162912af2ccbe99466fbce8c6d7e theorems=81 retired77_body=de60d0e1b47f36d5e0e2cf54e51209023de502da88dafd7fc3c71f03b06d6389 retired77_scratch=a8e75ebeb2146bdff474297b9058b0708453e5f20109090b348d791d7b57be08 prints8_subset_of_12=1 first77_identical=1 t18_scratch_exists=0 banners_existing=0 banner_sheets=5 banner_queue=1 lean_infile_banner=0 dispatch_ready_canonical=2 dispatch_ready_retired=2 edits_elsewhere=0 git_run=0 lean_run=0 gha_run=0 delta_paid=0 closes=0 EXIT:0

## Friction footer

- Slowed by: retirement of the 77 pair existed only as a
  recommendation buried in `swarm116_t18_axioms_spec.md`, while
  five sheets (incl. a same-day swarm116 prep and the live
  swarm116 lane list §6) still presented the 77 scratch dispatch
  as the next action — so this lane had to re-inventory every
  quoting sheet and re-verify the 77⊂81 extension before it
  could write banner text. Also: canonical side has the mirror
  ambiguity (plain-body vs scratch target across queue vs
  harness sheets).
- Rule that would help: when a slice closes and supersedes an
  artefact (t18 span 11/11 ⇒ 81 supersedes 77), the closing
  turn adds the retire banner to every sheet quoting a live
  dispatch/promotion command for the old artefact and names
  exactly one canonical target in the live queue; generated
  `.lean` bodies are never bannered in-file (sha/`--check`
  pins), sheets carry the retirement.
- Measure: grep in acceptance check 1 returns all five sheets;
  next enlarged dispatch names one 81 target; zero 77-scratch
  dispatches after 2026-12-21.
