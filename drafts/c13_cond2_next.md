# C13 cond2 — current q export/verifier state, 269 implication, exact next run

Date: 2026-12-19 (H2 swarm9 5/10). Disjoint scope: this file
only. No Lean, no git, no heavy CAS; nothing committed/pushed/
submitted. Light work only: JSON reads + one run of the
independent Q-verifier (pure python, <1 s) on the landed export.

## Verdict

**C13 cond2 halving is done and now independently verified.
No halving rerun is the next step.** The remaining C13 cond2
debt is exactly two labels, neither discharged by more halving:
`GRH=1` (ambient completeness) and `[269]` completeness
(PT-269 theory field *or* enlarged-S run — main-agent choice,
§3). `drafts/branchB_cond2_summary.md` §3.6 ("Q-verifier
recomputation not yet on record") is superseded by §1 below;
`drafts/c13_q_verify.md` ("no halving Q export exists",
N=70→80 design) is superseded wholesale — its §4 plumbing
mismatches were fixed in driver v4 before the real run.

## 1. Current q export / verifier state (exact)

Export `drafts/stoll_q_c13_export.json` (159,174 bytes,
sha256 `c2b3d040cc1e818aa483c22c2e8073777bcfe346b996c5ccb5e5c86275ea1aa3`),
pinned to Selmer `drafts/c13_selmer_export.json` (80,645 bytes,
sha256 `b7140d9146aeb5c4212e2a4f5d2faf2af98e95d38ef09ae69006192fafd5967e`,
echoed verbatim in header `selmer_json_sha256`, with
`testLabels`/`testCoeffs` echoes present — c13_q_verify §4.1
fixed):

- Run history: N=130 refused, trust floor T=2e+10=60 violated
  (min_abs_prec=57, loss 73 bits), `EXIT:4`, no pairing consumed
  (`drafts/stoll_q_c13_20261219.log`); ladder rerun whole tree
  at N=170 (`drafts/stoll_q_c13_20261219_n170.log`):
  `RESULT stoll_q t=13 s=2 cond2=1 tag=q_computed depth=1
  |Y|=4 N=170/180 stable=1 constancy=mod8 calib=1 GRH=1
  isoUsed=0`, `EXIT:0`, runtime 245.2 s (header), gp-timeout
  600 / whole-run cap 1800 (log header), depth cap 40,
  reps y=4,12,20,28 on disk y≡4 (mod 8), guard 10.
- Export content: `cond2=true`, `cond2_tag=q_computed`,
  `cond2_excluded_in_Y=[]` (also `excluded=[]`), depth 1,
  tree 16 nodes (depths 0–1), `nu_terminal_node_indices`
  8..15, acceptance all true (N_stability, calibration_pass,
  constancy_or_partition_union, depth_lt_cap, excluded_empty,
  newton_cert_ok, overall), calibration pass
  (vec(i(P₄))=vec(D0)=σ(d0), vec(i(P₄)+D0)=0), Newton cert
  count=1, e=25, f=1, `partition_used=null`, header `grh:true`,
  `iso_used:0`, synthetic=false, code `stoll_halving.py v4`.
- Y (27-bit rows, identical per representative):
  `0`, σ(d0)=`000000000000000111100001110`,
  v=`000010111101100001011100101`,
  v+σ(d0)=`000010111101100110111101011`.
  The two excluded im-σ candidates col0/col1
  (`drafts/c13_q_verify.md` §1) are absent:
  Y ∩ im σ = {0, σ(d0)} = π₂(Γ), s=2, rankSigma=2,
  kerSigmaDim=0.
- Provenance flags carried: `HALVING-PRECISION-N=170/180`,
  `Q-CONSTANCY-COR3.2-labelled constancy_at_mod=8`,
  `J_Q2_2TORSION-ZERO`, plus inherited GRH/B2a/B2b/B3 text —
  including the now-stale clause "omittedModelBadPrimes [269]
  audit owed/deferred, omission not yet justified" (audit has
  since landed, §2; do **not** edit the export to fix the
  wording — it is sha-pinned evidence; supersede in prose).

**Independent verifier, run here (light):**

```
$ python3 drafts/stoll_q_verifier.py drafts/stoll_q_c13_export.json drafts/c13_selmer_export.json
RESULT stoll_q_verifier t=13 s=2 rankSigma=2 cond2=1 claimed=1 excluded=0 consistent=1 ok=1
EXIT:0
```

Acceptance bundle per `drafts/c13_halving_runbook.md` §6 is
now complete: verifier PASS + calibration green + N→N+10
Y-stability. Verifier scope limit stands (S1b): it does not
check halving arithmetic beyond doubling flags, tree
completeness, disk constancy (Cor 3.2 label), σ correctness
(GRH/B2a), or the Newton cert behind J(Q₂)[2]=0.

## 2. Prime-269 audit implication for cond2

`drafts/prime269_audit.md` (swarm8) splits the `[269]` debt
into two halves; only the second remains:

- **Half (i) discharged exactly:** the omitted local condition
  at 269 is one F₂ functional on the ambient — tame pairing
  with β₀=14−θ (twin prime P_twin, f=2, v(β₀)=1; Im₂₆₉≠U₂₆₉,
  so "unramified ⇒ omit" was false). Both exported kernel
  basis elements pass it by exact arithmetic (α₀ residue
  177 mod 269; α₁ via d₀=α₀α₁ isotropy). Hence no 269 row can
  shrink the computed kernel, and **σ (27×2) and the cond2 q
  computation above are unaffected by the omission** — Y,
  excluded set, and verifier PASS need no redo on 269 grounds.
- **Half (ii) open:** completeness — a true Selmer element
  with odd v_{P_twin} would lie outside the S-unit ambient
  and be invisible to ker M, so s=2/im σ could in principle
  be too small (the dangerous direction for cond2: a larger
  im σ has more elements to exclude from Y). Closed by
  either (a) adopting PT-269 (Poitou–Tate/Greenberg–Wiles
  dimension invariance between U₂₆₉- and Im₂₆₉-Selmer
  structures) as a labelled theory field, or (b) the
  enlarged-S CAS run (§3). Until main agent adopts (a) or
  runs (b), `[269]` stays on every C13 claim and the export
  is not importable as a completed certificate — independent
  of GRH, which also stays (bnfcertify full+quotient
  EXIT:124 @3600 s, δ unbounded, slack 8;
  `drafts/grh_c13_c19_next.md`).

## 3. Exact next run (one of two routes; no halving rerun)

**Route A (preferred, zero CAS):** main agent adopts PT-269
as a labelled theory field alongside B2a/B2b/B3, citing
prime269_audit §4(a). Gate: field text states both local
conditions maximal isotropic dim c−1 in ker N₂₆₉, identical
Greenberg–Wiles local term, inclusion ker M ⊆ true Selmer
from §3 of the audit ⇒ equality. Effect: `[269]` replaced by
`PT-269` label; cond2 claim becomes "q_computed PASS,
verifier EXIT:0, modulo GRH + B2a/S1a + PT-269 + Cor 3.2".
No N, no cap, no slot consumed.

**Route B (finite check, one serialized CAS slot, main agent
only):** enlarged-S Selmer variant per
`drafts/c13_export_fast_plan.md` §5 / prime269_audit §4(b):

- Setup: S_fin ∪ {269}; c=#{P|269} from
  `idealprimedec(nf,269)` at run time (splitting not
  derivable mod 269, 269|index; c unknown on record — do not
  pre-assert it); ambient 45+c; norm rows 8; local rows at
  269: c−1; square (45+c)² matrix; same field/exporter,
  `C13_CERTIFY_MODE=0` (no certify rerun — EXIT:124 on
  record, longer caps are a Jason decision).
- Cap: `timeout 3600` whole slot (export-plan §7 precedent),
  one heavy CAS at a time, log to a new
  `drafts/pari_<date>_c13_selmer_enlarged269.log`; expiry =
  record + diagnose, never silently extend.
- Gates, all must hold or stop-and-report (disagreement is a
  finding, not a bug to patch): kerDim still 2; d0 in kernel
  with same representatives α₀, α₁ (supports {0,2},
  {6,10,11}) up to the ambient change; isoUsed=0; σ recomputed
  27×2 identical to exported `sigmaMatrix`, cond1=1,
  kerSigmaDim=0; RESULT line present (missing RESULT =
  failure regardless of EXIT). On agreement, `[269]` is
  discharged finitely and §1's q export stands as-is — **no
  halving rerun**, because σ/testCoeffs/Y are unchanged.
- Only if Route B (or GRH δ work) changes the kernel basis:
  contingency halving rerun at the measured pricing, whole
  tree, no resume across N: `--N 170 --guard 10
  --depth-cap 40 --gp-timeout 600`, whole-run cap 1800,
  reps 4,12,20,28, disk mod 8 residue 4, new output/log
  filenames (never `--force` over the current export);
  gates = calibration green before tree, trust floor
  T=60 pre-pairing, N=170/180 Y-stability, constancy mod 8
  (no `--allow-partition-union` without a fresh decision),
  acceptance.overall, then verifier EXIT:0 with
  consistent=1. Trust-floor refusal ⇒ ladder N+=40, max 2
  reruns, per the N=130 precedent.

## 4. Claims discipline (updated)

Allowed: "C13 cond2 q_computed PASS, depth 1, |Y|=4,
N=170/180 stable, calib=1, independent Q-verifier EXIT:0
(consistent=1, cond2=1) — GRH-conditional, [269] completeness
open (kernel-pass half discharged exactly), B2a/S1a/Cor 3.2
labels stand."
Forbidden: "C13/Branch B/H3/H2 closed"; dropping `GRH=1` or
`[269]` before Route A adoption or Route B agreement;
"269 justified because unramified / irrelevant"; quoting
prime269_audit as a verifier PASS; editing the q export's
stale provenance clause in place; scheduling a halving rerun
as the 269 discharge (it cannot see outside the ambient).

## Friction footer

- Trouble: three generations of C13 cond2 state coexist —
  c13_q_verify (no export, N=70 design), branchB summary
  (export, no verifier), prime269 audit (kernel half done) —
  and the export's own provenance flag still says "audit
  owed", so grep-level reading gives three different answers
  to "is C13 cond2 done?"; the verifier PASS that closed the
  bundle took <1 s of light python but sat unrun because it
  was bundled mentally with the CAS slot.
- Rule: light verifier runs are never queued behind CAS
  slots — any swarm agent may run `stoll_q_verifier.py` on a
  landed export and record the RESULT line; superseded state
  docs get a one-line "superseded by" pointer in the next
  md pass instead of relying on dates; sha-pinned exports are
  never edited for wording, prose supersedes.
- Expected effect: acceptance bundles close the same turn the
  export lands, `[269]`/`GRH` remain the only visible C13
  debts, and no future brief re-prices or reruns C13 halving
  from stale state.
