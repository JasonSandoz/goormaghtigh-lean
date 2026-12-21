# t15 C1 audit — exact (structural desk audit, Option C)

Date: 2026-12-21. Scope: this file only. No Lean/git/heavy CAS
run by author; nothing committed/pushed/submitted. **No driver
patch and no run is authorised by this sheet.** Authorisation
chain: Jason 2026-12-21 "Defaults go" = B+C (worst-reps diag +
this C1 audit), N ceiling 6200 set by main on Jason's "Your
choice"; cap1800 frozen, no in-slot extension. B (reps 16,32
subset diag, export discarded) is unaffected by this verdict —
16 and 32 are singleton v₂ classes.

Labels with every t15 number: **GRH-conditional**
(certifyMode=0/certifyResult=0, certify unattempted), cond1=1 at
s=kerDim=5, kerSigmaDim=0, isoUsed=0, kerDimUpper=5, slack=7,
Stage-1/halving diag, not true-Ann; e=29, g=14, T=68, Branch A
reps 4,8,12,16,20,24,28,32 (y≡0 mod 4). EXIT:4 at N=3460 is
precision exhaustion, **never a cond2 failure**; no t15 cond2
claim exists, Lmax ≥ 4024 censored.

## Verdict

**UNSOUND as standalone proof-carrying dedup. SOUND-WITH-VERIFY
only in split-tree / per-class-N form — which is structural
diag option O1, not C1 dedup — and that form needs its own
Jason/main decision before any patch.**

C1 as proposed (`drafts/t15_exit4_fork.md` §3.1,
`drafts/t15_b_launch_exact.md` §5): compute one rep per v₂ class
{4,8,16,32}, skip {12,20,24,28}, claim the skipped reps' Y /
constancy by class identity. That claim is exactly a subclaim
of the mod-4 constancy the tree exists to verify
(`run_tree`: `constancy = all(Y_per == Y_per[0])`,
`stoll_halving_v7.py:3125`; export `constancy_at_mod` only when
constancy holds over reps actually run, :3353/:3602). Assuming
within-class Y identity to avoid computing it is circular for a
cond2 constancy claim. No theorem forcing it was found in the
record (below), and the companion loss identity is falsified
on landed curves. For diag/pricing only (claims nothing, export
discarded — same quarantine as B), dedup is harmless and may
price wall; it may not carry a RESULT.

## 1. Evidence inventory (desk parse of landed logs, 2026-12-21)

Within-class comparison grouped by (stage, depth, path, coset),
reps by v₂ class {4,12,20,28}/{8,24}/{16}/{32}:

| log | NODEs | vec within-class divergences | loss within-class divergences |
|---|---|---|---|
| t11 diag v7 N4200 | 280 | 0 / 10 vec-groups | d1 half rep8/24: 623 vs 627 (+4), propagating to d2 pairing 662 vs 666 |
| t12 diag v7 retry3 N5700 EXIT:0 | 280 | 0 / 10 | d1 Q+D0 v₂=2 reps: 36/42/54 (spread 18); d2 Q+D0 rep8/24: 481 vs 491 (+10) |
| t14 diag v7 retry1 N2800 EXIT:0 | 280 | 0 / 10 | d1 half rep8/24: 578 vs 580 (+2), d2 pairing +2 |
| t15 diag v7 retry1 N3460 EXIT:4 | 101 (censored) | 0 / 4 | 0 — exact to the bit through d1 (`t15_structural_diag.md` §1) |

Reading:

- **Pairing-vector identity within class holds on every
  measured node of every curve checked**, including where loss
  diverges. Tree shape/termination likewise (v₂=2 terminal d1,
  v₂=3 d2, v₂=4 d3, v₂=5 d4; `halving_conditioning_survey.md`
  §1). This is strong empirical structure, not noise.
- **Loss identity is false in general.** t15's exactness
  through d1 is the exception so far, not the rule; t11-v6
  623/627 was not a v6 artefact — v7 reproduces it, and t12/t14
  diverge too. Any C1 text saying "identical losses" is wrong
  and must not be quoted. (Fork/decision sheets' "identical
  losses and pairing vectors" needs this correction wherever
  folded.)
- Loss divergence is nevertheless **harmless for the trust
  floor at t15 scale**: binding reps 32/16 are singleton
  classes, computed either way; skipped classes' losses
  (v₂=2 d1 input 79 terminal; v₂=3 d1 half 1031, tail by t11
  analogy ~+80) sit thousands of bits under any budget that
  prices rep32 (≥5932 at N=6000). Observed divergence ≤18 bits
  cannot trip T=68 there. This is a margin argument, not a
  bound — state it as such; it does not rescue Y transfer.

## 2. Theorem or accident?

**No forcing invariant is in the record; identity is empirical
to measured depth.** Representatives are genuinely different
points: `representative_point` builds i(P_y)=[Y−y, W_y],
W_y=√g_t(y) in Z₂ (`stoll_halving_v7.py:1174`); reps 4/12/20/28
are distinct subdisks (y/4 odd, distinct mod 8), not one disk.
Root vec(Q)=σ(D0), vec(Q+D0)=0 for every rep is consistent with
the μ-restriction picture (v=2 gain exact on y≡0 mod 4), and
v₂(rep) plausibly determines the conditioning/valuation pattern
of the half chain (affine v₂ slopes, weight-2 homogeneity,
structural diag §§1–2) — that explains loss *slopes* and tree
shape. It does not prove pairing vectors at depth ≥1 are
class-determined: those are square classes of μ(half) in
K₂*/squares, and no sheet derives them from v₂(rep) alone.
Until such a derivation exists, class identity of Y is part of
what constancy computation checks, per rep. Empirical-only ⇒
per §5 checklist rule, dedup cannot carry cond2 constancy
without independent per-rep verification.

## 3. What must transfer, itemised

| item | status |
|---|---|
| Per-rep Y value | **Not proved identical; empirical only.** Assuming it = assuming constancy subclaim. Blocker. |
| Pairing vectors per node | Same status as Y (Y is built from them). |
| Depth / termination | Empirical, shape-stable across t5–t15; if Y verified per rep, termination is read off, not transferred. |
| Loss / Lmax contribution | Identity falsified (§1); transfer unnecessary — skipped classes are non-binding by margin argument, Lmax is rep32's (singleton). |
| Stability (N, N+10) agreement | Cannot transfer: stability is per-rep empirical assert that lift ambiguity doesn't move square class. Skipped rep at global N has no stability tree. In verify form, stability runs at per-class N/N+10. |

## 4. Per-rep verification design (the sound form)

There is no cheap check of a skipped rep's Y short of computing
its (shallow) tree: Y is defined by the pairing vectors along
the halving path, and the halves are the expensive objects.
The saving is that skipped reps are shallow and low-loss, so
verify them at **per-class precision** (structural diag O1
allocation, judgement Ns to be priced from B's Lmax + own-class
losses): v₂=2 reps {12,20,28} at N≈160 (terminal d1, measured
loss 79), v₂=3 rep {24} at N≈1200 (d1 half 1031 + tail),
each with N+10 stability tree. Two implementation forms:

- **Split-tree (no driver patch):** main-held subset runs
  {4,8,16,32} at prod N and {12,20,24,28} at per-class N,
  separately capped; constancy assembled across exports from
  `Y_per_representative`, never from either subset's
  `constancy_at_mod` label (both subsets wear an unearned
  mod-4 label alone — B's quarantine applies verbatim).
  Needs: assembly/verifier step that checks all 8 Y_per equal
  and records reps_run per export; RESULT `reps_run=[…]`
  field still owed by driver (fork friction footer).
- **Driver patch (O1 proper):** per-rep N in one run; audit
  every `ctx.N` consumer first (structural diag test T4 —
  prediction: tree math separable, export/constancy/calib
  labelling not). New pins + self-test + toy/calib rerun,
  t15+ only, never retro-applied. Further Jason/main decision.

Wall accounting, honest: NODE share skipped is 102/280 = 36%
on completed t11/t12/t14 trees (unique-class 178/280), but
skipped NODEs are the shallow cheap ones and deep nodes cost
more per NODE (B's reps 16+32 are 41% of NODEs priced at
40–60% of wall). **36% is a NODE upper bound, not a measured
wall saving**; no per-node timing exists in logs to measure
it. Verify-form adds back the per-class-N trees (small N,
shallow — judgement ≪ the skipped global-N cost). Net saving
is real but unmeasured; quote it only as ≤36% NODEs until a
timed split run prices it. Do not promise cap1800 fit from C1
arithmetic alone.

## 5. Interaction with B

- **B EXIT:0** (Lmax measured ≤6132): prod priced
  Np=ceil10(68+Lmax+15); full 8-rep tree at Np is the cap
  problem C1 was meant to solve. Sound route is split-tree /
  O1 verify form above, priced with Lmax in hand — a new
  Jason/main decision (patch vs split, cap), not auto-queued.
- **B EXIT:4/124** (Lmax >6132 censored, slope-scaled
  transfer): C1 saves wall, not loss; dedup question is moot
  until structural loss work (addition-first, structural diag
  verdict 2 / O2–O3) or a cap-raise decision. Audit verdict
  stands either way; do not spend patch effort before B returns.

## 6. Exact next decision this prices

After B returns: (i) split-tree verify form (no patch, assembly
step + label quarantine) vs (ii) O1 driver patch (per-rep N,
new pins, toy/calib) vs (iii) cap raise 2700–3600 full tree —
priced from measured Lmax, not from the 36% NODE figure.
Pure C1 dedup carrying constancy is **closed: unsound**, do
not re-propose without a class-identity theorem.

## Friction footer

- Slowed by: fork/decision sheets assert "identical losses"
  within class; landed t11/t12/t14 logs falsify it (≤18 bits),
  so the audit had to re-parse four logs node-by-node instead
  of trusting the sheets. Vec identity, the load-bearing half,
  is nowhere tabulated per curve.
- Guessed: per-class verify Ns (≈160/≈1200) inherited from
  structural diag O1 judgement; wall saving unmeasured (NODE
  bound only); margin argument for skipped-class trust floor
  is empirical divergence ≤18 bits, not a proved bound.
- Rule that would help: halving logs/exports record per-rep
  Y and `reps_run=[…]` in RESULT, and diag sheets tabulate
  within-class vec/loss divergence counts per curve — class
  identity claims then cite a table, not an adjective; and
  "identical" without a named quantity (vec? loss? Y?) is
  banned in queue/fork sheets.
