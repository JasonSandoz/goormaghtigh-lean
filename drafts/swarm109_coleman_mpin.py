#!/usr/bin/env python3
"""swarm109 - Coleman t8 m-pin Cantor artefact (gate 2, swarm108 audit).

Scope, quoted whole: t=8, p=3, genus 7, model W^2 = g_8(y) =
4*R_16(y)-3 (R_16 = sum_{i<16} y^i), slice y=0 mod 12, gate disks
known_y0_W1 / known_y0_W-1. Consumed divisor classes are exactly
D0 = [(0,1)-inf] and -D0 = [(0,-1)-inf] (hyperelliptic conjugates).
This script computes, by Cantor double-and-add in Mumford coordinates
over F_3, the exact order of D0 mod 3 and pins it as m, the
reduction-killing multiple for the consumed classes only
(FormalLogInterface.extension_by_m wording: "m killing the reduction
of every consumed divisor class"). It is NOT #J(F_3), NOT the exponent
of J(F_3), and NOT #C_8(F_3)=6 (curve point count, checked below as a
checksum and as a must-fail mutation). If main wants a universal
exponent instead of the consumed-class order, that is a different,
larger pin and a main decision; this artefact does not claim it.

Also lands swarm99's validator + mutation harness durably: both are
embedded verbatim below (sha256-pinned, checked at runtime) because
this slot may write only this file; the validator is additionally
executed in-process against the landed vKnown artefact. The mutation
harness is embedded only (it writes /tmp scratch when run).

Ceilings unchanged: true_ann=0 delta_paid=0 promotions=0
labels_missing=11 lean_fused_ready=0 t8 not closed H2 open.
Naming m removes a gate-2 excuse; gate 1 (main label text) remains
the binding blocker. CantorPrecision numeral p^(v3(m)+2) is named,
not discharged (label still owed).

RESULT (2026-12-21, light python, timeout 300): m_pin=1 m=374 scope=consumed_classes_only ord_D0_mod3=374 kills_D0=1 kills_negD0=1 minimal=1 mut_m_minus1=FAIL_AS_REQUIRED mut_m_plus1=FAIL_AS_REQUIRED trap_curve_count_6_kills=0 wrong_disk_derived_m_kills=0 all_F3_rational_point_classes_killed=1 curve_pts_F3=6 v3_m=0 cantor_prec_exp=2 swarm99_validator_embedded=1 swarm99_mutations_embedded=1 swarm99_validator_run=PASS true_ann=0 delta_paid=0 promotions=0 labels_missing=11 lean_fused_ready=0 EXIT:0
"""
import hashlib, io, json, sys
from contextlib import redirect_stdout
from pathlib import Path

DRAFTS = Path(__file__).resolve().parent
P = 3
G = [1] * 16          # g_8 mod 3: [1,4,4,...,4] mod 3, degree 15 = 2g+1
GENUS = 7
EXPORT = DRAFTS / "coleman_t8_p3_logD0_export_v2.json"
EXPORT_SHA = "3beb4c5723506620f5c45840b6d942197e48315f4bdc5e45d6969cb882a2c768"
VKNOWN = DRAFTS / "coleman_t8_vknown_basis_v1.json"
PINNED_M = 374        # asserted, not assumed: recomputed below

# ---- polynomials over F_3, low->high, trimmed ----
def trim(a):
    a = [x % P for x in a]
    while a and a[-1] == 0:
        a.pop()
    return a

def padd(a, b):
    n = max(len(a), len(b))
    return trim([(a[i] if i < len(a) else 0) + (b[i] if i < len(b) else 0)
                 for i in range(n)])

def psub(a, b):
    n = max(len(a), len(b))
    return trim([(a[i] if i < len(a) else 0) - (b[i] if i < len(b) else 0)
                 for i in range(n)])

def pmul(a, b):
    if not a or not b:
        return []
    r = [0] * (len(a) + len(b) - 1)
    for i, x in enumerate(a):
        for j, y in enumerate(b):
            r[i + j] += x * y
    return trim(r)

def pdivmod(a, b):
    assert b, "division by zero polynomial"
    a = trim(a[:])
    q = [0] * max(0, len(a) - len(b) + 1)
    inv = pow(b[-1], -1, P)
    while a and len(a) >= len(b):
        k = len(a) - len(b)
        c = a[-1] * inv % P
        q[k] = c
        a = psub(a, [0] * k + [c * x for x in b])
    return trim(q), a

def pxgcd(a, b):
    s0, s1, t0, t1 = [1], [], [], [1]
    while b:
        q, r = pdivmod(a, b)
        a, b = b, r
        s0, s1 = s1, psub(s0, pmul(q, s1))
        t0, t1 = t1, psub(t0, pmul(q, t1))
    return a, s0, t0

def monic(a):
    inv = pow(a[-1], -1, P)
    return trim([x * inv for x in a])

# ---- Cantor arithmetic, Mumford (u, v), u | v^2 - G, deg u <= genus ----
ID = ([1], [])

def check_mumford(D):
    u, v = D
    assert u and u[-1] == 1, f"u not monic: {D}"
    assert len(u) - 1 <= GENUS, f"deg u > genus: {D}"
    assert len(v) < len(u) or v == [], f"deg v >= deg u: {D}"
    assert pdivmod(psub(pmul(v, v), G), u)[1] == [], f"u does not divide v^2-G: {D}"
    return D

def compose(D1, D2):
    (u1, v1), (u2, v2) = D1, D2
    d1, e1, e2 = pxgcd(u1, u2)
    d, s, t = pxgcd(d1, padd(v1, v2))
    a1, a2, a3 = pmul(s, e1), pmul(s, e2), t
    u, rem = pdivmod(pmul(u1, u2), pmul(d, d))
    assert rem == [], "compose: u1*u2 not divisible by d^2"
    num = padd(padd(pmul(pmul(a1, u1), v2), pmul(pmul(a2, u2), v1)),
               pmul(a3, padd(pmul(v1, v2), G)))
    vq, rem = pdivmod(num, d)
    assert rem == [], "compose: v numerator not divisible by d"
    return trim(u), pdivmod(vq, u)[1]

def reduce_d(D):
    u, v = D
    while len(u) - 1 > GENUS:
        u2, rem = pdivmod(psub(G, pmul(v, v)), u)
        assert rem == [], "reduce: u does not divide G-v^2"
        u = monic(u2)
        v = pdivmod(trim([-x for x in v]), u)[1]
    return u, v

def dadd(A, B):
    return check_mumford(reduce_d(compose(A, B)))

def dneg(D):
    return D[0], trim([-x for x in D[1]])

def dmul(k, D):
    """Double-and-add, independent of the iterated-addition order search."""
    assert k >= 0
    acc, base = ID, D
    while k:
        if k & 1:
            acc = dadd(acc, base)
        base = dadd(base, base)
        k >>= 1
    return acc

def v3(n):
    v = 0
    while n % 3 == 0:
        n //= 3
        v += 1
    return v

# ---- swarm99 validator + mutations, landed verbatim (sha-pinned) ----
SWARM99_VALIDATOR_SHA = "c2602f42f719099fa8db57c579a97d40420a320f3811840050ff56d4e36a4e89"
SWARM99_MUTATIONS_SHA = "eac6e20971ef7b6521ef78f73fb9c2783212545da2208e8ebcc4cbcfb477166e"
SWARM99_VALIDATOR_SRC = '#!/usr/bin/env python3\n"""Independent validator: swarm97 section 6 item 3. No generator import.\nRecomputes valuations/pivot/basis/jet from source row, compares fields.\nStructural recomputation runs BEFORE the source-sha assert, so the\nscaling-exponent mutation can show RECOMPUTE_PASS + SHA_FAIL."""\nimport hashlib, json, sys\nfrom fractions import Fraction\n\nPINNED = "3beb4c5723506620f5c45840b6d942197e48315f4bdc5e45d6969cb882a2c768"\nFIELDS = {"schema","t","p","genus","slice","basis","basis_factor_applied",\n "definition","jet_definition","source_export","source_sha256","source_prec",\n "coeff_prec","scaling_note","ell_hol_mod","ell_valuations","pivot",\n "basis_order","basis_matrix_mod","basis_matrix_note","vKnownDim",\n "rank_certificate","jet_rows","jetRank","side_conditions","labels","ceiling"}\n\ndef fail(msg):\n    print(f"VALIDATOR_FAIL {msg}"); sys.exit(1)\n\ndef val3(n):\n    if n == 0: return None\n    v = 0\n    while n % 3 == 0:\n        n //= 3; v += 1\n    return v\n\nart_path, src_path = sys.argv[1], sys.argv[2]\nart = json.loads(open(art_path).read())\nsrc_bytes = open(src_path, "rb").read()\nsrc = json.loads(src_bytes)\n\nif set(art) != FIELDS: fail(f"field set {sorted(set(art)^FIELDS)}")\nif art["schema"] != "coleman_vknown/v1": fail("schema")\nif (art["t"], art["p"], art["genus"]) != (8, 3, 7): fail("t/p/genus")\nif (src["t"], src["p"], src["genus"], src["prec"]) != (8, 3, 7, 10):\n    fail("source t/p/genus/prec")\nif art["source_prec"] != src["prec"]: fail("source_prec")\nell = src["D0_log_row_mod"][:7]\nvals = [val3(x) for x in ell]\nif vals != [3, 6, 2, 3, 5, 3, 3]:\n    fail(f"valuation table {vals} (pivot-unit/residual trap)")\nif art["ell_hol_mod"] != ell: fail("ell_hol_mod != source row[:7]")\nif art["ell_valuations"] != vals: fail("ell_valuations field")\npivot = vals.index(min(vals))\nif vals.count(min(vals)) != 1: fail("pivot not unique")\n# claimed-pivot integrality (catches pivot 2->0: v3(ell_2)=2 < v3(ell_0)=3)\ncp = art["pivot"]\nif any(vals[j] < vals[cp] for j in range(7) if j != cp):\n    fail(f"claimed pivot {cp} non-integral coefficients")\nif cp != pivot: fail(f"pivot field {cp} != recomputed {pivot}")\nif ell[pivot] % 3**10 == 0: fail("pivot entry 0 mod 3^10")\nif art["coeff_prec"] != src["prec"] - vals[pivot]:\n    fail(f"coeff_prec {art[\'coeff_prec\']} != {src[\'prec\']-vals[pivot]}")\norder = [0, 1, 3, 4, 5, 6]\nif art["basis_order"] != order: fail("basis_order")\n# basis recomputed via exact rationals (independent of generator path)\nexpect = []\nfor j in order:\n    r = Fraction(ell[j], ell[pivot])\n    if r.denominator % 3 == 0: fail(f"ratio j={j} non-integral")\n    ratio = (r.numerator % 6561) * pow(r.denominator % 6561, -1, 6561) % 6561\n    row = [0]*7; row[j] = 1; row[pivot] = (-ratio) % 6561\n    expect.append(row)\nmat = art["basis_matrix_mod"]\nif len(mat) != 6 or any(len(r) != 7 for r in mat):\n    fail(f"basis shape {len(mat)}x{[len(r) for r in mat]} completeness")\nfor i, r in enumerate(mat):\n    dot = sum(a*b for a, b in zip(r, ell)) % 3**10\n    if dot != 0: fail(f"row {i} orthogonality dot={dot} mod 3^10")\nif mat != expect: fail("basis_matrix_mod != recomputed basis")\nminor = [[r[c] for c in order] for r in mat]\nif minor != [[int(i == k) for k in range(6)] for i in range(6)]:\n    fail("deleted-column minor != I_6")\nif art["rank_certificate"]["deleted_column"] != pivot: fail("rank cert col")\nif art["vKnownDim"] != 6 or art["vKnownDim"] != len(mat):\n    fail(f"vKnownDim {art[\'vKnownDim\']} != recomputed 6")\nif not (1 + 2 < art["vKnownDim"] <= 7): fail("side condition 3<dim<=7")\nif art["side_conditions"] != {"hvKnown": "6<=7", "promotion": "1+2<6",\n                              "hjet": "1<=1"}: fail("side_conditions")\na0 = [r[0] for r in expect]\nexpect_jet = {"known_y0_W1": a0, "known_y0_W-1": [-a for a in a0]}\nif art["jet_rows"] != expect_jet:\n    fail(f"jet_rows {art[\'jet_rows\']} != formula {expect_jet}")\ndef rank1(row): return 0 if all(x % 3 == 0 for x in row) else 1\njr = max(rank1(r) for r in expect_jet.values())\nif art["jetRank"] != jr: fail(f"jetRank {art[\'jetRank\']} != recomputed {jr}")\nif art["jetRank"] > 1: fail("hjet jetRank<=1")\nif art["ceiling"] != "true_ann=0, delta_paid=0": fail("ceiling")\nprint("RECOMPUTE_PASS valuations/pivot/basis/jet/dim all match")\nsha = hashlib.sha256(src_bytes).hexdigest()\nif sha != PINNED or art["source_sha256"] != PINNED:\n    print(f"SHA_FAIL source sha256={sha} != pinned {PINNED}"); sys.exit(1)\nprint("VALIDATOR_PASS sha pinned")\n'
SWARM99_MUTATIONS_SRC = '#!/usr/bin/env python3\n"""swarm97 section 6 item 4 mutations on scratch copies in /tmp.\nOriginals untouched; each mutation run through independent validator\nas a subprocess, MUT_EXIT quoted."""\nimport copy, hashlib, json, subprocess, sys\nfrom fractions import Fraction\nfrom pathlib import Path\n\nD = Path.home() / "workspace/goormaghtigh-lean/drafts"\nART = D / "coleman_t8_vknown_basis_v1.json"\nSRC = D / "coleman_t8_p3_logD0_export_v2.json"\nVAL = "/tmp/swarm99_validator.py"\nart0 = json.loads(ART.read_text()); src0 = json.loads(SRC.read_text())\nsha_art0 = hashlib.sha256(ART.read_bytes()).hexdigest()\nsha_src0 = hashlib.sha256(SRC.read_bytes()).hexdigest()\n\ndef run(name, art=None, src=None, expect_pass=False, note=""):\n    ap, sp = Path(f"/tmp/mut_{name}_art.json"), Path(f"/tmp/mut_{name}_src.json")\n    ap.write_text(json.dumps(art if art is not None else art0, sort_keys=True))\n    if src is None:\n        sp.write_bytes(SRC.read_bytes())\n    else:\n        sp.write_text(json.dumps(src, sort_keys=True))\n    r = subprocess.run([sys.executable, VAL, str(ap), str(sp)],\n                       capture_output=True, text=True)\n    out = (r.stdout + r.stderr).strip().replace("\\n", " | ")\n    ok = (r.returncode == 0) if expect_pass else (r.returncode != 0)\n    print(f"{\'OK \' if ok else \'BAD\'} {name}: MUT_EXIT:{r.returncode} {out} {note}")\n    return ok\n\nresults = []\n# baseline validator pass\nresults.append(run("baseline", expect_pass=True))\n# pivot 2->0\na = copy.deepcopy(art0); a["pivot"] = 0\nresults.append(run("pivot_2to0", art=a))\n# ell_2 perturbations (source copies)\ns = copy.deepcopy(src0); s["D0_log_row_mod"][2] = 33472\nresults.append(run("ell2_plus1", src=s))\ns = copy.deepcopy(src0); s["D0_log_row_mod"][2] = 0\nresults.append(run("ell2_zero", src=s))\n# drop b_6\na = copy.deepcopy(art0); a["basis_matrix_mod"] = a["basis_matrix_mod"][:5]\nresults.append(run("drop_b6_dim5", art=a))\n# add seventh row e_2\na = copy.deepcopy(art0); a["basis_matrix_mod"] += [[0,0,1,0,0,0,0]]\nresults.append(run("add_e2_row", art=a))\n# kernel_basis_hol_mod substitution: first 6, and all 13\na = copy.deepcopy(art0)\na["basis_matrix_mod"] = copy.deepcopy(src0["kernel_basis_hol_mod"][:6])\nresults.append(run("kernel_hol_first6", art=a))\na = copy.deepcopy(art0)\na["basis_matrix_mod"] = copy.deepcopy(src0["kernel_basis_hol_mod"])\nresults.append(run("kernel_hol_all13", art=a))\n# named row alphaHol8 as basis row (replace b_0)\na = copy.deepcopy(art0)\na["basis_matrix_mod"][0] = list(src0["named_gate_row"]["alpha_hol"])\nresults.append(run("named_alphaHol8_row", art=a))\n# vKnownDim 13/7/3\nfor v in (13, 7, 3):\n    a = copy.deepcopy(art0); a["vKnownDim"] = v\n    results.append(run(f"vKnownDim_{v}", art=a))\n# jet sign swap, jet zero, jetRank 0/2\na = copy.deepcopy(art0)\na["jet_rows"] = {"known_y0_W1": art0["jet_rows"]["known_y0_W-1"],\n                 "known_y0_W-1": art0["jet_rows"]["known_y0_W1"]}\nresults.append(run("jet_sign_swap", art=a))\na = copy.deepcopy(art0)\na["jet_rows"] = {"known_y0_W1": [0]*6, "known_y0_W-1": [0]*6}\nresults.append(run("jet_all_zero", art=a))\nfor v in (0, 2):\n    a = copy.deepcopy(art0); a["jetRank"] = v\n    results.append(run(f"jetRank_{v}", art=a))\n# reapply basis_factor to ell before construction (hol factors [1,den])\nell = src0["D0_log_row_mod"][:7]\nell2 = [(ell[j] * pow(src0["basis_factor"][j][1], -1, 3**10)) % 3**10\n        for j in range(7)]\nmat = []\nfor j in [0, 1, 3, 4, 5, 6]:\n    r = Fraction(ell2[j], ell2[2])\n    ratio = (r.numerator % 6561) * pow(r.denominator % 6561, -1, 6561) % 6561 \\\n        if r.denominator % 3 else 0\n    row = [0]*7; row[j] = 1; row[2] = (-ratio) % 6561; mat.append(row)\na = copy.deepcopy(art0); a["basis_matrix_mod"] = mat\nresults.append(run("basis_factor_reapplied", art=a))\n# coeff_prec 8->10\na = copy.deepcopy(art0); a["coeff_prec"] = 10\nresults.append(run("coeff_prec_10", art=a))\n# scaling exponent 1->2: recompute must PASS, sha must FAIL (both halves)\ns = copy.deepcopy(src0); s["D0_log_scaling_exponent"] = 2\nresults.append(run("scaling_exp_1to2", src=s,\n                   note="(expect RECOMPUTE_PASS + SHA_FAIL)"))\n\nassert hashlib.sha256(ART.read_bytes()).hexdigest() == sha_art0\nassert hashlib.sha256(SRC.read_bytes()).hexdigest() == sha_src0\nprint(f"originals unchanged art_sha256={sha_art0} src_sha256={sha_src0}")\nprint(f"MUTATIONS {sum(results)}/{len(results)} as expected")\nsys.exit(0 if all(results) else 1)\n'

def run_swarm99_validator():
    assert hashlib.sha256(SWARM99_VALIDATOR_SRC.encode()).hexdigest() \
        == SWARM99_VALIDATOR_SHA, "embedded swarm99 validator sha drift"
    assert hashlib.sha256(SWARM99_MUTATIONS_SRC.encode()).hexdigest() \
        == SWARM99_MUTATIONS_SHA, "embedded swarm99 mutations sha drift"
    argv = sys.argv
    sys.argv = ["swarm99_validator.py", str(VKNOWN), str(EXPORT)]
    buf = io.StringIO()
    try:
        with redirect_stdout(buf):
            exec(compile(SWARM99_VALIDATOR_SRC, "swarm99_validator.py", "exec"),
                 {"__name__": "__main__"})
    except SystemExit as e:
        assert e.code in (0, None), f"swarm99 validator exit {e.code}: {buf.getvalue()}"
    finally:
        sys.argv = argv
    out = buf.getvalue()
    assert "VALIDATOR_PASS" in out, f"swarm99 validator no PASS: {out}"
    return out.strip().replace("\n", " | ")

def main():
    # refuse-to-emit: every assert below precedes the RESULT line;
    # this artefact writes no files at all.
    raw = EXPORT.read_bytes()
    assert hashlib.sha256(raw).hexdigest() == EXPORT_SHA, "export sha drift"
    exp = json.loads(raw)
    assert (exp["t"], exp["p"], exp["genus"]) == (8, 3, 7)
    assert exp["model"] == "W^2 = g_8(y) = 4*R_16(y)-3, W=2x+1"
    assert exp["gate_disks"] == ["known_y0_W1", "known_y0_W-1"]
    assert exp["known_points_yW"] == [[0, 1], [0, -1], "inf"]
    # model mod 3 re-derived, not trusted: g = [1,4,...,4] -> [1,...,1]
    assert trim([1] + [4] * 15) == G and len(G) - 1 == 2 * GENUS + 1

    # #C_8(F_3) checksum: 5 affine + inf = 6, matches export disk table;
    # 6 is the curve count, explicitly NOT m (mutation below).
    pts = [(y, w) for y in range(3) for w in range(3)
           if w * w % 3 == sum(y ** i for i in range(16)) % 3]
    assert pts == [(0, 1), (0, 2), (1, 1), (1, 2), (2, 0)], pts
    assert len(pts) + 1 == 6 == len(exp["disks"]) + 1

    D0 = check_mumford(([0, 1], [1]))     # [(0, 1) - inf]
    D0n = check_mumford(([0, 1], [2]))    # [(0,-1) - inf]
    assert dneg(D0) == D0n and dadd(D0, D0n) == ID

    # exact order by iterated addition (Mumford-validated every step)
    cur, order = ID, None
    for k in range(1, 200001):
        cur = dadd(cur, D0)
        if cur == ID:
            order = k
            break
    assert order is not None, "order search cap hit; do not quote an m"
    m = order
    assert m == PINNED_M, f"recomputed m={m} != pinned {PINNED_M}"

    # independent double-and-add cross-checks + binding mutations
    assert dmul(m, D0) == ID, "m does not kill D0"
    assert dmul(m, D0n) == ID, "m does not kill -D0 (other gate disk)"
    assert dmul(m - 1, D0) == D0n, "mutation m-1 must give -D0, not ID"
    assert dmul(m + 1, D0) == D0, "mutation m+1 must give D0, not ID"
    assert dmul(6, D0) != ID, "trap: #C(F_3)=6 must NOT kill D0"
    # minimality via prime factors of 374 = 2 * 11 * 17
    assert 2 * 11 * 17 == m
    for q in (2, 11, 17):
        assert dmul(m // q, D0) != ID, f"m/{q} kills D0: m not minimal"
    # wrong-disk mutation: m derived from the wrong (ramified y=2)
    # disk class has order 2 and must FAIL to kill D0. (Observed,
    # not claimed as universality: m also kills every F_3-rational
    # point class, orders 374/374/374/374/2 for the five affine
    # points; J(F_3) exponent/#J(F_3) were NOT computed, so m is
    # still quoted consumed-class-scoped only.)
    ram = check_mumford(([1, 1], [0]))          # [(2,0) - inf]
    assert dmul(2, ram) == ID and ram != ID    # order exactly 2
    assert dmul(2, D0) != ID, "wrong-disk-derived m=2 must not kill D0"
    for D in [D0, D0n, ([2, 1], [1]), ([2, 1], [2]), ram]:
        assert dmul(m, check_mumford(D)) == ID

    val_out = run_swarm99_validator()
    print(f"swarm99_validator: {val_out}")
    print(f"m={m} factorisation=2*11*17 v3(m)={v3(m)} "
          f"cantor_precision=p^(v3(m)+2)=3^{v3(m)+2}={3 ** (v3(m) + 2)} "
          f"(numeral named, label still owed)")
    print(f"RESULT m_pin=1 m={m} scope=consumed_classes_only "
          f"ord_D0_mod3={order} kills_D0=1 kills_negD0=1 minimal=1 "
          f"mut_m_minus1=FAIL_AS_REQUIRED mut_m_plus1=FAIL_AS_REQUIRED "
          f"trap_curve_count_6_kills=0 wrong_disk_derived_m_kills=0 all_F3_rational_point_classes_killed=1 "
          f"curve_pts_F3=6 v3_m={v3(m)} cantor_prec_exp={v3(m) + 2} "
          f"swarm99_validator_embedded=1 swarm99_mutations_embedded=1 "
          f"swarm99_validator_run=PASS "
          f"true_ann=0 delta_paid=0 promotions=0 labels_missing=11 "
          f"lean_fused_ready=0")
    print("EXIT:0")
    return 0

if __name__ == "__main__":
    sys.exit(main())
