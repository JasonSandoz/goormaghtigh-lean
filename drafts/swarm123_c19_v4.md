# Swarm123 C19 v4 GP — constructed per swarm122 spec

Date: 2026-12-22. Prep only: no Lean, no GHA dispatch (cap400 =
Jason decision, not taken), no git, no CAS run (no `gp` on host,
rechecked). Ceilings whole: C19 span 5/6 gap1 c5+c6=1, isoUsed=1,
kerDimUpper=7, s∈{5,6}, v=2 span 17/18, GRH=1, delta_paid=0,
closes=0. H2 OPEN; this closes nothing.

## Artefact

`drafts/c19_selmer_fast_v4.gp`, 1228 lines, sha256
`c4e00388bb43ef721c25199471ab6f9809ce90a3d81f337dff77e4e1859d7807`.
Built mechanically (counted replacements, each asserted unique):
byte copy of `c19_selmer_fast.gp` (1054 ll., stale c7 header kept
verbatim below new header) +

- **Header** (36 ll.): provenance, controls=12 permanent, pool
  order, cap default 120 / 400 Jason-gated, JSON-emit status
  (absent, trap 1), RESULT tokens, ceilings.
- **Patch A** (ll.137–247): exact block extracted verbatim from
  `t17_selmer_fast_v4.gp`, renames only `T17V4_`→`C19V4_`,
  `t17v4toy`→`c19v4toy`, `t17_v4_toy`→`c19_v4_toy`,
  FAIL string→`c19_selmer`. Inserted after `henselSquareCert`.
  Includes cap env `C19V4_EXACT_CAP` **default 120**,
  set-but-invalid/<1 ⇒ `RESULT c19_selmer FAIL …`+`quit(1)`,
  `C19V4_DIAG`, iferr sentinel −1, getwalltime timing, exactDiag
  always, prec40 frozen, toy `C19V4_TOY=1` same 6 cases
  expect `RESULT c19_v4_toy pass=1 r=[1, 0, 1, 0, 1, 1] tests=6
  prec=40` (+ issquareQp0/exactTests tokens copied from t17).
- **Patch B** Family C: m>4 skip removed; `famCBreak` in
  mi/code/var guards; p=2 m>4 exact-only tags routeb_m5/m6,
  Hensel never called there; p=2 m≤4 Hensel first, accept⇒
  permanent control, fail⇒hensel_fail exact; cap check before
  every exact call; cap-skip (routeb/hensel_fail) sets
  exactCapHit=1 (span<target) + famCBreak=1, reserve/iso still
  run; `wit=[p,"divpoly",cv,certTag]`; per-(v,m) line gains
  exactCertAccepted/exactTests/exactMs. Bounds, [3,4,5,6] order,
  classify cap 20000, odd-p path untouched. Cert block copied
  verbatim from t17 call site, so a cap-exhausted *control* is
  silently skipped (row already Hensel-certified; no famCBreak,
  no exactCapHit) — swarm122 §3's generic cap-skip sentence read
  against t17 shape; flag if main wants otherwise.
- **Patch D** RESULT gains `exactCertAccepted exactTests exactMs
  exactControlTests exactControlAccepted exactErrors exactCap
  exactCapHit` before `GRH=1`; existing tokens unchanged.

**Not applied, by spec:** Patch C witjson (base has no JSON emit —
no witjson/write in file, grep-confirmed; tail still
`}; main(); quit;`) and Patch E verifier exact branch. Both are
separate same-edit landings; exact slot cannot yield fresh
JSON+sha until emit path confirmed with main (trap 1).

## Syntax sanity (inspection/grep only, no gp host)

- Full diff vs base reviewed: only header, Patch A block,
  famCBreak init, Family C, wit, per-(v,m) print, RESULT.
- `T17V4|t17` occurs only in 2 provenance header lines.
- `exactSquareCert(P,R,p)==1` call sites = 3 (routeb/control/
  hensel_fail) + 6 toy calls + def. `henselSquareCert` = def +
  1 call, in the else-branch of `p==2 && m>4` (never at m5/6 p=2).
- Delimiter balance outside strings/comments: () 1294/1294,
  {} 34/34, [] 589/589.
- `EXACTCAP=120` once; no cap400 anywhere in code (400 only in
  header comment as Jason-gated); `factorpadic(P,p,40)` once.
- NOT verified: GP parse/run, toy pass, control set = pinned 12,
  pool counts 92+12=104 — all need a gp host / GHA toy slot
  (swarm122 §7 preflight 1–5 still owed before any dispatch ask).

RESULT swarm123_c19_v4 state=gp_constructed_inspection_only file=drafts/c19_selmer_fast_v4.gp lines=1228 sha256=c4e00388..d7807 base=c19_selmer_fast.gp_byte_copy patches=A_B_D_header patchC_witjson=not_applied_no_JSON_emit_trap1 patchE_verifier=not_in_this_lane cap_env=C19V4_EXACT_CAP_default120 cap400=not_set_not_dispatched_JASON controls=12_expected_m3x9_m4x3 pool=92plus12eq104_then_m5_m6 call_sites=3_plus_toy6 t17_strings=provenance_header_only delim_balance=0_0_0 gp_run=none_no_gp_on_host toy=not_run preflight_swarm122_S7=owed grh=1 delta_paid=0 closes=0 EXIT:0

## Friction footer

- Slowed by: nothing material; spec was build-ready. Only
  judgement call was control cap-skip semantics (above).
- Guessed: nothing numeric; toy/control/pool behaviour unrun.
- Rule that would help: none new — swarm122's header emit-path
  rule already applied in the new file header; measure at next
  port (zero structural greps needed here beyond confirming).
