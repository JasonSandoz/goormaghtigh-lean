# swarm116 — producer-ledger checker spec + seed-row corrections

Light audit only: read `drafts/swarm116_producer_ledger_spec.md`
(the producer spec, §-refs below are to it), `swarm116_t12_D0_recompute.md`,
`swarm116_t12_gap_next.md`; confirmed no `drafts/producer_ledger*`
exists yet. No git/Lean/GHA/CAS/execution; this note is the only write.
H2 OPEN ~84% unconditional / ~58% LTS (judgement); `delta_paid=0
closes=0`. This specifies the checker main runs at instantiation
(producer spec §5); it creates no ledger and changes no slice state.

## 0. Headline correction (seed is already stale at t12)

The producer spec §3 seed row for t12 (`6/7 claimed, 5/7 recomputed /
unverified / diagnostic_first (D0) / missing_w=UNRECORDED`) is
**superseded**: D0 landed (`swarm116_t12_D0_recompute.md`, RESULT
EXIT:0). t12 span is **5/7, gap 2**; 6/7 is rejected as a brief
transcription error (no sixth-generator `(u,v,coords)` record exists),
not merely unverified. The annihilator is 2-dimensional, two
independent hits are needed for span-full, the export sha256 is now
pinned, and the disputed mumford_gap boxes are **not on record as
searched** (no banked RESULT log) — so they must not enter
`killed_territories` even as `nominal`. Full corrected row in §4.
A checker instantiated from the uncorrected seed would (correctly)
block t12 producer briefs forever; §4 is the row main transcribes.

## 1. Checker contract

- Inputs: `drafts/producer_ledger.tsv`, `drafts/producer_ledger_history.log`
  (producer spec §1), optionally `--slice <s>` for the brief gate (§4
  there) and `--seed` during first transcription.
- Pure text/arithmetic: python stdlib only, no CAS, no network, no
  Lean. Hashing the pinned export files (col 4) is the only file read
  beyond the two ledger artefacts. Target <5s.
- Output: one line per defect `FAIL <slice> <col> <rule-id> <detail>`
  or `WARN ...` (seed mode only, §3), then exactly one RESULT line:
  `RESULT producer_ledger_check rows=17 fails=<n> warns=<n> briefable=<0|1> EXIT:<0|1>`
  with process exit = that EXIT. **Briefable iff fails=0 in strict
  mode** (producer spec §5: "RESULT line + EXIT:0 or the ledger is
  not briefable-from"). Checker never edits the ledger; fixes are
  main's fold + history line.
- Fail-closed: unparseable anything is a FAIL, never a skip. A rule
  that cannot be evaluated (e.g. missing export file) FAILs, it does
  not pass vacuously — the v2-exporter vacuous-cond1 lesson.

## 2. Rules (rule-ids are stable; briefs/history may cite them)

### Schema / registry
- **S1** Header exactly the 19 frozen columns of producer spec §2, in
  order, tab-separated, no BOM, no trailing tab, LF endings.
- **S2** Exactly 17 data rows; `slice` set = registry
  `t3,t4,t5,C7,t6,t8,t9,t10,t11,t12,C13,t14,t15,t16,t17,t18,C19`,
  each once, in registry order (order makes row diffs reviewable).
- **S3** No blank/whitespace-only cell; no cell containing a tab or
  newline; `UNKNOWN` is the only sanctioned missing value (and see
  B-rules: it blocks briefs). No `?`, `TBD`, `-` placeholders.
- **S4** `branch ∈ {A,B}`; `row_version` positive int; `updated`
  matches `YYYY-MM-DD-swarm<nnn>` (or `-main`).

### Numeric / span / iso arithmetic
- **N1** `kerDim, isoUsed, kerDimUpper` non-negative ints, or the
  triple all-`UNKNOWN` (seed mode WARN, strict FAIL). Mixed
  known/UNKNOWN in the triple is FAIL in both modes (t3 seed defect, §4).
- **N2** `kerDimUpper = kerDim + isoUsed` exactly (producer spec §2
  col 7). This is the quotable-s guard: any row with `isoUsed>0`
  must carry the upper in the same row, mechanically.
- **N3** `span` parses as `num/kerDim` with denominator **equal to
  col 5** (not upper — span is in the computed kernel), `0 ≤ num ≤
  kerDim`; or `UNKNOWN`; or `n/a`. `num/kerDimUpper` spellings FAIL.
- **N4** `span_status` is **derived, not asserted**, and must equal:
  `n/a` iff span `n/a`; `unverified` iff span `UNKNOWN`;
  `full` iff num=kerDim and isoUsed=0; `iso_gated_full` iff
  num=kerDim and isoUsed>0; `gap<k>` iff k=kerDim−num>0 (k any
  positive int — producer spec enum listed gap1/gap2, but t12 is
  gap2 and a future gap3 must not need a spec edit; checker accepts
  `gap[1-9][0-9]*` and checks k). Composite statuses (`gap1+iso_gated`,
  C19 seed; bare `iso_gated`, t16 seed) FAIL: iso-gating is already
  carried by cols 6–7 and must be quoted from there (brief gate §4.3
  of producer spec), not smuggled into the status enum.
- **N5** `missing_w`: `none` iff status ∈ {full, iso_gated_full};
  `n/a` iff span `n/a` (seed left this implicit — `none` on an n/a
  row would falsely claim span-full); `UNRECORDED` only with
  `unverified`; otherwise a functional expression whose **stated
  dimension equals kerDim−num**: checker counts `w<i>=` / vector
  entries in the cell (grammar §3) and FAILs on mismatch. This is
  the rule that makes t12's 2-dim w (not a single `w·coords=1`)
  mechanically enforced.
- **N6** `basis`: if span is `num/kerDim`, basis names exactly `num`
  generators (`{D0,D3,...}` count, coords optional but if present
  each coords vector has length kerDim over {0,1}); if span `n/a`,
  basis is `n/a` or names the landed-Γ basis with a `landed:` prefix
  (never a bare list implying an orbit-span claim). Duplicate names FAIL.
- **N7** `grh_certify` parses as `grh=<0|1>[+omitted[<ints>]],certify=<0|1>`;
  `certify=1 ⇒ grh=0` (a certify-backed row quoting grh=1, or vice
  versa, is exactly the stale-label defect); `omitted[...]` non-empty
  ⇒ grh=1.

### Producer-need cross-field (the anti-waste gate)
- **P1** `producer_need ∈ {none, closing, hedge_only,
  diagnostic_first, forbidden_iso, filler_only}`.
- **P2** status full ⇒ need ∈ {none} (t18/C13/t15 pattern; a closing
  hunt on a full row is the §0.1 waste). iso_gated_full ⇒ need ∈
  {hedge_only, forbidden_iso} (t17 hedge; never `closing` — a hit
  inside a possibly-deficient kernel closes nothing, producer §0.6).
- **P3** gap<k> with isoUsed=0 ⇒ need ∈ {closing, filler_only}
  (C19 is gap1 but isoUsed=1, so P4; t12 gap2 isoUsed=0 ⇒
  filler_only, payoff ceiling in col 19). gap<k> with isoUsed>0 ⇒
  need ∈ {closing, hedge_only, forbidden_iso} and col 19 must
  contain `iso_owed` (C19: hit still owes iso+saturation+Coleman+delta).
- **P4** unverified / missing_w=UNRECORDED ⇒ need = diagnostic_first
  exactly. span n/a ⇒ need ∈ {none, diagnostic_first} (no producer
  brief without a D0-style row, producer §3 preamble).
- **P5** need ∈ {closing, hedge_only, filler_only} ⇒
  `next_territory ≠ none` and `export_sha256 ≠ UNKNOWN`;
  need = none ⇒ next_territory = `none` (a stale next-cell on a
  closed row re-opens it in the next brief).

### Killed territories / next territory
- **K1** `killed_territories` is `none_recorded` or `;`-separated
  tokens matching producer §2 grammar:
  `deg<D>_w<W>_c<lo>..<hi>[_abs<K>present][_c0=<v>][_cell<i>|_cells<a>-<b>]:<done>/<total>@<tested>:<quotable|nominal>:<labels>`
  with D,W,total,tested positive ints, lo≤hi, done≤total.
  Free-prose summaries (t17/C19 seed cells) FAIL strict / WARN seed:
  they must be expanded to exact tokens or the row stays unbriefable.
- **K2** `quotable` ⇒ done=total, **or** done<total with every
  missing cell named as an exception in labels (deg12 35/36 cell2
  pattern) — and then `next_territory` or col 19 must name that
  exception cell as open. `nominal` ⇒ labels name the missing-Result
  crack ids (deg14 crack74/84/92 pattern); a nominal token with no
  named gap FAILs (it is prose wearing a token's clothes).
- **K3** No token may carry `deferred`, `timeout`, `EXIT≠0` spellings
  in labels as its evidence (producer §2: not kills). Checker greps
  labels for `deferred|timeout|exit[1-9]` case-insensitively → FAIL.
- **K4** Duplicate/overlapping tokens within a row: identical
  (deg,w,coeff-range,cell-range) prefixes FAIL; partial overlaps
  WARN (main adjudicates by partition predicate — checker cannot
  prove disjointness of differing predicates and must not pretend to).
- **K5** `next_territory` (when not `none`) must not textually match
  the prefix of any `quotable` token in the same row (cheap screen;
  real disjointness is the brief's §4.2 proof, checker only catches
  the verbatim re-open).

### Evidence / supersession / ceilings / pins
- **E1** `evidence` non-`UNKNOWN` ⇒ contains `EXIT:0` and a file or
  run-id token (`drafts/...` or a ≥8-digit run id). A sheet citing a
  run without RESULT/EXIT is not evidence (producer §0.5). Strict:
  evidence=UNKNOWN FAILs on every row with span≠n/a.
- **E2** `supersedes`: `none` only on row_version=1; version>1 ⇒
  names retired value + source (contains `->` or a sheet name).
  A span change without supersession is how 6/7 survived.
- **E3** `ceilings` parses `delta_paid=<0|1> closes=<0|1>` plus
  optional `;`-tags; `closes=1` ⇒ status full/iso_gated_full and
  delta_paid stated; any `tag=im_eq_pi2Gamma_enlarged` ⇒ status full
  (enlarged cond2 vacuity is not claimable at gap≥1 — t12 today).
- **E4** `export` path exists under repo; `export_sha256` is 64-hex
  and **equals the file's actual sha256** (checker hashes it) or
  `UNKNOWN` (strict FAIL if need≠none, WARN otherwise). A pinned-but-
  wrong hash FAILs in both modes — worse than UNKNOWN.
- **E5** History replay: history log lines parse
  `date swarm slice field old->new evidence`; per slice, versions in
  the log are consecutive and the last entry's version = col 18
  row_version; every field named in the log is a real column. Full
  seed→current value replay is main's audit, checker verifies the
  chain has no gaps (a missing line = an unrecorded fold).
- **E6** STATUS cross-check (optional `--status STATUS.md`): every
  `span` fraction quoted in STATUS for a registry slice equals cols
  9–10 or checker FAILs `STATUS stale` (producer §5: fold ledger
  first, then STATUS). Regex-extract `t1[0-9]|C(7|13|19)` near
  `\d+/\d+`; ambiguous matches WARN, never silently pass.

### Brief gate (`--slice <s>`, producer spec §4.4 mechanised)
- **B1** Row exists, strict-clean, `export_sha256` known, evidence
  EXIT:0. **B2** Reject closing scope if need ∈ {none, forbidden_iso};
  reject producer (non-diagnostic) scope if status=unverified or
  missing_w=UNRECORDED. **B3** Emit the row verbatim + row_version +
  ledger sha256 for pasting into the brief; checker prints, main
  pastes — no hand transcription (the original sin at t12).

## 3. Modes and the missing_w grammar

`--seed` (first transcription only): UNKNOWN pins, prose killed
cells, and all-UNKNOWN numeric triples are WARN not FAIL, so main can
transcribe the §3 seed and see the full defect list in one run;
`briefable=0` is forced in seed mode regardless. Everything else
(arithmetic N2/N4/N5, cross-field P, grammar K1 shape, wrong-hash E4)
FAILs even in seed mode — seed mode forgives *absence*, never
*inconsistency*. Strict is the default and the only briefable mode.

missing_w cell grammar (TSV-safe: no tabs/`;`, commas ok):
`none | n/a | UNRECORDED | w1=<expr>[,w2=<expr>...]` where `<expr>`
is `c<i>[+c<j>...]=1` (0-indexed coords, i<kerDim) optionally followed
by the explicit vector `[0,1,...]` of length kerDim; if both given,
checker verifies expr⇔vector (c4=1 ⇔ unit vector at index 4;
c3+c5=1 ⇔ ones exactly at 3,5). Screening sentence for briefs is
generated from this cell, not retyped.

## 4. Seed-row corrections main applies at transcription

### t12 — replace seed row wholesale (D0 landed)
19 cols, in order (basis coords from D0 RESULT, verbatim):

```
t12  A  drafts/t12_selmer_fast_v3.json  b5efe3fdce4bffca7ee11592c438222ec41a0c42123e195261d9915a1c21fb01  7  0  7  grh=1,certify=0  5/7  gap2  w1=c4=1 [0,0,0,0,1,0,0],w2=c3+c5=1 [0,0,0,1,0,1,0]  {D0=[0,0,0,1,0,1,0],D3=[0,1,0,0,0,0,1],D6=[1,0,0,0,0,0,0],D7=[1,0,1,1,0,1,1],D12=[0,1,0,0,0,0,0]}  filler_only  none_recorded  unassigned_P1-P4_swarm116_t12_gap_next  drafts/swarm116_t12_D0_recompute.md:RESULT_span=5/7_EXIT:0  span 6/7+unverified+diagnostic_first (producer-spec seed / swarm110) -> 5/7 gap2, 6/7 rejected, sixth_record=missing  1,2026-12-21-swarm116  delta_paid=0 closes=0;cond2_landed_grh1;payoff=S1b_retirement_only;hits_needed=2;screen=c4_or_c3xor_c5
```

Notes: (a) `killed=none_recorded`, **not** the seed's nominal mumford
token — D0 found no banked mumford_gap RESULT log, larger boxes
(deg2≤200,deg3≤16,deg4≤8,deg5≤3) declared unsearched; recording them
as even nominally killed would shrink producer space on no evidence.
(b) `next_territory` is deliberately `unassigned_...`: gap_next P1–P4
(ternary deg6–11 176,904; sparse 47,320; box2 deg6–8; v-first ext
2,017) are partitioned but lane assignment is main's dispatch call —
checker P5/K5 accept the token, brief gate B requires main to replace
it with the lane's exact cell before spawn. (c) row_version: 1 if this
is the instantiation row (history log's first t12 line records the
seed→D0 supersession); if main first transcribes the stale seed as v1,
this correction is v2 with its own history line — never both.
(d) One hit ⇒ 6/7 gap1 (need stays filler_only, missing_w collapses
to the surviving functional); span-full needs two hits whose
(w1,w2)-evaluations span F2². Checker N5 enforces the dimension drop.

### Other seed rows — defects checker will flag, main fixes from source (not invented here)
- **t3**: isoUsed/upper UNKNOWN with kerDim=1 known ⇒ N1 mixed-triple
  FAIL even in seed mode. Fix: pin isoUsed from export or set whole
  triple UNKNOWN + diagnostic_first until D0-style recompute.
- **t16**: status `iso_gated` not in enum ⇒ N4 FAIL. Span "enlarged
  1/3" is not `num/kerDim` in the computed kernel ⇒ N3 FAIL: record
  computed-kernel span or UNKNOWN/unverified, enlarged figure goes to
  ceilings tags. need=forbidden_iso stands.
- **C19**: status `gap1+iso_gated` ⇒ N4 FAIL; correct is `gap1`,
  isoUsed=1/upper=7 in cols 6–7, `iso_owed` tag in ceilings (P3),
  missing_w=`w1=c5+c6=1` (dim 1 = 6−5 ✓). Killed summary ⇒ K1 WARN
  until expanded to tokens with tested sums; deg14 token must be
  `nominal` naming crack74/84/92 (K2), deg12 35/36 quotable only
  with cell2 exception named + open (K2).
- **t17**: status iso_gated_full ✓ (5/5, iso2, upper7), need
  hedge_only ✓ (P2); killed prose ⇒ K1 WARN until tokenised with
  tested sums or marked nominal. Route-B cap decision stays Jason's;
  checker records it in ceilings, authorises nothing.
- **t18**: full/none ✓; basis + evidence must pin crack24 record
  `(u,v,coords)` + verifier 136/136 EXIT:0 (E1/N6) — seed names
  neither basis nor hash, so strict FAIL until pinned. Gap-1 briefs
  forbidden is then B2-mechanical.
- **C13/t15**: full/none ✓, bases named ({D0,D5} / {D0,D3,D6,D9,D15});
  coords/hash/evidence still owed (N6/E1/E4). C13 grh cell must parse
  as `grh=1+omitted[269],certify=0` (N7).
- **All n/a rows** (t4,t5,C7,t6,t8,t9,t10,t11,t14): missing_w=`n/a`
  (N5), next=`none` (P5), branch/export/sha/grh_certify/evidence
  absent from seed table ⇒ seed WARNs, strict FAILs until main pins
  from exports. Checker must not let `need=none` rows skip pinning
  silently in strict mode — they are quotable in STATUS too (E6).

## 5. Pseudocode (one light slot, stdlib only)

```python
REG = "t3 t4 t5 C7 t6 t8 t9 t10 t11 t12 C13 t14 t15 t16 t17 t18 C19".split()
COLS = [...19 names, producer spec §2 order...]
def check(tsv, hist, seed=False, slice_=None, status=None):
    fails, warns = [], []
    def fail(s,c,r,d): fails.append(f"FAIL {s} {c} {r} {d}")
    def soft(s,c,r,d): (warns if seed else fails).append(...)  # absence only
    rows = parse_tsv(tsv)                     # S1 header, S3 blanks/tabs
    assert_registry(rows, REG)                # S2 exactly-once, order
    for r in rows:
        enums(r)                              # S4, P1, N7 grh parse
        if mixed_unknown(r.kerDim, r.isoUsed, r.kerDimUpper): fail N1
        elif known: require(r.upper == r.kerDim + r.isoUsed, N2)
        span = parse_span(r.span, r.kerDim)   # N3: num/kerDim|UNKNOWN|n/a
        require(r.span_status == derive_status(span, r.isoUsed), N4)
        require(missing_w_dim(r.missing_w) == gap(span), N5)  # + expr⇔vec
        require(basis_count(r.basis) == span.num or n/a rules, N6)
        cross_field_need(r)                   # P2..P5 table
        for tok in split(r.killed, ';'):      # K1 grammar regex
            require_token(tok)                # K2 quotable/nominal, K3 grep
        require_no_dup_or_next_overlap(r)     # K4, K5
        evidence_exit0(r)                     # E1 (soft if UNKNOWN+seed)
        supersedes_vs_version(r)              # E2
        ceilings_parse(r)                     # E3 delta/closes/tags
        pin_hash(r)                           # E4 sha256(export)==col4
    replay_history(hist, rows)                # E5 consecutive versions
    if status: status_span_match(status, rows)  # E6
    if slice_: brief_gate(rows[slice_])       # B1,B2; print row+ver+sha B3
    print(f"RESULT producer_ledger_check rows={len(rows)} "
          f"fails={len(fails)} warns={len(warns)} "
          f"briefable={int(not fails and not seed)} EXIT:{int(bool(fails))}")
    return 1 if fails else 0
```

Mutation tests main runs once at instantiation (each must FAIL):
flip t12 span to 6/7 (N4/N5: w dim 2≠gap1); set t18 need=closing
(P2); drop isoUsed on t17 (N2/N4); mark deg14 token quotable (K2);
paste seed t12 row (P4 blocks producer, B2); corrupt one sha256 hex
digit (E4); delete a history line (E5); blank a cell (S3). A checker
that passes any mutation is not briefable-from either.

## 6. What this buys / does not buy

Buys: producer-spec §5 made mechanical — stale span/iso/w/killed
briefs reject before spawn, t12's corrected 5/7/gap2/2-dim-w row is
transcription-ready, and seed defects (t3/t16/C19 enums, prose killed
cells, unpinned hashes) enumerate in one seed-mode run instead of
surfacing lane by lane. Does not buy: the ledger itself, any span
raise (t12 still needs two hits, filler priority), iso discharge,
saturation, Coleman, delta, or % movement — `closes=0 delta_paid=0`.

RESULT swarm116_ledger_checker_spec rules=S1-S4,N1-N7,P1-P5,K1-K5,E1-E6,B1-B3 modes=seed_warn_absence_only,strict_briefable,brief_gate_slice pseudocode=stdlib_noCAS mutations=8 t12_correction=span5/7_gap2_w1=c4,w2=c3+c5_basis=D0,D3,D6,D7,D12_need=filler_only_killed=none_recorded_sha=b5efe3fd...fb01_supersedes_6/7_rejected seed_defects=t3_N1,t16_N3/N4,C19_N4+iso_owed,t17/C19_K1_prose,t18/C13/t15_E1/E4_pins,na_rows_missing_w=n/a delta_paid=0 closes=0 EXIT:0

Friction footer: producer seed was stale on arrival at t12 (D0 landed
same swarm) — third vintage in one day, which is the defect the ledger
exists to kill; checker spec therefore had to carry a corrected row,
not just rules. Seed table omits branch/export/sha/grh/basis/evidence
for most rows, so strict-mode defect list at instantiation will be
long by design; seed mode exists to make that list one run, not ten.
missing_w grammar and gap<k> generalisation extend producer spec §2
(where w was a single functional and status enum stopped at gap2) —
flagged in N4/N5/§3 for main to ratify or amend at instantiation.
No git/Lean/GHA/CAS/execution; this note only.
