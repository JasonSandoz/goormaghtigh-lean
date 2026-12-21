# t15 split-tree implementation spec (swarm77 9/10)

Date: 2026-12-21. **Spec only: no Lean/git/heavy CAS run, no driver
patch, nothing committed/pushed/submitted, no leg launch authorised
by this sheet.** Turns `drafts/t15_c1_splittree_design.md` (two-leg
form, §2–§4) + `drafts/t15_c1_audit_exact.md` (verdict: pure C1 dedup
UNSOUND standalone; SOUND-WITH-VERIFY only as split-tree/per-class-N)
into implementable driver + assembly-verifier pseudocode. Where the
design left a value to a decision, this spec names the gate instead
of inventing the value (§6).

Labels with every t15 number: **GRH-conditional**
(certifyMode=0/certifyResult=0, certify unattempted), cond1=1 at
s=kerDim=5, kerSigmaDim=0, isoUsed=0, kerDimUpper=5, slack=7,
Stage-1/halving diag, not true-Ann; e=29, g=14, T=68, Branch A
reps 4,8,12,16,20,24,28,32 (y≡0 mod 4). EXIT:4 is precision
exhaustion, never a cond2 failure; no t15 cond2 claim exists yet.

## 0. Invariants the implementation must enforce (not conventions)

I1. **Every rep computed exactly once.** No Y, pairing vector, depth,
    loss, or stability is transferred within a v₂ class. Class
    identity is empirical (vec identity measured, loss identity
    falsified ≤18 bits — audit §1) and assuming it is the circular
    step that killed pure C1.
I2. **No subset label is evidence.** Each leg's driver RESULT
    `constancy=mod4` token and header `constancy_at_mod`/`cond2`
    fields are computed over the reps that leg ran and labelled
    mod-4 regardless. Implementation must quarantine them: recorded
    in the certificate as subset-scoped, never quoted, never fed to
    STATUS/bridge. The only constancy/cond2 assertion in the system
    is emitted by the assembly verifier (§4) over all 8 reps.
I3. **Fail-closed.** Any gate/assertion failure ⇒ no constancy or
    cond2 claim, report leg+rep+obligation. No fallback to a leg
    label, no `--force`, no `--allow-partition-union`, no in-slot
    reps/N/cap improvisation.
I4. **Serial heavy lane, one leg at a time**, mem gate + no-overwrite
    naming per B-sheet gates 3/8, driver/helper pins re-verified at
    each leg launch (drift = stop + reprice).
I5. Labels (GRH-conditional, Stage-1, not true-Ann) propagate
    un-upgraded into every artefact and quote.

## 1. Constants and per-class N (design §3, uniform convention)

Pricing convention: `N = ceil10(T + L + 15)`, T=68, i.e.
`ceil10(L + 83)`, always run as stability pair `N / N+10`
(`--guard 10`). `ceil10(x) = 10*ceil(x/10)`.

| v₂ class | reps | loss basis L | own-class N | run in two-leg form |
|---|---|---|---|---|
| 2 | 4,12,20,28 | 79 measured, terminal d1 | ceil10(162)=**170** | rep4 @ Np (H); 12,20,28 @ 1200 (L, +1030 over-provisioned, harmless) |
| 3 | 8,24 | 1031 measured d1 half + ~80 d2 tail (t11 rep8 analogy) ≈1111 | ceil10(1194)=**1200** | rep8 @ Np (H); rep24 @ 1200 (L, binding for L) |
| 4 | 16 | unmeasured at t15; judgement N~3700–4200 | `N16 = ceil10(L16+83)` once B measures L16 | @ Np (H) |
| 5 | 32 | binding; Lmax censored ≥4024, analogues 5040–5829 / slope ~7000–7500 | **`Np = ceil10(L32+83)`** once B measures L32 | @ Np (H) |

Rules:
- Audit/structural "N≈160" for v₂=2 is judgement shorthand; **170
  governs** under the uniform +15 margin. Moot in two-leg form
  (leg L = 1200); binding if any variant leg is ever adopted.
- L32 extracted **per rep** from B (rep32's own max, not pooled
  16/32 max — pooled conflates L16 into Np and the ceiling question).
- v₂=3 tail ~80 is analogy, not measurement: if landed rep8 (leg H,
  prod N) or rep24 shows loss > 1117 (= 1200 − 83), leg L is
  under-priced ⇒ reprice L before any assembly claim (§4 V7).
- `Np` is **undefined until B returns EXIT:0**. B EXIT:4/124 ⇒ this
  spec does not launch (split-tree saves wall, not rep32 loss).

Leg definitions (design §2 two-leg form; four-leg per-class variant
{4,12,20,28}@170/{8,24}@1200/{16}@N16/{32}@Np is **not adopted** —
extra unexercised calib points y0=8,32 and four quarantined labels;
adopting it is part of the §6 decision, never a silent upgrade):

```
LEG_H = reps [4, 8, 16, 32],  N_pair [Np, Np+10],   calib y0 = 4  (exercised)
LEG_L = reps [12, 20, 24, 28], N_pair [1200, 1210],  calib y0 = 12 (UNEXERCISED)
CAP_LEG = 1800 s per leg, separately capped, serial (see §2 note)
COMMON = --t 15 --disk-mod 4 --disk-residue 0 --guard 10
         --depth-cap 40 --branch A --sqrt-sign 1 --d0-a 0,1 --d0-b 1
         same Selmer JSON both legs; no --force; no --allow-partition-union
```

## 2. Driver pseudocode (main-held, unpatched driver)

Wrapper is new desk code around the existing driver
(`drafts/stoll_halving_v7.py`); it adds no driver patch. Exact
export/log flag spellings must be confirmed against the pinned
driver's `--help`/header at implementation time (desk check, logged)
— the argument *values* below are fixed by this spec.

```
def run_leg(leg, Np):                      # leg in {H, L}
    reps  = LEG[leg].reps                  # order as listed, never sorted away
    N     = Np if leg == H else 1200
    assert N % 10 == 0 and N >= 170
    # Gate G-ceiling (§6) must already be answered for leg H;
    # wrapper refuses to start H while ceiling_status == JASON_OWED.
    assert ceiling_gate_open(leg, N)

    export = f"..._split{leg.lower()}_reps{'_'.join(reps)}_v7_n{N}_export.json"
    log    = f"..._split{leg.lower()}_reps{'_'.join(reps)}_v7_n{N}.log"
    assert not exists(export) and not exists(log)     # no-overwrite, I4
    assert pins_match_recorded()                      # driver/helper/Selmer sha
    assert mem_gate_ok()                              # B-sheet gate 3

    run_toy_and_calib(y0 = reps[0])        # calib y0: H=4 exercised,
                                           # L=12 unexercised; calib fail
                                           # = stop leg pre-tree, own sheet,
                                           # no --disk-reps improvisation
    rc, wall, rss = run_capped(            # timeout CAP_LEG=1800, serial lane
        driver_cmd(COMMON, disk_reps=reps, N=N, export=export),
        cap_seconds=1800)
    record(leg, rc, wall, rss, export, log, sha256(export) if exists)
    return LegResult(leg, rc, export, log, wall, rss)

def main():
    require B_result.exit == 0             # else: stop, §5 matrix
    L32 = per_rep_max_loss(B_log, rep=32)  # NOT pooled 16/32
    Np  = ceil10(L32 + 83)
    require ceiling_decision(Np)           # §6, Jason-owed; may cap/raise/hold
    h = run_leg(H, Np)                     # prod leg first: rep8 loss
    require h.rc == 0                      #   check prices leg L (V7 input)
    if per_rep_max_loss(h.log, rep=8) > 1117: reprice_or_stop(leg_L)
    l = run_leg(L, Np)                     # verify leg
    require l.rc == 0
    cert = assemble(h, l)                  # §4; only claim emitter (I2)
    emit(cert)                             # assembly certificate, §4.1
```

Cap note: `CAP_LEG=1800` is **per leg** (design: separately capped;
B's cap1800 was frozen for B only and does not itself authorise
these caps). Worst-case serial wall is therefore 2×1800 s + toy/
calib/verifier overhead. If Jason intends 1800 as a *combined*
budget, that is a §6 decision input — wrapper takes `cap_H, cap_L`
as explicit parameters, defaults 1800/1800, and refuses silent
extension: EXIT:124 in either leg voids assembly (§5), never
auto-retries at a higher cap. Wall saving vs full tree is unmeasured
(≤36% of NODEs are the shallow reps; audit §4) — do not promise
cap fit from NODE arithmetic.

Order note: H before L is deliberate — H's rep8 tree at prod N
measures the v₂=3 class loss that prices L's binding rep24, so the
1117 check uses landed data, not the tail analogy. (Reversing the
order forfeits that check; if main reverses it, V7 still catches
under-pricing post hoc, but L may have to re-run.)

## 3. Verify leg (L) specifics

Leg L is the audit's SOUND-WITH-VERIFY content: reps {12,20,24,28}
— exactly the reps pure C1 would have skipped — each computed with
its own tree and N/N+10 stability pair at 1200/1210. Implementation
must not shortcut it: no dedup flag, no borrowing rep4/rep8 depth
or Y, no reduced guard. Its RESULT/header subset labels are
quarantined per I2 even though its reps are "the verify reps".
Calib y0=12 is a new calibration point (cf. B's y0=16): toy+calib
run before L's tree, calib failure stops L pre-tree and needs its
own sheet. Leg-L wall is unmeasured (judgement ≪ leg H); cap1800
applies as a hard cap, not a prediction.

## 4. Assembly verifier pseudocode (new desk script, fail-closed)

Input: two `LegResult`s + exports/logs. Output: assembly
certificate (§4.1) or a named failure. **Not** a merged fake
single-N export; downstream consumption (Q-verifier / Lean bridge)
must be settled before launch (§6) — if a merged export is required
that is a schema change with its own decision, never faked here.

```
def assemble(h, l):
    eh, el = load_json(h.export), load_json(l.export)
    # V1 provenance identity
    for f in [t, branch, disk_mod, disk_residue, sqrt_sign, code_hash,
              selmer_json_sha256, trust_floor_T, depth_cap]:
        assert eh[f] == el[f], f"V1 {f}"
    assert eh.t == 15 and eh.trust_floor_T == 68
    assert sigma_section(eh) == sigma_section(el)   # s=5, kerSigmaDim=0,
                                                    # sigmaMatrix, sigmaD0
    assert labels(eh) == labels(el) == GRH_CONDITIONAL_STAGE1  # un-upgraded
    # V2 partition (header field is the reps_run record; driver RESULT
    #    still owes reps_run=[...] — cross-check log preflights too)
    assert eh.representatives == [4,8,16,32]
    assert el.representatives == [12,20,24,28]
    assert set(eh.representatives) | set(el.representatives) == FULL8
    assert preflight_reps(h.log) == eh.representatives
    assert preflight_reps(l.log) == el.representatives
    # V3 per-leg acceptance; subset labels recorded, never read as evidence
    for leg, e in [(H, eh), (L, el)]:
        assert leg.rc == 0 and result_token(leg.log, "stable") == 1
        assert result_token(leg.log, "calib") == 1
        assert e.N_pair == ([Np, Np+10] if leg is H else [1200, 1210])
        assert e.acceptance.N_stability and e.acceptance.calibration_pass
        quarantine(e.constancy_at_mod, e.cond2)     # I2: subset-scoped only
    # V4 constancy assembly — the only constancy claim in the system
    Y = dict(zip(eh.representatives, eh.Y_per_representative))
    Y.update(zip(el.representatives, el.Y_per_representative))
    assert len(Y) == 8 and all(len(e.Y_per_representative) == 4
                               for e in (eh, el))
    assert len({canon(y) for y in Y.values()}) == 1, "V4 Y disagreement"
    Y_common = canon(Y[4])            # sorted bit-vector list, exact equality
    # V5 stability scope: certificate states [Np,Np+10] for H reps and
    #    [1200,1210] for L reps separately; never a single-N stability claim
    # V6 cond2 recomputation from common Y + sigma (never copied token)
    excluded = cond2_excluded(Y_common, eh.sigmaMatrix, eh.sigmaD0)
    assert excluded == [] and excluded == eh.excluded == el.excluded
    # V7 loss audit: per-rep max loss_from_N from each leg log
    for leg, e in [(H, eh), (L, el)]:
        for rep in e.representatives:
            assert max_loss(leg.log, rep) <= e.N_pair[0] - 68   # budget
        binding = 32 if leg is H else 24
        assert max_loss(leg.log, binding) <= e.N_pair[0] - 83  # +15 intact
    # V8 artefact hygiene -> certificate (§4.1)
    return Certificate(...)
```

`cond2_excluded` (driver `cond2_evaluate` semantics; s=5 so the
column space has ≤32 elements — enumerate, don't approximate):

```
def cond2_excluded(Y, sigmaMatrix, sigmaD0):
    # vectors as frozensets of bit indices; addition = symmetric difference
    cols = [frozenset(c) for c in columns(sigmaMatrix)]
    span = {frozenset()}
    for c in cols: span |= {v ^ c for v in list(span)}
    return [y for y in Y if frozenset(y) in span
            and frozenset(y) not in (frozenset(), frozenset(sigmaD0))]
```

Log-parsing helpers (`result_token`, `preflight_reps`, `max_loss`)
parse the pinned driver's actual log format; their regexes are
fixed at implementation against a landed log (e.g. B's, once it
exists) and unit-checked on it before any leg runs — a parser that
finds no `loss_from_N` lines for a rep fails V7, never defaults 0.

### 4.1 Assembly certificate contents

Both export paths + sha256, both log paths, pins, `cap_H/cap_L`,
wall/RSS per leg, reps per leg (from headers + preflights, workaround
for missing RESULT `reps_run` stated), the two N pairs stated
separately (V5), per-rep max losses + terminal depths, common Y,
recomputed excluded=[], quarantined subset labels marked as such,
and the claim sentence verbatim-scoped: "mod-4 constancy + cond2 by
split-tree legs H/L assembled, GRH-conditional, Stage-1/halving,
not true-Ann". STATUS folding quotes constancy/cond2 only with that
scope in the same sentence until downstream consumption is settled.

## 5. Failure matrix (all fail-closed, I3)

| event | action |
|---|---|
| B EXIT:4 / 124 | No Np; spec does not launch. Fresh decision: structural loss work / ceiling-cap raise / backup route (design §6). Split-tree is not an answer to EXIT:4. |
| Ceiling gate unanswered (§6) | Wrapper refuses leg H. Leg L alone proves nothing; do not run it "to get ahead" without main instruction. |
| Pin drift / mem gate / export exists | Stop before tree; reprice/re-sheet. No `--force`, no overwrite. |
| Calib fail (esp. y0=12) | Stop that leg pre-tree; own sheet. No reps improvisation. |
| Leg EXIT:4 | Precision exhaustion (never cond2 failure): leg under-priced ⇒ reprice that leg's N on the record; assembly void; never borrow classmate depth/Y. |
| Leg EXIT:124 (cap1800) | Wall-censored; assembly void; cap raise is a Jason/main decision, no auto-retry. Partial NODE data is pricing input only. |
| Depth-cap hit on any rep | Assembly void; reprice/re-sheet that leg. |
| V1/V2 mismatch | Stop; provenance/partition broken — investigate, never patch exports by hand. |
| V4 Y disagreement | Stop-and-report (constancy false or leg defect — either is material). Never `--allow-partition-union` retroactively. |
| V6 excluded nonempty / leg disagreement | No cond2 claim; report excluded set. Leg tokens do not override recomputation. |
| V7 margin eaten (binding rep) | Leg repriced and re-run, not assembled. |

## 6. Launch gates — what is still Jason-owed

This spec authorises nothing. Launch requires, in order:
(1) B returns EXIT:0 with per-rep L32 (hence Np);
(2) **N-ceiling decision (Jason-owed, wording in design §6):** the
6200 ceiling was set by main under Jason's "Your choice" for B
(cap1800 frozen for B); whether it binds leg H is unrecorded.
Arithmetic edge: `Np = ceil10(L32+83) > 6200` iff `L32 ≥ 6118`,
while B EXIT:0 only needs `L32 ≤ 6132` — B can succeed and still
price Np ∈ {6210, 6220}, the +15 margin being exactly what crosses
the ceiling. Options: (A) hard ceiling, leg H at min(Np,6200)/+10
with reduced margin stated, or no launch; (B) B-only ceiling, leg H
at formula Np/Np+10, leg L 1200/1210, caps as set (this spec's
1800/leg default to confirm or replace); (C) hold for O1-patch /
cap-raise comparison. No leg launches on defaults.
(3) Assembly-certificate downstream consumption settled
(Q-verifier / Lean bridge) or schema-change decision taken;
(4) verifier built + parser unit-checks on landed logs (§4);
(5) main launch sheet with pins, filenames, caps frozen.
Pure C1 dedup carrying constancy stays **closed: unsound** (audit
§6) — this spec must not be cited as reviving it.

## Friction footer

- Slowed by: cap1800's scope is genuinely ambiguous across sheets
  (frozen for B only in design §2/§6; separately-capped legs with
  unset values), so the spec had to parameterise `cap_H/cap_L` and
  flag combined-vs-per-leg as a decision instead of just writing
  "cap1800"; likewise export/log flag spellings and log line formats
  aren't in either source sheet, forcing parser/flag confirmation
  steps rather than literal command lines.
- Guessed: H-before-L ordering (design doesn't fix leg order; chosen
  so rep8's landed loss prices leg L — reversible by main, cost
  noted in §2); GF(2) span enumeration assumes exported Y/sigma
  vectors are bit-index lists as `cond2_evaluate` semantics imply —
  to confirm against a real export header at implementation.
- Rule that would help: launch/design sheets state caps as
  `cap_<leg>=<s>` with combined-wall worst case, and quote one
  literal driver command line + one RESULT/log excerpt per run type
  — implementers then copy syntax instead of reconstructing it, and
  cap scope stops being re-litigated per sheet.
