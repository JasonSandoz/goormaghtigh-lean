# Finish small-t (t≤5) — live queue (2026-12-21, swarm 8/10)

Scope: this file only. No Lean/git/heavy CAS run by author.
Supersedes routing in `small_t_next.md`, `t3_next_exact.md`,
`pronic_smallt_next.md` only where state moved; design detail
stays there. H2 open; nothing here closes a curve or H2.

## 0. Target field

```lean
closed_small_t : ∀ s : RawSol, 2000 < s.y → 4 ∣ s.y → s.t ≤ 5 → False
```
(labelled field, `h2_spectral_bridge_full.lean`; untouched by
assembly W1). t=2 leaf must be scoped explicitly before any
discharge claim — never absorb silently.

## 1. State (verified from logs, 2026-12-21)

- **t3**: certify done (`RESULT t3_certify mode=full cert=1
  clgp=1 fu=2`, `pari_20261219_t3_certify_toy2.log`; cite toy2,
  never toy1). Field probe / Selmer / Coleman all still owed.
  Route is rank-1 + p=13 Coleman/MW-sieve, NOT Exact-3
  (threshold t-3=0, expected kerDim=1, slack=-1 pre-registered
  as expected, not a bug).
- **t4**: v3 export kerDim=1=threshold, slack 0,
  certifyResult=1, cond1=1, isoUsed=0
  (`pari_20261220_t4_selmer_v3.log`). Cond2 vacuous (s=1,
  `cond2_t4_im_eq_pi2Gamma` emitted into 69-thm bridge,
  generator --check PASS; Lean check of 69-thm bytes passed
  per 2026-12-20 run, axioms check failed/uncounted — do not
  quote axioms-clean for the 69-thm version). S1a/S1c +
  Coleman + B2a rows labelled/owed. t4 not closed.
- **t5**: v3 kerDim=2=threshold, certifyResult=1, cond1=1;
  cond2=1 prod N=900/910 verified, in bridge. Second kernel
  vector UNIDENTIFIED (never label d3). Coleman owed.
- Unconditional curves include t4, t5 (bnfcertify=1).

## 2. Finish queue (main only; Lean serialized, one heavy CAS)

1. **t3 field probe** (cap 300s, seconds expected): exact
   command in `t3_next_exact.md` §1. Acceptance: RESULT
   present, disc=2^8·3^5·23, clgp order 1, fu=2 matching
   claimed units up to recorded equivalence, n2=1.
   Kill: hK>1 / disc mismatch / n2≠1 → stop, re-examine.
2. **t3 fast Selmer** (cap 900s): amb/targets only from probe
   dec counts; expected `FAIL_ker_above_threshold` is the
   pre-registered outcome. Schema-v2 export + verifier
   `--allow-over-threshold`, non-canonical by design.
3. **t3 rank=1** (light python, may overlap CAS wait):
   G3 in `t3_small_curve_pipeline.md`.
4. **t3 p=13 Coleman/MW-sieve**: probe then 16-disk;
   sieve alone does not close — rank + Coleman together.
5. **t4/t5 Coleman promotion**: Stage-1 rows are
   necessary-not-sufficient; true-Ann assembly owed.
   Corrected gate: α₀-unit or c_e Newton polygon, never j0.
6. **Bridge/assembly wiring**: `closed_small_t` discharge
   only after t3/t4/t5 each closed + t=2 leaf scoped;
   single landing, docs same turn as EXIT:0.

## 3. Do-not list

- Do not rerun t3 certify (done, toy2).
- Do not quote t4 69-thm bridge axioms-clean (uncounted).
- Do not label t5 second kernel vector d3.
- Do not staff Exact-3 machinery at t3.
- No commit/push/submit without Jason approval.

## Friction footer

Trouble: small-t state scattered across ≥4 sheets at different
dates (t4 cond2 "not run" in `pronic_smallt_next.md` vs
emitted+checked in status_2217) risks re-staffing finished
work. Rule: one live finish sheet per slice, superseded in
place; §1 state grep-verified from RESULT lines at write
time, never copied from memory. Expected effect: no stale
queue gets launched twice.
