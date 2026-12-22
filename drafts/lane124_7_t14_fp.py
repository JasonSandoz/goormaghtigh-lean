#!/usr/bin/env python3
"""lane124-7: t14 non-literal FP/interval certificate.

Replaces the 170496-entry literal prefix of lane123_9 (fp_margin
+0.952883, scaled 999170) by geometric bins over p (ratio <= 101/100).
Per bin [lo,hi] an exact rational coefficient

    coeff = floor(2^20 * 4 * L * F / (hi+1)),
    L = logNatLower(lo, 8),  F = fMin(hi)   (exact Fractions)

is claimed to satisfy, for every principal witness (p, mult) in the
bin,  coeff * mult <= 2^20 * witnessTermLower(p, mult)  exactly.
This script verifies that pointwise over all 220153 aggregated
entries with exact Fraction arithmetic replicating the Lean checker
(lane123_9 form: m=1, logNat 8 terms, fStep endpoint-min, FP 2^20,
corrected ceiling), aggregates count-weighted bin coefficients, and
checks  binAgg + S_fp > C_fp  with exact scaled margin.  Hence
2^20 * (certWeightLower - poitouCeilingUpper) >= binAgg + S_fp - C_fp
> 0 for the t14 cert shape, i.e. hMargin holds for the actual data,
without any per-prime literal and bypassing checkBDDFMargin's
p < 2^20 guard (prefix pmax 3792809 makes literal hC unprovable as
stated; delta_class_le_of_linkage consumes hC only through
checkBDDFMargin_spec, so an hMargin variant is the consumption path).

Alpha records are NOT re-verified (banked verifier PASS, lane123_9
caveat); counts/coeffs are exact functions of the banked records.
delta_paid=0 regardless (linkage/gamma/arch/m1/witnessData owed,
plus Lean proof of hTerm interval monotonicity + hAgg count identity
against the eventual witness list; both verified numerically here).

Modes: default = exact check + emit Lean; --emit-only needs cache.
Cache: drafts/lane124_7_t14_fp_cache.json (bin table + scalars).
"""
import hashlib, json, re, sys, time
from collections import Counter
from fractions import Fraction
from pathlib import Path

ROOT = Path(__file__).resolve().parent.parent
D = ROOT / "drafts"
S = 2 ** 20
CFG = dict(n=27, B=5, d=64, ker=6, t=14, M=195, H=65, h_num=1, h_den=2)
S_FIN = [2, 3, 487, 48779677, 172948729, 125247914016097, 1659235422904441]
S_WIT = [(3, 1), (9, 1), (729, 4), (487, 2), (237169, 1)]
RATIO_NUM, RATIO_DEN = 101, 100
CACHE = D / "lane124_7_t14_fp_cache.json"
LEAN = D / "lane124_7_t14_fp.lean"
CHUNK = 128


def atanh_lower(u, terms):
    s, cur, u2 = Fraction(0), u, u * u
    for k in range(terms):
        s += 2 * cur / (2 * k + 1)
        cur *= u2
    return s


def atanh_upper(u, terms):
    u2 = u * u
    return atanh_lower(u, terms) + (2 * u * u2 ** terms) / ((2 * terms + 1) * (1 - u2))


_LOG2 = {}


def log_nat(p, terms, upper):
    if p <= 1:
        return Fraction(0)
    a, pow2 = 0, 1
    while 2 * pow2 <= p:
        a, pow2 = a + 1, 2 * pow2
    key = (terms, upper)
    if key not in _LOG2:
        fn = atanh_upper if upper else atanh_lower
        _LOG2[key] = fn(Fraction(1, 3), terms)
    fn = atanh_upper if upper else atanh_lower
    return a * _LOG2[key] + fn(Fraction(p - pow2, p + pow2), terms)


def make_bins(pmax):
    bins, lo = [], 2
    while lo <= pmax:
        hi = max(lo, (lo * RATIO_NUM) // RATIO_DEN)
        bins.append((lo, hi))
        lo = hi + 1
    return bins


def main():
    t0 = time.time()
    agg, seen, tot = Counter(), set(), 0
    for i in range(32):
        txt = (D / f"banked_t14_shard{i}" / "slot.log").read_text(errors="ignore")
        assert "EXIT:0" in txt, i
        recs = [(int(p), int(r)) for p, r in
                re.findall(r"^PAIRED p=(\d+) r=(\d+) e=0 alpha=", txt, re.M)]
        tot += len(recs)
        for p, r in recs:
            assert p not in S_FIN and p <= 5_000_000, (p, i)
            assert (p, r) not in seen, (p, r)
            seen.add((p, r))
            agg[p] += 1
    assert tot == 348145 and len(agg) == 220153, (tot, len(agg))
    print(f"records={tot} entries={len(agg)} mult_max={max(agg.values())} "
          f"pmax={max(agg)} parse_s={time.time()-t0:.1f}", flush=True)

    export = json.loads((D / "t14_selmer_fast_v3.json").read_text())
    assert (export["degree"], export["kerDimUpper"], export["descentPrimes"]) == \
        (27, 6, S_FIN)
    disc = abs(int(export["fieldDisc"]))
    M, H = CFG["M"], CFG["H"]
    h = Fraction(CFG["h_num"], CFG["h_den"])
    g = [min(i + 1, min(M - i, H)) for i in range(M)]
    R0 = sum(x * x for x in g)
    autoc = [sum(g[i] * g[i + k] for i in range(M - k)) for k in range(M + 1)]
    f_rat = [Fraction(a, R0) for a in autoc] + [Fraction(0)]

    def f_step(x):
        if x < 0:
            return Fraction(0)
        t = x / h
        k = t.numerator // t.denominator
        th = t - k
        fk = f_rat[k] if k < len(f_rat) else Fraction(0)
        fk1 = f_rat[k + 1] if k + 1 < len(f_rat) else Fraction(0)
        return (1 - th) * fk + th * fk1

    def log_bounds(p):
        return log_nat(p, 8, False), log_nat(p, 8, True)

    def f_min(p):
        lb, ub = log_bounds(p)
        return max(Fraction(0), min(f_step(lb), f_step(ub))), lb, ub

    def term(p, mult):
        fm, lb, _ = f_min(p)
        return (4 * mult * lb / (p + 1)) * fm

    # ceiling (exact, lane123_9 form)
    lu = log_nat(disc, 12, True)
    log_dk_num = -((-lu * 10 ** 6).numerator // (lu * 10 ** 6).denominator)
    assert log_dk_num == 128387871, log_dk_num
    log_dk = Fraction(log_dk_num, 10 ** 6)
    pole = (2 * h * sum(g) ** 2) / (CFG["d"] * R0)
    m1 = CFG["n"] * Fraction(24675, 10000) + Fraction(13863, 10000)
    m2 = CFG["n"] * Fraction(42072, 10000) + Fraction(32899, 10000)
    arch = (1 - f_rat[1]) * (m1 / h + m2 / h ** 2)
    ceiling = log_dk - CFG["n"] * Fraction(3108, 1000) - 1 + pole + arch
    c_fp = -((-S * ceiling).numerator // (S * ceiling).denominator)
    assert c_fp == 48244128, c_fp

    s_fp_list = []
    for q, mult in S_WIT:
        v = S * term(q, mult)
        s_fp_list.append((q, mult, v.numerator // v.denominator))
    s_fp = sum(v for _, _, v in s_fp_list)
    assert s_fp == 2322740, s_fp_list
    print(f"ceiling={float(ceiling):.6f} C_fp={c_fp} S_fp={s_fp} "
          f"S_witnesses={s_fp_list}", flush=True)

    bins = make_bins(max(agg))
    bin_of = {}
    for idx, (lo, hi) in enumerate(bins):
        for p in range(lo, hi + 1):
            if p in agg:
                bin_of[p] = idx
    assert len(bin_of) == len(agg)
    coeffs, counts = [], [0] * len(bins)
    for lo, hi in bins:
        L = log_nat(lo, 8, False)
        F, _, _ = f_min(hi)
        v = S * 4 * L * F / (hi + 1)
        coeffs.append(v.numerator // v.denominator)
    for p, mult in agg.items():
        counts[bin_of[p]] += mult
    bin_agg = sum(c * k for c, k in zip(counts, coeffs))
    nonempty = sum(1 for c in counts if c)
    print(f"bins={len(bins)} nonempty={nonempty} binAgg={bin_agg} "
          f"scaled_margin_bin={bin_agg + s_fp - c_fp} "
          f"margin_bin={(bin_agg + s_fp - c_fp) / S:.6f}", flush=True)

    # exact pointwise verification + full FP replication + guard audit
    w_fp = 0
    w_fp_smallp = 0          # p < 2^20 only (checkBDDFMargin guard)
    entries_smallp = 0
    min_slack = None         # min over entries of S*term/mult - coeff
    viol = 0
    for idx, p in enumerate(sorted(agg), 1):
        mult = agg[p]
        tv = term(p, mult)
        fp = (S * tv).numerator // (S * tv).denominator
        w_fp += fp
        if p < S:
            w_fp_smallp += fp
            entries_smallp += 1
        slack = S * tv / mult - coeffs[bin_of[p]]
        if slack < 0:
            viol += 1
        if min_slack is None or slack < min_slack[0]:
            min_slack = (slack, p, mult)
        if idx % 50000 == 0:
            print(f"  entries_done={idx} elapsed_s={time.time()-t0:.1f}",
                  flush=True)
    assert w_fp == 46920558, w_fp
    assert viol == 0, viol
    full_margin = w_fp + s_fp - c_fp
    assert full_margin == 999170, full_margin
    bin_margin = bin_agg + s_fp - c_fp
    smallp_margin = w_fp_smallp + s_fp - c_fp
    print(f"W_fp_principal={w_fp} full_scaled_margin={full_margin} "
          f"bin_scaled_margin={bin_margin} bin_loss={full_margin - bin_margin} "
          f"min_slack={float(min_slack[0]):.4f} at p={min_slack[1]} "
          f"mult={min_slack[2]} viol=0", flush=True)
    print(f"guard_audit: entries_p_lt_2^20={entries_smallp} "
          f"W_fp_smallp={w_fp_smallp} smallp_scaled_margin={smallp_margin} "
          f"(literal hC prefix pmax=3792809 >= 2^20: guard clause fails; "
          f"p<2^20-only margin {'positive' if smallp_margin > 0 else 'NEGATIVE'})",
          flush=True)
    # mutations: drop S, ceiling+1, coeff scale-up must break bin claim
    mut = {
        "drop_S": bin_agg - c_fp,
        "ceiling_plus_1": bin_margin - S,
        "counts_zero": s_fp - c_fp,
    }
    for name, v in mut.items():
        print(f"mutation_{name}: scaled_margin={v} rejected={v <= 0}")
    assert bin_margin > 0 and mut["drop_S"] <= 0 and mut["ceiling_plus_1"] <= 0

    table = [{"lo": lo, "hi": hi, "count": counts[i], "coeff": coeffs[i]}
              for i, (lo, hi) in enumerate(bins) if counts[i]]
    cache = dict(bins=table, bin_agg=bin_agg, s_fp=s_fp, c_fp=c_fp,
                 full_margin=full_margin, bin_margin=bin_margin,
                 w_fp=w_fp, entries=len(agg), records=tot,
                 entries_smallp=entries_smallp, smallp_margin=smallp_margin,
                 min_slack_p=min_slack[1],
                 sha256=hashlib.sha256(json.dumps(table).encode()).hexdigest())
    CACHE.write_text(json.dumps(cache, indent=1))
    emit_lean(cache)
    print(f"RESULT lane124_7_t14_fp slice=t14 records={tot} entries={len(agg)} "
          f"bins={len(bins)} nonempty_bins={len(table)} binAgg={bin_agg} "
          f"S_fp={s_fp} C_fp={c_fp} bin_scaled_margin={bin_margin} "
          f"bin_margin={bin_margin / S:.6f} full_scaled_margin={full_margin} "
          f"bin_loss={full_margin - bin_margin} pointwise_viol=0 "
          f"entries_smallp={entries_smallp} smallp_scaled_margin={smallp_margin} "
          f"alpha_reverified=0 delta_paid=0 closes=0 "
          f"elapsed_s={time.time()-t0:.1f}")
    print("EXIT:0")
    return 0


def emit_lean(cache):
    table = cache["bins"]
    chunks = [table[i:i + CHUNK] for i in range(0, len(table), CHUNK)]
    out = []
    out.append("""import Mathlib.Tactic.Linarith
import Mathlib.Tactic.Ring

/-!
  lane124_7_t14_fp.lean -- t14 non-literal FP/interval certificate.
  GENERATED by drafts/lane124_7_t14_fp.py (exact Fraction checker,
  see drafts/lane124_7_t14_fp.md/.log).  Do not hand-edit bin data.

  Replaces the 170496-entry literal prefix (lane123_9) by geometric
  p-bins (ratio <= 101/100) with exact rational coefficients
  coeff = floor(2^20 * 4 * logNatLower(lo,8) * fMin(hi) / (hi+1)).
  Python verified pointwise over all 220153 aggregated principal
  entries: coeff(bin p) * mult <= 2^20 * witnessTermLower(p,mult),
  and binAgg + S_fp - C_fp = BIN_MARGIN > 0 (scaled by 2^20), so
  hMargin : poitouCeilingUpper < certWeightLower holds for the t14
  cert shape on the actual banked data.  This bypasses
  checkBDDFMargin's `p < 2^20` guard (prefix pmax 3792809), which a
  literal hC cert cannot satisfy; delta_class_le_of_linkage uses
  hC only via checkBDDFMargin_spec, so consumption needs an
  hMargin variant of that theorem (same proof).

  What Lean checks here: (1) chunked bin aggregate arithmetic,
  (2) the generic soundness implication from the two named owed
  hypotheses hTerm (pointwise interval bound, to be proved from
  logNatLower/fStep monotonicity) and hAgg (bin counts = witness
  list aggregate).  Neither hypothesis is discharged here;
  delta_paid = 0, closes = 0.
-/

namespace Lane124T14FP

/-- One geometric p-bin: witnesses with lo <= p <= hi, total
    multiplicity `count`, FP coefficient per unit multiplicity. -/
structure Bin where
  lo : ℕ
  hi : ℕ
  count : ℕ
  coeff : ℤ
  deriving DecidableEq, Repr

def binAgg (bins : List Bin) : ℤ :=
  bins.foldl (fun a b => a + (b.count : ℤ) * b.coeff) 0

theorem binAgg_append (l₁ l₂ : List Bin) :
    binAgg (l₁ ++ l₂) = binAgg l₁ + binAgg l₂ := by
  unfold binAgg
  rw [List.foldl_append]
  have h : ∀ (l : List Bin) (acc : ℤ),
      l.foldl (fun a b => a + (b.count : ℤ) * b.coeff) acc =
        acc + l.foldl (fun a b => a + (b.count : ℤ) * b.coeff) 0 := by
    intro l
    induction l with
    | nil => intro acc; simp
    | cons b l ih =>
      intro acc
      simp only [List.foldl_cons]
      rw [ih, ih (0 + (b.count : ℤ) * b.coeff)]
      ring
  rw [h]
  ring

/-- Generic FP soundness: per-witness coefficient bounds sum to a
    bound on the scaled exact weight.  `term` is instantiated
    downstream by witnessTermLower certT14; `c w` by
    coeff(bin w.p) * w.mult. -/
theorem coeff_sum_le {α : Type*} (l : List α) (term : α → ℚ)
    (c : α → ℤ) (h : ∀ w ∈ l, (c w : ℚ) ≤ 1048576 * term w) :
    ((l.foldl (fun a w => a + c w) 0 : ℤ) : ℚ) ≤
      1048576 * l.foldl (fun a w => a + term w) 0 := by
  have key : ∀ (l : List α) (accI : ℤ) (accQ : ℚ),
      (∀ w ∈ l, (c w : ℚ) ≤ 1048576 * term w) →
      (accI : ℚ) ≤ 1048576 * accQ →
      ((l.foldl (fun a w => a + c w) accI : ℤ) : ℚ) ≤
        1048576 * l.foldl (fun a w => a + term w) accQ := by
    intro l
    induction l with
    | nil => intro accI accQ _ hacc; simpa using hacc
    | cons w l ih =>
      intro accI accQ hmem hacc
      simp only [List.foldl_cons]
      apply ih
      · intro x hx
        exact hmem x (List.mem_cons_of_mem w hx)
      · have hw := hmem w (by simp)
        have hexp : 1048576 * (accQ + term w) =
            1048576 * accQ + 1048576 * term w := by ring
        rw [hexp]
        push_cast
        linarith
  exact key l 0 0 h (by simp)

/-- Margin conclusion from the bin aggregate.  Owed hypotheses,
    named: hAgg (aggregate identity against the principal witness
    list), hTerm (pointwise interval bound), hS (S-witness FP sum
    below scaled S weight), hCeil (scaled ceiling below C_fp).
    The numeric inequality C_fp < binAgg + S_fp is proved below
    from the chunked bin data. -/
theorem margin_of_binAgg {α : Type*} (principal : List α)
    (term : α → ℚ) (c : α → ℤ) (wS ceiling : ℚ)
    (hTerm : ∀ w ∈ principal, (c w : ℚ) ≤ 1048576 * term w)
    (hAgg : principal.foldl (fun a w => a + c w) 0 = binAgg binsT14)
    (hS : (2322740 : ℚ) ≤ 1048576 * wS)
    (hCeil : 1048576 * ceiling ≤ 48244128)
    (hNum : 48244128 < binAgg binsT14 + 2322740) :
    ceiling < principal.foldl (fun a w => a + term w) 0 + wS := by
  have hW := coeff_sum_le principal term c hTerm
  rw [hAgg] at hW
  have hNumQ : (48244128 : ℚ) < (binAgg binsT14 : ℚ) + 2322740 := by
    exact_mod_cast hNum
  by_contra hcon
  push_neg at hcon
  have hmul := mul_le_mul_of_nonneg_left hcon
    (show (0 : ℚ) ≤ 1048576 by norm_num)
  have hexp : 1048576 * (principal.foldl (fun a w => a + term w) 0 + wS) =
      1048576 * principal.foldl (fun a w => a + term w) 0 +
        1048576 * wS := by ring
  rw [hexp] at hmul
  linarith [hW, hS, hCeil, hNumQ, hmul]

""".replace("BIN_MARGIN", str(cache["bin_margin"])))
    # bin chunks (forward declaration problem: binsT14 used above;
    # emitter therefore writes data BEFORE margin theorem -- see below)
    data = []
    for ci, chunk in enumerate(chunks):
        items = ",\n    ".join(
            f"⟨{b['lo']}, {b['hi']}, {b['count']}, {b['coeff']}⟩"
            for b in chunk)
        data.append(f"def binsChunk{ci} : List Bin :=\n  [{items}]\n")
        csum = sum(b["count"] * b["coeff"] for b in chunk)
        data.append(f"theorem binAgg_chunk{ci} : binAgg binsChunk{ci} = "
                    f"{csum} := by decide +kernel\n")
    concat = " ++ ".join(f"binsChunk{ci}" for ci in range(len(chunks)))
    data.append(f"def binsT14 : List Bin := {concat}\n")
    # assemble: header+defs up to coeff_sum_le, then data, then margin thm
    head = out[0]
    marker = "/-- Margin conclusion"
    pre, post = head.split(marker, 1)
    post = marker + post
    total = cache["bin_agg"]
    proof = [f"theorem binAgg_binsT14 : binAgg binsT14 = {total} := by",
             "  unfold binsT14"]
    # fold appends left-associated: rewrite repeatedly
    for _ in range(len(chunks) - 1):
        proof.append("  rw [binAgg_append]")
    proof.append("  rw [" + ", ".join(
        f"binAgg_chunk{ci}" for ci in range(len(chunks))) + "]")
    proof.append("  norm_num")
    proof.append("")
    proof.append(f"theorem numeric_margin_t14 : "
                 f"48244128 < binAgg binsT14 + 2322740 := by")
    proof.append("  rw [binAgg_binsT14]; norm_num")
    proof.append("")
    proof.append(f"/-- Exact scaled bin margin: binAgg + S_fp - C_fp = "
                 f"{cache['bin_margin']} (full FP margin "
                 f"{cache['full_margin']}, binning loss "
                 f"{cache['full_margin'] - cache['bin_margin']}). -/")
    proof.append(f"theorem bin_margin_t14 : binAgg binsT14 + 2322740 "
                 f"- 48244128 = {cache['bin_margin']} := by")
    proof.append("  rw [binAgg_binsT14]; norm_num")
    proof.append("")
    proof.append("end Lane124T14FP")
    proof.append("")
    proof.append("#print axioms Lane124T14FP.binAgg_binsT14")
    proof.append("#print axioms Lane124T14FP.numeric_margin_t14")
    proof.append("#print axioms Lane124T14FP.margin_of_binAgg")
    proof.append("#print axioms Lane124T14FP.coeff_sum_le")
    proof.append(f'#eval IO.println "RESULT lane124_7_t14_fp '
                 f'binAgg={cache["bin_agg"]} S_fp={cache["s_fp"]} '
                 f'C_fp={cache["c_fp"]} '
                 f'bin_scaled_margin={cache["bin_margin"]}"')
    # ordering: pre (defs+generic lemma) + data chunks + margin
    # theorem (inside namespace) + numeric proof + end + axioms
    post_body = post
    LEAN.write_text(pre + "\n".join(data) + "\n" + post_body + "\n" +
                    "\n".join(proof) + "\n")


if __name__ == "__main__":
    if "--emit-only" in sys.argv:
        emit_lean(json.loads(CACHE.read_text()))
        print("emitted", LEAN)
        sys.exit(0)
    sys.exit(main())
