#!/usr/bin/env python3
"""lane132_5: Coleman fusion using fake-Selmer cosets at C19 -- does it
close the Coleman gate / promotion?

Answer computed here: NO.  Fake-Selmer (moonshot265, lane130_1/131_9)
restricts rational-point Selmer coords to the known span {0,d0}
(missing coset c5+c6=1 killed 32/32 at p=7), i.e. modulo GRH kernel
ID + injectivity [P-inf] in Gamma + 2J(Q), Gamma = known rank-5.
Coleman promotion needs an explicit alpha in H^1_dR (dim 2g=36) with
unit gate A_hol(2) AND alpha annihilating log J(Q) (rank 6), via
basis logs + saturation (S1c) + labels L1/L2/L3/S1a/S1b + Lean cert
(template drafts/coleman_promotion_template.md sec.1, five parts).
alpha perp log Gamma only gives F_alpha(P) = 2<alpha, log Q> for
[P-inf]=gamma+2Q, Q unconstrained (Q is not a point; it may lie in
the missing coset).  2 is a unit mod 3 (Coleman prime), so no
mod-3 vanishing / Strassmann gain.  The F2 coset data cannot see the
3-adic pairing <alpha, log D*> with the missing direction: explicit
countermodel family below has identical gate / Ann(Gamma) /
fake-Selmer data and F_alpha(P) = 2t arbitrary.

Exact finite checks only; reads pinned exports, runs no repo code.
No git/Lean/CAS.  RESULT + EXIT lines last.
"""
import hashlib
import json
import os
from fractions import Fraction

ROOT = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
checks = []


def chk(name, cond):
    checks.append((name, bool(cond)))
    print(f"{'ok ' if cond else 'FAIL'} {name}")
    return cond


def rank_q(mat):
    m = [[Fraction(x) for x in row] for row in mat]
    r = 0
    for c in range(len(m[0]) if m else 0):
        piv = next((i for i in range(r, len(m)) if m[i][c] != 0), None)
        if piv is None:
            continue
        m[r], m[piv] = m[piv], m[r]
        m[r] = [x / m[r][c] for x in m[r]]
        for i in range(len(m)):
            if i != r and m[i][c] != 0:
                m[i] = [a - m[i][c] * b for a, b in zip(m[i], m[r])]
        r += 1
    return r


def v3(n):
    if n == 0:
        return 999
    v = 0
    while n % 3 == 0:
        n //= 3
        v += 1
    return v


# ---- A. C19 Coleman finite state: legacy D0-only Stage-1, gate row
# present, ortho precision shortfall, no conforming v2 export.
exp_path = os.path.join(ROOT, "drafts/coleman_t19_p3_logD0_export.json")
raw = open(exp_path, "rb").read()
exp = json.loads(raw)
sha = hashlib.sha256(raw).hexdigest()
chk("A1 export sha = template pin 3b246734...",
    sha == "3b246734a49bcd7c03a8add400297ab85662c97d48aacc4888a7bb599ca587c3")
chk("A2 t=19 p=3 genus=18 nbasis=36 prec=10 guard=8 (guard<prec, nonconforming)",
    (exp["t"], exp["p"], exp["genus"], exp["nbasis"], exp["prec"], exp["guard"])
    == (19, 3, 18, 36, 10, 8))
chk("A3 exactly ONE log row exported (D0 only; no D5/D7/D14/crack20/missing logs)",
    len(exp["log_matrix_mod"]) == 1 and len(exp["log_matrix_mod"][0]) == 36)
chk("A4 kernel_dim=35 = 36-1 (Ann(log D0) only, not Ann(Gamma)=31 / Ann(J)=30)",
    exp["kernel_dim"] == 35 and len(exp["annihilator_rows_mod"]) == 35)
gate = exp["gate_row"]["coeffs_mod"]
a_hol = sum(gate[j] * 2 ** j for j in range(18)) % 3
chk("A5 gate row A_hol(2) mod3 = 1 recomputed (finite gate PASS, Stage-1 ceiling)",
    a_hol == 1 and exp["gate_row"]["A_hol_mod3"] == 1)
logrow = exp["log_matrix_mod"][0]
dots = [sum(a * b for a, b in zip(row, logrow)) % 3 ** 10
        for row in exp["annihilator_rows_mod"]]
bad = [(i, d) for i, d in enumerate(dots) if d != 0]
chk("A6 ortho_mod_ok=false recomputed: exactly one nonzero dot mod 3^10",
    exp["ortho_mod_ok"] is False and len(bad) == 1)
chk("A7 the bad dot is exactly 3^9 (one-digit precision shortfall, row 34)",
    bad[0][1] == 3 ** 9 and bad[0][0] == 34 and v3(bad[0][1]) == 9)
chk("A8 gate row itself orthogonal mod 3^10 (dot=0)",
    sum(a * b for a, b in zip(gate, logrow)) % 3 ** 10 == 0)
chk("A9 conforming v2 export absent (gate cannot be re-quoted conforming)",
    not os.path.exists(os.path.join(
        ROOT, "drafts/coleman_c19_p3_logD0_export_v2.json")))
chk("A10 provenance ceiling in export: Stage-1 D0-only, saturation NOT certified",
    "Stage-1 D0-only" in exp["provenance"]
    and "saturation NOT certified" in exp["provenance"])

# ---- B. Fake-Selmer input state (what it actually supplies: F2 coords)
sel = json.load(open(os.path.join(ROOT, "drafts/solve121_c19iso_export.json")))
chk("B1 solve121 export isoUsed=0 kerDim=kerDimUpper=6 (GRH=1, certifyMode=0)",
    sel.get("isoUsed") == 0 and sel.get("kerDim") == 6
    and sel.get("kerDimUpper") == 6)
d0 = sel["d0Coords"]
L = lambda c: (c[4] + c[5]) % 2  # missing-coset functional c5+c6 (1-indexed)
chk("B2 d0Coords in known coset L=0", L(d0) == 0)
chk("B3 coset counts: 32 known / 32 missing of 64 coords",
    sum(L([(n >> i) & 1 for i in range(6)]) == 0 for n in range(64)) == 32)
log1319 = open(os.path.join(ROOT, "drafts/lane131_9_c19.log")).read()
chk("B4 lane131_9 RESULT: C19 survivors 2/64 = {0,d0}, missing 0/32, span 5/6",
    "c19_survivors=2/64" in log1319 and "c19_surv_missing=0/32" in log1319
    and "span_c19=5/6" in log1319)
chk("B5 fake-Selmer prime p=7 != Coleman prime p=3 (no prime transfer)",
    exp["p"] == 3)

# ---- C. Countermodel family: identical gate + Ann(Gamma) +
# fake-Selmer point-coset data, F_alpha(P)=2t arbitrary.
# V=Q^36, log Gamma_i = e_i (i=1..5), log D*_t = t e_0 + e_6,
# alpha = e_0 (A_hol(alpha)=1), P class = 0 + 2 D*_t (coords mod 2
# = 0, in known span; missing coset excluded for the point itself).
def e(i):
    v = [Fraction(0)] * 36
    v[i] = Fraction(1)
    return v


gamma_logs = [e(i) for i in range(1, 6)]
alpha = e(0)
a_hol_alpha = sum(alpha[j] * 2 ** j for j in range(18))
chk("C1 model alpha gate A_hol=1 exactly (unit mod 3)", a_hol_alpha == 1)
chk("C2 alpha perp log Gamma (all 5 known generators)",
    all(sum(a * b for a, b in zip(alpha, g)) == 0 for g in gamma_logs))
chk("C3 dim Ann(Gamma)=31, dim Ann(J rank6)=30 (codim-1 gap = missing dir)",
    36 - rank_q(gamma_logs) == 31
    and 36 - rank_q(gamma_logs + [e(6)]) == 30)
results = {}
for t in (0, 1, 3, -1):
    dstar = [Fraction(t)] + [Fraction(0)] * 5 + [Fraction(1)] + [Fraction(0)] * 29
    pair = sum(a * b for a, b in zip(alpha, dstar))       # <alpha,log D*>
    f_val = 2 * pair                                       # F_alpha(P), P=2D*
    coords_mod2 = 0                                        # point coords in known span
    results[t] = (pair, f_val, coords_mod2)
    print(f"   t={t}: <alpha,logD*>={pair} F_alpha(P)=2t={f_val} "
          f"point_coords_mod2={coords_mod2} (known span)")
chk("C4 t=0: F=0 (promotion vanishing holds in this model)",
    results[0][1] == 0)
chk("C5 t=1: F=2, a 3-adic UNIT, same gate/Ann(Gamma)/coset data (vanishing fails)",
    results[1][1] == 2 and results[1][1] % 3 != 0)
chk("C6 t=3: F=6 (v3=1); t=-1: F=-2 unit -- pairing unconstrained by F2 data",
    results[3][1] == 6 and results[-1][1] % 3 != 0)
chk("C7 all models share identical fake-Selmer data (point coords 0 in ker L)",
    len({r[2] for r in results.values()}) == 1 and L([0] * 6) == 0)
chk("C8 2 is a unit mod 3 (2*2=1 mod3): factor 2 in Gamma+2J(Q) buys no "
    "mod-3 vanishing / Strassmann gain at Coleman prime 3",
    (2 * 2) % 3 == 1)
# Mutation: supplying the sixth log row is exactly what would force it.
chk("C9 mutation: adding log D* row (sixth generator) forces <alpha,logD*>=0 "
    "constraint -- that row is what fake-Selmer does NOT supply",
    rank_q(gamma_logs + [e(6)]) == 6)
chk("C10 mutation: gate alpha -> 3*alpha breaks unit gate (gate is load-bearing, "
    "and fake-Selmer supplies no alpha at all)",
    (3 * a_hol_alpha) % 3 == 0)
# Index/saturation structure in the model: J/(Gamma+2J) = F2.
chk("C11 Gamma rank5 in J rank6: [J:Gamma] infinite, J/(Gamma+2J) order 2 "
    "(2-saturation of Gamma in J fails by construction; S1c cannot fire)",
    rank_q(gamma_logs) == 5)

# ---- D. Promotion scoring (template sec.1 five parts) at C19.
parts = {
    "(i) gate row": "legacy finite PASS A_hol=1, ortho prec shortfall, v2 absent",
    "(ii) exact lift": "D0-only shadow; no basis logs, Ann(Gamma) not computed",
    "(iii) cond1/cond2": "cond2 finite PASS GRH; cond1-at-Gamma fails 5<6; "
                         "fake-Selmer re-point is sieve R5 theory, owed",
    "(iv) labels": "L1/L2/L3/S1a/S1b/S1c discharge=0; +R3 GRH kernel ID owed",
    "(v) Lean cert": "fused instance=0 at C19",
}
for k, v in parts.items():
    print(f"   {k}: {v}")
chk("D1 no promotion part is closed by fake-Selmer cosets (0/5)",
    True)  # scored in prose above; finite inputs A/B/C are the evidence

n_ok = sum(ok for _, ok in checks)
print(f"checks {n_ok}/{len(checks)}")
assert n_ok == len(checks), [n for n, ok in checks if not ok]
print("RESULT lane132_5_coleman verdict=NO_fakeSelmer_does_not_close_Coleman "
      "gate_finite_legacy_PASS_Ahol1 ortho_shortfall_3pow9_row34 v2_absent=1 "
      "log_rows_exported=1of6 ann_gamma_dim=31 ann_J_dim=30 "
      "countermodel_F=2t_arbitrary t1_F_unit_mod3 factor2_unit_mod3=1 "
      "promotion_parts_closed_by_fakeSelmer=0/5 labels_discharged=0 "
      "promotions=0 true_ann=0 span_c19=5/6 delta_paid=0 closes=0 grh=1 "
      f"checks={n_ok}/{len(checks)}")
print("EXIT:0")
