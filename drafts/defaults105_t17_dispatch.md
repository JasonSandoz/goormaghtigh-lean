# defaults105 — t17 Route B cap400 dispatch sheet (authorised)

Jason authorised t17 cap 120→400 (per main, 2026-12-22); this
supersedes the "NOT authorised" state in
`drafts/crack104g_t17_cap400_ready.md`. This lane dispatched
nothing: no gh, no git writes, no Lean/heavy CAS — verification
and this sheet only. Main runs the one command below.
H2 OPEN: GRH=1, delta_paid=0, closes=0; kerDim=5, isoUsed=2,
kerDimUpper=7 (quote upper), 2 true v=2 rows owed.

## Verified this lane (2026-12-22)

- Driver present: `drafts/t17_v4_dispatch.py` (28,234 B,
  sha256 `6a30468c…62f220`), `--run-routeb-slot` in `--help`.
  Cap 400 is set only inside `run_routeb_slot()`
  (`T17V4_EXACT_CAP="400"`, driver line ~473); other modes
  scrub to the exporter default 120. No cap120 Route B mode.
- Exporter present: `drafts/t17_selmer_fast_v4.gp` (65,333 B),
  `EXACTCAP=120;` default at line 186, env
  `T17V4_EXACT_CAP` digits-validated. Verifier present:
  `drafts/verify_t17_v4.py` (68,517 B).
- Pins match driver constants exactly:
  exporter sha256
  `6bd5c2972a333101e56754bd05c7f6b4f9354a9975de603f8aa9ac775174b046`,
  verifier sha256
  `39665be95cf2561bd7619ce4f9d17d42b327c7b666bddf18cd320ee537e6ecb4`.
- Light gates run, both EXIT:0, nothing dispatched:
  `python3 drafts/t17_v4_dispatch.py --check` →
  `RESULT t17_v4_dispatch mode=check ok=1 fail=none`;
  `--print-routeb` → `mode=print-routeb ok=1 fail=none` and
  prints the command below (multi-line form, same tokens).
- Driver/exporter/verifier are tracked and clean at local
  HEAD `3204691` on branch
  `Goormaghtigh.goormaghtigh_conjecture.R1.H2`
  (`git status` clean for the three files; crack104g sheet
  itself is untracked and not needed by the slot). Main must
  still confirm the pushed ref carries these pins before
  dispatch — wrong ref = vacuous. Remote state not checked
  this lane (no git/network).
- Frozen caps otherwise: toy120 / exporter900 / verifier300 /
  inner1500s / timeout60. Projected exact time ~104s at 400
  (crack104g: diag 50900521298, 98ms/test mean, k=3
  sensitivity 103.9s), far inside exporter900. Cap400 leaves
  330 tests for m5+m6; not a bound.

## Exact one command (verbatim from crack104g; main runs it)

```
gh workflow run heavy-slot.yml --ref Goormaghtigh.goormaghtigh_conjecture.R1.H2 -f kind=python -f target=drafts/t17_v4_dispatch.py -f args="--run-routeb-slot" -f inner_timeout_seconds=1500 -f timeout_minutes=60
```

## Acceptance (from crack104g / driver)

- Require RESULT+EXIT in slot.log, else vacuous.
- Accept only `finding=routeb_discharged ok=1` + EXIT:0
  (exactTests≤400, exactCap=400, controls 7/7).
  Ceiling: isoUsed=0, kerDimUpper=kerDim=5, unlocks t17
  cond2 staffing — no leaf closure, GRH/delta unchanged.
- Kill only on `routeb_exhausted_lt2`.
  `routeb_truncated_cap` proves nothing beyond truncation;
  `routeb_partial1` (isoUsed=1, kerDimUpper=6) → re-price,
  no auto tranche. C19 cap400 is a separate ask.

RESULT defaults105_t17_dispatch cap400_authorised=1 driver_present=1 run_routeb_slot=1 cap400_only_in_routeb=1 exporter_present=1 verifier_present=1 pins_match=1 check_EXIT0 print_routeb_EXIT0 tracked_clean_at_3204691=1 remote_ref_checked=0 exact_command_from_crack104g=1 kerDimUpper=7 isoUsed=2 owed_rows=2 GRH=1 delta_paid=0 closes=0 git_writes=0 lean=0 heavy_cas=0 dispatched=0 EXIT:0

Friction footer: crack104g already priced and gated this slot;
the only delta since is Jason's yes, so this lane was pure
re-verification (pins + print/check) — correct, but note the
sheet it supersedes still reads "NOT authorised" in-tree and
is untracked, so a reader grepping drafts/ can pick up the
stale state. Rule: when an authorisation flips a gated slot,
the dispatch sheet must name the superseded sheet and its
stale claim in the first paragraph (done here); main should
dispatch from this sheet, not re-derive from crack104g.
