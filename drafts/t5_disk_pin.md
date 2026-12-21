# t5 disk pin — X = {y ≡ 0 mod 4}, reps 4,8,…,32 (derived, not inherited)

Date: 2026-12-20 (H2 swarm14 7/10). Disjoint scope: this file only.
No Lean, no git, no heavy CAS by author; nothing
committed/pushed/submitted. This discharges the disk gate in
`drafts/t5_halving_queue.md` §2 / `plan.md` ("disk is not pinned …
needs main-agent confirmation/derivation recorded before the slot")
by derivation from the consumer slice. It claims no cond2 result:
t5 halving is still unrun, s=2, exclusion set 2^2−2 = 2.

## 0. The pin

```
X_t5  = { P ∈ C_5(Q_2) : y(P) ≡ 0 (mod 4) }
reps  = 4, 8, 12, 16, 20, 24, 28, 32
config: --disk-mod 4 --disk-residue 0 --disk-reps 4,8,12,16,20,24,28,32
        --branch zone3 --sqrt-sign 1 --d0-a 0,1 --d0-b 1
```

This is exactly the config already written in
`t5_halving_queue.md` §4 — **no queue command changes**; only the
log-header gate line in §4 below is added. `--branch zone3` matches
the Selmer JSON's branch label (`t5_selmer_fast_v3.json`:
`t=5, branch=zone3`); do not relabel A or B (see §1).

## 1. Derivation from branch/zone — t5 is small-t, neither A nor B

- t5 is **not Branch A**: `curve_A` is `y % 12 = 0, 6 ≤ t ≤ 22`
  (OBLIGATIONS row 19). t5 is **not Branch B**: B is
  `t ∈ {7,13,19}`, `y ≡ 20 (mod 36)`, disk `y ≡ 4 (mod 8)`
  (`branchB_cond2_summary.md`, `stoll_cond2_c7_design.md` §2).
  "zone3" is the small-t label with a known name collision
  (`zone3_t4_t5_pipeline.md` header: "small-t curves C4/C5, not
  Zone 3").
- The consumer slice for t5 in the H2 assembly is
  `BridgeInputs.closed_small_t : 2000 < s.y → 4 ∣ s.y → s.t ≤ 5 →
  False` (`h2_spectral_bridge_full.lean:3064-3065`, OBLIGATIONS
  row 16). Assembly dispatch reaches it exactly on `y > 2000`,
  `4 ∣ y` (`h2_spectral_bridge_full.lean:3294-3297`: `y % 4 = 2`
  goes to `closed_mod4`, `y ≤ 2000` to the closed_small assembly).
  There is **no mod-3 and no mod-8 condition** on this slice.
- 2-adic closure: `{y ∈ Z : 4 ∣ y, y > 2000}` closes to `4Z_2`
  (⊆ is clear; conversely any `4a ∈ 4Z_2` is approximated mod
  `2^k` by integers `≡ 4a (mod 2^k)` chosen `> 2000`). The
  `y > 2000` condition is archimedean and has no 2-adic content.
  Hence the endgame disk Stoll cond2 must cover for this consumer
  is **exactly** `X_t5 = {y ≡ 0 (mod 4)}` — not a superset guess.
- Coincidence, stated to prevent mis-citation: Branch A's slice
  `y ≡ 0 (mod 12)` has the same 2-adic closure `y ≡ 0 (mod 4)`
  (`branchA_cond2_rollout.md` §2), because its mod-3 part also has
  no 2-adic content. t5's disk is therefore *equal* to X_A as a
  set, but it is derived here from `closed_small_t`, not inherited
  from Branch A; cite this file / row 16, not the Branch A sheet,
  in t5 log headers. The t6/t8 exports
  (`stoll_q_t{6,8}_export.json`: `disk_congruence "y == 0 (mod 4)"`,
  same 8 reps, `constancy_at_mod=4`) are precedent that the driver
  config is well-formed, not the justification for t5.
- **Scope limit (load-bearing).** This pin covers the
  `closed_small_t` slice only. It does **not** cover the all-y
  hypothesis `h_zone3_t5 : ∀ x y, 2 ≤ y → … → False`
  (`h2_zones1_to_4_master.lean:122`, OBLIGATIONS row 59): a
  cond2 PASS on X_t5 says nothing about `y ≢ 0 (mod 4)` points.
  In the assembly those y are dispatched elsewhere (above), so
  the slice is sufficient there; anyone wanting an all-y
  Stoll-only closure owes additional disks and must not quote a
  t5 PASS on this pin for it. Cond2 PASS alone closes no curve
  regardless (theory-bridge fields, Coleman assembly, second
  kernel vector still UNIDENTIFIED, Lean instantiation remain).

## 2. Why the 8 reps are valid (and B reps would not be)

1. **Coverage of both mod-8 subclasses.** X_t5 splits as
   `y ≡ 4 (mod 8)` ∪ `y ≡ 0 (mod 8)`. Reps split 4+4:
   `{4,12,20,28}` (the Branch B subdisk) and `{8,16,24,32}`.
   Running only B reps `4,12,20,28` would leave the entire
   `y ≡ 0 (mod 8)` half of the t5 slice unexamined — that config
   is invalid for t5, not merely unpriced.
2. **Each rep is an actual Q_2 point of X_t5.** Every rep is even
   and `≡ 0 (mod 4)`, nonzero (known point `y=0`/D0 avoided), and
   the model RHS `g_5(y) = 1 + 4(y + … + y^9)` satisfies
   `g_5(y) ≡ 1 (mod 8)` for even y, so a Hensel sqrt in Z_2 exists
   (`stoll_bypass_design.md` §4 step 1; `--sqrt-sign 1` pins the
   branch). Reps are points in the disk, not formal placeholders.
3. **Monotonicity — superset PASS implies slice PASS.** Cond2 is
   `q(i(X)+Γ) ∩ im σ ⊆ π_2(Γ)`, Γ = ⟨D0⟩. If `X' ⊆ X` then
   `q(i(X')+Γ) ⊆ q(i(X)+Γ)`, so exclusion proved on X holds on
   any sub-slice X'. Consequences: (a) even if a narrower t5
   slice is pinned later (mod-8 subclass, mod-12, …), a PASS on
   this pin remains valid for it — only the N pricing was
   conservative; (b) conversely no narrower-disk PASS (e.g. B
   reps) can be promoted to X_t5. This is the precise sense in
   which the queue sheet's "conservative superset config" is
   valid; §1 shows it is in fact exact for the actual consumer.
4. **Reps do not by themselves prove constancy.** Identifying the
   computed Y with `q(i(X_t5)+Γ)` rests on the finite constancy
   check (Y identical across all 8 reps ⇒ `constancy=mod4`) plus
   the labelled S1b / Cor 3.2 justification, exactly as at t6/t8
   (`cond2_halving_code_plan.md`, driver CONSTANCY-SUBDIVISION
   gate: driver refuses a PASS export if Y differs across reps
   unless `--allow-partition-union`). Outcome rules, unchanged
   from queue §2: identical ⇒ `constancy=mod4`; split exactly by
   mod-8 class ⇒ stop, partition-union `Y = Y_{4 mod 8} ∪
   Y_{0 mod 8}` only as a recorded main-agent decision (still
   valid by monotonicity, partition exported); split finer ⇒
   stop, subdivide, reprice. Never export truncated Y.
5. **Level-0 sanity, t5 numbers.** μ_2 is constant on X_t5 with
   `μ_2(i(P)) = σ(d0)`: the valuation computation
   (`stoll_bypass_design.md` §2, `selmer_mu_restriction.md` §0.3)
   is all-t; at t=5, e = 2t−1 = 9, `(y−θ)/(−θ) = 1 − yz` with
   `v(yz) ≥ 2e+2 = 20 > 18 = 2e` for `y ≡ 0 (mod 4)`, so the
   ratio is a square in K_2. This is what calibration checks
   (vec(i(P_4)) = σ(d0), vec(i(P_4)+D0) = 0). It does **not**
   prove q-constancy — q sees iterated halves, not just μ_2 —
   so item 4's check is still owed by the run.

## 3. Exact gate before the t5 halving queue commands

Gate **G-T5-DISK** — all items must hold before Slot T of
`t5_halving_queue.md` §4 is started; any failure = do not take
the slot, record why:

1. Main agent records this pin in the header of **every** t5 log
   (toy, calib, diag, prod), verbatim line:
   `DISK-PIN drafts/t5_disk_pin.md X={y==0 mod4} reps=4,8,12,16,20,24,28,32 scope=closed_small_t slice (y>2000,4|y) only, not all-y h_zone3_t5`
   (add via the existing `{ echo …; sha256sum …; } > log` header
   blocks; commands otherwise unchanged).
2. Config in every command matches §0 exactly:
   `--disk-mod 4 --disk-residue 0 --disk-reps 4,8,12,16,20,24,28,32
   --branch zone3 --sqrt-sign 1 --d0-a 0,1 --d0-b 1`.
   Branch B reps (`4,12,20,28`, mod 8) or a `--branch A/B` label
   = abort: wrong disk/label for this curve (§§1–2).
3. No narrower-disk claim is attached to the run: N pricing stays
   the queue sheet's diag N=460 / prod `ceil_10(Lmax+28+15)`
   (priced for the rep-32 chain this pin includes). A narrower
   disk would reprice N down sharply, but none is pinned — do
   not shrink reps or N on this pin.
4. Input state re-verified at run time (queue §0/§5): v3 JSON
   sha256 pinned in header, preflight `t=5 s=2 kerDim=2
   kerSigmaDim=0 rankSigma=2 sigmaD0_nonzero=1`; s=1 = stale JSON,
   stop. One heavy CAS at a time; t8 prod slot discipline per
   queue §3 unchanged.
5. Constancy outcome handled per §2 item 4; claim wording per
   queue §5 (labels in the same sentence, `GRH=unknown` driver
   tag quoted exactly, unconditionality cited from v3
   certify/verifier pair, diag never quoted as prod).

With G-T5-DISK recorded, the queue sheet's §2 gate ("main agent
confirms this disk pinning (or records the derivation…) in the
log header before Slot H") is satisfied by derivation, and
`plan.md`'s "disk is not pinned" blocker is discharged for the
`closed_small_t` consumer. Fold-in owed to main agent on
integration: plan/STATUS disk-not-pinned lines updated to cite
this file; queue §2 superset-assumption wording superseded by
§1 exactness (commands unchanged).

## Friction footer

- Slowed by: t5's consumer slice lives in a Lean bridge field
  (`closed_small_t`) and OBLIGATIONS row 16, while every cond2
  doc discusses disks per Branch A/B — the derivation is two
  greps once you look at the consumer, but nothing in the cond2
  sheets points there; "zone3" naming collision further hid that
  t5 belongs to neither branch.
- Guessed: nothing about the disk (exact from the slice); the
  remaining empirical unknown is q-constancy at mod 4 for t5,
  which t6/t8 measured but t5 has not — gated in §2 item 4, not
  assumed.
- Rule that would help: every halving queue sheet names its
  consumer slice (bridge field / OBLIGATIONS row) and derives
  the disk as that slice's 2-adic closure in the sheet itself —
  branch labels (A/B/zone3) are not disk justifications, and
  small-t curves fall between branch sheets by construction.
