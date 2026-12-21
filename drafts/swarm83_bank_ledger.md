# swarm83 4/10 — GHA banking ledger, 2026-12-21

Checked ~17:03Z (09:03 PST) via read-only `gh run list` / artifacts API
(repo JasonSandoz/goormaghtigh-lean) + local drafts scan. No Lean/git/
heavy/dispatch by this agent. "Today" = 2026-12-21 PST (≥08:00Z):
**15 runs, all workflow `heavy-slot`, all UNBANKED.**

Banking test: no `*.log` anywhere in repo (maxdepth 3, excl .git) is
newer than 2026-12-21 08:00Z; newest drafts log is 2026-12-20 17:30Z;
zero `*20261221*.log` in drafts/ (the 16 such names in drafts/*.md are
all planned/absent, verified). So no run below has a banked log
filename — every row is UNBANKED until main downloads `slot.log`
fresh-dated + sha256 + verifier per acceptance bundle.

| # | run id | created Z | identity (per drafts) | status/conclusion | artifact `heavy-slot-log` | banked log |
|---|---|---|---|---|---|---|
| 1 | 50845431550 | 16:24:06 | smoke lean `h2_valuation_kill.lean`, EXIT:0, RSS 2.03GB | completed/success | 999 B, expires 2027-03-21T16:24:10Z | UNBANKED |
| 2 | 50845845193 | 16:26:10 | φ attempt, exit 143 SIGTERM concurrency kill, inconclusive/void | completed/failure | **none** | UNBANKED — nothing to download |
| 3 | 50846493139 | 16:29:30 | t3, concurrency-cancelled, no jobs | completed/cancelled | **none** | UNBANKED — nothing to download |
| 4 | 50846501482 | 16:29:32 | t9 paircheck 1st, GP syntax errors, EXIT:0/no RESULT = void, superseded by #6 | completed/success | 2,135 B, expires 2027-03-21T16:29:34Z | UNBANKED |
| 5 | 50847253259 | 16:33:12 | φ t10 lean `drafts/h2_phi_t10_bridge.lean`, Run slot failed, stuck | **in_progress** | **none yet** | UNBANKED — no artifact exists |
| 6 | 50848701579 | 16:40:33 | t9 paircheck gp, PASS-shaped, authoritative (supersedes #4) | completed/success | 1,290 B, expires 2027-03-21T16:40:34Z | UNBANKED |
| 7 | 50848709075 | 16:40:35 | t3 field probe gp, EXIT:0 but disc_ok=0 (false kill, disc 89424≠1430784) | completed/success | 965 B, expires 2027-03-21T16:40:36Z | UNBANKED |
| 8 | 50850919084 | 16:51:45 | R4b t9 certify diag gp `T=9 MODE=diag` cap600 | completed/**failure** (17:02:20Z) | 384,087 B, expires 2027-03-21T16:51:47Z | UNBANKED |
| 9 | 50850926820 | 16:51:48 | t15 B subset diag python, toy/calib PASS, tree EXIT:4 precision | completed/failure | 378,961 B, expires 2027-03-21T16:51:49Z | UNBANKED |
| 10 | 50850933151 | 16:51:50 | δ t16 Slot V 1st, EXIT:99 missing `--main-agent-held`, void, superseded by #11 | completed/failure | 372,082 B, expires 2027-03-21T16:51:51Z | UNBANKED |
| 11 | 50851319589 | 16:53:48 | δ t16 Slot V retry, EXIT:0, RESULT rankV=40 kerVdim=16 (pays nothing, s=0) | completed/success | 375,054 B, expires 2027-03-21T16:53:49Z | UNBANKED |
| 12 | 50851564083 | 16:55:05 | δ t15 Slot V gp, EXIT:0 RESULT | completed/success | 373,444 B, expires 2027-03-21T16:55:06Z | UNBANKED |
| 13 | 50851678582 | 16:55:39 | assembly kill lean, EXIT:1 sole error :130 `Nat.Prime 3` norm_num gap | completed/failure | 373,001 B, expires 2027-03-21T16:55:40Z | UNBANKED |
| 14 | 50851706711 | 16:55:48 | δ t10 Slot V, success RESULT | completed/success | 373,272 B, expires 2027-03-21T16:55:49Z | UNBANKED |
| 15 | 50852376977 | 16:59:17 | assembly kill rerun (`Nat.prime_three` fix 6034bfd) | completed/success | 5,707,189 B, expires 2027-03-21T16:59:19Z | UNBANKED |

## Artifact expiry risk order (download/bank in this order)

Calendar risk is uniformly low: all 12 existing artifacts expire
2027-03-21 (~90 days), earliest #1 16:24:10Z, spread only 35 min — so
order below is by evidence value / irreplaceability, not expiry date.
The real risk today is quoting any of these as banked: none is.

1. **50848701579** t9 paircheck PASS — authoritative, gates §0 fold.
2. **50852376977** assembly-kill rerun success — kill unchecked until its slot.log EXIT/RSS/head banked; largest artifact (5.7 MB).
3. **50850919084** R4b t9 certify diag failure — just completed 17:02Z, diag verdict only in artifact.
4. **50850926820** t15 B EXIT:4 — precision-wall evidence.
5. **50851319589** δ t16 RESULT, 6. **50851564083** δ t15 RESULT, 7. **50851706711** δ t10 RESULT — Slot V trio, fold with labels.
8. **50848709075** t3 false-kill disc record. 9. **50851678582** assembly EXIT:1 error record (superseded by #15). 10. **50845431550** smoke/RSS datum.
11. **50846501482**, 12. **50850933151** — void runs; bank only as void-ledger evidence, never quoted as results.
- **No artifact, nothing bankable:** 50847253259 (in_progress/stuck, φ t10 — if it dies like 50845845193 its log may never upload), 50845845193 (SIGTERM, already artifact-less), 50846493139 (cancelled pre-job). For these the run record itself is the only evidence; fold as void/stuck, do not wait on expiry.

Note artifact sizes ~373 KB for #9–#14 suggest `drafts/*.log` bundle
copies ride along (per drafts note) — banking should extract `slot.log`
only, fresh-dated, never overwrite.

FOLD: all 15 of today's GHA runs are UNBANKED (12 artifacts expiring 2027-03-21, 3 artifact-less incl. stuck φ 50847253259); main to download/bank in risk order 50848701579 → 50852376977 → 50850919084 → 50850926820 → δ trio, fresh-dated slot.log + sha256 + verifier each, before any is quoted as checked/PASS in STATUS.
Friction: identity of each run had to be reconstructed from ~10 drafts (workflow displayTitle is just "heavy-slot" for all 15); a dispatch record naming target+planned banked-log filename per run id would make this ledger mechanical — also two runs changed state during the ~4 min check (50852376977, 50850919084 completed), so ledger timestamps matter.
