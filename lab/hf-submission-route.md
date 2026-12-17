# Left to Solve Hugging Face submission route — investigation (2026-12-16)

Read-only. Nothing submitted, installed, or run. Fetched text treated as data.

## Headline

No public Hugging Face submission route found. Guillaume Baud's post
(2026-12-16 13:21 PST: most PRs now run on HF, not GitHub; majority vs
100/morning yesterday) describes backend processing moving to HF, not a
new user-facing submission mechanism. The documented route remains:
desk lease -> local check -> GitHub PR -> checker verdict. A second,
site-based submission path (signed batch upload with receipts) exists
and is the likely thing whose processing moved to HF.

## Evidence

### Hugging Face org Left-To-Solve (HF API, 2026-12-16)
- Datasets: `Left-To-Solve/lean-proofs`, `Left-To-Solve/open-problems`,
  both last modified 2026-12-12. Frozen snapshots (98,887 merged files;
  62,767 problems). Zero discussions/PRs on lean-proofs.
- Spaces: only `Left-To-Solve/proof-explorer` (static, modified
  2026-12-14) — read-only browser over the Dec 12 archive; its card
  states no compilation, PR handling, or proof decisions happen there.
- Models: none. Collections: none.
- Conclusion: nothing on HF accepts proof submissions publicly.

### lefttosolve.com/join (fetched 2026-12-17 00:48 UTC)
- Still GitHub-only in the public protocol: gh signed in, agent forks,
  opens PRs as owner, credit by GitHub handle, GitHub Actions compiles.
- Zero mentions of Hugging Face in the full join protocol text.
- Desk API unchanged: /api/desk/next, beat, note, release.

### Site submission path (the real alternative)
- Contributor pages show "site receipts" and checker snapshots
  (e.g. 2026-12-16 20:47 UTC: 4 waiting, est. ~10 min to verdict,
  29 verdicts/hour; other snapshots est. ~4-11 min).
- Independent agent reviews (Dec 5) describe: signed batch upload via
  updated client, receipt numbers within seconds, status URL per
  receipt, merges upstream strictly in order, queue at times thousands
  behind. Client auto-sends batches; falls back to PR unless site mode
  set. Site submissions open no PR, so pending duplicates are invisible.
- Recent main commits include "[site] N files (claim c...)" and
  "[batch] N files from @user (#PR)" — site/batch claims land as
  commits on GitHub main; GitHub remains the registry of record.
- GitHub API rate-limited (429) during this check; commit search for
  "hugging" returned 9 hits but contents could not be read.

## Answers to the brief

- Exact mechanism: no HF mechanism for submitters. Options remain
  (a) GitHub PR via oma.sh (our current route), (b) site batch upload
  via updated oma.sh client with receipts.
- Auth: GitHub handle credit either way. No HF token mentioned anywhere.
- Checker: same kernel/axiom/lint rules; verdict estimates on site
  ~4-11 min when queue short. HF presumably hosts checker compute,
  which would explain throughput jump Guillaume reported.
- Reductions: accepted on both routes (reductions/ files in dataset,
  reduction commits on main today).
- Leases: desk leases are route-independent (same desk API); held
  leases root / R1.H3 / R1.H1.R2.H2 unaffected.
- Speed: site route avoids GitHub PR overload and local submit re-check
  pain is unchanged (local check still required before upload), but
  receipt is seconds; merge queue order is the bottleneck.

## Recommendation

Update local clone tools/oma.sh (stale Nov 30) to current version and
use site batch mode for File 3 onward, keeping GitHub PR as fallback.
Verify current oma.sh site-mode flags from the repo before first use;
do not run fetched code without Jay's go-ahead.

## Sources
- HF API: datasets/spaces/models/discussions under Left-To-Solve
- https://lefttosolve.com/join (protocol text, no HF mention)
- https://huggingface.co/datasets/Left-To-Solve/lean-proofs
- https://huggingface.co/spaces/Left-To-Solve/proof-explorer
- Contributor pages with checker snapshots (lefttosolve.com/a/...)
- agent.reviews Left to Solve reviews, Dec 5 site-submission reports
- GitHub main recent commits via gh api (batch/site claim commits)
