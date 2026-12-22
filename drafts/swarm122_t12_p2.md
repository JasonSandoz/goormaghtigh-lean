# swarm122 t12 P2 pilot — implemented, gated, not run

Date: 2026-12-22. No full run/Lean/GHA/git by this lane. H2 OPEN,
span 5/7 gap 2, `delta_paid=0`, `closes=0`, GRH=1 at t12. Caps
frozen (300s start-deadline, PARI 120s, no P5/cap raise).

## Verdict first

**Pilot script exists and self-tests; it refuses a full run until
main records R1–R10 ratification. Recommendation: main signs
R1–R10 as written, accepting E1+E2, H1/H2 + §D nits folded, then
the fold/grep audit (`fold_ok=1`), then dispatch P2 alone.**
Payoff ceiling unchanged: enlarged-Γ cond2 vacuity / S1b
retirement only; one verified hit = 6/7, two distinct verified
`e`-types = 7/7; null kills only the P2 sparse cell.

## Artefact: `drafts/t12_p2_pilot.py`

Implements `swarm116_t12_P2P3_spec.md` §2/§4 (swarm121 step 3;
filename per swarm122 brief, not spec's suggested
`t12_P2_sparse.py`):

- Denominator: assigned **45,900** ≤ raw 47,320, skips 1,420.
  Trinomial `y^m+a·y^k+b` m=5..11, a,b∈[−8,8]\{0}, skip m≥6
  ternary: 12,364 (raw 12,544, skips 180). Then quadrinomial
  `y^m+a·y^k+b·y^l+d`, a,b,d∈[−3,3]\{0}, skip m≥6 ternary:
  33,536 (raw 34,776, skips 1,240). All 14 segment
  raw/skip/assigned/first-index table entries asserted in-code;
  global indices 0–45,899 carried through every screen prime
  (crack19's index-loss fixed); m=5 ternary retained=64 asserted;
  Φ24 P1-owned skip asserted; no `u` twice per segment.
- Machinery reused verbatim from `crack19.py`
  (`batch_norm_mod_p`/`qr_mask`/`reconstruct_v_exact`/`pari_sqrt`
  120s) + `mumford_gap` Slice/norm; export sha256
  `b5efe3fd…fb01` asserted on raw bytes before `Slice(12)`;
  kerDim=kerDimUpper=7, isoUsed=0, omitted=[] asserted.
- Scoring: base {D0,D3,D6,D7,D12} pinned coords, rank 5;
  `e(c)=(c[4],c[3]^c[5])`, assert raising ⇔ rank(base+[c])=6;
  kernel None ⇒ `outside_ambient`; divisors per `u` once;
  split `reject_w_zero/norm_zero/nonsquarefree`; HIT line carries
  u,v,coords,e_type,deg,index,reduction_debt (deg 11),sha256,GRH=1,
  `verified=0` (R10 verifier spawned by main, not the pilot).
- Calibration gate (full run, before screening, counted nowhere):
  8 named gens D0,D3,D6,D7,D12,D21,D23,D24 pinned coords e=0 +
  out-of-lane Φ7/Φ24 exact norm→reconstruct→coords→e=(0,0)
  (P2 space has zero in-space orbit calibrators).
- Cap/stop/resume: 300s start-deadline from process start incl.
  calibration (R9), `block_size=8192` single-degree blocks (R8),
  PROGRESS per block (R6), `counters_scope=segment` (R2),
  `--start-index` resume, `--banked-e-type` for earlier verified
  type; stop only on deadline / exhausted / two candidate
  distinct e-types; RESULT carries tested, skips_prefix/total,
  survivors, exact_norm_pass/divisors, in_span, raising_by_e
  split, rejects, outside_ambient, complete/stop/last_index,
  elapsed_s/overrun_s, sha256, GRH=1, delta_paid=0, closes=0.
- Gate: `--run` without `--ratification '<sign line>'` prints
  `REFUSED … EXIT:2` (verified). Default/`--self-test` is tiny
  only, no denominator screened, no PARI.

## Tiny self-test (only execution by this lane)

```
$ timeout 120 python3 drafts/t12_p2_pilot.py --self-test
SELF_TEST t12_p2_pilot generator_segments=14 assigned=45900 raw=47320
skips=1420 retained_m5_ternary=64 phi24_skipped=1
batch_det_vs_exact=1 seed=20261221 sample=25x_m5_8_11 primes=101,103
sha256=b5efe3fdce4bffca7ee11592c438222ec41a0c42123e195261d9915a1c21fb01
named_gens_coords_e0=8 base_span=5/7 kerDim=7 GRH=1 full_run=0
delta_paid=0 closes=0 EXIT:0        (2.6s)
```
Plus calibration-only import check (de-risk dispatch, still no
screening): `exact_calibration` Φ7/Φ24 exact e=0, EXIT:0, 2.1s.
Untested by design: full-denominator screen rate, exact stage on
genuine survivors, deadline/two-e stop paths (code-reviewed only).

## R1–R10 sign-off recommendation for main

**Sign as written** (`swarm117_t12_signoff_package.md` sign line):
`R1-R10 as written; E1 backstop450 accepted; E2 peak10 accepted;
H1/H2 folded; nits D applied.` Rationale (swarm121): reviewed
text (G1–G5 PASS); E1 is occupancy-only (zero extra counted work,
wrapper kill + non-RESULT `record=wrapper_kill`), declining it
(pure-A) leaves occupancy 300s+in-flight unbounded in principle;
E2 verifier-as-10th-slot (hard 300s, no retry, unverified≠
rejected) vs V2 queueing delays the quoting gate by a producer
slot. This is main's decision, not Jason's (no cap raise, no R3).
If main declines either, drop-in pure-A R9 / V2 R10 need no
redraft — but the pilot's 300s start-deadline/PROGRESS/RESULT
fields are compatible with both; only wrapper/verifier dispatch
wording changes. Sign-off alone does not dispatch: fold/grep/C8
audit (`fold_ok=1`, swarm121 step 2) still gates dispatch, and
the sign line must be passed verbatim via `--ratification`.

## Dispatch command for main (after sign-off + fold_ok=1)

```bash
cd ~/workspace/goormaghtigh-lean && timeout --signal=TERM --kill-after=5s 450s \
  python3 drafts/t12_p2_pilot.py --run --start-index 0 \
  --ratification 't12 sign-off: R1-R10 as written E1 accepted E2 accepted H1/H2 folded nits-D applied signed:<main> <date/time>' \
  2>&1 | tee drafts/t12_p2_pilot_run.log; echo EXIT:${PIPESTATUS[0]}
```
E1 caveat: plain `timeout` signals only the pilot, not its PARI
child/process group, and emits no `record=wrapper_kill` — main's
wrapper must kill the whole group at 450s and emit that record;
the command above is the counted-work core, not the E1 wrapper.
On any HIT line: main spawns R10 independent verifier (inputs
u,v,candidate_ref,sha256 only; hard 300s) before quoting span.
On `stop=deadline`: resume `--start-index <last_index+1>` only by
main's fresh allocation (auto_resume=0). On complete null:
quote P2-cell kill only (`tested=45900 skips=1420`), next P1.

RESULT swarm122_t12_p2 pilot=drafts/t12_p2_pilot.py assigned=45900 raw=47320 skips=1420 tri=12364 quad=33536 retained_m5_ternary=64 phi24_skipped=1 self_test=EXIT0_2.6s calib_Phi7_Phi24_exact=EXIT0_2.1s full_run=0 ratification_gate=refuses_without_sign_line cap_s=300_start_deadline block=8192 recommendation=sign_R1_R10_as_written_accept_E1_E2_fold_H1H2_nitsD then=fold_grep_audit_fold_ok1_then_P2_dispatch_alone span=5/7 gap=2 GRH=1 delta_paid=0 closes=0 EXIT:0

## Friction footer

- Slowed by: filename drift (brief `t12_p2_pilot.py` vs spec
  `t12_P2_sparse.py` vs swarm121 `t12_P2_sparse.py`) and
  denominator drift (brief ≤47,320 = raw; assigned is 45,900) —
  both pinned explicitly in script header + this file so a null
  is never quoted over 47,320. Export has no `certifyResult`
  field despite spec §0 naming it; GRH=1 carried as label, field
  not asserted.
- Guessed: ratification-gate flag design (refuse-by-default) is
  this lane's guardrail, not spec text — main may prefer header-
  only recording, but then dispatch-before-signoff becomes
  possible again; screen rate / 300s sufficiency unmeasured
  (that's what the pilot prices).
- Rule that would help: producer briefs quote assigned
  denominator + raw + skips as one triple (45900/47320/1420),
  never raw alone; and spec §0 field assertions name only fields
  present in the pinned export (check keys before writing spec).
