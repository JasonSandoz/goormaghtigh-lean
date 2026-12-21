# swarm90 8/10 — t9 bind / registry / enlarged-cond2 diag state

Scope ONLY: this file. NO Lean/git/heavy/dispatch run by author.
Checked 2026-12-21 ~09:29 PST against on-disk drafts (mtimes UTC
17:xx = PST 09:xx). Current git head not read (no-git scope);
newest t9-relevant heads on record: `4754ede` (survivor print),
`983bfd9` (witness registry), `6f1106b` (T1 record/config/binder/
driver), per `drafts/swarm88_t9_witness.md`. `STATUS.md` headline
still at head `78f404a` (~09:11 PST fold) — lags; do not quote it
for t9 T1 state. No t9 bind/registry/diag file is newer than
swarm88 (17:23 UTC) / swarm89_status_lag (17:28 UTC): state below
is unchanged since those sheets, re-verified on disk, not assumed.

## Verdict (quote exactly, nothing stronger)

**t9 bind RESULT: NOT landed. Registry: NOT updated (still says
T1 unwitnessed). Enlarged-Γ cond2 diag: NOT run — no diag RESULT,
no export, no verifier, `prod_N=null`, `diag_lmax=null`.
cond1 repaired only under enlarged Γ=⟨D0,D1⟩ as a code/record
claim awaiting the bind RESULT; cond2 not run; closes nothing.**

## 1. Bind RESULT landed? NO

- Landed artefacts (all ~17:18–17:20 UTC): distinct-survivor
  transcript `drafts/t9_survivors.md` (GHA run `50855564578`,
  head `4754ede78b4f30b2d8ebe61b693126d3777ec479`, `slot.log`
  sha256 `6d0ee8813cc14183cc80c2fdd7fdd48977a9adc0bb4a457b388f19f2621ec8b7`,
  `RESULT t9_d1 stage=B scanned=6161972 survivors=2 target_hits=2
  offtarget_hits=0 s=4 cond1=0 GRH=1 status=EXHAUSTED
  cond_hash=2e91be995e2beee6 exact=1`, `EXIT:0`; 2 records =
  **1 distinct divisor**, dedupe on `(u,v,coords,label)`);
  `drafts/t9_t1_record.json` (T1, coords `[1,0,1,1]`,
  `u=[1,-1,-1,1,0,1,-1,-2,1]`, `v=[-7,2,8,-2,-2,-10,-2,12]`,
  selmer sha256 `7158fdeed7a26e31b9d76d8a582a68ae8c85eb6c061512a6cd0512bd43521944`,
  `saturation=UNKNOWN`, `GRH=1`);
  `drafts/t9_t1_exact_verifier.log` (2 lines only:
  `RESULT t9_exact_verifier status=ok coords=(1, 0, 1, 1) label=T1`
  + source line — thin evidence, no GP detail);
  `drafts/t9_t1_enlarged_config.json`; binder
  `drafts/t9_d1_bind.py`; gate `drafts/t9_enlarged_cond2.py`;
  driver `drafts/t9_cond2_4coset_driver.py`.
- **No landed log contains `RESULT t9_d1_bind pass=1`,
  `RESULT t9_t1_record gate=1`, `RESULT t9_enlarged_cond2 pass=1`,
  or any 4-coset driver RESULT** (grep `drafts/*.log drafts/*.md`:
  only hit is swarm88_t9_witness.md naming their absence; the
  strings otherwise exist only as `print` templates in the .py
  files). No `drafts/t9_d1_bind_*.log` exists. Code present ≠
  gate passed. Driver `--self-test`/`--check` print
  `d1_accepted=0` by construction — never quote as acceptance;
  acceptance is `gate.accept_d1=1` inside a landed bind RESULT log.
- The quotable triple (transcript + bound record + landed
  `t9_d1_bind pass=1` RESULT log) is still 2/3. "T1 found, cond1
  repaired" from file presence alone remains a misquote.

## 2. Registry updated? NO — stale in the T1 clause

- `drafts/t9_all_ker_witnesses.py` mtime 17:15 UTC predates the
  T1 record (17:19 UTC) and is unmodified since. It still reads:
  resolved span dim 2 (`0000`, `1001` D0, `1000` extra, `0001`
  D0*extra), unresolved dim 2 ≤ B9=2 counting, remaining 12
  combos "NO witness claimed, incl. enlarged-Gamma targets
  T1=(1,0,1,1), T2=(0,0,1,0); cond1 repair NOT claimed", RESULT
  template carries `targets_T1_T2_witnessed=0
  cond1_repair_claimed=0 grh=1`.
- That was true at `983bfd9`, superseded for T1 only by the
  survivor/record; T2 still genuinely unwitnessed. Do not quote
  span dim 3 until the registry itself registers T1 (exact
  Mumford + ambient support `{0,2,4,5,6,8}`) and is rerun with a
  landed RESULT log. Either way it pays no δ_class by itself
  (Route2a identification + theory fields owed, per file ceiling).
- Both misquotes stay live simultaneously: "T1 no witness"
  (registry) and "cond1 repaired" (file presence). Fix is the
  bind log + registry rerun in the same fold, per swarm88/89.

## 3. Enlarged cond2 diag state: priced, gated, NOT run

- Config `drafts/t9_t1_enlarged_config.json` (schema
  `t9_enlarged_cond2_config/v1`): `gamma=<D0,D1>`, `d1_label=T1`,
  4 cosets `0/D0/D1/D0+D1`, `cond1_enlarged=1`,
  `pi2_gamma={0,sigmaD0} RHS unchanged`, pricing `e=17`,
  `trust_floor_T=44`, `diag_N_start=1800`, **`diag_lmax=null`,
  `prod_N=null`**, rule `prod_N=ceil10(44+Lmax+15)` from landed
  diag Lmax only. N=1800 is a starting price, not an inheritance;
  no silent N/cap escalation.
- No diag artefact exists: no `drafts/stoll_q_t9_enlarged*`
  export, no diag RESULT/verifier log (only pre-T1 pricing/plan
  sheets `t9_halving_diag_pricing.md`, `t9_enlarged_gamma_*.md`,
  `next_t9_enlarged_gamma.md`, and the Dec-19 pari diag log).
  Hence no Y, no Lmax, no cond2 claim of any tier.
- Stale owed-list inside the config: it still says
  `driver_generalisation_owed=1`, D0+D1 Mumford
  `OWED: Cantor composition in driver`, "4-coset halving tree
  owed", "toy/calib re-run owed" — but
  `drafts/t9_cond2_4coset_driver.py` (17:20 UTC, after config)
  claims all of these at construction (Cantor `mumford_add`,
  branches over both divisible cosets, calibrate4 over 7 classes,
  N/N+10 stability, both cond1 values exported). Unproven until
  a driver RESULT lands; config and driver currently contradict
  each other on what is owed. Diag slot must re-derive coords
  in-slot, not inherit the 2-line verifier log as sole evidence.
- Owed after any diag: prod at `ceil10(44+Lmax+15)`, same-slot
  verifier, Coleman p=5 rows annihilating log D0 **and** log D1,
  Lean cond1 field naming Γ=⟨D0,D1⟩, δ_class≤2. Diag buys Lmax
  pricing only — cond2 claim waits for prod.

## Labels whole (every quote)

t9 Branch A, GRH-conditional (`GRH=1`, certifyMode=0, clgp order
2), `s=4=kerDim`, threshold 6, slack B=2, kerSigmaDim=1,
ker σ=⟨v⟩, v=T1=(1,0,1,1), d0Coords=(1,0,0,1), σ(d0)≠0, σ(D1)=0,
cond1=0 under ⟨D0⟩ (genuine), repaired only under enlarged
Γ=⟨D0,D1⟩ pending bind RESULT, cond2 not run, saturation
UNKNOWN, Stage-1/halving not true-Ann, isoUsed=0, δ_class≤2 open,
δ_unit=0, H2 OPEN ~81%/~55% judgement, closes no curve/leaf,
nothing uploadable.

## Next gates, in order (main-held; none run here)

1. Bind light (no heavy CAS): `python3 drafts/t9_d1_bind.py
   --self-test`, then `python3 drafts/t9_d1_bind.py` to a new
   refuse-overwrite log (e.g. `drafts/t9_d1_bind_20261221.log`).
   Accept only EXIT:0 + `RESULT t9_d1_bind pass=1 … records=2
   distinct=1 label=T1 coords=1,0,1,1 gate_accept=1
   driver_self_test=1 driver_check=1 cond1_enlarged=1
   cond2=not_run GRH=1 s=4 slack=2 saturation=UNKNOWN
   closes=none`. Missing RESULT = failure at any EXIT; drift
   refusal = STOP, fix provenance, never re-derive targets.
2. Registry: register T1 in `drafts/t9_all_ker_witnesses.py`,
   rerun `--table`, land RESULT log; ceiling unchanged.
3. Diag slot (one heavy CAS, mem-gated, caps frozen):
   `python3 drafts/t9_cond2_4coset_driver.py --d1-record
   drafts/t9_t1_record.json --N 1800 --disk-reps
   4,8,12,16,20,24,28,32 --out
   drafts/stoll_q_t9_enlarged_diag_export.json`, same-slot
   verifier, RESULT+export+verifier in artefact; cap/depth hit
   = FAIL with partial Y, never truncated PASS.
4. Fold bind+registry+diag into STATUS/plan/OBLIGATIONS same
   turn, labels whole, STATUS head advanced past `6f1106b`.

## Friction footer

FOLD: Trouble: third consecutive sweep (swarm88, swarm89, now
swarm90) re-verifying the same 2/3 triple — transcript+record
landed, bind RESULT log + registry update + diag all still owed,
while config's owed-list now contradicts the driver file that
landed after it. Each re-audit sheet costs a slot and moves no
gate; the blocker is one light (non-heavy) bind run that nobody
has dispatched. Rule: a D1 landing is quotable only as the full
triple; file-presence without RESULT = not-landed; config
owed-lists must be regenerated or struck when the driver lands;
and after two audit sweeps name the same owed light run, main
dispatches it instead of commissioning a third audit — further
t9 state sheets without a new artefact are scored no-op.
Measure: next t9 artefact = `t9_d1_bind pass=1` RESULT log +
updated registry table log, then diag RESULT+export+verifier;
0 new t9 bind/witness/state sheets until one of those lands.
