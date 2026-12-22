# defaults105 — t15 BDDF pairing dispatch readiness (shard4 tail + shards 5–15)

Date: 2026-12-22. Scope: verification + exact dispatch commands only.
**Nothing dispatched, no git action, no heavy run.** Labels throughout:
GRH ambient, `delta_class<=5` OPEN, `delta_paid=0`, closes=0.

## Verdict

Scripts are ready; dispatch is **not yet executable** — one blocker:

- All 12 targets exist locally and are template-uniform (below), but
  **none is tracked in git** (`git ls-files` empty for every target;
  HEAD `3204691` on `Goormaghtigh.goormaghtigh_conjecture.R1.H2`).
  `heavy-slot.yml` checks out the dispatched ref and its guard step
  (`test -f "$TARGET"`) would `REFUSE … exit 2` for every one.
- Fix = commit + push these 12 `.gp` files on the working branch,
  which needs Jason's approval for that action (defaults
  authorisation ≠ push approval, per agents.md heavy-slot rule).
  That approval is the only gate; no script edit is needed.

## Targets verified (exist, ranges contiguous, no gap/overlap)

| target | shard | prime range (lo,hi] | bytes | sha256[:12] |
|---|---|---|---|---|
| `drafts/crack104a_t15_shard4_tail.gp` | 4tail | (308951, 312500] | 2351 | `5a9cb2fe03e6` |
| `drafts/bddf_t15_shard5.gp` | 5 | (312500, 375000] | 2027 | `9eb96a5121f0` |
| `drafts/bddf_t15_shard6.gp` | 6 | (375000, 437500] | 2027 | `710679b216e0` |
| `drafts/bddf_t15_shard7.gp` | 7 | (437500, 500000] | 2027 | `4cfe3f9ae37d` |
| `drafts/bddf_t15_shard8.gp` | 8 | (500000, 562500] | 2027 | `3a980ae5a670` |
| `drafts/bddf_t15_shard9.gp` | 9 | (562500, 625000] | 2027 | `e86ba3481c0b` |
| `drafts/bddf_t15_shard10.gp` | 10 | (625000, 687500] | 2032 | `cf9c92f9beae` |
| `drafts/bddf_t15_shard11.gp` | 11 | (687500, 750000] | 2032 | `f9fd2e8ac205` |
| `drafts/bddf_t15_shard12.gp` | 12 | (750000, 812500] | 2032 | `c60ae44f905c` |
| `drafts/bddf_t15_shard13.gp` | 13 | (812500, 875000] | 2032 | `e597e2eff17f` |
| `drafts/bddf_t15_shard14.gp` | 14 | (875000, 937500] | 2032 | `7fbf0385e425` |
| `drafts/bddf_t15_shard15.gp` | 15 | (937500, 1000000] | 2036 | `91ddd0a52573` |

- Tail + shards 5–15 chain exactly onto the salvaged shard-4 log
  (4772 PAIRED records, p ≤ 308951; tail is p > 308951, disjoint,
  union on `(p,r)`), completing (0, 1000000] at cutoff=1000000.
- Uniformity: shards 5–15 are byte-identical modulo shard/lo/hi
  numerals (normalised sha256[:12] all `944450721373`); the tail's
  executable body is identical to shard 5's modulo range/label
  (`diff` clean after substitution). Same template as shards 0–3,
  which already ran to RESULT locally, so GP parse is sibling-proven;
  no separate definitions-load toy exists in-script (scripts call
  `main()` immediately) — accepted on sibling evidence, flagged here.
- Common parameters in every script: `g=x^29+4*sum(i=0,28,x^i)`,
  `default(parisize,2000000000)`, S primes {2,3} skipped,
  `A=58 B_taper=60 ceiling=48.2885 index=49152`, witness
  `alpha=nfbasistoalg(bnf,res[2])` (power-basis Mod form).

## RESULT discipline (all 12, verified in source)

1. `START bddf_t15_pairing_gp shard=<s> lo=<lo> hi=<hi> gp=<version>`
2. `stage bnfinit_done clgp=… cyc=… fu=… elapsed_ms=…`
3. Guard: if `clgp!=1 || cyc!=[] || fu!=14`, prints
   `RESULT bddf_t15_pairing_gp shard=<s> ABORT … delta_paid=0` and
   returns — an ABORT RESULT is a failure, **not** coverage.
4. Per-candidate `PAIRED p=… r=… e=0 alpha=…` / `SKIP p=… r=… why=…`
   lines; `heartbeat` every 2000 primes.
5. Final line, exactly one on success:
   `RESULT bddf_t15_pairing_gp shard=<s> lo=<lo> hi=<hi> primes=…
   candidates=… paired=… skipped=… cutoff=1000000 A=58 B_taper=60
   ceiling=48.2885 index=49152 elapsed_ms=… delta_paid=0 grh=1`
6. Ends `main();quit;` — no interactive hang.

Acceptance per slot (agents.md): download `heavy-slot-log` artefact;
require in `slot.log` the header `kind: gp` + exact `target:` +
`head:` = the pushed commit containing the target, the non-ABORT
RESULT line with matching shard/lo/hi, `paired+skipped=candidates`,
and `EXIT:0`. GP exits 0 on syntax error, so **missing RESULT =
failure regardless of EXIT**. A timeout/SIGTERM kill is inconclusive,
never coverage; requeue only with differing discipline stated.

## Timeout pricing

Local evidence: shards 0–3 completed in 295/299/431/421 s
(elapsed_ms in their RESULT lines); shard 4 reached 4066 candidates
at 269 s before dying pre-RESULT. Shards 5–15 are the same width
(62500) at larger p. Proposed (main/Jason to confirm — these are
proposals, not an authorised cap extension):

- Shards 5–15: `inner_timeout_seconds=1800` (≈4× slowest completed
  shard, covers larger-p `bnfisprincipal` cost + slower runner),
  `timeout_minutes=45` (apt pari-gp install + 30 min inner + upload).
- Shard-4 tail: width 3549 (≈6% of a shard) + ~11 s `bnfinit`;
  `inner_timeout_seconds=600`, `timeout_minutes=20`.

## Exact dispatch commands (run only after commit+push approval)

Concurrency group is per kind+target, so all 12 may dispatch in
parallel on separate runners. `--ref` is mandatory on every line
(wrong-ref runs are vacuous).

```bash
gh workflow run heavy-slot.yml --ref Goormaghtigh.goormaghtigh_conjecture.R1.H2 -f kind=gp -f target=drafts/crack104a_t15_shard4_tail.gp -f inner_timeout_seconds=600 -f timeout_minutes=20
gh workflow run heavy-slot.yml --ref Goormaghtigh.goormaghtigh_conjecture.R1.H2 -f kind=gp -f target=drafts/bddf_t15_shard5.gp -f inner_timeout_seconds=1800 -f timeout_minutes=45
gh workflow run heavy-slot.yml --ref Goormaghtigh.goormaghtigh_conjecture.R1.H2 -f kind=gp -f target=drafts/bddf_t15_shard6.gp -f inner_timeout_seconds=1800 -f timeout_minutes=45
gh workflow run heavy-slot.yml --ref Goormaghtigh.goormaghtigh_conjecture.R1.H2 -f kind=gp -f target=drafts/bddf_t15_shard7.gp -f inner_timeout_seconds=1800 -f timeout_minutes=45
gh workflow run heavy-slot.yml --ref Goormaghtigh.goormaghtigh_conjecture.R1.H2 -f kind=gp -f target=drafts/bddf_t15_shard8.gp -f inner_timeout_seconds=1800 -f timeout_minutes=45
gh workflow run heavy-slot.yml --ref Goormaghtigh.goormaghtigh_conjecture.R1.H2 -f kind=gp -f target=drafts/bddf_t15_shard9.gp -f inner_timeout_seconds=1800 -f timeout_minutes=45
gh workflow run heavy-slot.yml --ref Goormaghtigh.goormaghtigh_conjecture.R1.H2 -f kind=gp -f target=drafts/bddf_t15_shard10.gp -f inner_timeout_seconds=1800 -f timeout_minutes=45
gh workflow run heavy-slot.yml --ref Goormaghtigh.goormaghtigh_conjecture.R1.H2 -f kind=gp -f target=drafts/bddf_t15_shard11.gp -f inner_timeout_seconds=1800 -f timeout_minutes=45
gh workflow run heavy-slot.yml --ref Goormaghtigh.goormaghtigh_conjecture.R1.H2 -f kind=gp -f target=drafts/bddf_t15_shard12.gp -f inner_timeout_seconds=1800 -f timeout_minutes=45
gh workflow run heavy-slot.yml --ref Goormaghtigh.goormaghtigh_conjecture.R1.H2 -f kind=gp -f target=drafts/bddf_t15_shard13.gp -f inner_timeout_seconds=1800 -f timeout_minutes=45
gh workflow run heavy-slot.yml --ref Goormaghtigh.goormaghtigh_conjecture.R1.H2 -f kind=gp -f target=drafts/bddf_t15_shard14.gp -f inner_timeout_seconds=1800 -f timeout_minutes=45
gh workflow run heavy-slot.yml --ref Goormaghtigh.goormaghtigh_conjecture.R1.H2 -f kind=gp -f target=drafts/bddf_t15_shard15.gp -f inner_timeout_seconds=1800 -f timeout_minutes=45
```

No `args`/`env`/`oai` inputs needed (defaults `""`/`""`/`false`).
Post-dispatch: record run IDs, then fold each artefact's RESULT +
EXIT into STATUS/plan/OBLIGATIONS same turn; full-16 acceptance
(margin ≥ +1) is judged only after tail + 5–15 all land and are
exact-verified — dispatch alone pays nothing (`delta_paid=0`).

RESULT defaults105_t15_dispatch targets=12 exist=12 tracked=0 ranges_contiguous=1 template_uniform=1 result_discipline_ok=1 dispatch_blocker=commit_push_approval_owed dispatched=0 git=0 heavy=0 delta_paid=0 grh=1 closes=0

## Friction footer

- Trouble: readiness looked complete from the filesystem alone; the
  actual blocker (all 12 targets untracked, workflow guard would
  REFUSE) only showed via `git ls-files`. Rule: every dispatch-
  readiness check includes tracked-on-ref status, not just existence.
- Trouble: no in-script definitions-load toy RESULT (agents.md asks
  for one); sibling shards 0–3 running the identical template is the
  substitute evidence — stated explicitly rather than assumed.
- No timeouts, no EXIT:127, one file written as scoped.
