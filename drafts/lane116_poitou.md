# lane116 — Poitou/delta next formal step: consumption adapter + import-fix patch

Head `7a4d9f3`, lane115 uncommitted. Scope `drafts/lane116_poitou*`
only. No git, no local Lean, no GHA dispatch (target not on pushed
ref — see below). delta_paid=0 except t9; nothing here pays delta.

## Where lane115 left it

GHA 51140578411 PASS: `delta_class_le_of_linkage` compiles in the
self-contained lane114 copy, axioms standard three, sorry=0. But it
is hypothesis-projection (fields l5/m1/r4), consumed nowhere, and
both real inputs are uninstantiated: no `PoitouLinkage` term exists,
and — checked this lane — **no concrete `BDDFCertData` literal
exists anywhere in-repo** (`checkBDDFMargin` occurs only in
PoitouBDDFCert/PoitouLinkage/lane114 copy), so even the checker
hypothesis `hC` has no Lean witness despite the Python margins.

## Next formal step identified + produced (apply-ready scope copies)

1. `drafts/lane116_poitou.lean` (1097 lines, sha256
   `dd6a8c143ae118ebaff9433cb642399e5381c84bb3a81ad38e1664e45f86c7cd`):
   lane114 copy verbatim as prefix (verified byte-prefix) + 90-line
   adapter section, sorry/admit=0, 3 `#print axioms`:
   - `Lane116Poitou.linkage_to_bddfHyp`: linkage → frozen
     `PoitouBDDFHyp` (fields l5/m1/r4 + cast), proving the
     frozen-route equivalence the bridge comment asserted, so
     `delta_class_le_of_bddf_cert` applies verbatim.
   - `Lane116Poitou.budget_of_linkage`: linkage + `hC` + row
     arithmetic `ker + B ≤ t - 3` → `ker + deltaClass ≤ t - 3`,
     the assembly budget shape, ker supplied by caller.
   - Row arithmetic `decide` examples: kerDimUpper+B = t−3
     **exactly** at all five rows (t10 2+5=7, t11 4+4=8, t12 7+2=9,
     C13 2+8=10, t14 6+5=11) — zero slack, B cannot grow anywhere.
   No new hypotheses, no field discharged; adapter is
   statement-wiring only.
2. `drafts/lane116_poitou_importfix.patch`: the slot-validated
   3-line defaults105 fix for the original `drafts/PoitouLinkage.lean`
   (lines 6, 9 imports; k2 `nrRealPlaces` rename). Verified:
   applies cleanly to a temp copy, result byte-identical to the
   intended fixed file, exactly 3 lines changed. Caveat unchanged:
   original still cannot slot-check (`import drafts.PoitouBDDFCert`
   needs a prebuilt olean); the inlined copy remains the checkable
   form. Apply only under main/Jason-approved commit.

## Verify prep / dispatch: NOT-RUN

`drafts/lane116_poitou.lean` is uncommitted, not on ref `7a4d9f3`
(`git ls-tree HEAD` empty for it) — dispatching now would repeat
lane114's guard REFUSE. After an approved commit/push of lane116
files, exact command:

```
gh workflow run heavy-slot.yml --ref Goormaghtigh.goormaghtigh_conjecture.R1.H2 \
  -f kind=lean -f target=drafts/lane116_poitou.lean -f timeout_minutes=120
```

Acceptance: slot.log `EXIT:0` + three axiom lines, each exactly
[propext, Classical.choice, Quot.sound] (no RESULT token in
slot.log — lane115 friction). Expected ~5s check like lane115.
Prep done here: prefix-verbatim, sorry=0, patch dry-run exact,
row arithmetic machine-checked in Python and as Lean `decide`
examples. Adapter Lean itself is UNCHECKED until that slot runs;
risk concentrated in `show`-unfold of `PoitouBDDFHyp` and the
ℚ→ℝ `exact_mod_cast` (both standard shapes, mirrors bridge proof).

## What remains to actually pay delta (unchanged, in order)

1. Emit one concrete cert literal (suggest t10 first: widest
   excl-S margin +9.544615) as `BDDFCertData` + prove
   `checkBDDFMargin cert = true` in-slot — kernel `decide` cost on
   the full witness list is untested; may need sharding/`rfl`
   strategy. This is the next *substantive* formal step.
2. Discharge linkage fields: 22 non-trivial (r2/f3/f4/m2pin are
   `True`); m1 gated on BDF08 journal waiver-vs-fetch (Jason);
   fDom/fPole/l5/r4 steps 8/9, witnessData/w5/d3d5 steps 7/11,
   k1–k3/d1 pinning step 6.
3. Instantiate per slice + consume via `budget_of_linkage` into
   assembly; only then delta_paid flips (per slice, WEAK
   `deltaClass ≤ B` only — never GRH removal by itself).

RESULT lane116_poitou adapter=drafts/lane116_poitou.lean_1097lines_prefix_verbatim sorry=0 importfix_patch=applies_exact_3lines dispatch=NOT-RUN_target_not_on_ref_7a4d9f3 lean_checked=0 consumption_shape=budget_ker+delta_le_t-3 rows_exact_slack0 cert_literal=absent_in_repo delta_paid=0 poitou_owed=1 grh=1

## Friction

- Brief again pairs "produce patch + dispatch GHA if on ref": the
  conditional saved it, but every lane116-style lane structurally
  ends NOT-RUN until main commits. Smallest rule: briefs should
  name the commit that will carry the target, or accept
  dispatch-ready-only as the deliverable (as here).
- Cert-literal absence was not recorded in lane115/STATUS-facing
  notes: margins read as "numeric gates close" while `hC` has no
  Lean witness at any slice. Rule: delta status lines should
  carry `cert_literal=0/1` alongside delta_paid so the checker
  gap is visible.

---

# lane5 (post-lane117) — Poitou consumption wiring: design + script

Head `40163f3`. Scope: this file only (appended; lane116 sheet above
preserved). No git, no local Lean, no dispatch. **Verdict: H2 open,
closes=0, delta_paid=0, poitou_owed=1, grh=1.** State consumed:
adapter Lean-checked (GHA 51148246381 EXIT:0, standard axioms,
lane117_t17poitou); first cert literal `certT10` exists but frozen
`checkBDDFMargin certT10 = false` exactly (ceiling omits
`-n(γ+log 4π)-r1`, lane117_poitou_t10). This section designs the
wiring that turns that literal into a consumable `hC`, and prices it
exactly with the script below (run EXIT:0, output after script).

## Design decisions

1. **Additive v2 ceiling, frozen defs untouched.** New defs in a
   `PoitouBDDF2` namespace appended to the self-contained copy:
   `gammaLog4piLower : ℚ := 3108/1000` (a *constant*, not a cert
   field — `certT10` literal stays byte-stable, and the bound
   `γ + log(4π) ≥ 3108/1000` is one global analytic lemma, not
   per-slice data);
   `poitouCeilingUpper2 cert := cert.logDKUpper - cert.n * C0 - cert.r1
   + poleTerm … + archUpper …` (= lane117 `correctedCeilingUpper`,
   promoted); `PoitouBDDFHyp2` = frozen hyp with ceiling2;
   linkage field `r4` restated as `r4' : B < deltaClass → A ≤
   (poitouCeilingUpper2 cert : ℝ)`, all other 25 fields verbatim
   (l5/m1 unchanged — aPin already contains the analytic term, so
   r4' is the *provable* form: r1 + γ-bound + fPole + arch bound).
   `linkage_to_bddfHyp2` / `budget_of_linkage2` are lane116 proofs
   with ceiling ↦ ceiling2, shape-identical. Decision for
   main/Jason is thereby shrunk: approve additive v2 defs, not an
   edit to the frozen checker.
2. **Subset cert, prefix-by-p, margin buffer ≥ 1.** Consume
   `certT10sub := { certT10 with witnesses := witnessesT10.take 790 }`
   (p ≤ 10091, mult_sum 1222): exact margin vs ceiling2
   **+1.000858** (script). Minimal prefixes: margin>0 at 614 entries
   (p≤7757, margin +0.002735 — too thin), >0.5 at 703, >1 at 790.
   Greedy largest-term needs 709 entries for margin>1 but p_max
   31391 and non-prefix provenance; saving 81 entries is not worth
   the audit cost. Subset also shrinks linkage debt: witnessData/w5
   quantify over 790 witnesses / 1222 ideals, not 5934 / 9442.
   Buffer ≥1 absorbs fixed-point loss (≤790/2^20 ≈ 0.000753 at
   k=20) with three orders to spare.
3. **Fixed-point checker; exact-Rat `decide` is dead at every
   size.** Exact weight denominator: 304,792 digits full, still
   38,609 digits at the 790-entry subset — kernel `decide` on the
   Rat foldl is not viable subset or not. Per-term denominators are
   ≤197 digits, so floor per term and sum in ℤ:
   `witnessTermFloor cert w := ⌊2^20 * witnessTermLower cert w⌋`,
   `certWeightScaled := witnesses.foldl (· + witnessTermFloor ·) 0`,
   `ceilingScaled := ⌈2^20 * poitouCeilingUpper2 cert⌉`,
   `checkBDDFMarginFP cert := validity && decide (ceilingScaled
   cert < certWeightScaled cert)`. Soundness spec
   `checkBDDFMarginFP_spec : … → poitouCeilingUpper2 cert <
   certWeightLower cert` via two lemmas: foldl-floor bound
   `(certWeightScaled cert : ℚ) ≤ 2^20 * certWeightLower cert`
   (list induction generalising accumulator; per step
   `Int.floor_le`) and `2^20 * ceiling2 ≤ ceilingScaled`
   (`Int.le_ceil`). Script exact values at k=20, subset:
   scaled_margin = 1,049,078, margin 1.000478, checkFP=True
   (also True full-list and at k=10/30; k=20 chosen: scaled ints
   ~2.5×10^7, loss negligible). Rejected alternative: precomputed
   scaled-integer literal — soundness then needs a per-entry
   inequality `decide` of the same cost, plus literal bloat and a
   second provenance chain.
4. **Consumption chain (the wiring).**
   `checkBDDFMarginFP certT10sub = true` (kernel decide, slot) →
   spec → `ceiling2 < W_sub`; linkage2 fields l5+m1+r4' →
   `W_sub ≤ P ≤ A ≤ ceiling2` under `B < deltaClass`;
   contradiction → `deltaClass ≤ B = 5`; `budget_of_linkage2` with
   ker=2 → `2 + deltaClass ≤ 7 = t-3`. Row audit (script):
   ker+B = t-3 exactly, slack 0, at t10/t11/t12/C13/t14
   (2+5, 4+4, 7+2, 2+8, 6+5), d=2^(B+1) each row. Which
   BridgeInputs field ultimately consumes `ker + delta ≤ t-3` is
   assembly-side identification, **not asserted here**.
5. **File shape for the slot target** (next lane, after commit
   approval): lane116 self-contained prefix + subset literal only
   (790 witnesses) + v2 defs/spec/adapter + `example :
   checkBDDFMarginFP certT10sub = true := by decide` +
   `#print axioms`. Do **not** extend lane117_poitou_t10.lean: its
   trailing `#eval checkBDDFMargin certT10` evaluates the full
   5934-witness Rat foldl (timeout risk priced in lane117) and the
   full literal is dead weight once the subset is chosen. Kernel
   cost of FP decide is untested: first slot runs `#eval
   checkBDDFMarginFP certT10sub` + decide on `take 100/200/400`
   prefixes as cost probes in the same file, so one slot prices
   the scaling even if the 790 decide times out.
6. **Per-slice rollout.** cert_literal=1 only at t10; t11/t12/C13/
   t14 = 0 (script row table). Same pipeline per slice: emit
   literal from banked pairing records → script subset/FP pricing
   (parameterise ROWS/cert path) → v2 consumption file. Do not
   start t15/t16: record logs incomplete in-repo (lane117_delta:
   t15 shards 5–15 absent, t16 1–31 absent), so no honest literal
   can be emitted there yet.

## Owed gates, in order (none discharged here)

(i) main/Jason: approve additive v2 ceiling (decision 1);
(ii) formalise `γ + log(4π) ≥ 3108/1000` (check Mathlib
`Real.eulerMascheroniConstant` bounds first; not verified here)
and LogSound L3.4/L3.5 logNat soundness;
(iii) FP spec proof + kernel decide slot (file shape §5);
(iv) linkage 22 non-trivial fields, m1 BDF08 journal
waiver-vs-fetch (Jason), witnessData/w5 for the 790 subset;
(v) per-slice literals t11–t14; assembly field identification.
delta_paid flips per slice only after (i)–(iv) land Lean-checked,
WEAK `deltaClass ≤ B` only, never GRH removal by itself.

## Script (exact, Fraction-only; run EXIT:0)

```python
#!/usr/bin/env python3
"""Poitou consumption wiring: corrected-ceiling checker audit + subset
minimisation + fixed-point pricing + row-budget audit + Lean snippet.

Reads drafts/lane117_poitou_t10.lean (only cert literal in-repo),
replicates frozen definitions exactly over Fraction, and prices the
three ways to obtain hC2 : checkBDDFMargin2 cert = true in Lean:
  (a) exact Rat decide on full witness list,
  (b) exact Rat decide on a minimal prefix-by-p subset cert,
  (c) fixed-point scaled-integer checker (floor per term).
delta_paid=0 regardless: linkage fields + gamma/log soundness owed.
"""
import re, sys
from functools import lru_cache
sys.set_int_max_str_digits(1000000)
from fractions import Fraction
from pathlib import Path

ROOT = Path(sys.argv[1]) if len(sys.argv) > 1 else Path.home() / "workspace/goormaghtigh-lean"
C0 = Fraction(3108, 1000)  # gamma+log(4pi) >= C0; formalisation owed (global, once)
ROWS = [  # t, n, kerDimUpper, B  (lane116 RowData + Selmer ker; slack 0)
    (10, 19, 2, 5), (11, 21, 4, 4), (12, 23, 7, 2), (13, 25, 2, 8), (14, 27, 6, 5)]

def dec(fr, digits=6):
    sign = "-" if fr < 0 else ""
    fr = abs(fr); ip, rem = divmod(fr.numerator, fr.denominator); out = []
    for _ in range(digits):
        rem *= 10; q, rem = divmod(rem, fr.denominator); out.append(str(q))
    return f"{sign}{ip}." + "".join(out)

@lru_cache(maxsize=None)
def atanh_lower(u, terms):
    s, cur, u2 = Fraction(0), u, u * u
    for k in range(terms):
        s += 2 * cur / (2 * k + 1); cur *= u2
    return s

def atanh_upper(u, terms):
    u2 = u * u
    return atanh_lower(u, terms) + (2 * u * u2 ** terms) / ((2 * terms + 1) * (1 - u2))

def dyadic(p):
    a, pow2 = 0, 1
    while 2 * pow2 <= p: a, pow2 = a + 1, 2 * pow2
    return a, pow2

def log_nat(p, terms, upper):
    if p <= 1: return Fraction(0)
    a, pow2 = dyadic(p); u = Fraction(p - pow2, p + pow2)
    f = atanh_upper if upper else atanh_lower
    return a * f(Fraction(1, 3), terms) + f(u, terms)

def main():
    lean = (ROOT / "drafts/lane117_poitou_t10.lean").read_text()
    wit = [(int(p), int(m), int(mult)) for p, m, mult in re.findall(
        r"\{ p := (\d+), m := (\d+), alphaNorm := \d+, "
        r"kind := WitnessKind\.principal, mult := (\d+) \}", lean)]
    assert len(wit) == 5934 and sum(w[2] for w in wit) == 9442
    assert wit == sorted(wit)
    # certT10 fields (lane117 literal, asserted there; re-asserted here)
    n, r1, d, B, M, log_terms = 19, 1, 64, 5, 131, 8
    log_dk, h = Fraction(81705625, 1000000), Fraction(1, 2)
    assert d == 2 ** (B + 1)
    g = [min(i + 1, min(131 - i, 55)) for i in range(M)]
    autocorr = [sum(g[i] * g[i + k] for i in range(M) if i + k < M)
                for k in range(M + 2)]
    R0 = autocorr[0]; assert (R0, sum(g)) == (177485, 4235)
    f_rat = [Fraction(a, R0) for a in autocorr]
    def f_step(x):
        if x < 0: return Fraction(0)
        t = x / h; k = t.numerator // t.denominator; th = t - k
        fk1 = f_rat[k + 1] if k + 1 < len(f_rat) else Fraction(0)
        return (1 - th) * f_rat[k] + th * fk1
    pole = (2 * h * sum(g) ** 2) / (d * R0)
    m1 = n * Fraction(24675, 10000) + r1 * Fraction(13863, 10000)
    m2 = n * Fraction(42072, 10000) + r1 * Fraction(32899, 10000)
    arch = (1 - f_rat[1]) * (m1 / h + m2 / h ** 2)
    frozen = log_dk + pole + arch
    ceiling2 = log_dk - n * C0 - r1 + pole + arch
    print(f"ceiling_frozen={dec(frozen)} ceiling2_corrected={dec(ceiling2)} "
          f"pole={dec(pole)} arch={dec(arch)}")

    terms = []
    for p, m, mult in wit:
        lb, ub = log_nat(p, log_terms, False), log_nat(p, log_terms, True)
        f_min = max(Fraction(0), min(f_step(m * lb), f_step(m * ub)))
        terms.append((p, mult, (4 * mult * lb / (p ** m + 1)) * f_min))
    weight = sum(t[2] for t in terms)
    print(f"max_term_den_digits={max(len(str(t[2].denominator)) for t in terms)} "
          f"max_term_num_digits={max(len(str(t[2].numerator)) for t in terms)}")
    print(f"W_full={dec(weight)} margin2_full={dec(weight - ceiling2)} "
          f"frozen_gap={dec(weight - frozen)} "
          f"den_digits_full={len(str(weight.denominator))}")
    assert weight > ceiling2 and weight < frozen

    # (b) minimal prefix-by-p subset cert for margin thresholds
    chosen = {}
    acc = Fraction(0)
    for i, (p, mult, term) in enumerate(terms, 1):
        acc += term
        for thr in (Fraction(0), Fraction(1, 2), Fraction(1)):
            if thr not in chosen and acc - ceiling2 > thr:
                chosen[thr] = (i, p, acc)
    for thr in (Fraction(0), Fraction(1, 2), Fraction(1)):
        i, p, acc = chosen[thr]
        print(f"prefix_margin_gt_{dec(thr,1)} entries={i} p_max={p} "
              f"W={dec(acc)} margin={dec(acc - ceiling2)} "
              f"den_digits={len(str(acc.denominator))} "
              f"mult_sum={sum(t[1] for t in terms[:i])}")
    # greedy largest-term subset (count-minimal, provenance still subset)
    order = sorted(terms, key=lambda t: -t[2])
    acc, cnt = Fraction(0), 0
    for p, mult, term in order:
        acc += term; cnt += 1
        if acc - ceiling2 > 1: break
    print(f"greedy_margin_gt_1 entries={cnt} W={dec(acc)} "
          f"margin={dec(acc - ceiling2)} p_max={max(t[0] for t in order[:cnt])}")

    # (c) fixed-point checker pricing: floor each term to 2^-k grid,
    # ceil the ceiling; sound: ceil(2^k C) < sum floor(2^k term)
    #   => C <= ceil/2^k < sum/2^k <= W.
    i1 = chosen[Fraction(1)][0]
    for label, sub in (("full", terms), ("prefix_margin1", terms[:i1])):
        for k in (10, 20, 30):
            scale = 1 << k
            w_scaled = sum((t[2] * scale).numerator // (t[2] * scale).denominator
                           for t in sub)
            c_scaled = -((-ceiling2 * scale).numerator // (ceiling2 * scale).denominator)
            print(f"fp_{label} k={k} entries={len(sub)} "
                  f"scaled_margin={w_scaled - c_scaled} "
                  f"margin={dec(Fraction(w_scaled - c_scaled, scale))} "
                  f"loss_bound={dec(Fraction(len(sub), scale))} "
                  f"checkFP={w_scaled > c_scaled}")
            assert w_scaled > c_scaled

    # row-budget audit (consumption shape ker + delta <= t - 3)
    for t, nn, ker, b in ROWS:
        assert ker + b == t - 3 and nn == 2 * t - 1
        print(f"row t={t} n={nn} ker={ker} B={b} d={2 ** (b + 1)} "
              f"ker_plus_B={ker + b} t_minus_3={t - 3} slack=0 "
              f"cert_literal={1 if t == 10 else 0}")
    print("RESULT poitou_consumption ceiling2=" + dec(ceiling2) +
          f" margin2_full={dec(weight - ceiling2)}"
          f" prefix_entries_margin1={i1} prefix_p_max={chosen[Fraction(1)][1]}"
          f" greedy_entries_margin1={cnt} fp_check=1 rows_slack0=5/5"
          " delta_paid=0 poitou_owed=1 grh=1 closes=0")
    print("EXIT:0")

if __name__ == "__main__":
    main()
```

Output (verbatim, EXIT:0; ~52s CPU, wall longer under parallel-lane
contention):

```
ceiling_frozen=83.417641 ceiling2_corrected=23.365641 pole=1.578938 arch=0.133078
max_term_den_digits=197 max_term_num_digits=194
W_full=32.252653 margin2_full=8.887011 frozen_gap=-51.164988 den_digits_full=304792
prefix_margin_gt_0.0 entries=614 p_max=7757 W=23.368377 margin=0.002735 den_digits=29624 mult_sum=953
prefix_margin_gt_0.5 entries=703 p_max=8941 W=23.871445 margin=0.505804 den_digits=34604 mult_sum=1081
prefix_margin_gt_1.0 entries=790 p_max=10091 W=24.366500 margin=1.000858 den_digits=38609 mult_sum=1222
greedy_margin_gt_1 entries=709 W=24.369185 margin=1.003543 p_max=31391
fp_full k=10 entries=5934 scaled_margin=5985 margin=5.844726 loss_bound=5.794921 checkFP=True
fp_full k=20 entries=5934 scaled_margin=9315759 margin=8.884200 loss_bound=0.005659 checkFP=True
fp_full k=30 entries=5934 scaled_margin=9542352467 margin=8.887008 loss_bound=0.000005 checkFP=True
fp_prefix_margin1 k=10 entries=790 scaled_margin=625 margin=0.610351 loss_bound=0.771484 checkFP=True
fp_prefix_margin1 k=20 entries=790 scaled_margin=1049078 margin=1.000478 loss_bound=0.000753 checkFP=True
fp_prefix_margin1 k=30 entries=790 scaled_margin=1074662761 margin=1.000857 loss_bound=0.000000 checkFP=True
row t=10 n=19 ker=2 B=5 d=64 ker_plus_B=7 t_minus_3=7 slack=0 cert_literal=1
row t=11 n=21 ker=4 B=4 d=32 ker_plus_B=8 t_minus_3=8 slack=0 cert_literal=0
row t=12 n=23 ker=7 B=2 d=8 ker_plus_B=9 t_minus_3=9 slack=0 cert_literal=0
row t=13 n=25 ker=2 B=8 d=512 ker_plus_B=10 t_minus_3=10 slack=0 cert_literal=0
row t=14 n=27 ker=6 B=5 d=64 ker_plus_B=11 t_minus_3=11 slack=0 cert_literal=0
RESULT poitou_consumption ceiling2=23.365641 margin2_full=8.887011 prefix_entries_margin1=790 prefix_p_max=10091 greedy_entries_margin1=709 fp_check=1 rows_slack0=5/5 delta_paid=0 poitou_owed=1 grh=1 closes=0
EXIT:0
```

RESULT lane5_poitou_consumption design=additive_v2_ceiling_C0_const subset=take790_p_le_10091 margin2_subset=+1.000858 fp_k20_scaled_margin=1049078 fp_margin=1.000478 exact_rat_decide=dead_den38609digits_subset rows_slack0=5/5 cert_literal_t10=1 cert_literal_t11_t14=0 lean_checked=0 dispatch=NOT-RUN_design_only delta_paid=0 poitou_owed=1 grh=1 closes=0
EXIT:0

## Friction

- Brief named `drafts/lane116_poitou.md` for a post-lane117 lane5
  deliverable; that file is the committed lane116 sheet, so this
  design is appended below it rather than overwriting — future
  briefs should name the new lane's file (e.g. lane118_*) or say
  "append". Rule: a brief naming an existing committed sheet as
  sole write target must specify append-vs-replace.
- Exact-Rat script wall time 2m48–3m10 under parallel-lane CPU
  contention vs ~52s CPU; the 304,792-digit denominator string
  conversion is part of the cost. Rule: exact-audit scripts print
  digit counts via `bit_length`-based estimates when only magnitude
  matters, reserving full decimal conversion for the chosen subset.
- Subset/FP pricing was derivable at lane117 time from its own
  verifier terms but wasn't computed; the lane ended at "checker
  needs redesign" without the subset size or scaled margin that
  make the redesign concrete. Rule: a lane that kills a checker
  shape must price its replacement (subset entries, scaled margin,
  loss bound) in the same sheet.
