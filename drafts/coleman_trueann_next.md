# Coleman true-annihilator — exact next gate (t6/t8 v3; halving STOPPED for repricing; C19 toy queued)

Date: 2026-12-20. H2 swarm11 7/10, this file only. No Lean, no git,
no heavy CAS by author; nothing committed/pushed/submitted.
Sources: `coleman_true_ann_plan.md`, `coleman_branchA_next.md`,
`coleman_export_contract.md` (`coleman_d0/v2`), `branchA_cond2_queue.md`,
`c13_cond2_next.md`, `t6_halving_exec.md`, `t8_halving_exec.md`,
`c19_halving_exec.md`, landed JSON/logs below. H2 remains OPEN;
nothing here is a closure claim. **No t6/t8/C19 cond2 PASS exists.**

## 0. Supersessions (read first — older drafts are stale here)

- **t6/t8 v2 inputs in the previous version of this file are retired.**
  `t6_selmer_fast_v2.json` / `t8_selmer_fast_v2.json` verifier-PASSed
  on kernel/certify but carried only s=1 σ (13×1 / 17×1), not the
  full kerBasis (kerDim=3): halving on v2, or quoting its cond1, is
  forbidden. Current inputs are the v3 full-kerBasis exports in §1
  (σ 13×3 / 17×3, s=3). Any command, sha, or Slot-V argument naming
  v2 (or the never-existent `t6_selmer_export.json`) is stale.
- `coleman_true_ann_plan.md` §1/§6 ("cond2 not yet computed for any
  curve; implement halving, validate C7, then C13") is **done**:
  C7 validation `RESULT stoll_q t=7 s=1 cond2=1
  tag=q_computed_validation depth=1 |Y|=4 N=90/100 stable=1
  constancy=mod8 calib=1 GRH=0`, EXIT:0
  (`stoll_q_c7_validation_20261219.log`, `stoll_q_c7_export.json`);
  C13 first real gate `RESULT stoll_q t=13 s=2 cond2=1
  tag=q_computed depth=1 |Y|=4 N=170/180 stable=1 constancy=mod8
  calib=1 GRH=1 isoUsed=0`, EXIT:0, Q-verifier PASS
  (`stoll_q_c13_20261219_n170.log`, `c13_cond2_next.md` §1).
  C13's remaining cond2 debt is labels only: GRH + prime-269
  completeness — not more halving.
- **The t6-pilot-first plan in the previous §2/§4 has been executed
  and is spent** (§2): t6/t8 toy+calibration PASS on v3, then both
  halving trees refused EXIT:4 through the whole pre-registered
  ladder. Do not re-staff Slot T or another +40 ladder step from
  this file; the membership half is at a repricing stop.
- `branchA_cond2_queue.md` §0 ("no Branch A Selmer JSON exists;
  every entry starts with an export slot") is superseded for t6/t8
  by §1. Its order/caps/gates otherwise stand, including the
  stop-for-repricing rule now in force.
- `coleman_export_contract.md` §5 ("no Sage D0 export exists for
  any Branch A t") still stands. The t6/t8/C19 JSON are
  **Selmer/σ exports, not Coleman D0-log exports** — they feed
  cond2 halving, they do not supply a gate row.
- C19 correction to the previous §2: the iso row is **not** a
  prerequisite for *running* the C19 toy/calibration/tree steps in
  `c19_halving_exec.md`; it is a prerequisite for *trusting/quoting*
  any C19 cond2 at full strength (§3). The C19 toy is now **queued
  behind a memory gate** (§4) — queued, not run: no
  `stoll_q_c19*.log` / `stoll_q_c19_export.json` exists yet.

## 1. Inputs now available (verified on disk)

| curve | file (Selmer/σ, not Coleman) | kerDim/thr | σ / cond1 | provenance | verifier |
|---|---|---|---|---|---|
| t6 (A, g5, p5) | `t6_selmer_fast_v3.json` (sha256 `b1567fed29fb2a190903ba299c8d5ad651b07043438e6aaaace05777a3f8f4b6`) | 3/3, slack 0, kerDimUpper 3, isoUsed 0, depUsed 1 | localDim 13, σ 13×3 (s=3), kerSigmaDim 0, cond1 true, g0ok, sigmaD0 ≠ 0, d0Coords `[1,1,0]` | **unconditional**, certifyMode 2/result 1 (`pari_20261219_t6_certify.log`) | PASS, 1 warning (quadpair witnesses exporter-asserted) — `t6_v3_verify.log`, VERIFY_EXIT:0 |
| t8 (A, g7, p3) | `t8_selmer_fast_v3.json` (sha256 `24c656263ccf59b92d39ab6b445c33f369e1548bf5567e4ad72a99f17de5f781`) | 3/5, slack 2, kerDimUpper 3, isoUsed 0, depUsed 0 | localDim 17, σ 17×3 (s=3), kerSigmaDim 0, cond1 true, g0ok, d0Coords `[1,0,1]` | **unconditional**, certifyMode 2/result 1 (`pari_20261219_t8_certify.log`) | PASS, 2 warnings (quadpair; fieldDisc cofactor) — `t8_v3_verify.log`, VERIFY_EXIT:0 |
| C19 (B, t19, g18, p3) | `c19_selmer_export.json` (sha256 `af8a79385febcfdfe73fe8e2eebe74fed14ee5752e2b0828554928c2b70c3286`) | 6/16, **kerDimUpper 7**, isoUsed 1, depUsed 0 | localDim 39, σ 39×6 (s=6), kerSigmaDim 0, cond1 true, g0ok, d0Coords `[1,0,1,0,0,0]` | **GRH-conditional**, certifyMode 0/result 0, never certify-run | PASS, 4 warnings (GRH; fieldDisc; quadpair/divpoly; 1 iso witness — quote kerDimUpper=7, not bare 6) — `c19_verify.log`, VERIFY_EXIT:0 |

RESULT lines: `pari_20261220_t6_selmer_v3.log`,
`pari_20261220_t8_selmer_v3.log` (both `gate=PASS_threshold
Md0ok=1 kerEqD0=0 certOk=1 cond1=1`, sigma_rank 13/13 and 17/17),
`pari_20261219_c19_selmer_export2.log`
(`rank=46 kerDim=6 sigma_rank=39/39 cond1=1 g0ok=1 isoUsed=1 GRH=1`).
Note kerEqD0=0 / kerSigmaDim=0 on t6/t8/C19: σ is injective on the
exported kernel, so cond1 is the injective case, not ker σ = ⟨d0⟩ —
record it that way in any Lean field (true-ann plan §1).
All three JSON carry `stollSigma` (testLabels/testCoeffs/sigmaMatrix/
sigmaD0) verbatim-echoable by the halving driver; test elements must
never be re-selected. A curve counts as halving-ready only with
JSON + verifier PASS + sigmaCols=kerDim + sha256 on record — the
check whose absence let v2 look ready.

Coleman-side inputs unchanged: Branch B Stage-1 D0 rows only
(`coleman_t{7,13,19}_p3_logD0_export.json`, gate row `[1,0,…,0]`,
A(2)=1; t19 kernel_dim 35, A_hol pass 18, **`ortho_mod_ok:false`**,
guard 8 < prec 10, negative log scaling — non-conforming per
export contract §7, re-export owed, do not patch by hand).
Validators exist (`coleman_t6_validator.py`, `coleman_t8_p3_validator.py`,
`coleman_t8_export_fix.py`); no Branch A Sage export to validate yet.

## 2. Halving state: EXIT:4 repricing stop (t6 and t8)

Executed on v3, 8 Branch A reps [4,8,12,16,20,24,28,32]:

- **Toy + calibration PASS, both curves.** t6 N=100, floor T=32:
  toy `pass=1` 0.561s EXIT:0 (`halving_t6_toy_v3_20261220.log`),
  calibration `calib=1` 1.047s EXIT:0
  (`halving_t6_calib_v3_20261220.log`). t8 N=120, floor T=40:
  toy `pass=1` 4.244s, calibration `calib=1` 8.296s, both EXIT:0
  (`halving_t8_toycalib_v3_20261220.log`). Preflights read s=3,
  kerSigmaDim=0, sigmaD0_nonzero=1 — the v3 inputs are the right
  ones and the pairing path is calibrated.
- **Trees refused EXIT:4 at every ladder rung; ladder exhausted.**
  t6 (`halving_t6_v3_20261220.log`): N=100 and N=140 Mumford
  invariant unverifiable at guard precision (remainder vals
  ≈ −66..−73, then −99..−110 — scaling with N); N=180 halve FAIL,
  deg_w=5 the only consistent degree, loss_from_N=149,
  min_abs_prec=31 < T=32. t8 (`halving_t8_v3_20261220.log`):
  N=120/160/200, same Mumford guard refusal, remainder vals
  ≈ −0.8N. No RESULT line, no `stoll_q_t6_export.json`, no
  `stoll_q_t8_export.json`; disk constancy (mod 4 vs mod 8 vs
  finer) is therefore **unsettled** for Branch A.
- **EXIT:4 here is the guard working, not a cond2 failure** — and
  distinct from the superseded v2 toy noise (`halving_t6_toy_20261220.log`
  EXIT:2 missing `--N`, EXIT:4 `gp` not on PATH; cite neither).
  The pre-registered rule (start + max 2 reruns of +40, then stop)
  has fired on both curves: **no third ladder step** (no t6
  N=181/190/220 to chase the 1-bit miss, no t8 N=240 by inertia),
  no widened tolerance, no resume across N. A rerun slot must state
  in its log header what changed (driver fix / repriced N0 / new δ
  model) or it is just a fourth refusal being purchased.
- Why blind +40 is wrong, per `t6_halving_exec.md` §4.1: the three
  t6 FAILs are not points on one N-independent loss curve (guard
  remainder scales with N while the N=180 halve node reports
  loss 149), so either failures sit at different nodes/depths or
  the invariant-check abs_prec accounting double-counts a
  denominator valuation. The blocker is the missing per-node
  instrumentation, not N. Repricing protocol (in order): (1)
  instrument `stoll_halving.py` to log rep/depth/path/deg_a/
  min_abs_prec/loss_from_N at pairing, halve, double-back, and in
  every FAIL line (self-test stays green, no tolerance change);
  (2) audit invariant-check accounting + planted exact-half
  self-test; (3) one diagnostic CAS run (e.g. t6 N_diag=260,
  cap 900s, diagnostic filename — never the production export,
  no PASS claim even if it completes) to measure L(depth);
  (4) production run only at N_prod = T + L_max + 10 with
  stability pair, §4 gates of the exec sheets unchanged. If
  N_prod > ~300 or per-depth δ ≥ ~30 with depth still growing,
  stop and price the model/coordinate alternative instead of
  buying bits — a main/Jason decision. t8 diagnosis
  (`t8_halving_exec.md` §4) is the same gate: localise which
  rep/node/depth first loses guard precision before more CAS.

## 3. The exact next gate

True-Ann per curve = named primitive row gating **every** endgame
disk **and** membership (Stoll cond1+cond2, Route A preferred;
finite-index log matrix, Route B, only on logged Route A failure).
Cond1 is in hand everywhere in §1. The two missing halves are
independent and both owed; neither promotes alone:

- **Membership half (cond2 halving, p=2):** C7/C13 done (§0).
  t6/t8 are at the §2 repricing stop — next is instrumentation +
  diagnosis (light/code first), not a tree. GRH tail stays in
  queue order behind a working Branch A price: t10, t9, t11,
  t16*, t15*, t17*, t14, t12, t18 (* = iso-row / norm-test
  prerequisite first; `branchA_cond2_queue.md` §1); none of these
  may be priced off C7/C13 N or off the spent t6/t8 ladders.
  C19: toy queued (§4); any eventual cond2 there quotes verbatim
  "cond2=1 modulo GRH ambient + ALGEBRAIC-B2a iso row at v=2
  (kerDimUpper=7) + B2a/S1a pairing identification", never bare,
  never at C13 strength; same iso caution for t16/t17 (isoUsed=2).
- **Row half (Sage D0-log export, `coleman_d0/v2`):** first is
  **t8 p3** (unconditional, known pair only, no c0 owed, α₀-unit or
  corrected c_e Newton check — never j0), then **t6 p5** (known
  pair + ramified y≡1 disk at Hensel root r≡1 mod 5, per-basis-row
  c0 owed, multi-disk intersection dimension reported before any
  named row), then t12, t10/t11, … (`coleman_branchA_next.md` §1).
  Branch B C7/C13/C19 owe conforming re-exports; C19's Branch A
  t19 known-pair gate needs its own named row/gate_disks, not the
  S-disk row reused silently.

One heavy CAS job at a time machine-wide, so CAS slots serialize:
the C19 toy (§4), the t6/t8 diagnostic run (§2 step 3, only after
instrumentation), and the t8 Sage export compete for the same
single slot; main agent orders them. Instrumentation/audit work
(§2 steps 1–2) is light and need not wait for a CAS slot.

## 4. C19 toy — queued, memory gate (not run)

Queued per `c19_halving_exec.md` Steps A–B; author ran nothing.
It prices deg-37 GP batches and gates C19 calibration/tree; it
does not unblock t6/t8 and its PASS would not be a cond2 result.

- **Memory gate (hard pre-flight, same turn as launch):** helper
  sets `default(parisize, 4000000000)` (4 GB) — confirm **free
  memory ≥ 4 GB** (`free -h`), no concurrent Selmer/certify/Lean/
  Sage job, one heavy CAS machine-wide. If the gate fails, the
  toy stays queued; do not launch into swap or shrink parisize
  silently.
- Pins before consuming the slot: `c19_selmer_export.json` sha256
  matches §1, verifier PASS on record (`c19_verify.log`),
  `stoll_q_c19_export.json` absent (hence no `--force`), fast
  helper only (`--gp-helper drafts/stoll_halving_hilbert_fast.gp`;
  naive helper at deg 37 is void, not slow), sage-env `gp` on PATH.
  Preflight must read `t=19 s=6 kerSigmaDim=0 rankSigma=6
  sigmaD0_nonzero=1`; anything else = STOP before GP batches.
- Step A (light): `stoll_halving.py --self-test` and
  `stoll_q_verifier.py --self-test`, both exit 0, else stop.
- Step B (the queued toy): N=230 (floor T=84, loss budget 146),
  `--guard 10 --branch B --sqrt-sign 1 --d0-a 0,1 --d0-b 1`,
  `--gp-timeout 600` explicit (argparse default 3600 is a trap),
  outer `timeout 900`, no disk flags / no `--output` (driver
  refuses them in toy mode), log
  `drafts/stoll_q_c19_toy_<rundate>.log` with EXIT appended —
  actual run date, never backdated. Acceptance:
  `RESULT stoll_q_toy t=19 s=6 mu1_zero=1 mu_minus_z_sigmaD0=1
  newton_e=37 newton_f=1 nprimes=1 pass=1` + EXIT:0. Record wall
  time: toy batch > ~300s ⇒ stop and reprice calibration/tree
  caps from the measured price; do not just raise caps. Failure ⇒
  definitions/toy diagnosis before any tree batch.
- Only after toy PASS: calibration (Step C, same caps/pins,
  `calib=1` + EXIT:0) and only then the N=230/240 tree (Step D,
  outer cap 3600s, `--gp-timeout 900`, reps 4,12,20,28,
  no `--allow-partition-union` first run), Q-verifier before the
  words "cond2 PASS", labels per §3. Trust-floor abort there
  ladders N+=40 max 2 then stops for repricing — the same rule
  now in force at t6/t8; cap expiry = record + diagnose, never
  silently extend (longer = Jason machine-commitment decision).

## 5. Blockers, by curve

- **t6:** depUsed=1 flag travels verbatim; zero slack (3=3) — any
  kernel shrinkage is fatal to the threshold, none is available
  (isoUsed=0, certified). Membership blocked at §2 repricing stop;
  row half blocked on t6 p5 Sage export behind t8 p3.
- **t8:** no mathematical blocker on inputs; membership blocked at
  the same §2 stop (its ladder is spent too — t6 diagnosis prices
  t8, not vice versa); row half is the first Sage slot.
- **C19:** GRH ambient (dangerous direction: missed units/classes
  shrink ambient); isoUsed=1 (`ISO-ROW-OPEN`, kerDimUpper 7);
  Coleman export non-conforming + `ortho_mod_ok:false` unexplained;
  toy queued behind the §4 memory gate. No certify run is planned
  at deg 37 — GRH removal, if ever, is the δ≤slack route, not
  bnfcertify.
- **All:** theory-bridge fields B2a/B2b/B3, S1a (σ identification),
  S1b (qSet ⊇ q(i(X)+Γ), Cor 3.2 constancy label), S1c (Stoll
  Thm 2.1, Γ=⟨D0⟩) remain labelled obligations, proved in-file or
  carried in the R3 leaf — never transcription-filled. Lean
  instantiation (GateCert3 / p3 / p5 bridges, fused
  `annihilator_vanishes_of_stoll`) is main-agent serialized and
  downstream of both halves. Route B generator search is staffed
  only for a curve with a logged cond2/gate failure — EXIT:4 guard
  refusals do not qualify.

Acceptance for "true Ann done" per curve remains: named row +
per-disk gate + cond2 export + Q-verifier PASS + provenance labels
+ Lean field checked EXIT:0. Anything less is Stage-1, called
Stage-1.

## Friction footer

- Friction: this file's previous version was stale within hours on
  two axes at once — v2 inputs (s=1 σ that verifier-PASSed without
  a sigmaCols check) and a forward-looking Slot T/H plan that main
  executed during the drafting window, ending in EXIT:4 ×3 on both
  t6 and t8. A reader staffed from it would have re-run a spent
  ladder on retired inputs.
  Rule: every "next gate" note opens with supersessions naming
  retired premises, states ladder state in its first lines
  ("t6 100/140/180, t8 120/160/200 consumed, EXIT:4, repricing
  stop"), and input tables carry sigmaCols=kerDim + sha256 beside
  kerDim/threshold. Expected effect: no slot re-staffs spent work
  or halving-ready-looking inputs that are not.
- Friction: three documents each said "next" about a different
  half (true-ann plan: build halving; Branch A next: t8 Sage
  first; cond2 queue: eleven export slots first), and "JSON
  landed" reads as Coleman progress when the landed JSON are
  Selmer/σ, not D0-log rows — C19's in particular looks
  queue-ready while isoUsed=1 + GRH + `ortho_mod_ok:false` make
  it the least promotable of the three, and its toy additionally
  needs a 4 GB parisize memory gate that a bare "run the toy"
  brief would miss.
  Rule: input tables state object type (Selmer vs Coleman vs
  q-export), kerDimUpper beside kerDim whenever isoUsed>0, and
  provenance in the same row as the filename; every queued CAS
  slot names its memory/cap gate in the queueing note, not only
  in the exec sheet. Expected effect: queue order follows
  promotability and machine state, not file recency.
