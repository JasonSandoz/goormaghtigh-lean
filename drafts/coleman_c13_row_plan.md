# Coleman C13 gate-row export plan — `coleman_d0/v2` re-export

Date: 2026-12-19. Swarm6 5/10, this file only. No Lean, no git,
no heavy CAS run, nothing committed/pushed (Jason approval).
First-line tuple (contract friction rule): **t=13, p=3,
kerDim=2 vs threshold=10, gate_disks=[S-disk y≡2 mod 3],
c0 disks=none.**
Governing schema: `drafts/coleman_export_contract.md`
(`coleman_d0/v2`, §1–§7). State checked against
`drafts/coleman_t13_p3_logD0_export.json`,
`drafts/sage_20261219_t13_logD0_prec10_v3.log`,
`drafts/sage_logD0_t13.py`, `drafts/status_2217.md` (23:07,
supersedes contract §5 on the C13 Selmer verifier — see §5).

## 0. Verdict: re-export owed, no new row search

A Stage-1 gate row already exists as a screen; what is owed is
a **conforming re-export + Branch-B validator**, not a search:

- Existing export (Sage 10.10, prec 10, elapsed 82.74s, EXIT:0):
  `kernel_dim=23`, `ortho_mod_ok=true`, `A_hol_pass_rows=12`,
  gate row index 0 with `A_hol_mod3=1`, `primitive_ok=true`;
  its holomorphic part mod 3 is `[1,0,…,0]` (length g=12), so
  `A(2) ≡ 1 mod 3`. Cite as `coleman_t13_p3_logD0_export.json:gate_row`,
  never bare index 0.
- It predates the contract and is at most `GATE_ONLY` (§3 of
  contract), in fact non-conforming in field shape (§4 below).
  Do not patch the JSON by hand; re-run the exporter once it
  emits v2 (contract §7).
- Even a perfect re-export is `FULL_STAGE1_EXPORT` at best:
  **Stage-1, necessary-not-sufficient.** Promotion to true Ann
  is Stoll cond2 halving at p=2 — C13 is the first real cond2
  gate (s=2, kerSigmaDim=0) — governed by
  `drafts/c13_halving_runbook.md`, a separate CAS slot with its
  own pre-gates (GP calibration at C13 scale EXIT:124, price
  unmeasured; do not launch halving from this plan, do not
  silently extend that cap). Gate pass closes nothing alone.
- Dimension counting is not evidence: `dim Ann ≥ g − kerDim`
  does not imply a row with `A(2) ≢ 0 mod 3` exists; the
  exported row + functional value is the evidence (contract
  §3, `coleman_gate_general_t.md` §0.2). Conversely the
  D0-kernel row count (23) is reported as-is and is **not**
  Selmer kerDim (2) — different objects (contract §1).

## 1. Model pins and disks (p=3 Coleman; not the p=2 halving disk)

- `W² = g_13(y) = 4·R_26(y) − 3`, `W = 2x+1`, genus g=12,
  degree 25. Basis `ω_j = y^j dy/W`, j=0..11 holomorphic,
  full basis length 2g=24, holomorphic = first 12 entries.
  Row `α = Σ α_j ω_j`, `A(y) = Σ_{j<12} α_j y^j` (holomorphic
  part only — see A_full trap in §4).
- Branch B, slice `y ≡ 20 mod 36` (hence `y ≡ 2 mod 3`),
  basepoint `D0 = (0,0)` desk / `(0,1)` in `(y,W)`.
  Known points `(y,W) = (0,1), (0,−1), ∞`; recheck on import.
- Full affine `#C_13(F_3)` table (validator recomputes by
  enumeration; 3 affine points):

  | y mod 3 | W mod 3 | ramified | known | gated? |
  |---|---|---|---|---|
  | 0 | 1 | no | yes (D0) | no — slice is y≡2 mod 3 |
  | 0 | 2 | no | yes | no — slice is y≡2 mod 3 |
  | 2 | 0 | **yes** | no | **yes — the S-disk, sole gate disk** |

  Slice argument for the ungated known pair must be stated in
  the export (`gate_disks` subset + reason), per contract §1:
  Branch B `y≡20 mod 36 ⇒ y≡2 mod 3`, disjoint from y≡0 disks.
  No known-pair `α_0`/polygon gate is owed for this slice, and
  the S-disk row must not be silently reused as a Branch A
  known-pair row (contract §5, t19/C19 warning applies in kind).
- S-disk centre: Hensel root `r` of `g_13(r)=0`, `r≡2 mod 3`,
  centre `S=(r,0)`, parameter `w=W`. Pinned check values:
  `r ≡ 448697 mod 3^12`, `g_13'(r) ≡ 7 mod 9` (unit ⇒ simple
  root, ramified disk). Export centre residue + parameter.
- Gate (contract §3, Branch B S-disk): **`A(2) ≢ 0 mod 3`**
  (⟺ `b0 = 2A(2) mod 3` a unit, `F_α = b0·w + …`).
  `b0` is recomputed from `α` by the validator, **not exported
  as data**, and is not `c0_disk`: this export has **no `c0`
  anywhere** (`kernel_basis_c0_mod` present-empty `{}`, named
  row `c0: {}`, `c0_guard: {}` — present, not absent, contract
  §7). No endpoint/P* Coleman integral is owed for C13; the
  only Sage Coleman number is the D0 log row. Do not import
  the `sage_coleman_general_script.py` endgameB `c0`-to-P*
  shape here — different centre, different gate.
- Distinct disk, do not merge: the cond2 halving disk
  `X={y≡4 mod 8}` at p=2 (reps 4,12,20,28) belongs to the
  halving export, never to `gate_disks` of this p=3 export.

## 2. Owed Sage data — exact v2 field values for C13

One exporter run must emit all of the following (contract §1
names verbatim; `"<…>"`/missing = non-conforming):

| field | C13 value / rule |
|---|---|
| `schema` | `"coleman_d0/v2"` |
| `t`, `p`, `genus` | `13`, `3`, `12` (p never silently switched; no backup prime in this plan) |
| `branch`, `slice` | `"B"`, `"y ≡ 20 mod 36"` |
| `model`, `basis` | strings pinning §1 (`W²=g_13(y)`, `ω_j=y^j dy/W`, order, hol = first 12 of 24) |
| `basis_factor` | per-index list `2·4^{i+1−13}`, i=0..23, as `[num,den]` pairs; each a 3-adic unit (validator checks; a single string is non-conforming) |
| `known_points_yW` | `[[0,1],[0,-1],"inf"]` |
| `disks` | 3-row table of §1 (`y_mod_p, W_mod_p, ramified, known`) |
| `gate_disks` | `["S_y2_W0"]` (id naming is exporter's, must tie to the (2,0) row) + slice reason for ungated pair |
| `prec`, `guard_prec` | `10`, `15` (§3; guard is a rerun precision, not internal digits) |
| `sage_version` | string from the run (10.10 precedent; record actual) |
| `selmer` | §5 block, exact values, truthful provenance |
| `D0_log_row_mod` | length-24 int reps mod 3^10 (old `log_matrix_mod[0]`, renamed) |
| `D0_log_scaling_exponent` | int `s ≥ 0`, `exported = 3^s · true_row`; computed, not hardcoded (§4) |
| `kernel_basis_full_mod` | 23 rows × length 24, D0-orthogonal mod 3^10, standard dot product in stated order |
| `kernel_basis_hol_mod` | 23 rows × length 12, each `= full[:12] mod 3^10` (disagreement = STOP, basis collision) |
| `kernel_basis_c0_mod` | `{}` present-empty (no c0 disks) |
| `named_gate_row` | §2.1 |
| `membership` | contains `Stage-1` until cond2 promotion |

Forbidden: any key containing `j0` at any depth (refuted
criterion; a value noting refutation is fine).

### 2.1 Named gate row

```json
"named_gate_row": {
  "alpha_hol":       [12 int reps mod 3^10],
  "alpha_full":      [24 reps; [:12] = alpha_hol mod 3^10, else STOP],
  "alpha_hol_guard": [12 reps at prec 15, ≡ alpha_hol mod 3^10],
  "c0": {}, "c0_guard": {},
  "mode": "mod", "K": 10,
  "combo_coeffs":    [23 exact ints]   // or state: basis row itself
}
```

- Selection rule (fix vs old exporter, §4): first kernel basis
  row with **`A_hol(2) = Σ_{j<12} α_j 2^j ≢ 0 mod 3`** and
  primitive; expected to reproduce row 0, `alpha_hol ≡
  [1,0,…,0] mod 3`, `A(2)≡1`. If selection lands elsewhere,
  that is a finding to log, not to override by hand.
- Combo: if the named row is basis row 0, say so explicitly
  (or `combo_coeffs = e_0`, length 23); combo must reproduce
  `alpha_hol` mod 3^10. No `c0` reproduction is owed (none).
- Clean-gate functional evidence: export/log the functional
  `α ↦ A(2) mod 3` over all 23 basis rows (old screen:
  12/23 pass on `A_hol`); functional not identically zero is
  the empirical fact — never substitute a dimension field.
- Guard stability: `alpha_hol_guard ≡ alpha_hol (mod 3^10)`
  and same verdict `A(2)≢0 mod 3`. **Basis-drift risk
  (UNKNOWN until run):** Sage `right_kernel` basis at prec 15
  need not order/choose rows as at prec 10, so "row 0" may not
  be the same row. Exporter must select the guard row by the
  same rule + normalisation (`alpha_hol mod 3 = [1,0,…,0]`,
  `A(2)≡1`) and assert congruence mod 3^10; if no guard row
  matches, STOP and report basis drift — do not silently name
  a different row, do not relax to mod-3-only agreement.
- Verdict vocabulary (contract §3): `PASS_ALL_DISKS` means
  the sole S-disk passes; `REJECT_NONPRIMITIVE` if `α≡0 mod 3`
  (rescale/re-export); there is no tie/polygon verdict on this
  disk type and no `FAIL`-means-closure reading.

## 3. Precision and caps (pre-registered; expiry = record, never extend)

- `prec=10` primary (comparable to existing export; gate needs
  only mod 3, orthogonality/combo are mod 3^10 checks),
  `guard_prec=15` rerun (contract: `guard_prec > prec`, row
  unchanged mod 3^10). Internal Sage working precision stays
  `prec + internal_guard` with `internal_guard=8` as today
  (working 18 / 23 digits) — renamed so it cannot be confused
  with `guard_prec` (§4).
- Measured precedent: prec-10 run 82.74s elapsed, EXIT:0
  (`sage_20261219_t13_logD0_prec10_v3.log`). Prec-15 cost is
  **UNKNOWN** (never run for C13).
- Caps for the re-export slot (one heavy CAS at a time; no
  concurrent Selmer/certify/halving/Lean; Lean serialized
  main-agent only and not part of this slot):
  prec-10 run `timeout 600`; prec-15 guard run `timeout 900`;
  sequential, total slot ≤ 1500s of Sage wall time. These are
  hang-guards at ~7× precedent, not budgets to consume.
  Timeout/EXIT:124 = recorded result; longer is a Jason
  machine-commitment decision, never a silent rerun.
- No precision ladder beyond 15 in this plan: if guard
  stability fails, log the differing entries and stop for
  diagnosis (basis drift vs precision), per §2.1.

## 4. Exporter changes owed before any run (separate brief; not this file)

`drafts/sage_logD0_t13.py` as-is emits the old shape. Owed:

1. Emit §2 fields under v2 names; keep old fields only if
   clearly namespaced as legacy (validator must not need them).
2. `guard` (internal extra digits, =8) renamed
   `internal_guard`; add `--guard-prec 15` second computation
   in the same process where possible (one long-lived process
   per `(t,p,prec)`; scaled monic model, variable `x`, basis
   length 24, `K(p)**int(...)` never float negative powers —
   contract §4 Sage discipline, already the script's shape).
3. Scaling exponent sign: old `log_scaling_exponents:[-2]` is
   `mv = min valuation = −2`; the exported row is
   `true / 3^{mv} = 3^2 · true`, so contract `s = −mv = 2 ≥ 0`
   already in value — exporter must compute `s = −mv`, assert
   `s ≥ 0`, export as `D0_log_scaling_exponent`. (Contract §7's
   generic "`[-1]`, 2g+1 rows" does not match actual C13:
   `[-2]`, 23 rows of length 24=2g. Compute, never hardcode
   from §7 prose.)
4. Gate selection on `A_hol`, not `A_full`: old script picks
   first `A_full(2)≠0` (21/23 pass) — wrong functional; the
   gate polynomial is the holomorphic `A`. Coincidentally row 0
   also passes `A_hol`; selection rule must still be fixed and
   both screens logged so the trap stays visible.
5. `kernel_basis_hol_mod` split, `disks`/`gate_disks`,
   `known_points_yW`, `selmer` block (§5), `membership`,
   per-index `basis_factor` list, present-empty c0 fields.
6. Refuse overwrite of the existing export; v2 goes to a new
   filename (§6). RESULT line last on every exit path, with
   `schema=coleman_d0/v2 gate=A2_mod3=<v> kernel_dim=<n>
   prec=10 guard_prec=15 stable=<0|1>`.

Validator owed (also separate brief): no Branch-B validator
exists (t6/t8 validators are Branch A). Parameterise from the
t6/t8 pair per contract §6 — `(t=13, p=3, gate_disks=[S],
kerDim=2, thr=10, provenance=GRH)` — checking: disk table by
enumeration, centre root/`g'(r)` unit, `A(2)` recomputed from
`alpha_hol`, `hol=full[:12]`, D0-orthogonality mod 3^10,
combo→row, guard stability + same verdict, basis-factor
units, selmer block exact, `j0` key absent, `guard_prec>prec`,
`K=prec`; report `GATE_ONLY` vs `FULL_STAGE1_EXPORT`, exit 0
only on `PASS_ALL_DISKS` (+ completeness under `--strict`),
with mutation self-tests (flip `alpha_hol[0]` to kill `A(2)`;
truncate a row; corrupt guard congruence — each must fail).

## 5. Selmer/provenance block (exact; never upgrade)

```json
"selmer": {"kerDim": 2, "threshold": 10,
  "provenance": "GRH",
  "log_pointer": "drafts/pari_20261219_c13_selmer_fast3.log"}
```

- RESULT: `rank=43 kerDim=2 sigma_rank=27/27 cond1=1 g0ok=1
  isoUsed=0 depUsed=0 GRH=1`. Slack 8. **GRH-conditional**:
  bnfcertify full + quotient both EXIT:124 @3600s — do not
  rerun without Jason machine commitment; GRH removal is the
  δ≤slack route, separate from this export.
- Update vs contract §5: "Selmer verifier FAIL (3 divpoly
  witnesses)" is **superseded** — generic verifier PASS after
  the f-truncation fix (`drafts/status_2217.md` 23:07;
  `drafts/c13_verify_report.md` is the stale buggy record).
  kerDim=2 is verifier-passed as finite data; provenance in
  the export still says `GRH`, and audit items travel:
  `omittedModelBadPrimes=[269]` justification owed. A verifier
  PASS never upgrades GRH, and this Coleman export must not
  claim unconditional.
- `membership`: Stage-1 until cond2 halving promotes the row
  (first real gate; runbook pre-gates apply). Lean
  instantiation of the named row is a separate serialized
  main-agent check after validator PASS; nothing in this plan
  is a Lean claim.

## 6. Commands (do not run until §4 exporter + validator land)

From repo root. Flags `--guard-prec`/`--schema` below are
**owed, not yet implemented** — running today's script with
them will fail; that failure is expected, not a result.
Log filenames use the actual run date (do not backdate).

```sh
# light pre-flight, no CAS: exporter + validator self-tests,
# confirm no other heavy CAS/Lean job, output file absent
python3 drafts/sage_logD0_t13.py --self-test
python3 drafts/coleman_c13_validator.py --self-test   # owed file

# CAS slot: one Sage process, prec 10 + guard 15, caps §3
PATH=$HOME/miniforge3/envs/sage/bin:$PATH timeout 1500 \
  ~/miniforge3/envs/sage/bin/python drafts/sage_logD0_t13.py \
  --t 13 --prec 10 --guard-prec 15 --internal-guard 8 \
  --schema coleman_d0/v2 \
  --out drafts/coleman_t13_p3_logD0_export_v2.json \
  > drafts/sage_<YYYYMMDD>_t13_logD0_v2.log 2>&1; echo "EXIT:$?" >> drafts/sage_<YYYYMMDD>_t13_logD0_v2.log

# same slot, immediately after, only if export exists
python3 drafts/coleman_c13_validator.py --strict \
  drafts/coleman_t13_p3_logD0_export_v2.json
```

Acceptance bundle (all legs, no single leg suffices):
exporter EXIT:0 + RESULT line with `stable=1`; validator
`--strict` exit 0, `PASS_ALL_DISKS`, `FULL_STAGE1_EXPORT`;
named row `A(2)≡1 mod 3` recomputed; guard congruence holds;
selmer block exact with `GRH`. Anything less is reported at
its actual level (`GATE_ONLY`, basis drift, timeout) with the
log preserved — never overwritten with `--force`, never
renamed into a pass. Bookkeeping on RESULT (parent agent):
STATUS row carries Stage-1 + GRH + cond2-still-open labels;
md updates per standing rules; nothing committed/pushed/
submitted without Jason approval.

## 7. Unknowns register (none may be guessed at run time)

1. Prec-15 Sage cost and guard-row basis drift (§2.1, §3).
2. Whether exporter computes prec 10/15 in one process or two
   invocations (either acceptable if caps + stability assert
   unchanged; record which).
3. `gate_disks` id spelling (exporter's choice, tied to (2,0)).
4. Cond2 halving outcome/cost — separate runbook, not priced
   here; C13 GP calibration EXIT:124 stands unextended.

## Friction footer

- Slowed by: three naming collisions on one curve — old
  `guard=8` (internal digits) vs contract `guard_prec` (rerun
  precision); old `log_scaling_exponents=[-2]` (min valuation)
  vs contract `s≥0` (its negation, already satisfied in
  value); `A_full` vs `A_hol` gate screen (21 vs 12 pass rows,
  exporter selects on the wrong one and is saved by luck).
  Contract §7's generic non-conformance list also mismatches
  actual C13 (`[-1]`/2g+1 vs `[-2]`/24), and its §5 verifier
  FAIL was superseded by status_2217 — every inherited number
  had to be checked against the artifact itself.
- Guessed: prec/guard_prec = 10/15 and caps 600/900/1500s are
  this plan's pre-registration from the single 82.74s
  precedent, not measured prec-15 data; basis-drift behaviour
  at guard precision is explicitly UNKNOWN (§7.1), gated by a
  STOP assert rather than assumed away.
- Rule that would help: exporter RESULT lines and JSON should
  carry `schema=` + gate functional name (`A_hol(2) mod 3`)
  from birth, and contract §7-style audit prose should quote
  per-curve actuals (exponent, row length) instead of a
  family-wide approximation the next agent must re-derive.
