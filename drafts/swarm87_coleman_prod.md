# swarm87 10/10 — Coleman production synthesis (t5/t6/t10/t11+)

Scope ONLY this file. NO Lean/git/heavy/dispatch by author; synthesis
of `drafts/swarm86_sage_pass.md` + `drafts/swarm86_latest_runs.md`
(production head `10b5dbcf`, ~09:13–09:16 PST snapshot) against the
exporter sources. Run/head/RESULT quoted as triples, per swarm86 rule.

## Count: Stage-1 exports 4 → 5; promotions still 0

- **Stage-1 exports = 5**: prior C7/C13/C19/t8 (C19 with its
  `ortho_mod_ok=false` top-digit caveat + conforming re-export still
  owed; t8 smoke 50854685859 @ `1e3aa30` was a reproduction, not a
  sixth) **+ t10 new**.
- **t10 PASS** (run 50855146595 @ `10b5dbcf`, 42s, EXIT:0):
  `t=10 p=3 gate=alpha0-unit alpha0_hol_mod3=1 GRH=1 kernel_dim=17
  prec=10 guard_prec=15 stable=1 ortho=1`; validator
  `PASS_ALL_DISKS completeness=FULL_STAGE1_EXPORT stage1=1
  true_ann=0`; mutation correctly rejected; export sha256
  `013e34e5…b5e0`. Labels whole: Stage-1 only, GRH-conditional,
  gate on alpha0-unit disjunct (c_e not computed, j0 unused).
- **Promotions / true-Ann / Coleman-closed = 0** — unchanged by t10.
  Stage-1 closes no curve; t8 promotion chain (Gate1 onward) is
  still the only promotion in flight and has not moved.
- **t11+ beyond t11: no identified result yet.** Runs
  50855166975/50855181061/50855187022 were in-progress/unidentified
  at snapshot; do not fold them as t12/t14 until slot.log TARGET +
  RESULT are read (swarm87 latest2 sweep owns that).

## Failures: three distinct shapes, not one "precision" bucket

| t | run @10b5dbcf | RESULT (trimmed) | shape |
|---|---|---|---|
| t5 | 50855153856, 9s EXIT:1 | `p=5 gate=alpha0-unit+c0-unit alpha0_mod5=-1 c0_mod5=-1,-1 GRH=0 kernel_dim=7 alpha0_pass_rows=1 stable=0 ortho=1` | guard drift |
| t6 | 50855159344, 15s EXIT:1 | `p=5 gate=alpha0_unit+c0_unit kernel_dim=9 stable=0 ortho=1 status=NOT_CERTIFIED_INTERSECTION_EMPTY` | structural gate |
| t11 | 50855175051, EXIT:1 | `p=3 gate=alpha0-unit alpha0_hol_mod3=1 GRH=1 kernel_dim=19 alpha0_pass_rows=1 stable=1 ortho=0` | ortho top-digit |

- **t5 stable=0 is genuine guard drift.** Gate row exists
  (alpha0/c0 both units mod 5, ortho=1), so in
  `coleman_t5_export.py` `stable=0` can only be `match_guard`
  returning None: primary kernel rows at prec 10 do not match
  guard-prec-15 rows up to a unit mod 5^10
  (`UNCERTIFIED_GUARD_DRIFT`). Export file was written but is
  uncertified — no claim. Unconditional (GRH=0) curve, so this is
  worth fixing, not parking.
- **t6 stable=0 is NOT drift.** In `coleman_t6_export.py`,
  `stable` is set False by construction when the intersection
  search fails; guard matching was never reached. Facts: c0
  functional vanishes mod 5 identically (per-row v5(c0)≥1, header
  note), so the c0-unit disjunct is impossible, AND the ramified
  polygon fallback (`polygon_search`: alpha0=1 mod 5, A(1)=0 mod 5,
  v5(c0)=1) also found no combo. These are mod-5/mod-25 facts —
  low digits, ortho=1 — so **a precision bump cannot fix t6**.
  Unconditional, zero-slack (kerDim=3=thr), so the gate route
  itself must change.
- **t11 ortho=0 with stable=1** is the C19 shape
  (`drafts/c19_ortho_adjudication.md`): named gate row guard-matched
  mod 3^10 and alpha0 unit, but some kernel row's plain dot with
  the scaled log row is nonzero mod 3^10 — most plausibly a
  top-digit precision shortfall in a tail row after rescaling,
  not a gate failure. Unproven until the artefact JSON is
  recomputed row-by-row (C19: 34/35 dots 0, one dot = 3^9).

Alpha0 rows at t5/t11 pay nothing while stable/ortho fail; venue
Gate 0 (Sage-on-GHA) remains discharged — these are per-curve
acceptance failures, not infra.

## Next precision / route (one slot each, diagnostic first)

Cheap diagnostic before any rerun (no CAS): retrieve the three
failure artefacts and recompute (i) t11 ortho dot valuations per
row, (ii) t5 best guard-match congruence exponent per row,
(iii) t6 distribution of (A(1) mod 5, v5(c0)) over alpha0=1 combos.
Each localises the failing digit/valuation; blind prec bumps
without this repeat the C19 lesson. Exporters should emit these
three diagnostics in RESULT/JSON on failure so the next failure
is self-localising.

1. **t11 (ortho): raise internal-guard, not prec.** Rerun
   `--prec 10 --guard-prec 15 --internal-guard 16` (working
   26/31 vs 18/23): ortho test stays mod 3^10, entries get more
   reliable top digits. Raising prec instead makes the test
   stricter and exports more unreliable digits — wrong direction.
   If dots then fail only at valuation 9, honest fallback is a
   prec-9 export (main decision; contract freezes prec 10).
2. **t5 (stable): same knob, same reasoning.** Rerun prec10/
   guard15/internal-guard 16; match criterion mod 5^10 unchanged,
   row entries more accurate. If drift persists at the same digit,
   suspect `match_guard` unit-matching (all-rows match is stricter
   than t11's named-row match) before more precision; fallback
   prec8/guard13 is a main decision, not a swarm default.
3. **t6 (intersection): route change, no rerun at higher prec.**
   From diagnostic (iii): if combos with alpha0=1, A(1)=0 exist
   but all have v5(c0)≥2, the polygon gate needs the v=2 term
   analysis (higher odd terms on ramified disk) — a derivation
   task, then exporter change. If A(1)=0 itself is unreachable
   with alpha0=1, p=5 ramified route is dead: price backup prime
   (new bridge cost) vs subdisk refinement. Either way exporter
   header's "polygon is live" must be corrected — polygon search
   ran and returned empty.
4. **t12/t14+:** dispatch only after t5/t11 internal-guard reruns
   show whether 16 is the new frozen default; dispatching more
   curves at internal-guard 8 risks manufacturing more ortho/
   stable failures of the same shape. t10 at guard 8 passed, so
   this is curve-dependent (scaling depth), not universal.

Order: diagnostics (artefact recompute) → t11 + t5 internal-guard-16
reruns (parallel per-target GHA, one slot each) → t6 polygon-v2
derivation / backup-prime pricing → t12/t14 at the settled guard →
promotions still gated on t8 Gate1 chain, count stays 0 until then.

FOLD: Coleman Stage-1 exports 4→5 (t10 50855146595 @10b5dbcf full
bundle PASS, GRH=1, true_ann=0); promotions/true-Ann/closed = 0.
Failures are three shapes: t5 50855153856 stable=0 genuine guard
drift (gate row + ortho ok, GRH=0), t6 50855159344
NOT_CERTIFIED_INTERSECTION_EMPTY structural (c0 functional 0 mod 5
and polygon v5(c0)=1 search empty; stable=0 by construction, not
drift; precision cannot fix), t11 50855175051 stable=1 ortho=0
C19-shape top-digit suspect. Next: artefact diagnostics first
(dot valuations / match exponent / t6 combo distribution), then
t5+t11 rerun internal-guard 8→16 at frozen prec10/guard15, t6
polygon-v2 derivation or backup prime, t12/t14 held until guard
default settles; t11+ beyond t11 unidentified, not folded.
Friction: (1) `stable=0` means drift at t5 but "never reached" at
t6 — same field, two semantics; smallest rule: RESULT carries
`stable_reason=drift|not_reached|ok`, measure next failure fold
needs no source-read to classify. (2) Failure artefacts lack the
localising diagnostic (dot valuation / match exponent), forcing a
separate recompute step — emit on failure. (3) t6 exporter header
already stale ("polygon is live" vs search returned empty) —
headers updated post-run must quote the RESULT they summarise.
