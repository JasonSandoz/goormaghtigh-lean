# swarm88 10/10 — Coleman prec12 / polygon gate t5 t6

Scope ONLY this file. NO Lean/git/heavy/dispatch by author.
Heads: polygon gate `983bfd9`, prec12 `6f1106b` (current).
Sources: `drafts/coleman_results_0920.md` (artefact slot.log
extraction), `drafts/swarm87_coleman_prod.md`, exporter diffs
at the two heads. Run/head/RESULT quoted as triples.

## Count: Stage-1 exports 5 → 8; promotions still 0

- **Stage-1 = 8**: prior C7/C13/C19/t8 (C19 `ortho_mod_ok=false`
  caveat + conforming re-export still owed) + t10 + **t12 + t5
  + t6 new**. Promotions / true-Ann / Coleman-closed = **0**.
  Stage-1 closes no curve/leaf; labels ride every row below.
- **t12 PASS** (50855166975 @ `10b5dbc`, EXIT:0, 184s):
  `t=12 p=5 gate=alpha0-unit alpha0_hol_mod5=1 GRH=1
  kernel_dim=21 alpha0_pass_rows=1 gate_row=0 prec=10
  guard_prec=15 stable=1 ortho=1`; JSON sha256 `6c05ad93…0067d`.
  Exporter-only slot: validator/mutation NOT in slot (owed);
  JSON not yet in-tree. GRH-conditional, Stage-1, true_ann=0.
  This resolves swarm87's "t11+ beyond t11 unidentified" for
  t12 — it was the in-progress sage run, now banked
  (`drafts/banked_20261221_coleman_50855166975.log`).
- **t5 PASS polygon** (50856229496 @ `983bfd9`, EXIT:0, 8s):
  `gate=alpha0-unit+c0-unit-or-polygon
  status=PASS_ALPHA0_C0_POLYGON_V1 alpha0_mod5=1 c0_v5=1,1
  GRH=0 kernel_dim=7 prec=10 guard_prec=15 stable=1 ortho=1`;
  JSON sha256 `1f2e9941…58147`, exporter-only, validator owed.
- **t6 PASS polygon** (50856235692 @ `983bfd9`, EXIT:0, 12s):
  `kernel_dim=9 prec=10 guard_prec=15 stable=1 ortho=1
  status=PASS_ALPHA0_C0_POLYGON_V1`; JSON sha256
  `ebcc3e0b…cf85`, exporter-only, validator owed (v1 scalar-c0
  schema caveat). Zero-slack kerDim=3=thr, GRH=0 ambient.
- Acceptance tiers differ: of the four new exports only t10
  has the full bundle (validator PASS + mutation rejected).
  t12/t5/t6 count as Stage-1 exporter PASS, not bundle PASS —
  quote the tier, never bare "PASS".

## Route vs swarm87: two of its three diagnoses were wrong

Swarm87 classified t5 as guard drift and t6 as polygon-already-
empty. The `983bfd9` diff + PASS runs show both were misreads
of sentinel/stale fields; only t11's shape survived.

1. **t5 was never drift.** Swarm87 read `alpha0_mod5=-1
   c0_mod5=-1,-1` (50855153856 @ `10b5dbcf`) as a gate row with
   units; `-1` is the no-named-row sentinel. Reality: c0
   functionals vanish mod 5 identically (per-row v5(c0)≥1), so
   c0-unit is impossible for integral combos — same structural
   shape as t6, not drift. Fix at `983bfd9`: polygon fallback
   `c0-polygon-v1` (alpha0=1 mod 5, A(2)=0 mod 5, v5(c0)=1 on
   both y=2 disks ⇒ F_alpha exact valuation 1, no zero), plus
   disk-id rename `y2_W*` → `unknown_y2_W*` aligning with
   validator v2's polygon-aware `gate_disk`. PASS first try at
   unchanged prec10/guard15/internal8 — **no precision change
   was needed**, contra swarm87's internal-guard-16 rerun.
2. **t6 polygon had never run.** Swarm87 said the ramified
   polygon search "ran and returned empty"; `polygon_search`
   was only added at `983bfd9`. Also fixed there: `match_guard`
   unit matching (full 5-adic unit from a unit entry, not just
   F5 reps 1–4 — guard rows differing by 1+5k previously
   failed match, a latent false-drift bug). PASS first try at
   prec10/guard15/internal8. Swarm87's "precision cannot fix
   t6 / price backup prime" is moot — route change was the
   polygon gate itself, already the right shape.
3. **t11 ortho shape confirmed, remedy differs.** Header at
   `6f1106b` records the diagnostic swarm87 asked for:
   50855175051 ortho dot = 3^9 mod 3^10, rows 15/16/18 — the
   C19 one-digit shortfall, as suspected. But remedy taken is
   NOT swarm87's prec10/internal16; it is **prec12/guard20/
   internal12** (t11 and t14 defaults, enforced
   `guard>=20, prec>=12`) **+ guard-span combo match**
   replacing single-row guard match. t14's stable=0
   (50855181061, ortho=1, kernel_dim=25) is thereby
   reclassified: single-row match too strict (bases at two
   precisions need not share a row), not drift.

## Prec12 assessment (t11/t14 only; not yet run at this fold)

- Working precision prec+internal = 24 (guard 32) vs swarm87's
  proposed 26 at prec10/internal16. Ortho test is now mod
  3^12 — stricter, exporting 2 more digits. This pays only if
  entries are accurate well past digit 12; internal12 gives
  12 guard digits beyond prec, so a truncation dot at 3^9
  should vanish mod 3^12 if true ortho holds. Plausible, but
  it is a bet swarm87 explicitly warned against ("raising
  prec makes the test stricter"); the run RESULT decides.
  Pre-register: ortho=1 stable=1 at prec12 = fix confirmed;
  ortho dot at 3^11 = shortfall moved, not cured → revert to
  prec10/internal16 rather than prec14.
- Validator v2 accepts any `guard>prec>=1` (no frozen prec10
  in code), so prec12 exports validate in principle; any
  promotion consumer assuming K=10 must be checked before
  quoting. Contract-freeze question is main's, not swarm's.
- **Guard-span combo weakens the stability claim.** Combo
  coeffs are digit-lifted mod 3^prec and `alpha_hol_guard`
  is checked mod prec only — by construction congruent, so
  the validator's "guard row changed mod p^prec" check is
  near-vacuous for the named row vs the old single-row match.
  Sound for Stage-1 (named row in guard kernel span mod
  prec), but quote it as span-stability, not row-stability,
  and do not let promotion inherit it silently.
- t5/t6/t12 stay prec10 — correct: polygon gate is a
  low-digit (mod 5 / v=1) fact; prec12 there buys nothing.

## Next (one slot each, bundle shape)

1. Land t12/t5/t6 JSONs in-tree (sha-verify vs above), run
   validator v2 --strict + mutation on each; t6 needs v1→v2
   dict-c0 adapter or validator v1 path first. Only then
   "bundle PASS" quotable; count stays 8 either way.
2. Dispatch t11 + t14 at new defaults (prec12/guard20/
   internal12) via bundle dispatcher (t10 shape), pre-
   registered readings above. If both PASS: Stage-1 = 10,
   promotions still 0.
3. Fix stale RESULT strings before those runs fold: t6 RESULT
   still prints `gate=alpha0_unit+c0_unit` on a polygon PASS;
   t11/t14 headers still say guard-prec default 15 in prose.

FOLD: Coleman Stage-1 exports 5→8 (t12 50855166975 @10b5dbc
prec10 GRH=1 kernel_dim=21 stable=1 ortho=1; t5 50856229496 +
t6 50856235692 @983bfd9 polygon-v1 PASS prec10 GRH=0 stable=1
ortho=1), promotions/true-Ann/closed=0; t12/t5/t6 exporter-
only (validator/mutation + JSON landing owed), only t10 full
bundle. Swarm87 corrections: t5 was c0-vanishes-mod5
structural (sentinel -1 misread as gate row), not guard drift;
t6 polygon had never run before 983bfd9, not empty — both
fixed by c0-polygon-v1 gate at unchanged prec10, no internal-
guard bump, no backup prime. t11 ortho dot=3^9 rows15/16/18
confirmed C19 shape; remedy at 6f1106b is prec12/guard20/
internal12 + guard-span combo match (also reclassifies t14
stable=0 as single-row-match artefact), not yet run — dot at
3^11 on rerun = shortfall moved, revert prec10/internal16.
Friction: (1) sentinel `-1` in RESULT fields read as data —
rule: RESULT uses `none` for absent row (t5 now does; audit
others), measure next fold classifies without source-read.
(2) Swarm87 asserted code behaviour ("polygon ran empty")
without checking the dispatched head contained the code —
rule: failure classification quotes exporter sha/head it was
read at. (3) Stale RESULT gate string at t6 (c0_unit on
polygon PASS) + stale default-15 prose at t11/t14 — headers/
RESULT updated in same commit as the gate they describe.
