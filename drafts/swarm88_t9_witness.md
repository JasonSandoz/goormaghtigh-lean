# swarm88 9/10 — t9 witnesses / T1 at heads 983bfd9 / 6f1106b

Scope ONLY: this file. NO Lean/git/heavy/dispatch run by author.
Heads as briefed: `983bfd9` (Coleman polygon gate t5 t6, t9 witnesses),
`6f1106b` (Coleman prec12, pronic prime, BDDF audit, t9 T1), on top of
`4754ede` (t9 survivor print). STATUS.md headline still reads head
`78f404a` (~09:11 PST fold) — it lags both heads; do not quote it for
t9 T1 state.

## Verdict

**Survivor identity: RESOLVED as one distinct T1 divisor; enlarged-Γ
acceptance: code+record+config landed, acceptance RESULT log NOT yet
landed; cond2 NOT run.** Quote exactly that, nothing stronger.

- 2 survivor *records* = **1 distinct survivor** (`drafts/t9_survivors.md`):
  B2 and B3 records identical in `(u,v,label,coords,ambient,hashes)`,
  only `stage` differs. Never "two D1s / two hits" as distinct divisors.
- Distinct candidate, coeffs low-to-high:
  `u=[1,-1,-1,1,0,1,-1,-2,1]` (deg 8,
  `1-y-y^2+y^3+y^5-y^6-2y^7+y^8`),
  `v=[-7,2,8,-2,-2,-10,-2,12]` (deg 7), `label=T1`, `coords=[1,0,1,1]`,
  `sieve_mask=1`, ambient support `{0,2,4,5,6,8}`,
  `selmer_sha256=7158fdeed7a26e31b9d76d8a582a68ae8c85eb6c061512a6cd0512bd43521944`,
  `sieve_hash/cond_hash=2e91be995e2beee6`, `saturation=UNKNOWN`.
- Provenance chain on disk: GHA run `50855564578`, head
  `4754ede78b4f30b2d8ebe61b693126d3777ec479`, `--stage B`,
  artefact `slot.log` sha256
  `6d0ee8813cc14183cc80c2fdd7fdd48977a9adc0bb4a457b388f19f2621ec8b7`,
  `RESULT t9_d1 stage=B scanned=6161972 survivors=2 target_hits=2
  offtarget_hits=0 s=4 cond1=0 GRH=1 status=EXHAUSTED exact=1`, `EXIT:0`
  (`drafts/t9_survivors.md`, verbatim SURVIVOR lines there). This
  supersedes the identity gap in `drafts/t9_box_B_result.md`
  (run 50854715969: counts PASS, `.jsonl` missing from artefact,
  identities unquotable) — that sheet's ceiling still stands for
  that run; the rerun is the identity source.
- T1 record/config landed at 6f1106b:
  `drafts/t9_t1_record.json` (mumford/coords/label/selmer sha,
  `exact_verifier_result="RESULT t9_exact_verifier status=ok
  coords=(1, 0, 1, 1) label=T1"`, artefact
  `drafts/t9_t1_exact_verifier.log` sha256
  `6695496790e32b9eb7298ea41d54ed232fbe02650407ce56dabfbbd178d23b3d`,
  `saturation=UNKNOWN`, `GRH=1`) and
  `drafts/t9_t1_enlarged_config.json` (`gamma=<D0,D1>`, 4 cosets
  `0/D0/D1/D0+D1` with D0+D1 Mumford still `OWED: Cantor composition
  in driver`, `cond1_enlarged=1`, `driver_generalisation_owed=1`,
  pricing `e=17, trust_floor_T=44, diag_N_start=1800, prod_N=null`,
  rule `ceil10(44+Lmax+15)`).
- Binder + 4-coset driver landed same head:
  `drafts/t9_d1_bind.py` (slot transcript → record → verifier
  artefact → `t9_enlarged_cond2.accept_d1` → config → driver
  `--self-test`/`--check` light; drift refuses) and
  `drafts/t9_cond2_4coset_driver.py` (branches over both divisible
  cosets, calibrate4 over 7 classes, N/N+10 stability, export both
  cond1 values). **No landed log contains
  `RESULT t9_d1_bind pass=1`, `RESULT t9_t1_record gate=1`,
  `RESULT t9_enlarged_cond2 pass=1`, or a driver RESULT** (grep of
  `drafts/*.md`, `drafts/*.log`, `STATUS.md`: no hits; only
  `drafts/t9_t1_exact_verifier.log`, 2 lines, exists). Code present
  ≠ gate passed. Driver `--self-test`/`--check` print
  `d1_accepted=0` by construction — never quote them as acceptance;
  acceptance is `gate.accept_d1=1` on the bound record, in a landed
  RESULT log.

## Witness registry (983bfd9) — now stale in one clause

`drafts/t9_all_ker_witnesses.py`: all 16 ker combos, ambient/local
checks, exact Mumford witnesses registered only for
`0000` trivial, `1001` D0 (`u=y,v=-1`), `1000` extra
(`u=y^2-y+1,v=2y-1`, square cert rechecked), `0001` D0*extra;
resolved span dim 2, unresolved dim 2 ≤ B9=2 counting; remaining 12
incl. T1/T2 "NO witness claimed". That was true at writing and is
**superseded for T1 only** by the survivor/record above; T2 still
has no witness, and the registry file has not been updated to
register T1 (span would become dim 3 with T1=(1,0,1,1) — do not
quote that until the registry itself is updated and rerun; it pays
no δ_class by itself either way: Route2a identification + theory
fields owed, per the file's own ceiling).

## Labels table (quote whole, every time)

| label | value |
|---|---|
| curve/branch | t9, Branch A, leaf R1.H2.R1.H1 first; H2 OPEN ~81%/~55% judgement |
| GRH | GRH-conditional, `GRH=1`, certifyMode=0, clgp order 2; δ_class≤2 open, δ_unit=0 |
| s / kerDim | `s=4=kerDim`, threshold 6, slack B=2 (tightest, with t12) |
| isoUsed | 0 (kerDim, not kerDimUpper) |
| kerSigmaDim | 1, ker σ=⟨v⟩, v=T1=(1,0,1,1), d0Coords=(1,0,0,1), σ(d0)≠0 |
| cond1 | **0 under ⟨D0⟩** (genuine, paircheck PASS 50848701579); repaired **only** under enlarged Γ=⟨D0,D1⟩ with D1=T1, σ(D1)=0, π₂(Γ)={0,σD0}, cond2 RHS unchanged |
| cond2 | **not run** under enlarged Γ; no Y, no export, no verifier |
| saturation | UNKNOWN (record, config, driver export schema all carry it) |
| Stage-1 vs true-Ann | Stage-1/halving, not true-Ann; Coleman p=5 rows annihilating log D0 **and** log D1 still owed |
| vacuity | not vacuous: s=4=kerDim preflight in RESULT; cond1=0 is measured, not s=1 shorthand (2026-12-19 cond1=1 void) |
| closes | nothing: no curve, no leaf, nothing uploadable |

Thin-evidence flag: `drafts/t9_t1_exact_verifier.log` is 2 lines
(RESULT + source line) — no GP `definitions_load/done` RESULTs, no
delta-coords/square-cert detail. It satisfies `accept_d1`'s
mechanical binding (file+sha+RESULT-in-artefact,
`t9_enlarged_cond2.py:242-280`) but is weaker than the verifier
artefacts elsewhere; the bind/diag slot should re-derive coords
in-slot (exact verifier stage) rather than inherit the 2-line log
as the sole coords evidence.

## Next enlarged-Γ gate (main-held, in order)

1. **Bind light (no heavy CAS):** `python3 drafts/t9_d1_bind.py
   --self-test`, then `python3 drafts/t9_d1_bind.py`, output to a
   named new log (refuse-overwrite; e.g.
   `drafts/t9_d1_bind_20261221.log`). Acceptance conjunctive:
   EXIT:0 + `RESULT t9_d1_bind pass=1 … records=2 distinct=1
   label=T1 coords=1,0,1,1 gate_accept=1 driver_self_test=1
   driver_check=1 cond1_enlarged=1 cond2=not_run GRH=1 s=4
   slack=2 saturation=UNKNOWN closes=none`. Missing RESULT =
   failure at any EXIT. Any drift refusal = STOP, fix provenance,
   never re-derive targets from a drifted export.
2. **Registry update:** register T1 in
   `drafts/t9_all_ker_witnesses.py` (exact Mumford + ambient
   support {0,2,4,5,6,8}), rerun `--table`, land RESULT log;
   ceiling unchanged (no δ payment).
3. **Diag slot (one heavy CAS, mem-gated, caps frozen):** driver
   production at diag price only —
   `python3 drafts/t9_cond2_4coset_driver.py
   --d1-record drafts/t9_t1_record.json --N 1800
   --disk-reps 4,8,12,16,20,24,28,32
   --out drafts/stoll_q_t9_enlarged_diag_export.json`
   (refuse-overwrite out; disk reps y≡0 mod 4 Branch A asserted;
   toy batch + calibrate4 + tree4 at N and N+10 stability +
   constancy gate inside driver; state/depth cap hit = FAIL with
   partial Y, never truncated PASS; `--allow-partition-union`
   only if pre-registered, not as in-slot rescue). Same-slot
   verifier on the export; RESULT + export + verifier log all in
   artefact, survivor/record identity verbatim. Diag buys Lmax
   pricing only — cond2 claim waits for prod.
4. **Prod:** `prod_N=ceil10(44+Lmax+15)` from landed diag Lmax
   only (config `prod_N=null` until then; N=1800 is a price, not
   an inheritance, no silent cap/N escalation). Then Coleman p=5
   annihilating log D0+log D1, Lean cond1 field naming
   Γ=⟨D0,D1⟩, δ_class≤2 — all still owed after any cond2 PASS.
5. Fold same turn into STATUS/plan/OBLIGATIONS with labels whole;
   STATUS headline head must advance past 6f1106b when folded.

## Friction footer

FOLD: Trouble: identity resolved across three heads (4754ede print,
983bfd9 registry saying T1 unwitnessed, 6f1106b record/driver) with
no landed acceptance RESULT log and STATUS still at 78f404a — a
reader can quote "T1 found, cond1 repaired" from file presence
alone, or "T1 no witness" from the stale registry clause. Rule:
a D1 landing is quotable only as the triple (distinct-survivor
transcript + bound record + landed `t9_d1_bind pass=1` RESULT log);
registry and STATUS fold in the same turn the bind log lands, and
file-presence without RESULT is scored not-landed. Measure: next
t9 artefact = bind RESULT log + updated registry table log, then
diag slot RESULT+export+verifier; 0 new t9 witness/identity sheets.
