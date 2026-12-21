# t15 C1 split-tree design — exact (swarm76 5/10)

Date: 2026-12-21. Design only: no Lean/git/heavy CAS run, nothing
committed/pushed/submitted, **no run or patch authorised by this
sheet**. Source: `drafts/t15_c1_audit_exact.md` (verdict: C1 dedup
UNSOUND standalone; SOUND-WITH-VERIFY only as split-tree /
per-class-N, needing its own Jason/main decision), with
`drafts/t15_b_launch_exact.md` (B terms) and
`drafts/t15_structural_diag.md` §3 O1 (per-class Ns) as inputs.
Driver facts checked desk-only in `drafts/stoll_halving_v7.py`
(export header / `Y_per_representative` / RESULT line).

Labels with every t15 number: **GRH-conditional**
(certifyMode=0/certifyResult=0, certify unattempted), cond1=1 at
s=kerDim=5, kerSigmaDim=0, isoUsed=0, kerDimUpper=5, slack=7,
Stage-1/halving diag, not true-Ann; e=29, g=14, T=68, Branch A
reps 4,8,12,16,20,24,28,32 (y≡0 mod 4). EXIT:4 is precision
exhaustion, never a cond2 failure; no t15 cond2 claim exists.

## 0. Summary

Split-tree = run **every** rep, in two subset legs at different
single-N precisions, and assemble constancy across the two exports
from `Y_per_representative`. No rep's Y, pairing vectors, depth, or
stability is transferred from its v₂ class — that transfer is the
circular step the audit killed. The saving is only that the four
shallow reps {12,20,24,28} never run at prod precision. This needs
no driver patch; it does need (a) a new Jason/main decision after B
returns, (b) an assembly verifier (§4) that does not exist yet, and
(c) the N-ceiling clarification in §6. Pure C1 dedup carrying
constancy stays **closed: unsound** (audit §6).

## 1. Inputs from the audit (not re-derived)

- Pairing-vector identity within v₂ class is empirical on every
  measured node (t11/t12/t14/t15-censored); **loss identity is
  falsified** (divergences ≤18 bits on t11/t12/t14). Neither may be
  assumed: Y identity within class is a subclaim of the mod-4
  constancy being verified, and no forcing theorem is in the record.
- Skipped-under-C1 classes are non-binding by a margin argument
  (v₂=2 d1 loss 79 terminal; v₂=3 d1 half 1031 + tail), thousands of
  bits under any budget pricing rep32. Margin argument, not a bound;
  it prices N, it does not transfer Y.
- Wall saving is unmeasured: ≤36% of NODEs (102/280) are the shallow
  cheap ones. Do not promise cap fit from C1 arithmetic (audit §4).

## 2. Split-tree design (exact, audit-faithful two-leg form)

Two main-held subset runs of the unpatched driver, serial heavy
lane, separately capped (cap values are part of the §6 decision,
not set here; B's cap1800 was frozen for B only):

| leg | reps (`--disk-reps`) | N pair | calib y0 (= reps[0]) |
|---|---|---|---|
| H (prod) | 4,8,16,32 | Np / Np+10 (§3) | 4 (exercised in full-tree runs) |
| L (verify) | 12,20,24,28 | 1200 / 1210 (§3) | 12 (**unexercised** — new calib point, cf. B's y0=16) |

Common terms, both legs: `--t 15 --disk-mod 4 --disk-residue 0
--guard 10 --depth-cap 40 --branch A --sqrt-sign 1 --d0-a 0,1
--d0-b 1`, same Selmer JSON, driver/helper pins re-verified at
launch (drift = stop + reprice, as in B sheet gate 4), mem gate and
no-overwrite naming as in B sheet gates 3/8, toy + calib steps
before each leg's tree, no `--force`, no `--allow-partition-union`.
Export filenames must encode leg + reps + N (e.g.
`..._splith_reps4_8_16_32_v7_n<Np>_export.json`,
`..._splitl_reps12_20_24_28_v7_n1200_export.json`) — never a name
that reads as a full-disk export.

Soundness invariant, per leg and assembled:

1. Every one of the 8 reps is computed by exactly one leg, at a
   precision whose budget covers T + that rep's own measured/
   priced loss + margin (§3), with its own N/N+10 stability tree.
2. Constancy is asserted **only** by the assembly verifier (§4)
   over all 8 exported `Y_per_representative` values. Neither leg's
   `constancy=mod4` RESULT token nor its header `constancy_at_mod`
   is evidence: the driver computes constancy over reps run and
   labels it mod-4 regardless (audit §4; B quarantine applies
   verbatim to both legs until assembly passes).
3. cond2 is recomputed by the assembly verifier from the common Y
   and the (identical-across-legs) sigma section — never copied
   from either leg's `cond2` token.

Termination/coverage: coverage is the partition check (§4 V2), not
class identity. Depth/termination per rep is read off its own leg's
tree; a rep hitting depth-cap or EXIT:4/124 in either leg voids the
assembly (reprice that leg; never borrow the classmate's depth).

**Variant not adopted here:** a four-leg true per-class split
({4,12,20,28}@170, {8,24}@1200, {16}@N16, {32}@Np) would also avoid
running reps 4/8 at prod N and rep16 above its own N16, at the cost
of two further unexercised calib points (y0=8, y0=32; y0=16 is
exercised by B) and four subset labels to quarantine instead of two.
It is sound for the same reason (every rep computed), but it is not
the audit's §4 form; adopting it is part of the §6 decision, not a
silent upgrade. Likewise splitting leg L into {12,20,28}@170 +
{24}@1200 saves ~1030 bits on three terminal reps and buys a
y0=24 calib point — not worth it; leg L runs at the max class N.

## 3. Per-class N accounting

Convention (same as prod pricing in B sheet §4): a rep/class with
max loss L is priced N = ceil10(T + L + 15), T=68, i.e.
ceil10(L + 83), run as the stability pair N/N+10 (`--guard 10`).

| v₂ class | reps | loss basis | priced N (own class) | N actually run (two-leg) |
|---|---|---|---|---|
| 2 | 4,12,20,28 | 79 measured, terminal d1 | ceil10(162) = **170** | rep4 at Np (leg H); 12,20,28 at 1200 (leg L, over-provisioned 1030 bits, harmless) |
| 3 | 8,24 | 1031 measured d1 half + ~80 d2 tail (t11 rep8 analogy) = ~1111 | ceil10(1194) = **1200** | rep8 at Np (leg H); rep24 at 1200 (leg L, binding for leg L) |
| 4 | 16 | not yet measured at t15; structural judgement N~3700–4200 | ceil10(L16 + 83) once B measures L16 | Np (leg H) |
| 5 | 32 | binding; Lmax censored ≥4024, analogue 5040–5829, slope-scaled ~7000–7500 | **Np = ceil10(Lmax + 83)** once B measures Lmax | Np (leg H) |

Notes:

- Audit/structural sheets quote v₂=2 as "N≈160" and v₂=3 as
  "N≈1200" (judgement). Under the uniform +15-margin convention
  above, v₂=2 prices to 170, v₂=3 to exactly 1200. The 160 figure
  must not be quoted as exact; in the two-leg form it is moot
  (leg L = 1200), and in any variant leg the 170 figure governs
  unless main reprices the margin on the record.
- The v₂=3 tail (~80) is an analogy, not a measurement: if rep24
  (or rep8's leg-H tree, which measures the class at prod N)
  shows loss >1117 (= 1200 − 83), leg L is under-priced and must
  be repriced before any assembly claim. Leg H running rep8 at Np
  is what makes this checkable from landed data rather than assumed.
- Lmax for Np must be extracted **per rep** from B (rep32's own
  max, not the pooled 16/32 max): pooled pricing is conservative
  but conflates L16 into Np and into the §6 ceiling question.
- Np is undefined until B returns EXIT:0. On B EXIT:4/124 there is
  no Np and this design does not launch (§5).

## 4. Verifier obligations (assembly verifier — to be built, desk-only)

Fail-closed: any obligation failing = no constancy/cond2 claim,
report which leg/rep failed; never fall back to a leg's own labels.
The verifier is a new desk script (no driver patch); its output is
an assembly certificate referencing both export hashes — **not** a
merged fake single-N export. Whether downstream (existing
Q-verifier / Lean bridge) can consume an assembly certificate, or
needs a schema change, must be settled before launch, not after.

- **V1 Provenance identity:** both exports agree on t=15, branch A,
  disk y≡0 mod 4, sqrt_sign, `code_hash`, `selmer_json_sha256`,
  sigma section (s=5, kerSigmaDim=0, sigmaMatrix, sigmaD0),
  trust_floor_T=68, depth_cap; GRH/isoUsed labels carried through
  un-upgraded (GRH-conditional, isoUsed=0). Any mismatch = stop.
- **V2 Partition:** header `representatives` of the two legs are
  exactly {4,8,16,32} and {12,20,24,28} (order as run), union =
  full 8 reps, intersection empty. This field, not the RESULT
  line, is the reps_run record (driver RESULT still owes a
  `reps_run=[…]` field — audit §4; until then the assembly
  certificate records reps per leg from the headers + log
  preflights, cross-checked against each other).
- **V3 Per-leg acceptance:** each leg EXIT:0, RESULT `stable=1
  calib=1`, header `N_pair` = [Np, Np+10] resp. [1200, 1210],
  acceptance `N_stability` and `calibration_pass` true, calib y0 =
  4 resp. 12 in the calib logs. `constancy_at_mod`/`cond2` tokens
  in either leg are explicitly ignored as evidence (recorded in
  the certificate as subset-scoped labels, quarantined).
- **V4 Constancy assembly:** `Y_per_representative` present in both
  exports, lengths 4 and 4, aligned with `representatives` order;
  all 8 Y values exactly equal as exported (sorted bit-vector
  lists). This equality, over computed reps only, is the mod-4
  constancy claim. Y16≠Y32-style disagreement anywhere =
  stop-and-report, never `--allow-partition-union` retroactively.
- **V5 Stability scope:** per-rep stability is claimed only to the
  extent each leg's `stable=1`/`N_stability` covers its own reps at
  its own N pair. The certificate states the two N pairs
  separately; it must not state a single "stable at Np" for reps
  12,20,24,28, nor "stable at 1200" for leg H reps.
- **V6 cond2 recomputation:** recompute cond2/excluded from the
  common Y and sigma section (driver's `cond2_evaluate` semantics:
  excluded = Y elements in colspace(sigmaMatrix) \ {0, sigmaD0});
  require excluded empty and agreement with both legs' exported
  `excluded` lists. The assembled cond2 claim inherits every label:
  GRH-conditional, Stage-1/halving, not true-Ann.
- **V7 Loss audit:** from each leg's log, per-rep max `loss_from_N`
  ≤ N_leg − 68 (budget) with the +15 margin intact for the binding
  rep of each leg (rep32 in H, rep24 in L); record per-rep losses
  and terminal depths in the certificate. A leg that completed
  only by eating the margin is repriced, not assembled.
- **V8 Artefact hygiene:** certificate records both export paths +
  sha256, both log paths, pins, caps, wall/RSS per leg; exports
  keep their leg-scoped names; STATUS folding quotes constancy/
  cond2 only with "split-tree legs H/L assembled, GRH-conditional"
  in the same sentence until downstream consumption is settled.

## 5. What B (cap1800, worst-reps 16/32, export discarded) can / cannot feed

B terms (B sheet): reps 16,32 at N=6200/6210, cap1800 frozen,
diag-only, export discarded, no constancy/cond2 claim, no verifier.

**Can feed:**

- On EXIT:0: measured L16 and L32 separately (per-rep extraction,
  §3), hence Np = ceil10(L32 + 83) and the four-leg variant's
  N16 = ceil10(L16 + 83); terminal depths for reps 16/32;
  Y16 = Y32 and N/N+10 stability **on those two reps at 6200** as
  a consistency signal; wall/RSS anchor for reps 16+32 at ceiling N
  (leg H wall will exceed B's at equal N — it adds reps 4,8 — and
  Np < 6200 scaling is judgement, so B prices leg H only as an
  anchor, not a bound); calib y0=16 exercised (needed only by the
  four-leg variant); discriminator between the absolute-increment
  (Lmax 5040–5829) and slope-scaled (~7000–7500) transfers.
- On EXIT:4: censored lower bound Lmax > 6132 and falsification of
  the absolute-increment transfer. On EXIT:124: wall-censored
  partial NODE/depth data. Both are decision inputs, not design
  inputs: split-tree saves wall, not loss — rep32 still needs
  N > ceiling, so this design is moot until structural loss work
  or a ceiling/cap decision (audit §5). Do not spend assembly-
  verifier effort before B returns EXIT:0.

**Cannot feed:**

- B's export cannot serve as leg H (or any leg): reps 4,8 missing,
  export discarded under quarantine, `constancy=mod4`/`cond2`
  tokens unearned at subset scope, N=6200 ≠ Np in general, no
  verifier step by design. Even a perfect B result must be re-run
  inside leg H for the assembly; B is pricing data, never a
  proof-carrying artefact.
- No Y/depth/stability for reps 4,8,12,20,24,28; no per-class N
  for v₂=2/3 (those come from the earlier full-tree diag losses,
  §3); no full-disk constancy, cond2, Lmax_full, GRH removal, or
  true-Ann claim (B sheet §4, verbatim).
- No leg-L wall price (reps 12,20,24,28 at 1200 never run as a
  subset; judgement ≪ leg H, unmeasured) and no exact leg-H wall
  (see anchor caveat above). Cap fit for either leg is therefore
  a priced judgement at decision time, not a B-derived fact.

## 6. N-ceiling question for Jason (wording only — no ceiling invented here)

Recorded state: the 6200 ceiling was set by main under Jason's
"Your choice" for B (cap1800 frozen, B sheet header); EXIT:4 at
6200 authorises no higher-N rerun. What is **not** recorded is how
that ceiling binds split-tree prod pricing. Note the arithmetic
edge: Np = ceil10(Lmax + 83) exceeds 6200 iff Lmax ≥ 6118, while B
EXIT:0 only requires Lmax ≤ 6132 — so B can succeed and still price
Np ∈ {6210, 6220}, above the ceiling, with the +15 margin being
exactly what crosses it. Suggested wording, to send once B returns
(with Lmax/Np filled in from B, placeholders below):

> t15 split-tree ceiling check. B measured Lmax=[Lmax] (reps 16/32,
> GRH-conditional), so prod pricing Np=ceil10(68+Lmax+15)=[Np].
> The 6200 ceiling was set for B; does it bind split-tree leg H?
> (A) Yes, hard: leg H runs at min(Np, 6200)/+10, accepting margin
> [6200−68−Lmax] bits instead of 15 — or doesn't launch if you
> want the full margin. (B) No: ceiling was B-only; leg H runs at
> formula Np/[Np+10], leg L at 1200/1210, each leg separately
> capped at [cap you set]. (C) Neither yet: hold split-tree for
> the O1 driver patch / cap-raise comparison first.
> No leg launches on defaults; pure C1 dedup stays closed unsound.

If B returns EXIT:4/124 instead, the question is different and
must not be conflated with the above: Lmax > 6132 censored at the
6200 ceiling — structural loss work, ceiling/cap raise, or backup
route is a fresh decision with that number in hand (B sheet §4);
split-tree does not change rep32's loss and is not an answer to
EXIT:4.

## 7. Open risks / unknowns

- Calib y0=12 unexercised (leg L); failure stops that leg pre-tree
  and needs its own sheet — no in-slot `--disk-reps` improvisation
  (same rule as B's y0=16).
- Assembly-certificate consumption downstream (Q-verifier / Lean
  bridge) unsettled — §4 preamble. If a merged single export is
  required, that is a schema/verifier change needing its own
  decision; do not fake a single N or a full-disk header.
- v₂=3 tail analogy (~80) and leg walls unmeasured; §3 V7 checks
  catch under-pricing only after a leg runs.
- Driver RESULT `reps_run=[…]` field still owed; V2 works around
  it via headers + preflights, but the workaround must be stated
  wherever the assembly is quoted.

## Friction footer

- Slowed by: three sheets quote per-class N three ways (audit
  ≈160/≈1200 judgement, structural O1 ranges, B-sheet prod formula
  ceil10(68+Lmax+15)); reconciling them into one convention (§3)
  took longer than the design itself, and the 160-vs-170 gap is
  exactly the kind of silent margin difference that later reads as
  a pricing error.
- Guessed: leg-L wall (unmeasured, judgement ≪ leg H); v₂=3 tail
  ~80 inherited by analogy; downstream consumption of an assembly
  certificate assumed possible pending check; four-leg variant
  calib risk at y0=8/32 unpriced.
- Rule that would help: every pricing sheet states N as
  ceil10(T + L + margin) with L's source (measured/analogy/
  censored) named per class, and subset-run sheets state calib y0
  and reps_run in the header — then split/assembly designs cite
  arithmetic, not adjectives.
