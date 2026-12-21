#!/usr/bin/env python3
"""t9 all 16 ker combos: witness registry. NO heavy CAS.

Labels whole: t9 Branch A GRH-conditional (bnfinit uncertified),
kerDim=s=4, threshold 6, slack B9=2, cond1=0, kerSigmaDim=1,
isoUsed=0, clgp order 2, export sha256 pinned below.
Enumerates all 2^4=16 combos c in F2^4 of kernelBasis columns,
ambient support = {i : (kernelBasis*c)_i = 1}, verifies
localMatrix * support = 0 for every combo, distinctness, and
group closure. Exact Mumford witnesses (u | v^2-h over Q,
h = 1+4*sum_{i=1}^{17} y^i, gcd(u,h)=1, u separable) are
registered only where proved:
  0000  u=1            v=0      trivial
  1001  u=y            v=-1     D0, support = export d0 {2,5,6,8}
  1000  u=y^2-y+1      v=2y-1   extra (delta_t9_extra_row.py,
                                 square cert w rechecked here)
  0001  u=y^3-y^2+y    v=2y-1   product D0*extra (coords add)
Resolved span dim 2, unresolved dim 4-2=2 <= B9=2 counting.
Remaining 12 combos: NO witness claimed, incl. enlarged-Gamma
targets T1=(1,0,1,1), T2=(0,0,1,0); cond1 repair NOT claimed
(registered witnesses are off-target), delta_class<=2 NOT
proved by this alone (Route2a identification + theory fields
owed). --table prints all 16 rows.
"""
import copy, hashlib, itertools, json, sys
from fractions import Fraction as F

PATH = "drafts/t9_selmer_fast_v3.json"
SHA256 = "7158fdeed7a26e31b9d76d8a582a68ae8c85eb6c061512a6cd0512bd43521944"
TARGETS = {(1, 0, 1, 1): "T1", (0, 0, 1, 0): "T2"}
# coords -> (u coeffs low->high, v coeffs low->high, label)
WITNESSES = {
    (0, 0, 0, 0): ([1], [0], "trivial"),
    (1, 0, 0, 1): ([0, 1], [-1], "D0"),
    (1, 0, 0, 0): ([1, -1, 1], [-1, 2], "extra"),
    (0, 0, 0, 1): ([0, 1, -1, 1], [-1, 2], "D0*extra"),
}
# square cert for extra: w^2*(a1*a2)*z^2 == 1-z+z^2 (mod g)
W_EXTRA = [F(1), F(0), F(2), F(0), F(2), F(0), F(2), F(0), F(1, 2),
           F(1), F(-1, 2), F(1, 2), F(-1, 2), F(1, 2), F(-1, 2),
           F(1, 2), F(1, 4)]


def trim(p):
    p = list(p)
    while len(p) > 1 and p[-1] == 0:
        p.pop()
    return p


def pmul(a, b):
    c = [F(0)] * (len(a) + len(b) - 1)
    for i, x in enumerate(a):
        for j, y in enumerate(b):
            c[i + j] += x * y
    return trim(c)


def pmod(a, m):
    a = [F(x) for x in a]
    while len(a) >= len(m) and any(a):
        k = len(a) - len(m)
        coef = a[-1] / m[-1]
        for i in range(len(m)):
            a[k + i] -= coef * m[i]
        a = trim(a)
    return a


def pgcd(a, b):
    a, b = trim([F(x) for x in a]), trim([F(x) for x in b])
    while any(b):
        a, b = b, pmod(a, b)
    return a


def rank(rows):
    rows = [r[:] for r in rows if any(r)]
    if not rows:
        return 0
    r = 0
    for c in range(len(rows[0])):
        p = next((i for i in range(r, len(rows)) if rows[i][c]), None)
        if p is None:
            continue
        rows[r], rows[p] = rows[p], rows[r]
        for i in range(len(rows)):
            if i != r and rows[i][c]:
                rows[i] = [x ^ y for x, y in zip(rows[i], rows[r])]
        r += 1
    return r


def analyse(d, witnesses=WITNESSES, w_extra=W_EXTRA):
    assert d["t"] == 9 and d["degree"] == 17 and d["branch"] == "A"
    assert d["kerDim"] == 4 and d["threshold"] == 6 and d["slack"] == 2
    assert d["isoUsed"] == 0 and d["clgpOrder"] == 2
    assert d["d0Coords"] == [1, 0, 0, 1]
    amb = d["ambientDim"]
    assert amb == 32 and len(d["kernelBasis"]) == amb
    assert len(d["localMatrix"]) == amb
    kb = [[d["kernelBasis"][i][j] for i in range(amb)] for j in range(4)]
    assert rank(kb) == 4
    M = d["localMatrix"]
    combos = list(itertools.product([0, 1], repeat=4))
    assert len(combos) == 16
    rows = []
    seen = set()
    for c in combos:
        vec = [sum(c[j] * kb[j][i] for j in range(4)) % 2
               for i in range(amb)]
        support = tuple(i for i, x in enumerate(vec) if x)
        assert support not in seen, "distinct"
        seen.add(support)
        assert all(sum(a * b for a, b in zip(row, vec)) % 2 == 0
                   for row in M), ("in_ker", c)
        rows.append((c, support))
    # group closure: xor of supports = support of coords sum
    sup = dict(rows)
    for c1, c2 in itertools.product(combos, repeat=2):
        s = tuple(sorted(set(sup[c1]) ^ set(sup[c2])))
        assert s == sup[tuple(a ^ b for a, b in zip(c1, c2))]
    # D0 anchor
    assert list(sup[(1, 0, 0, 1)]) == [i for i, x in enumerate(d["d0"]) if x]
    # exact Mumford witnesses
    h = [F(1)] + [F(4)] * 17
    for c, (u, v, label) in witnesses.items():
        assert c in sup, ("witness_coords", c)
        assert u[-1] == 1 and len(v) <= max(1, len(u) - 1), label
        if u == [1]:
            assert c == (0, 0, 0, 0) and sup[c] == ()
            continue
        diff = pmul([F(x) for x in v], [F(x) for x in v])
        diff = [(diff[i] if i < len(diff) else F(0)) - h[i]
                for i in range(len(h))]
        assert pmod(diff, [F(x) for x in u]) == [F(0)], ("mumford", label)
        assert len(pgcd(u, h)) == 1, ("gcd_u_h", label)
        du = [F(i * u[i]) for i in range(1, len(u))]
        assert len(pgcd(u, du)) == 1, ("separable", label)
    # product witness coords/support are sums of factors
    assert tuple(a ^ b for a, b in zip((1, 0, 0, 1), (1, 0, 0, 0))) \
        == (0, 0, 0, 1)
    assert sup[(0, 0, 0, 1)] == tuple(sorted(
        set(sup[(1, 0, 0, 1)]) ^ set(sup[(1, 0, 0, 0)])))
    # extra square certificate mod g = z^17+4(z^16+...+1)
    g = [F(4)] * 17 + [F(1)]
    lhs = pmul(w_extra, w_extra)
    for i in sup[(1, 0, 0, 0)]:
        gen = [F(int(n), int(q)) for n, q in d["ambientGeneratorCoeffs"][i]]
        lhs = pmul(lhs, gen)
    lhs = pmul(lhs, [F(0), F(0), F(1)])
    assert pmod(lhs, g) == [F(1), F(-1), F(1)], "extra_square_cert"
    # resolved span / unresolved counting; targets unresolved
    resolved = [list(c) for c in witnesses if any(c)]
    resolved_dim = rank(resolved)
    assert resolved_dim == 2
    unresolved_dim = d["kerDim"] - resolved_dim
    assert unresolved_dim == 2 <= d["slack"]
    assert not (set(TARGETS) & set(witnesses)), "target_witness_claimed"
    return rows, resolved_dim, unresolved_dim


def main():
    raw = open(PATH, "rb").read()
    assert hashlib.sha256(raw).hexdigest() == SHA256, "export_sha_drift"
    d = json.loads(raw)
    rows, resolved_dim, unresolved_dim = analyse(d)
    if "--table" in sys.argv:
        for c, support in rows:
            tag = WITNESSES[c][2] if c in WITNESSES else \
                TARGETS.get(c, "unresolved")
            print("combo=%s support=%s witness=%s" % (
                "".join(map(str, c)),
                ",".join(map(str, support)) or "-", tag))
    if "--self-test" in sys.argv:
        muts = 0
        bad_w = W_EXTRA[:]; bad_w[0] += 1
        bad_reg = dict(WITNESSES)
        bad_reg[(0, 0, 1, 0)] = ([1, -1, 1], [-1, 2], "planted_T2")
        cases = [dict(w_extra=bad_w), dict(witnesses=bad_reg)]
        for kw in cases:
            try:
                analyse(d, **kw)
            except AssertionError:
                muts += 1
        for fn in [lambda x: x["localMatrix"][8].__setitem__(
                       1, x["localMatrix"][8][1] ^ 1),
                   lambda x: x.__setitem__("slack", 1),
                   lambda x: x.__setitem__("d0Coords", [1, 0, 0, 0]),
                   lambda x: x["kernelBasis"][1].__setitem__(
                       0, x["kernelBasis"][1][0] ^ 1)]:
            m = copy.deepcopy(d)
            try:
                fn(m); analyse(m)
            except AssertionError:
                muts += 1
        assert muts == 6, muts
        print(f"RESULT t9_all_ker_witnesses selftest=1 "
              f"mutations_rejected={muts}")
    print("RESULT t9_all_ker_witnesses t=9 combos=16 in_ker=16 "
          f"witnessed={len(WITNESSES)} resolved_dim={resolved_dim} "
          f"unresolved_dim={unresolved_dim} B9=2 pays_counting=1 "
          "targets_T1_T2_witnessed=0 cond1_repair_claimed=0 grh=1 "
          f"delta_class_proved=0 sha256={SHA256[:12]}")
    return 0


if __name__ == "__main__":
    sys.exit(main())
# Friction: witness registry is only the resolved span <D0,extra>
# (4 of 16 combos); the other 12, incl. targets T1/T2, have no
# exact witness and must not inherit one by closure. Rule: closure
# products of registered witnesses are registered explicitly with
# their own Mumford check; every other combo stays unresolved
# until an exact-verifier record names its coords. Measure: next
# artefact = witness/target record changing witnessed count or
# resolved_dim, 0 new ker-counting sheets.
