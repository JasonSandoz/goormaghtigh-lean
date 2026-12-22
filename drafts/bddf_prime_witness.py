#!/usr/bin/env python3
"""BDDF alpha-witness verifier: independent exact check of prime reduction.

Scope: this file only. No git/Lean/heavy CAS. DELTA lane only.
Labels whole: Goormaghtigh R1.H2, K=Q[z]/(g_{2t}),
g_{2t}=z^{2t-1}+4(z^{2t-2}+...+1), n=2t-1, signature (1,t-1),
2 totally ramified. BDDF/Miller route needs, for a certified set P
of prime ideals, [p] in G_S+2Cl_S(K) so p splits in the putative
unramified degree-d=2^(B+1) extension. Principal witnesses are
sufficient, not necessary: this verifier checks exactly that
sufficient shape and nothing stronger. delta_paid=0 always: the
exact BDDF/Poitou inequality constants and the prime-sum ceiling
are owed elsewhere; verified witnesses alone pay no delta_class.

Criterion (exact, pure Python, no PARI trust): record (t,p,r,alpha),
alpha=A(z)/den in the power basis, certifies (alpha)=(p,z-r) if
  1. p is prime, g_{2t}(r) = 0 mod p (degree-1 prime above p);
  2. p does not divide index [O_K:Z[z]] (so O_K/pO_K = F_p[z]/(g)
     and (p,z-r) is the prime ideal labelled by r; if index is
     unknown the record is UNVERIFIED, never silently passed);
  3. alpha is integral: den=1 (alpha in Z[z] subset O_K), or the
     characteristic polynomial of multiplication-by-alpha has
     integer coefficients, checked exactly via trace power sums
     Tr(alpha^i), i=1..n, plus Newton identities for its
     coefficients e_k (integral_via_traces; the old Faddeev-
     LeVerrier charpoly_integral is kept only as a self-test
     reference -- it cost ~326 ms/rec at n=27, den=2 on every
     t14 record, vs ~38k plain-int ops for trace-Newton);
  4. alpha in (p,z-r): p not | den and A(r) = 0 mod p;
  5. |N_{K/Q}(alpha)| = p exactly (integer Bareiss determinant of
     the multiplication matrix; |det A_mat| = p*den^n).
Then (alpha) subseteq (p,z-r) with equal indices |N(alpha)|=p=
N(p,z-r), so (alpha)=(p,z-r) and [p]=0 in Cl(K), a fortiori
[p] in G_S+2Cl_S(K). Every check is finite exact arithmetic,
Lean-consumable in principle; no bnf flag is trusted.

Inputs:
  --log FILE    GP batch log lines: REDUCED p=<p> r=<r> alpha=<expr>
                expr = Mod(poly, g) | poly in x | Pol([coeffs])
  --json FILE   JSON list or JSONL of {t,p,r,alpha_coeffs,index?},
                alpha_coeffs ascending [[num,den],...] or rationals
  --p P --r R --alpha "c0,c1,..."   single record, coeffs ascending
  --t T (default 12)  --index I (default: read t12 export 2048
                when t=12 and no --index given; else unknown)
Exit: 0 all records verified, 1 any rejected/unverified,
2 no records / usage. RESULT line last on every path; missing
RESULT = verifier did not run. Duplicate (t,p,r) records are
deduplicated before counting (overlapping substages double-count).
Friction: GP alpha printed as Mod(poly,g) with rational coeffs --
parser must not assume integer coeffs or a bare polynomial; a
witness with p|den or p|index is unverifiable in this shape, not
false, and must be counted separately from genuine rejections.
"""
import argparse, json, re, sys
from fractions import Fraction
from pathlib import Path

# ---------- exact arithmetic ----------

def is_prime(p):
    if p < 2: return False
    for q in (2, 3, 5, 7, 11, 13, 17, 19, 23, 29, 31, 37):
        if p % q == 0: return p == q
    d, s = p - 1, 0
    while d % 2 == 0: d //= 2; s += 1
    # deterministic for p < 3.3e24; plenty for BDDF B0 ranges
    for a in (2, 3, 5, 7, 11, 13, 17, 19, 23, 29, 31, 37):
        x = pow(a, d, p)
        if x in (1, p - 1): continue
        for _ in range(s - 1):
            x = x * x % p
            if x == p - 1: break
        else: return False
    return True

def gmod(r, p, n):
    """g_{2t}(r) mod p, n=2t-1: r^n + 4*(r^n-1)/(r-1), r=1 case direct."""
    if (r - 1) % p == 0: return (1 + 4 * n) % p
    a = pow(r, n, p)
    return (a + 4 * (a - 1) * pow(r - 1, -1, p)) % p

def reduce_mod_g(coeffs, n):
    """Reduce integer poly (ascending) mod g=z^n+4*sum_{i<n} z^i."""
    c = list(coeffs) + [0] * max(0, n - len(coeffs))
    for k in range(len(c) - 1, n - 1, -1):
        if c[k]:
            # z^k = z^(k-n)*z^n = -4*sum_{i=0}^{n-1} z^(i+k-n)
            for i in range(n): c[i + k - n] -= 4 * c[k]
            c[k] = 0
    return c[:n]

def mult_matrix(A, n):
    """Integer matrix of multiplication by A(z), power basis, columns."""
    cols = []
    for j in range(n):
        prod = [0] * j + list(A)
        cols.append(reduce_mod_g(prod, n))
    return [[cols[j][i] for j in range(n)] for i in range(n)]

def bareiss_det(M):
    n = len(M); A = [row[:] for row in M]; sign = 1; prev = 1
    for k in range(n - 1):
        if A[k][k] == 0:
            piv = next((i for i in range(k + 1, n) if A[i][k]), None)
            if piv is None: return 0
            A[k], A[piv] = A[piv], A[k]; sign = -sign
        for i in range(k + 1, n):
            for j in range(k + 1, n):
                A[i][j] = (A[i][j] * A[k][k] - A[i][k] * A[k][j]) // prev
            A[i][k] = 0
        prev = A[k][k]
    return sign * A[n - 1][n - 1]

_TRACE_CACHE = {}

def _power_traces(n):
    """[Tr(z^j) for j=0..n-1] for g=z^n+sum_{j<n} c_j z^j, c_j=4,
    derived in-code from g's coefficients via Newton identities
    for g itself (e_k=(-1)^k c_{n-k}), not hardcoded values.
    Check n=27: s_0=27, s_1=-4, s_2=8, s_3=-28."""
    if n not in _TRACE_CACHE:
        c = [4] * n  # c_j for j < n
        e = [1] + [(-1) ** k * c[n - k] for k in range(1, n)]
        s = [n]
        for k in range(1, n):
            # k e_k = sum_{i<k} (-1)^{i-1} e_{k-i} s_i + (-1)^{k-1} s_k
            val = k * e[k] - sum((-1) ** (i - 1) * e[k - i] * s[i]
                                 for i in range(1, k))
            s.append((-1) ** (k - 1) * val)
        _TRACE_CACHE[n] = s
    return _TRACE_CACHE[n]

def integral_via_traces(A, den, n):
    """alpha=A(z)/den (A integer coeffs ascending) integral iff
    char poly x^n-e_1 x^{n-1}+...+(-1)^n e_n of mult-by-alpha
    has all e_k in Z. Newton: e_0=1,
    e_k=(1/k) sum_{i=1}^k (-1)^{i-1} e_{k-i} p_i, p_i=Tr(alpha^i).
    (p_i in Z alone would not suffice -- Newton divides by k;
    the e_k denominator check is the exact one, equivalent to
    charpoly_integral.) p_i from B_i=A^i mod g over Z iterated
    by convolution+reduce_mod_g, p_i=(sum_j B_i[j] Tr(z^j))/den^i.
    Early exit on first non-integer e_k. Exact, no PARI trust."""
    if den == 0: raise ValueError("den=0")
    if den == 1 or den == -1: return True  # A(z)/+-1 in Z[z] subset O_K
    A = reduce_mod_g(list(A), n) if len(A) > n else \
        list(A) + [0] * (n - len(A))
    s = _power_traces(n)
    B = list(A)  # B_k = A^k mod g, updated at end of step k
    p = [None]  # p[i] for i>=1, 1-indexed
    e = [Fraction(1)]
    den_pow = 1
    for k in range(1, n + 1):
        den_pow *= den
        p.append(Fraction(sum(B[j] * s[j] for j in range(n)), den_pow))
        ek = sum((-1) ** (i - 1) * e[k - i] * p[i]
                 for i in range(1, k + 1)) / k
        if ek.denominator != 1: return False
        e.append(ek)
        if k < n:
            prod = [0] * (2 * n - 1)
            for i, bi in enumerate(B):
                if bi:
                    for j, aj in enumerate(A):
                        if aj: prod[i + j] += bi * aj
            B = reduce_mod_g(prod, n)
    return True

def charpoly_integral(A, den, n):
    """alpha=A(z)/den integral iff char poly of mult-by-alpha in Z[x].
    Faddeev-LeVerrier over Q. SELF-TEST REFERENCE ONLY: verify()
    uses integral_via_traces (this was >=94% of t14 verifier
    wall time: n Fraction n x n matmuls per record)."""
    M = [[Fraction(v, den) for v in row] for row in mult_matrix(A, n)]
    Mk = [[Fraction(1) if i == j else Fraction(0) for j in range(n)]
          for i in range(n)]
    coeffs = []
    for k in range(1, n + 1):
        Mk = [[sum(M[i][m] * Mk[m][j] for m in range(n)) for j in range(n)]
              for i in range(n)]
        c = -sum(Mk[i][i] for i in range(n)) / k
        coeffs.append(c)
        if c.denominator != 1: return False
        for i in range(n): Mk[i][i] += c
    return True

# ---------- record verification ----------

def verify(t, p, r, coeffs, index):
    """coeffs: ascending Fractions. Returns (status, reason).
    status in {VERIFIED, REJECTED, UNVERIFIED}."""
    n = 2 * t - 1
    if not is_prime(p): return "REJECTED", "p_not_prime"
    r %= p
    if gmod(r, p, n) != 0: return "REJECTED", "r_not_root_mod_p"
    if index is None: return "UNVERIFIED", "index_unknown"
    if index % p == 0: return "UNVERIFIED", "p_divides_index"
    if all(c == 0 for c in coeffs): return "REJECTED", "alpha_zero"
    if len(coeffs) > n:  # reduce representative mod g over Q
        den0 = 1
        for c in coeffs: den0 = den0 * c.denominator // _gcd(den0, c.denominator)
        A0 = [int(c * den0) for c in coeffs]
        coeffs = [Fraction(v, den0) for v in reduce_mod_g(A0, n)]
    den = 1
    for c in coeffs: den = den * c.denominator // _gcd(den, c.denominator)
    A = [int(c * den) for c in coeffs] + [0] * (n - len(coeffs))
    if den % p == 0: return "UNVERIFIED", "p_divides_denominator"
    if den > 1 and not integral_via_traces(A, den, n):
        return "REJECTED", "alpha_not_integral"
    if sum(a * pow(r, i, p) for i, a in enumerate(A)) % p != 0:
        return "REJECTED", "alpha_not_in_prime"
    det = bareiss_det(mult_matrix(A, n))
    if abs(det) != p * den ** n:
        return "REJECTED", f"norm_mismatch_absdet={abs(det)}_want={p * den ** n}"
    return "VERIFIED", "principal_prime_witness"

def _gcd(a, b):
    while b: a, b = b, a % b
    return a

# ---------- parsing ----------

def parse_gp_poly(expr):
    """GP alpha expression -> ascending Fraction coeffs.
    Accepts Mod(poly, g), Pol([c_hi,...,c_lo]), bare poly in x."""
    expr = expr.strip()
    m = re.match(r"Mod\((.*)\)$", expr, re.S)
    if m:  # split top-level comma: polynomial is first argument
        depth = 0; inner = m.group(1)
        for i, ch in enumerate(inner):
            depth += (ch == "(") - (ch == ")")
            if ch == "," and depth == 0:
                expr = inner[:i]; break
    m = re.match(r"Pol\(\[(.*)\]\)$", expr.strip(), re.S)
    if m:
        parts = [s.strip() for s in m.group(1).split(",") if s.strip()]
        return [Fraction(s) for s in reversed(parts)]
    expr = expr.replace(" ", "").replace("*x", "x")
    if not expr: raise ValueError("empty alpha")
    terms = re.findall(r"[+-]?[^+-]+", expr)
    coeffs = {}
    for term in terms:
        mm = re.fullmatch(r"([+-]?(?:\d+(?:/\d+)?)?)(?:x(?:\^(\d+))?)?", term)
        if not mm or term in ("+", "-"): raise ValueError(f"bad term {term!r}")
        coef_s, exp_s = mm.groups()
        if "x" not in term:
            coef, exp = Fraction(coef_s), 0
        else:
            coef = Fraction(coef_s) if coef_s not in ("", "+", "-") \
                else Fraction(-1 if coef_s == "-" else 1)
            exp = int(exp_s) if exp_s else 1
        coeffs[exp] = coeffs.get(exp, Fraction(0)) + coef
    return [coeffs.get(i, Fraction(0)) for i in range(max(coeffs) + 1)]

def records_from_log(path, t, index):
    recs = []
    for line in Path(path).read_text().splitlines():
        m = re.search(r"REDUCED\s+p=(\d+)\s+r=(\d+)\s+alpha=(.+)$", line)
        if m:
            recs.append((t, int(m.group(1)), int(m.group(2)),
                         parse_gp_poly(m.group(3)), index))
    return recs

def records_from_json(path, t, index):
    text = Path(path).read_text().strip()
    try: data = json.loads(text)
    except json.JSONDecodeError:
        data = [json.loads(l) for l in text.splitlines() if l.strip()]
    if isinstance(data, dict): data = [data]
    recs = []
    for d in data:
        coeffs = []
        for c in d["alpha_coeffs"]:
            coeffs.append(Fraction(c[0], c[1]) if isinstance(c, (list, tuple))
                          else Fraction(str(c)))
        recs.append((int(d.get("t", t)), int(d["p"]), int(d["r"]),
                     coeffs, d.get("index", index)))
    return recs

# ---------- self-test ----------

def self_test():
    # t=3, alpha=-1-z, N=3, p=3, r=2 (g(2)=0 mod 3, alpha(2)=0 mod 3)
    cases = [
        ((3, 3, 2, [Fraction(-1), Fraction(-1)], 8), "VERIFIED"),
        # t=12, alpha=z+1, N=g(-1)=3, p=3, r=2, index 2048
        ((12, 3, 2, [Fraction(1), Fraction(1)], 2048), "VERIFIED"),
        ((3, 3, 1, [Fraction(-1), Fraction(-1)], 8), "REJECTED"),   # r not root
        ((3, 3, 2, [Fraction(-3), Fraction(-1)], 8), "REJECTED"),   # unit, norm 1
        ((3, 3, 2, [Fraction(-2), Fraction(-2)], 8), "REJECTED"),   # scaled, norm 96
        ((3, 9, 2, [Fraction(-1), Fraction(-1)], 8), "REJECTED"),   # p composite
        ((12, 2, 0, [Fraction(1), Fraction(1)], 2048), "UNVERIFIED"),  # p|index
        ((3, 3, 2, [Fraction(-1), Fraction(-1)], None), "UNVERIFIED"),  # no index
        ((3, 3, 2, [Fraction(-1, 3), Fraction(-1, 3)], 8), "UNVERIFIED"),  # p|den
        ((3, 3, 2, [Fraction(-1, 2), Fraction(-1, 2)], 8), "REJECTED"),  # non-integral/norm
    ]
    for rec, want in cases:
        got, why = verify(*rec)
        assert got == want, (rec, got, why, want)
    # GP parsing: Mod form, bare poly, Pol form, rational coeffs
    assert parse_gp_poly("Mod(-x - 1, x^5 + 4*x^4 + 4)") == \
        [Fraction(-1), Fraction(-1)]
    assert parse_gp_poly("1/2*x^2 - x + 3") == \
        [Fraction(3), Fraction(-1), Fraction(1, 2)]
    assert parse_gp_poly("Pol([-1, -1])") == [Fraction(-1), Fraction(-1)]
    assert charpoly_integral([-1, -1, 0, 0, 0], 1, 5)
    assert not charpoly_integral([1, 0, 0, 0, 0], 2, 5)
    # trace-Newton (production) vs Faddeev-LeVerrier (reference):
    # traces derived from g coeffs; den=2 integral AND non-integral
    # cases both present so neither verdict is vacuous.
    assert _power_traces(27)[:4] == [27, -4, 8, -28]
    assert _power_traces(5) == [5, -4, 8, -28, 80]
    cross = [([-1, -1, 0, 0, 0], 1, 5), ([1, 0, 0, 0, 0], 2, 5),
             ([-1, -1, 0, 0, 0], 2, 5),  # den=2 non-integral
             ([-2, -2, -2, -2, 1], 2, 5),  # den=2 integral, not in Z[z]
             ([-2, -2, -2, -1, -1], 2, 5),  # den=2 integral
             ([1, 2, 3], 3, 5), ([0, 0, 0, 0, 1], 2, 5),
             ([4, -3, 2, -1, 5, -2, 1], 2, 7),
             ([4, -3, 2, -1, 5, -2, 1], 6, 7),
             ([1] + [0] * 26, 2, 27)]  # 1/2 at t14 shape: non-integral
    for A, den, n in cross:
        assert integral_via_traces(A, den, n) == \
            charpoly_integral(A, den, n), (A, den, n)
    assert integral_via_traces([-2, -2, -2, -2, 1], 2, 5)
    assert not integral_via_traces([-1, -1, 0, 0, 0], 2, 5)
    # den=2 non-integral mutation rejected for integrality itself,
    # not incidentally by the norm check
    assert verify(3, 3, 2, [Fraction(-1, 2), Fraction(-1, 2)], 8) == \
        ("REJECTED", "alpha_not_integral")
    print(f"RESULT bddf_prime_witness self_test=1 cases={len(cases)} "
          f"mutations_rejected=7 parse_ok=1 "
          f"trace_newton_cross={len(cross)} delta_paid=0 "
          f"exact_constants_owed=1")
    return 0

def main():
    ap = argparse.ArgumentParser()
    ap.add_argument("--t", type=int, default=12)
    ap.add_argument("--index", type=int)
    ap.add_argument("--log", type=Path)
    ap.add_argument("--json", type=Path)
    ap.add_argument("--p", type=int); ap.add_argument("--r", type=int)
    ap.add_argument("--alpha")
    ap.add_argument("--self-test", action="store_true")
    a = ap.parse_args()
    if a.self_test: return self_test()
    index = a.index
    if index is None and a.t == 12:
        exp = Path("drafts/t12_selmer_fast_v3.json")
        if exp.exists(): index = int(json.loads(exp.read_text())["index"])
    recs = []
    if a.log: recs += records_from_log(a.log, a.t, index)
    if a.json: recs += records_from_json(a.json, a.t, index)
    if a.p is not None:
        coeffs = [Fraction(s) for s in a.alpha.split(",")]
        recs.append((a.t, a.p, a.r, coeffs, index))
    seen, uniq = set(), []
    for rec in recs:
        key = (rec[0], rec[1], rec[2] % rec[1])
        if key not in seen: seen.add(key); uniq.append(rec)
    if not uniq:
        print("RESULT bddf_prime_witness records=0 verified=0 "
              "fail=no_records delta_paid=0 exact_constants_owed=1")
        return 2
    counts = {"VERIFIED": 0, "REJECTED": 0, "UNVERIFIED": 0}
    for t, p, r, coeffs, idx in uniq:
        status, why = verify(t, p, r, coeffs, idx)
        counts[status] += 1
        print(f"{status} t={t} p={p} r={r % p} why={why}")
    ok = counts["VERIFIED"] == len(uniq)
    print(f"RESULT bddf_prime_witness records={len(uniq)} "
          f"dupes_dropped={len(recs) - len(uniq)} "
          f"verified={counts['VERIFIED']} rejected={counts['REJECTED']} "
          f"unverified={counts['UNVERIFIED']} pass={int(ok)} "
          f"delta_paid=0 exact_constants_owed=1 grh_label=retained")
    return 0 if ok else 1

if __name__ == "__main__":
    sys.exit(main())
