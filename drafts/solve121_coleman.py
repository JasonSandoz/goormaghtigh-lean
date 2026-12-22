#!/usr/bin/env python3
"""Lane3 Coleman fusion: execute true-ann instance t7/t8/C13.

Independent recomputation (does NOT import true_ann_intersection.analyse)
from the paired Coleman D0-log + Stoll cond2 JSON artefacts:
  ortho: every kernel row . logD0 == 0 mod 3^prec
  gate:  t7/C13 Branch B A(2)=sum_{j<g} a_j 2^j != 0 mod 3 (hol trunc);
         t8 Branch A alpha0 != 0 mod 3
  cond1: kerSigmaDim==0, sigmaD0 != 0, sigmaD0 in span_F2(imSigmaBasis)
  cond2: Y cap span_F2(imSigmaBasis) subset {0, sigmaD0}, pi2Gamma={0,sigmaD0},
         claimed cond2 is True
Slice-true-Ann (modulo labelled theory: Stoll Thm2.1, Coleman ID, GRH
where flagged) iff all hold. This is NOT a Lean promotion: fused t8
Lean PASS (GHA 51151868211, sha cdf94c94...ae51b, rehashed here),
labels 11/11 presence/digest only, rows 87-97 OPEN 11/11, row98 absent,
cert_instances=0 => promotions=0, closes=0. Mutations per curve must
kill slice promotion. RESULT line always; missing RESULT = failure.
"""
import copy, hashlib, itertools, json, os, sys
HERE = os.path.dirname(os.path.abspath(__file__))
PAIRS = {7: ("coleman_t7_p3_logD0_export.json", "stoll_q_c7_export.json"),
         8: ("coleman_t8_p3_logD0_export_v2.json", "stoll_q_t8_export.json"),
         13: ("coleman_t13_p3_logD0_export.json", "stoll_q_c13_export.json")}
FUSED_SHA = "cdf94c9457b6fac19fe0c7a0fe4f37cd5aa04273d9e684313b11b095169ae51b"

def span_f2(basis, n):
    out = set()
    for mask in range(1 << len(basis)):
        v = [0]*n
        for i, b in enumerate(basis):
            if mask >> i & 1: v = [x ^ y for x, y in zip(v, b)]
        out.add(tuple(v))
    return out

def parse(c):
    if c.get("schema") == "coleman_d0/v2":
        return c["genus"], c["prec"], c["D0_log_row_mod"], c["kernel_basis_full_mod"], \
               c["kernel_dim"], c["named_gate_row"]["alpha_full"], "alpha0"
    return c["genus"], c["prec"], c["log_matrix_mod"][0], c["annihilator_rows_mod"], \
           c["kernel_dim"], c["gate_row"]["coeffs_mod"], "A2"

def gate(g, kind, row):
    return row[0] % 3 if kind == "alpha0" else sum(a*pow(2, j, 3) for j, a in enumerate(row[:g])) % 3

def analyse(t, c, s):
    g, prec, log, kern, kdim, grow, kind = parse(c)
    mod = 3**prec
    assert len(log) == 2*g and len(grow) == 2*g, (t, len(log), g)
    dots = [sum(a*b for a, b in zip(r, log)) % mod for r in kern]
    ortho = all(d == 0 for d in dots)
    gv = gate(g, kind, grow)
    sig = s["sigma"]; Y = [tuple(y) for y in s["Y"]]; amb = len(Y[0])
    span = span_f2(sig["imSigmaBasis"], amb)
    d0 = tuple(sig["sigmaD0"]); zero = tuple([0]*amb)
    inter = set(Y) & span
    cond1 = sig["kerSigmaDim"] == 0 and any(d0) and d0 in span
    cond2 = inter <= {zero, d0}
    pi2 = {tuple(v) for v in sig["pi2Gamma"]} == {zero, d0}
    claimed = s.get("cond2") is True
    slice_ann = bool(ortho and gv != 0 and cond1 and cond2 and pi2 and claimed
                     and len(kern) == kdim)
    return dict(t=t, genus=g, prec=prec, kernel_dim=kdim, kernel_rows=len(kern),
                ortho=int(ortho), gate_kind=kind, gate=gv,
                gate_pass_rows=sum(1 for r in kern if gate(g, kind, r) != 0),
                s=sig["s"], cond1=int(cond1), cond2=int(cond2), pi2=int(pi2),
                claimed=int(claimed), inter=len(inter), slice_ann=int(slice_ann),
                grh=s["header"].get("grh"))

def load(t):
    cf, sf = PAIRS[t]
    return (json.load(open(os.path.join(HERE, cf))),
            json.load(open(os.path.join(HERE, sf))))

def mutations(t, c, s):
    """Each mutation must kill slice_ann (or ortho). Returns dict name->killed."""
    out = {}
    m = copy.deepcopy(c)  # gate kill: alpha0->3 (t8) / A(2) shift (B: a0+=1 flips A2 by1; set a0 so A2=0)
    if t == 8: m["named_gate_row"]["alpha_full"][0] = 3
    else:
        g = m["genus"]; row = m["gate_row"]["coeffs_mod"]
        row[0] = (row[0] - gate(g, "A2", row)) % 3
    out["gate"] = not analyse(t, m, s)["slice_ann"]
    m = copy.deepcopy(c)  # ortho perturb kernel row last coeff
    key = "kernel_basis_full_mod" if t == 8 else "annihilator_rows_mod"
    m[key][0][-1] += 1
    out["ortho"] = not analyse(t, m, s)["ortho"]
    m = copy.deepcopy(s); m["cond2"] = False
    out["claimed"] = not analyse(t, c, m)["slice_ann"]
    # cond2: add a span class outside {0,d0} to Y if one exists (s>=2: t8/C13;
    # t7 s=1 span={0,d0} exactly, so instead corrupt pi2Gamma)
    span = span_f2(s["sigma"]["imSigmaBasis"], len(s["Y"][0]))
    d0 = tuple(s["sigma"]["sigmaD0"]); zero = tuple([0]*len(s["Y"][0]))
    outside = [v for v in span if v not in (zero, d0)]
    m = copy.deepcopy(s)
    if outside: m["Y"].append(list(outside[0])); name = "cond2_Y"
    else: m["sigma"]["pi2Gamma"] = [list(zero)]; name = "pi2"
    out[name] = not analyse(t, c, m)["slice_ann"]
    return out

def main():
    rows, muts = {}, {}
    for t in (7, 8, 13):
        c, s = load(t); rows[t] = analyse(t, c, s); muts[t] = mutations(t, c, s)
        r = rows[t]
        print("RESULT solve121_coleman t=%(t)d genus=%(genus)d prec=%(prec)d "
              "kernel_dim=%(kernel_dim)d rows=%(kernel_rows)d ortho=%(ortho)d "
              "gate=%(gate_kind)s:%(gate)d gate_pass_rows=%(gate_pass_rows)d s=%(s)d "
              "cond1=%(cond1)d cond2=%(cond2)d pi2=%(pi2)d claimed=%(claimed)d "
              "inter=%(inter)d slice_true_ann=%(slice_ann)d grh=%(grh)s" % r)
        print("  mutations_killed=%s" % ",".join("%s:%d" % kv for kv in muts[t].items()))
    fused = open(os.path.join(HERE, "lane117_coleman_t8_promotion.lean"), "rb").read()
    fused_ok = hashlib.sha256(fused).hexdigest() == FUSED_SHA
    labels = fused.decode().count("labelDigests8")  # def + use; 11 entries checked in lane122
    slice_all = all(r["slice_ann"] for r in rows.values())
    mut_all = all(all(m.values()) for m in muts.values())
    # Promotion conjunction: slice_ann AND fused AND labels AND cert_instance
    # AND rows87-97 discharged AND row98. Last three are 0 (lane121/122) =>
    # promotions=0 regardless of slice result. Never count presence-only.
    promotions = int(slice_all and fused_ok and False)  # cert_instances=0
    ok = slice_all and mut_all and fused_ok
    print("RESULT solve121_coleman slice_true_ann_t7_t8_C13=%d mutations=%d/%d "
          "fused_sha_ok=%d fused_pass_gha=51151868211 labels=11/11_presence_only "
          "rows87_97_open=11/11 row98=0 cert_instances=0 promotions=%d "
          "true_ann_fused=0 closes=0 EXIT:%d"
          % (slice_all, sum(sum(m.values()) for m in muts.values()),
             sum(len(m) for m in muts.values()), fused_ok, promotions, 0 if ok else 1))
    print("ceiling: slice-true-Ann modulo Stoll/Coleman theory fields + GRH(C13); "
          "t7 VALIDATION-ONLY label travels; no curve/leaf closed, nothing uploadable")
    return 0 if ok else 1

if __name__ == "__main__":
    sys.exit(main())
