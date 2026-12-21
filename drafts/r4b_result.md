# R4b result — t9 certify diag, GHA 50850919084

Date folded: 2026-12-21. Scope of this fold: this file only.

## Verdict

**EXIT:124 at cap600 — pre-registered expiry branch. No RESULT, no cert.**
t9 remains GRH-conditional; δ_class≤2 (slack B=2) still open; nothing
uploadable. Per pre-registration (`drafts/apply_r4b_fold_card.md`): pricing
only, R4d priced not authorised, **no cap escalation without Jason**.

## Artefact evidence (slot.log in heavy-slot-log artefact)

- Run: https://github.com/JasonSandoz/goormaghtigh-lean/actions/runs/50850919084
  completed/failure, job 10m27s, head `cabb6b7ec360a5edcad04c4a0f61c72a7b12637a`.
- Dispatch: `kind=gp target=drafts/certify_one.gp env="T=9 MODE=diag"
  inner_timeout_seconds=600 timeout_minutes=30` (venue supersession: GHA
  runner apt GP, not local gate-B/Sage GP — recorded honestly).
- `START certify t=9 mode=diag gp=[2, 17, 3]` (apt GP 2.17.3).
- bnfinit fast: `stage bnfinit_done bnfinit_ms=130 clgp=2 fu=8`,
  `stage asserts_pass exp_clgp=2 exp_fu=8 elapsed_ms=130` — tentative
  class number 2, regulator 436575628.8367…, check 1.02135…
- `PHASE 1 [CLASS GROUP]: are all primes good ? Testing primes <= 47685028`
- Last line before kill: `passing p = 37131307 / 47685028` = **77.87%**
  of Phase-1 prime bound (2267 passing-p lines, all passing, no bad prime
  found in tested range).
- Kill: `timeout 600 gp -q drafts/certify_one.gp`, elapsed_seconds=600,
  `EXIT:124`, peak RSS 25,832 kB (~26 MB — memory irrelevant here),
  user 599.92s / system 0.04s, 99% CPU single-core bound.
- `grep -c RESULT slot.log` = 0 → by acceptance discipline this is a
  failure/expiry, not a pass; GP green would not have counted either.

## Pricing (what this slot bought)

- Phase-1 rate on GHA: ~37.13M/600s ≈ 61,900 p-units/s; remaining
  10,553,721 ≈ **~171s** more for Phase 1 alone at linear rate
  (Phase-1 total ≈ 771s). This is ~3× faster than the prior local diag
  (26.2% at cap600, extrapolated ~2,290s) — venue/CPU effect, same bound
  47,685,028.
- Unknowns not priced by this slot: Phase 2 (units) cost after Phase 1,
  and whether any prime ≤47,685,028 is bad (none in first 77.87%).
  So a full certify cap cannot be priced from Phase 1 alone; lower bound
  for Phase 1 completion ≈ 771s, total certify > that.
- R4d (longer cap, e.g. 1800/3600) remains a Jason decision; do not
  silently extend. If authorised, GHA venue + cap ≥1800 would clear
  Phase 1 with margin and measure Phase 2.

## Ceiling

Expiry buys gate readings only: bnfinit/clgp/fu asserts pass, Phase-1
77.87% clean, rate re-measured. It pays nothing toward δ_class≤2,
cond1=0 defect, or leaf closure. H2 open ~81%/55% judgement unchanged.

## Friction footer

- Trouble: artefact bundles every `drafts/*.log` (~200 stale logs) with
  slot.log — diagnosis must grep slot.log specifically, stale logs are
  noise and could be mistaken for this run's output.
- Rule: acceptance/fold reads `slot.log` RESULT+EXIT only; other artefact
  logs ignored unless named in dispatch card. Measure: fold cites slot.log
  lines verbatim (done above).
- Trouble: no heartbeat timestamps inside Phase 1, rate inferred from
  endpoints only. Rule: diag scripts emit elapsed_ms heartbeat per N
  passing-p lines so rate/curvature is measured, not extrapolated.
