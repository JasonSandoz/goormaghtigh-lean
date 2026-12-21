# Coleman D0 export contract — unified (Sage → validator → Lean)

Date: 2026-12-19. Swarm5 9/10, this file only. No Lean, no git,
no heavy CAS. Uncommitted (Jason approval required).
Sources unified: `drafts/coleman_t8_p3_validator.py` (t8/p3,
first validator), `drafts/coleman_t6_validator.py` (t6/p5 port),
`drafts/coleman_branchA_next.md` §0–§3,
`drafts/coleman_alt_prime_3divt.md` §1–§2,
`drafts/coleman_gate_general_t.md` §1 (notation collisions),
existing Stage-1 exports `drafts/coleman_t{7,13,19}_p3_logD0_export.json`
(audited against this contract in §7 — they do **not** conform).

Purpose: one schema every Sage D0 export must satisfy so a
validator can recompute the gate from exported integers alone —
never from Sage/GP booleans, never from a `j0` pattern — and so
the Lean bridge consumes the same named row. A conforming export
is still **Stage-1 (necessary-not-sufficient)** until Stoll cond2
halving / finite-index log matrix promotes the row to true Ann
(`drafts/coleman_true_ann_plan.md` §1–§2). Gate pass closes
nothing by itself.

## 0. Model pins (state in every export; collisions have burned audits)

- `g_t(y) = 4·R_{2t}(y) − 3`, `R_{2t} = Σ_{i<2t} y^i`;
  curve `W² = g_t(y)`, `W = 2x+1`, genus `g = t−1`, degree `2g+1`.
  Write `g_t`, never bare `f_t` (repo desk `f_t = R_{2t}−1`).
- Holomorphic basis `ω_j = y^j dy/W`, `j = 0..g−1`;
  row `α = Σ_j α_j ω_j`, `A(y) = Σ_j α_j y^j`.
  Full basis length `2g`, holomorphic = first `g` entries.
- Known points `(y,W) = (0,1), (0,−1), ∞` [desk `(0,0),(0,−1),∞`];
  recheck on import — any extra known point changes gate types.
- Basepoint `D0 = (0,0)` desk / `(0,1)` in `(y,W)`. Every `c0`
  below is `∫_{D0}^{P*} α` unless the export explicitly states
  another basepoint (then it is non-conforming until converted).
- **Three different `c0`s — name them apart, always:**
  1. `c0_disk` = constant term `F_α(P*)` on an unknown/ramified
     disk (t6 ramified disk; p5 unknown disks). Exported number,
     cannot be recomputed by the validator. This contract's `c0`.
  2. `b0` = linear coefficient on the Branch B S-disk
     (`F_α = b0·w + …`, `w = W`, `b0 ≡ 2A(2) mod 3`). Recomputed
     from `α`; **not exported as data** (gate is `A(2) ≢ 0 mod 3`).
  3. Lean `DiskSeriesCert3.coeffs` constant term at the `P*`-centre
     `v = x−1` — failed at C7, never a gate input.
  An export field named bare `c0` means (1) only, tied to a named
  disk in `gate_disks[]` (§3). Anything else must be renamed.

## 1. Schema `coleman_d0/v2` — required fields

Top level (placeholder/`"<…>"` = missing; wrong value = error):

| field | type / rule |
|---|---|
| `schema` | `"coleman_d0/v2"` (per-curve suffixes retired; `t,p` carry identity) |
| `t`, `p`, `genus` | ints, `genus = t−1`; `p` per §5 table, never silently switched |
| `branch`, `slice` | `"A"`/`"B"` + slice congruence (A: `y≡0 mod 12`; B: `y≡20 mod 36`). Same curve, different slice ⇒ different gate rows (§5, t19/C19) |
| `model`, `basis` | strings pinning §0 (`W²=g_t(y)`, `ω_j=y^j dy/W`, order) |
| `basis_factor` | Sage→repo conversion, int or `[num,den]`, must be a `p`-adic unit (Sage basis half ours: factor 2; per-index factors `2·4^{i+1−t}` must be listed per index, not as one string) |
| `known_points_yW` | exactly `[[0,1],[0,-1],"inf"]` unless rechecked otherwise |
| `disks` | full `#C_t(F_p)` affine table `{y_mod_p, W_mod_p, ramified, known}`; validator recomputes by enumeration and compares |
| `gate_disks` | subset actually gated, §3 (the rest need a slice argument, stated) |
| `prec`, `guard_prec` | ints, `guard_prec > prec ≥ 1`; rerun at guard prec, row + every `c0` unchanged mod `p^prec` |
| `sage_version` | string |
| `selmer` | `{kerDim, threshold, provenance, log_pointer, certify_log_pointer?}` — exact values §5; provenance must say `unconditional (bnfcertify=1)` or `GRH` truthfully; zero-slack curves flagged |
| `D0_log_row_mod` | length-`2g` int reps mod `p^prec` |
| `D0_log_scaling_exponent` | int `s ≥ 0`: `exported = p^s · true_row`. Negative `s` is non-conforming (see §7): rescale the row, don't export the fraction |
| `kernel_basis_full_mod` | rows length `2g`, D0-orthogonal mod `p^prec` under the **standard dot product in stated basis order** (transform first if Sage uses a pairing) |
| `kernel_basis_hol_mod` | rows length `g`, must equal `full[:g]` mod `p^prec` — disagreement = STOP, basis collision |
| `kernel_basis_c0_mod` | per-basis-row `c0` values, §2 (one list per gated unknown disk) |
| `named_gate_row` | §4 |
| `membership` | must contain `Stage-1` until cond2/Route-B promotion |

Forbidden anywhere, any nesting depth: any key containing `j0`
(refuted criterion, `drafts/user_thm1_p0_audit.md` §3; t8
counterexamples `[-3,0,1]`, t6 `[5,1]`, `[0,5,1]` tie at `m=1`).
A *value* noting "j0 refuted" is fine.

D0-kernel row count is **reported as-is, never assumed =
Selmer kerDim** (different objects; t7 export kernel_dim 11 vs
C7 kerDim 1 is the standing warning).

## 2. Per-row `c0` (the t6 generalisation; t8 needed none)

`c0` is linear in `α`, so per-basis-row values determine every
combination — export them **with the basis, before a named row is
chosen**, or the intersection search (§4) cannot run.

- For each gated disk whose centre `P*` is not a known rational
  point (unknown or ramified): `kernel_basis_c0_mod[disk_id]` =
  int list aligned with `kernel_basis_hol_mod`,
  `c0_i = ∫_{D0}^{P*} α_i` reps mod `p^prec`, via Sage
  `coleman_integral`, basepoint stated.
- Centre pinned per disk: Hensel root, not the residue point
  (t6: `P*=(r,0)`, `r≡1 mod 5`, `g_6(r)=0`; **not** `y=1`,
  `g_6(1)=45`). Export `centre` residue + parameter `u`
  (`u=W` ramified, `u=y−y0` unramified unknown, `u=y` known).
- Known-point disks export **no** `c0` (it is 0 for D0-kernel
  rows by construction; the gate is on `α_0`/polygon, §3).
  Branch B S-disk exports no `c0` either (`b0` recomputed, §0).
- Guard: each `c0_i` rerun at `guard_prec`, unchanged mod
  `p^prec`; named-row `c0` likewise (`c0_guard`).
- Precision semantics: `c0 = 0 mod p^K` never certifies a disk,
  however large `K` (uncertified smallest-`e` term eventually
  competes as `m→∞`). Only a unit `c0`, a certified exact
  valuation feeding the polygon check, or exact `c0=0` (with
  explicit `P* ∉ C(Q)` statement) can pass.

## 3. Gate rows per disk type (corrected gate, never `j0`)

One named row must gate **all** `gate_disks` simultaneously —
intersection inside the D0 kernel; per-disk existence separately
proves nothing. Per disk, exactly one of:

- **Known pair** (`y≡0`, `W=±1`; one computation gates both,
  `W→−W` flips all `c_e` signs): (a) `α_0` a `p`-adic unit, or
  (b) Newton unique-minimum: `F_α(y)=Σ_{e≥1} c_e y^e`,
  `c_e=(1/e)Σ_{j<e} α_j a_{e−1−j}`, `1/W=Σ a_i y^i` (`a_i∈Z`
  exact, validator-recomputed), `min_e(v_p(c_e)+e·m)` attained
  at exactly one `e` for every `m=v_p(y)≥1`, tail
  `v_p(c_e) ≥ −v_p(e)`.
- **Unknown/ramified disk** (centre `P*`, parameter `u`,
  `v_p(u)≥1`): (a) `c0` a `p`-adic unit, or (b) same
  unique-minimum check over `e∈{0}∪{odd e≥1}` (ramified,
  `d_{2k+1}=h_k/(2k+1)`, `Σh_k u^{2k}=2A(y(u))/g'(y(u))`,
  validator-recomputed from `α` via Hensel centre) resp.
  `e≥0` (unramified unknown), tail `v_p(d_e) ≥ −v_p(e)`.
  `c0` is the only exported Coleman number here.
- **Branch B S-disk** (`3∤t`, `p=3`, `r≡2 mod 3`, `w=W`):
  `A(2) ≢ 0 mod 3` (⟺ `b0` unit; margin `2km−v3(2k+1)>0`).
  Dimension `dim Ann ≥ g−kerDim` does **not** imply such a row
  exists — it is a per-curve empirical fact about the exported
  rows (`coleman_gate_general_t.md` §0.2).

Verdict semantics (harmonised to t6; t8's `FAIL` is retired —
a tied minimum does not prove a second zero exists):

- `PASS_*` — gate certified as above, all disks: `PASS_ALL_DISKS`.
- `NOT_CERTIFIED_TIE` — exact tied minimum exhibited at some
  `m≥1`. Route: other kernel combinations → subdisk mod `p²`
  → more rows (Stoll/parity) → backup prime (t15 p11 only) /
  Route B. Never report as curve closure failure.
- `UNCERTIFIED_PRECISION` — truncated mod-`p^K` data cannot
  decide (valuation ≥ cap `K−v_p(e)`). Raise prec / exact lifts.
- `REJECT_NONPRIMITIVE` — `α≡0 mod p`; rescale and re-export.

Completeness (never conflated): bare named row + `c0`s passing
= `GATE_ONLY`. All §1 fields present and cross-checked
(orthogonality, `hol=full[:g]`, combo reproduces row **and**
each `c0`, guard stability, unit basis factor, provenance)
= `FULL_STAGE1_EXPORT` — still not true-Ann. Validators run
`--strict` for the latter; exit 0 only on `PASS_ALL_DISKS`
(+ completeness under `--strict`).

## 4. Named gate row

```json
"named_gate_row": {
  "alpha_hol":        [g int reps],
  "alpha_full":       [2g reps; [:g] = alpha_hol mod p^K, else STOP],
  "alpha_hol_guard":  [guard-prec reps, unchanged mod p^K, same verdict],
  "c0":               {disk_id: int rep mod p^K, ...},   // §2 disks only
  "c0_guard":         {disk_id: int rep, ...},
  "mode": "mod", "K": prec,
  "combo_coeffs":     [exact ints]        // or combo_coeffs_modp
}
```

- `mode:"mod"` with `K=prec` is the Sage reality; `"exact"`
  only for genuinely exact integer rows. `α_0`-unit / `c0`-unit
  need only `K≥1`; polygon passes need certified valuations
  below cap (in mod mode the winning `e*` is effectively the
  first certified term — smaller uncertified terms block it).
- Combo coefficients must reproduce `alpha_hol` **and every
  `c0`** (mod `p^K` for exact coeffs, mod `p` for `_modp`);
  or state the row is a basis row itself. Clean-gate search
  first: functionals `α↦α_0`, `α↦c0_disk` (resp. `A(2)`) on the
  kernel mod `p` must jointly hit units (`intersection_search`
  in t6 validator); if a functional vanishes / functionals are
  proportional with wrong ratio, log that + row-space dimension
  as evidence and route per §3 — do not stall, do not switch prime.
- Sage run discipline: scaled monic model, variable `x`, basis
  length `2g`, `K(p)**int(...)` never float `p**negative`, one
  long-lived process per `(t,p,prec)`, one heavy CAS at a time.

## 5. Owed data per curve (nothing below is a closure claim)

Branch A (`y≡0 mod 12`; Selmer RESULT logs
`drafts/pari_20261219_t*_selmer_fast*.log`; **no Sage D0 export
exists for any Branch A t yet** — full §1+§2+§4 owed for each):

| t | g | p | kerDim/thr | gate disks | provenance | owed beyond generic export |
|---|---|---|---|---|---|---|
| 6 | 5 | 5 | 3/3 zero slack | known pair + ramified `y≡1` | unconditional | per-row `c0` (ramified); no backup prime (`#C(F7)=13,#C(F11)=12` rejected); Lean p5 C3 `diskOf_spec` |
| 8 | 7 | 3 | 3/5 | known pair only (`#C8(F3)=5` affine, slice kills rest) | unconditional | first export; validates pipeline; no `c0` owed |
| 9 | 8 | 5 | 4/6 | 6 (most expensive) | GRH, clgp order 2 | per-row `c0` ×4 unknown disks; clgp-2 noted in export |
| 10 | 9 | 3 | 2/7 | known pair | GRH | — |
| 11 | 10 | 3 | 4/8 | known pair | GRH | — |
| 12 | 11 | 5 | 7/9 | known pair only (`#C12(F5)=3`, Exact-3-shaped) | GRH | cheapest p5; no `c0` owed |
| 14 | 13 | 3 | 6/11 | known pair | GRH | — |
| 15 | 14 | 5 | 5/12 | 4 | GRH | per-row `c0` ×2; norm-test audit; p11 backup only if p5 intersection empty |
| 16 | 15 | 3 | 3 (upper 5)/13 | known pair | GRH, isoUsed=2 | quote kerDimUpper; iso rows omitted from Lean cert |
| 17 | 16 | 3 | 5 (upper 7)/14 | known pair | GRH, isoUsed=2 | as t16 |
| 18 | 17 | 5 | 11/15 | 4 (`y≡0,1`) | GRH | per-row `c0` ×2 (`y≡1` disks have `Q5` points, no rational centre); norm-test audit; last |

t20/t21 (height+finite, modulo wiring) and t22 (eliminated):
no Coleman slot. t3/t4/t5 small-t: not in this contract's scope
(t4/t5 certify-passed, verifier owed — see status sheet).

Branch B (`y≡20 mod 36`, S-disk, gate `A(2)≢0 mod 3`, no `c0`):

| curve | g | kerDim/thr | provenance | owed |
|---|---|---|---|---|
| C7 (t7) | 6 | 1/4 | unconditional | conforming re-export (§7); cond2 vacuous, so promotion is not the gate here |
| C13 (t13) | 12 | 2/10 | GRH; Selmer verifier FAIL (3 divpoly witnesses) | conforming re-export; first real cond2 halving gate; kerDim not verifier-passed until witnesses resolved |
| C19 (t19) | 18 | 6/16 | GRH, isoUsed=1 | conforming re-export + fix `ortho_mod_ok:false`; same D0 data serves Branch A t19 known-pair gate, but that needs its own named row/`gate_disks` — do not reuse the S-disk gate row silently |

All curves additionally owe, separately from the export:
membership promotion (cond2 halving at p=2 or finite-index log
matrix; cond2 genuine for every Branch A t, kerDim≥2) and Lean
instantiation of the named row (+`c0`s) in the checked bridge
(p3 two-disk / p5 multi-disk / exact-3), serialized main-agent only.

Order (one CAS slot): t8 → t6 → t12 → t10, t11 → t15, t9 →
t14, t16, t17 → t18; Branch B C7 validation → C13 → C19 in
parallel only as CAS queue allows (`coleman_branchA_next.md` §1).

## 6. Validator obligations (what "conforming" is checked by)

Recompute, never trust: disk table by enumeration; `a_i`, `c_e`,
ramified `d_e` from `α`; Hensel centre; `hol=full[:g]`;
D0-orthogonality mod `p^prec`; combo→row and combo→each `c0`;
guard row/`c0` stability + same verdict; basis factor unit;
`kerDim/threshold/provenance` exact; `j0` key absent at any depth;
`guard_prec > prec`; `K = prec` in mod mode. Report
`GATE_ONLY` vs `FULL_STAGE1_EXPORT` and per-disk verdicts with
first tie `m` / uncertified reason. New curves get a validator
by parameterising `(t,p,gate_disks,kerDim,thr,provenance)` from
the t6/t8 pair — not by copying with edits (t6 was not a
mechanical t8 port: p flips, zero slack, third ramified disk).

## 7. Existing t7/t13/t19 exports — non-conformances to fix on re-export

`coleman_t{7,13,19}_p3_logD0_export.json` are Stage-1 screens
(A(2) pass rows exist: hol 6/12/18) but predate this contract:
`guard:8 < prec:10` (guard must exceed prec); `log_scaling_exponents:[-1]`
(negative, §1 requires `s≥0` after rescaling); annihilator rows
length `2g+1` with no `kernel_basis_hol/full` split, no
`D0_log_row_mod` under that name, no `selmer`/`known_points_yW`/
`disks`/`membership` fields in contract form; `basis_factor`
only inside a basis string with per-index factors; no per-row
`c0` (not needed for S-disk, but field must be present-empty
with disk list, not absent); t19 `ortho_mod_ok:false` unexplained.
Re-export under `coleman_d0/v2` rather than patching JSON by hand.

## Friction footer

- Slowed by: three incompatible shapes for the same object —
  t8 schema (no `c0`), t6 schema (scalar `c0`, one ramified
  disk), t7/t13/t19 JSON (different field names, `2g+1` rows,
  negative scaling, guard<prec). Reconciling meant deciding
  which differences are mathematics (disk types, `c0` linearity)
  vs drift (names, guard direction). Rule: new exports cite
  `coleman_d0/v2` + this file; schema changes land here first,
  then in validators, then in exporters — never JSON-first.
- Guessed: nothing about real data — every Branch A export,
  every `c0`, all functionals/membership are explicit unknowns
  (§5). Harmonising t8 `FAIL` → `NOT_CERTIFIED_TIE` is a
  deliberate semantic change (tie ≠ zero exists); t8 validator
  still prints `FAIL` until parameterised per §6 — flagged, not
  silently renamed here.
- Rule that would help: Coleman briefs state
  `(t, p, kerDim vs thr, gate_disks, c0 disks)` in the first
  line (per t6 validator friction footer); "t6 ker3"-style
  briefs hide the p-flip, zero slack, and ramified disk.
