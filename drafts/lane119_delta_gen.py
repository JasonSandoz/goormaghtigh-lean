#!/usr/bin/env python3
"""lane119-7 generator: BDDFCertData literals t11 + C13 (next after t10).

Scope: writes ONLY drafts/lane119_delta_t11.lean and
drafts/lane119_delta_c13.lean. No git/Lean/dispatch here.

Prefix: drafts/lane118_poitou_subset.lean (sha-pinned) truncated
before its lane118 suffix, i.e. lane116 monolith with the lane118
ceiling/FP patch applied in-copy (corrected ceiling
logDKUpper - n*(3108/1000) - r1 + pole + arch, marginScale=2^20
fixed-point checker). Canonical files untouched; patch application
remains a main decision (lane119_poitou.md).

Witnesses: aggregated by p (m=1, principal, alphaNorm=p,
mult=ideal count) from banked PAIRED logs (sha-pinned; alpha fields
ARE present in these two logs, unlike t12/t14/t15/t16 extracts).
Step g discretises the banked plateau exactly:
  t11 A=10.25 B_taper=26.25 -> M=251 h=1/4 height=105
  C13 A=32.5  B_taper=32.5  -> M=195 h=1/2 height=65
logDKUpper = ceil(logNatUpper(|fieldDisc|,12)*10^6)/10^6 exactly.
Subset cert = prefix-by-p take K, K minimal with fixed-point
scaled margin > 2^20 (exact margin > 1 guaranteed, since FP
margin <= exact margin). No margin decide asserted (kernel cost
untested; #eval only). delta_paid=0: linkage/gamma-lemma/LogSound/
fDom/witnessData owed, Lean unchecked in this lane.
"""
import hashlib, json, re, sys
from collections import Counter
from fractions import Fraction
from pathlib import Path

ROOT = Path(__file__).resolve().parent.parent
D = ROOT / "drafts"
S = 2 ** 20
C_LOWER = Fraction(3108, 1000)
PINNED = {
    "lane118_poitou_subset.lean":
        "af63137f6ce911ddb915cf1426b2cd586e79e4886fdc487fa84873b2fbd44234",
    "banked_20261221_t11pairing_50862580735.log":
        "04ac83d3695e814aa5408e9258e6fe45abcac81f6657e208ba4a92469b5022e3",
    "banked_20261221_t13pairing_50863239138.log":
        "6e5a5a191cd05852dfe778f20418d24d84bbaf1a71343c218859e3805a222058",
    "t11_selmer_fast_v3.json":
        "dc21cc7ac8979ef301b30c9f324f7c2441ebd6c2517b4b7ba121d596dc66bc28",
    "c13_selmer_export.json":
        "b7140d9146aeb5c4212e2a4f5d2faf2af98e95d38ef09ae69006192fafd5967e",
}
SLICES = [
    dict(tag="t11", name="T11", log="banked_20261221_t11pairing_50862580735.log",
         export="t11_selmer_fast_v3.json", n=21, B=4, d=32, ker=4, t=11,
         M=251, H=105, h_num=1, h_den=4, records=9322, run="50862580735",
         plateau="A=10.25 B_taper=26.25"),
    dict(tag="c13", name="C13", log="banked_20261221_t13pairing_50863239138.log",
         export="c13_selmer_export.json", n=25, B=8, d=512, ker=2, t=13,
         M=195, H=65, h_num=1, h_den=2, records=9778, run="50863239138",
         plateau="A=32.5 B_taper=32.5"),
]


def dec(fr, digits=6):
    sign = "-" if fr < 0 else ""
    fr = abs(fr)
    ip, rem = divmod(fr.numerator, fr.denominator)
    out = []
    for _ in range(digits):
        rem *= 10
        q, rem = divmod(rem, fr.denominator)
        out.append(str(q))
    return f"{sign}{ip}." + "".join(out)


def atanh_lower(u, terms):
    s, cur, u2 = Fraction(0), u, u * u
    for k in range(terms):
        s += 2 * cur / (2 * k + 1)
        cur *= u2
    return s


def atanh_upper(u, terms):
    u2 = u * u
    return atanh_lower(u, terms) + (2 * u * u2 ** terms) / ((2 * terms + 1) * (1 - u2))


def log_nat(p, terms, upper):
    if p <= 1:
        return Fraction(0)
    a, pow2 = 0, 1
    while 2 * pow2 <= p:
        a, pow2 = a + 1, 2 * pow2
    fn = atanh_upper if upper else atanh_lower
    return a * fn(Fraction(1, 3), terms) + fn(Fraction(p - pow2, p + pow2), terms)


def slice_math(cfg, agg, disc):
    M, H = cfg["M"], cfg["H"]
    h = Fraction(cfg["h_num"], cfg["h_den"])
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

    lu = log_nat(disc, 12, True)
    log_dk_num = -((-lu * 10 ** 6).numerator // (lu * 10 ** 6).denominator)
    log_dk = Fraction(log_dk_num, 10 ** 6)
    assert log_nat(disc, 12, False) < lu <= log_dk
    pole = (2 * h * sum(g) ** 2) / (cfg["d"] * R0)
    m1 = cfg["n"] * Fraction(24675, 10000) + Fraction(13863, 10000)
    m2 = cfg["n"] * Fraction(42072, 10000) + Fraction(32899, 10000)
    arch = (1 - f_rat[1]) * (m1 / h + m2 / h ** 2)
    ceiling = log_dk - cfg["n"] * C_LOWER - 1 + pole + arch
    c_fp = -((-S * ceiling).numerator // (S * ceiling).denominator)
    # per-witness FP floors, prefix cumulative
    w_fp_list = []
    for p in sorted(agg):
        lb, ub = log_nat(p, 8, False), log_nat(p, 8, True)
        f_min = max(Fraction(0), min(f_step(lb), f_step(ub)))
        term = (4 * agg[p] * lb / (p + 1)) * f_min
        w_fp_list.append((S * term).numerator // (S * term).denominator)
    w_fp = sum(w_fp_list)
    cum, K = 0, None
    for i, w in enumerate(w_fp_list, 1):
        cum += w
        if cum - c_fp > S:
            K = i
            break
    assert K is not None and w_fp > c_fp
    sub_w_fp = sum(w_fp_list[:K])
    return dict(g=g, R0=R0, sum_g=sum(g), log_dk_num=log_dk_num, log_dk=log_dk,
                pole=pole, arch=arch, ceiling=ceiling, c_fp=c_fp, w_fp=w_fp,
                K=K, sub_w_fp=sub_w_fp,
                p_sub_max=sorted(agg)[K - 1],
                mult_sub=sum(agg[p] for p in sorted(agg)[:K]))


def main():
    for name, want in PINNED.items():
        got = hashlib.sha256((D / name).read_bytes()).hexdigest()
        assert got == want, (name, got, want)
    print("source_shas=PASS", len(PINNED))
    subset = (D / "lane118_poitou_subset.lean").read_text()
    marker = "/-! === lane118 lane5: Poitou consumption"
    assert subset.count(marker) == 1
    prefix = subset[:subset.index(marker)]
    assert "def gammaLog4piLower" in prefix and "certWeightLowerFP" in prefix
    assert "certT10sub" not in prefix and "sorry" not in prefix
    print("prefix=patched_lane116_via_lane118_subset_truncation PASS")

    for cfg in SLICES:
        log = (D / cfg["log"]).read_text()
        recs = [(int(p), int(r)) for p, r in
                re.findall(r"^PAIRED p=(\d+) r=(\d+) e=0 alpha=", log, re.M)]
        assert len(recs) == cfg["records"] and len(set(recs)) == len(recs)
        assert f"paired0={cfg['records']} skipped=0" in log and "EXIT:0" in log
        agg = Counter(p for p, _ in recs)
        export = json.loads((D / cfg["export"]).read_text())
        assert export["degree"] == cfg["n"]
        disc = abs(int(export["fieldDisc"]))
        m = slice_math(cfg, agg, disc)
        wit_lines = []
        for p in sorted(agg):
            wit_lines.append(
                f"  {{ p := {p}, m := 1, alphaNorm := {p}, "
                f"kind := WitnessKind.principal, mult := {agg[p]} }}")
        body = ",\n".join(wit_lines)
        name = cfg["name"]
        suffix = f"""/-! === lane119-7: BDDFCertData literal {cfg['tag']} (next after t10) ===

  Generated by drafts/lane119_delta_gen.py; do not edit by hand.
  Prefix above is drafts/lane116_poitou.lean with the lane118
  ceiling/fixed-point patch applied in-copy (extracted byte-exact
  from sha-pinned drafts/lane118_poitou_subset.lean before its
  suffix; canonical PoitouBDDFCert.lean / PoitouLinkage.lean
  untouched, patch application is a separate main decision).
  Corrected ceiling: logDKUpper - n*(3108/1000) - r1 + pole + arch;
  checker margin clause is the 2^20 fixed-point comparison.

  - witnesses: {len(agg)} entries aggregated by p (m=1, principal,
    alphaNorm=p, mult sums to {cfg['records']}) from the
    {cfg['records']} PAIRED records of drafts/{cfg['log']}
    sha256 {PINNED[cfg['log']]} (GHA {cfg['run']}). Alpha fields are
    present in this log and exact-reverified (norm/integrality/
    A(r)=0 mod p, GP) by drafts/lane119_delta_verify.py.
  - n={cfg['n']}, r1=1, B={cfg['B']}, d={cfg['d']}=2^(B+1) (RowData).
  - fieldDisc={export['fieldDisc']} from drafts/{cfg['export']}
    sha256 {PINNED[cfg['export']]}; logDKUpper={m['log_dk_num']}/1000000
    >= logNatUpper(|disc|,12) exactly (verifier-checked); soundness
    of logNatUpper as a log bound is LogSound L3.5, still owed.
  - step g discretises plateau {cfg['plateau']} exactly:
    M={cfg['M']}, h={cfg['h_num']}/{cfg['h_den']}, height={cfg['H']},
    R0={m['R0']}, sum g={m['sum_g']}, pole={dec(m['pole'])},
    archUpper={dec(m['arch'])}.
  - Exact fixed-point values (verifier-recomputed): ceiling
    {dec(m['ceiling'])}, C_fp={m['c_fp']}, W_fp(full)={m['w_fp']},
    scaled margin {m['w_fp'] - m['c_fp']} (FP margin
    {dec(Fraction(m['w_fp'] - m['c_fp'], S))} <= exact margin).
    Subset cert = first {m['K']} entries by p (p <= {m['p_sub_max']},
    mult sum {m['mult_sub']}), W_fp={m['sub_w_fp']}, scaled margin
    {m['sub_w_fp'] - m['c_fp']} > 2^20, minimal such prefix.
  - No margin decide asserted: kernel cost at {m['K']}-entry subset /
    {len(agg)}-entry full list is untested; #eval lines below give
    compiled-code values for slot comparison. delta_paid=0,
    poitou_owed=1, grh=1, closes=0: gamma-lemma, LogSound, fDom,
    witnessData/w5 and 22 linkage fields remain owed; a checker
    PASS would validate arithmetic only. -/

namespace Lane119Delta{name}

open PoitouBDDF PoitouLinkageNs

/-- {cfg['tag']} witness list: {len(agg)} entries aggregated by p from
    {cfg['records']} exact-verified PAIRED records (mult sums to
    {cfg['records']}), sorted by p ascending. -/
def witnesses{name} : List BDDFWitness :=
[
{body}
]

/-- Concrete BDDFCertData literal ({cfg['tag']}), full witness list. -/
def cert{name} : BDDFCertData :=
  {{ n := {cfg['n']}
    r1 := 1
    d := {cfg['d']}
    B := {cfg['B']}
    logDK_num := {m['log_dk_num']}
    logDK_den := 1000000
    M := {cfg['M']}
    g := fun i => min (i.val + 1) (min ({cfg['M']} - i.val) {cfg['H']})
    h_num := {cfg['h_num']}
    h_den := {cfg['h_den']}
    logTerms := 8
    witnesses := witnesses{name} }}

/-- Priced subset cert: first {m['K']} witnesses by p, exact margin
    > 1 (fixed-point scaled margin {m['sub_w_fp'] - m['c_fp']} > 2^20).
    Kernel decide on this subset is the priced next slot step,
    deliberately not asserted here. -/
def cert{name}sub : BDDFCertData :=
  {{ cert{name} with witnesses := witnesses{name}.take {m['K']} }}

example : cert{name}.witnesses.length = {len(agg)} := by decide
example : cert{name}.witnesses.all checkWitnessValid = true := by decide
example : cert{name}sub.witnesses.length = {m['K']} := by decide
example : {cfg['ker']} + cert{name}.B ≤ {cfg['t']} - 3 := by decide
example : cert{name}.d = 2 ^ (cert{name}.B + 1) := by decide

end Lane119Delta{name}

/- Expected #eval values (exact verifier): check full/sub = true,
   W_fp full/sub = {m['w_fp']} / {m['sub_w_fp']}, C_fp = {m['c_fp']},
   lengths {len(agg)} / {m['K']}, mult sum {cfg['records']}. -/
#eval PoitouBDDF.checkBDDFMargin Lane119Delta{name}.cert{name}
#eval PoitouBDDF.checkBDDFMargin Lane119Delta{name}.cert{name}sub
#eval PoitouBDDF.certWeightLowerFP Lane119Delta{name}.cert{name}
#eval PoitouBDDF.certWeightLowerFP Lane119Delta{name}.cert{name}sub
#eval PoitouBDDF.poitouCeilingUpperFP Lane119Delta{name}.cert{name}
#eval Lane119Delta{name}.cert{name}.witnesses.length
#eval Lane119Delta{name}.cert{name}.witnesses.foldl (fun acc w => acc + w.mult) 0
"""
        out = D / f"lane119_delta_{cfg['tag']}.lean"
        out.write_text(prefix + suffix)
        sha = hashlib.sha256(out.read_bytes()).hexdigest()
        print(f"{cfg['tag']} entries={len(agg)} mult_sum={cfg['records']} "
              f"K={m['K']} p_sub_max={m['p_sub_max']} mult_sub={m['mult_sub']} "
              f"ceiling={dec(m['ceiling'])} C_fp={m['c_fp']} W_fp={m['w_fp']} "
              f"sub_W_fp={m['sub_w_fp']} fp_margin={dec(Fraction(m['w_fp']-m['c_fp'], S))} "
              f"sub_fp_margin={dec(Fraction(m['sub_w_fp']-m['c_fp'], S))} "
              f"logDK_num={m['log_dk_num']} file={out.name} sha256={sha}")
    print("RESULT lane119_delta_gen slices=t11,c13 lean_checked=0 "
          "delta_paid=0 poitou_owed=1 grh=1 closes=0")
    print("EXIT:0")
    return 0


if __name__ == "__main__":
    sys.exit(main())
