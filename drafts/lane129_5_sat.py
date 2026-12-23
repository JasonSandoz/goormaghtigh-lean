#!/usr/bin/env python3
"""Lane129-5 saturation next slice: t15 basis-Gamma witness cert.

Slice choice: t15 (s=5, Coleman ell=5, genus 14,
Gamma=<D0,D3,D6,D9,D15>, all orbit generators) over t12 (s=7,
ell=5, genus 11, two non-orbit hit generators, 19531 lines):
t15 needs 5 primes x 5 generators and its basis records are
pure orbit (u,v) pairs.  CAS sat5=1 was moonshot244 (coord
form, primes 19/29/37/47/71); lane128_9 table lists t15
saturation as CAS-only with s=5 basis logs missing, and
lane128_6 (t8) / lane128_9 (C13) witness certs do not cover
it.  New here: maximal-order witness form recomputed exact +
memory-bounded Lean shard emitted UNCHECKED.

Form (shared-b, lane128_6 design, extended to s=5/ell=5):
per prime p, N=#J(F_p)=5^k*m, 5∤m, W=5^(k-1)*m, banked
b_i = W*Dbar_i.  All five primes have k=1, so W=m=N/5 and
b_i lies in the order-5 Sylow; h_p := b_0 != 0, 5*h_p=0, and
b_i = c_{p,i}*h_p with c_{p,i} in F_5 (checkCoeffs).  The
5x5 coefficient matrix C=(c_{p,i}) is invertible mod 5
(explicit inverse, checkMatrix), so for every nonzero
e in F_5^5 some prime has dot(c_p,e) != 0, hence
sum e_i*b_i = dot(c_p,e)*h_p != 0 at that prime: all
781 lines of F_5^5 are covered WITHOUT enumerating line
combos in Lean (Python enumerates the 781 lines and the
dots; Lean checks 25 split checkGen theorems -- one big
smul each, W bitlen 58..84 -- plus 5 checkCoeffs and the
matrix inverse).  Since W*(sum e_i Dbar_i)=sum e_i b_i and
5*W=N annihilates J(F_p) (labelled transfer), covered lines
give Gamma cap 5*J(Q) = 5*Gamma, basis-only, modulo the
labelled transfer fields in the emitted Lean file.

Own Cantor arithmetic mirroring the emitted Lean definitions
and fuel (div/xgcd 64, reduction 32, mul 96 -- W at p=71 has
bitlen 84; poly ops iterative here, identical values).
Cross-checks: gp hyperellcharpoly N (labelled engine) +
direct #X(F_p) vs L coefficient + N*R=0 (1 random divisor
per prime) + orbit relations D0+D29=0 and 3*D0+D3+D9+D27=0
mod p + exact u|v^2-f_15 over Z per generator + Sage
Jacobian b_i verbatim (25/25).  Mutations 4/4 must be
detected.  Lean emitted UNCHECKED (no local Lean; GHA slot
owed, dispatch card in .md).

Run: PYTHONDONTWRITEBYTECODE=1 ~/miniforge3/envs/sage/bin/python -u drafts/lane129_5_sat.py
Scope only drafts/lane129_5_sat.*; no commit/dispatch/local Lean.
"""
import itertools
import random
import subprocess
import sys
import warnings
sys.dont_write_bytecode = True
warnings.filterwarnings("ignore")

GP = "/home/hatch/miniforge3/envs/sage/bin/gp"
T, ELL, GENUS = 15, 5, 14
# Basis generators (integer Mumford pairs; orbit reps, moonshot244):
# D0 u=y; D3 u=Phi3, v=2y+1; D6 u=Phi6, v=2y^2+1;
# D9 u=Phi9, v=2y+1 (9 | 2t-3); D15 u=Phi15, v=2y^5+1.
GENS = [("D0", [0, 1], [1]),
        ("D3", [1, 1, 1], [1, 2]),
        ("D6", [1, -1, 1], [1, 0, 2]),
        ("D9", [1, 0, 0, 1, 0, 0, 1], [1, 2]),
        ("D15", [1, -1, 0, 1, -1, 1, 0, -1, 1], [1, 0, 0, 0, 0, 2])]
PRIMES = [19, 29, 37, 47, 71]  # moonshot244 ell5 hits, re-derived here
FUEL_DIV, FUEL_XGCD, FUEL_RED, FUEL_MUL = 64, 64, 32, 96
ZERO = ([1], [])


# ---------- polynomials over F_p (values mirror the Lean definitions) ----------
def trim(a):
    a = list(a)
    while a and a[-1] == 0:
        a.pop()
    return a


def padd(p, a, b):
    n = max(len(a), len(b))
    return trim([((a[i] if i < len(a) else 0)
                  + (b[i] if i < len(b) else 0)) % p for i in range(n)])


def psub(p, a, b):
    n = max(len(a), len(b))
    return trim([((a[i] if i < len(a) else 0)
                  - (b[i] if i < len(b) else 0)) % p for i in range(n)])


def pmul(p, a, b):
    if not a or not b:
        return []
    r = [0] * (len(a) + len(b) - 1)
    for i, x in enumerate(a):
        if x:
            for j, y in enumerate(b):
                r[i + j] = (r[i + j] + x * y) % p
    return trim(r)


def lead(a):
    return a[-1] if a else 0


def invmod(p, x):
    return pow(x % p, p - 2, p)


def pdivmod(p, fuel, a, b):
    assert fuel > 0, "divmod fuel exhausted"
    if not b or len(a) < len(b):
        return [], trim(a)
    c = lead(a) * invmod(p, lead(b)) % p
    d = len(a) - len(b)
    a2 = psub(p, a, [0] * d + [(c * y) % p for y in b])
    q, r = pdivmod(p, fuel - 1, a2, b)
    return trim(padd(p, [0] * d + [c], q)), r


def pmod(p, a, b):
    return pdivmod(p, FUEL_DIV, a, b)[1]


def monic(p, a):
    if not a:
        return []
    inv = invmod(p, lead(a))
    return trim([(inv * x) % p for x in a])


def xgcd(p, fuel, a, b):
    assert fuel > 0, "xgcd fuel exhausted"
    if not b:
        return monic(p, a), [invmod(p, lead(a))], []
    q, r = pdivmod(p, FUEL_DIV, a, b)
    d, s, t = xgcd(p, fuel - 1, b, r)
    return d, t, psub(p, s, pmul(p, q, t))


def deriv(p, a):
    return trim([(i * a[i]) % p for i in range(1, len(a))])


def f_of(p):
    return trim([c % p for c in [1] + [4] * (2 * T - 1)])


# ---------- Cantor arithmetic, mirroring Lean ----------
def norm(p, D):
    u, v = D
    u = monic(p, u)
    v = pmod(p, v, u) if len(u) > 1 else []
    return (u, v)


def cantor_add(p, D1, D2):
    f, g = f_of(p), GENUS
    u1, v1 = D1
    u2, v2 = D2
    d1, e1, e2 = xgcd(p, FUEL_XGCD, u1, u2)
    d, c1, c2 = xgcd(p, FUEL_XGCD, d1, padd(p, v1, v2))
    s1, s2, s3 = pmul(p, c1, e1), pmul(p, c1, e2), c2
    u = pdivmod(p, FUEL_DIV, pmul(p, u1, u2), pmul(p, d, d))[0]
    num = padd(p, padd(p, pmul(p, pmul(p, s1, u1), v2),
                       pmul(p, pmul(p, s2, u2), v1)),
               pmul(p, s3, padd(p, pmul(p, v1, v2), f)))
    v = pmod(p, pdivmod(p, FUEL_DIV, num, d)[0], u)
    fuel = FUEL_RED
    while len(u) - 1 > g:
        assert fuel > 0, "reduction fuel exhausted"
        fuel -= 1
        u = monic(p, pdivmod(p, FUEL_DIV, psub(p, f, pmul(p, v, v)), u)[0])
        v = pmod(p, [(-x) % p for x in v], u) if len(u) > 1 else []
    return norm(p, (u, v))


def smul(p, n, D):
    fuel, acc, base = FUEL_MUL, ZERO, D
    while n:
        assert fuel > 0, "mul fuel exhausted"
        fuel -= 1
        if n % 2 == 1:
            acc = cantor_add(p, acc, base)
        base = cantor_add(p, base, base)
        n //= 2
    return acc


def valid_pair(p, D):
    # Mumford validity only: u monic, deg<=g, deg v<deg u, u|v^2-f.
    # u separability is NOT required (banked b at p=71 has
    # non-separable u; the t8 template's extra clause is over-strong
    # for banked witnesses).  Generator separability is checked
    # separately in check_gen, where reduction identification needs it.
    u, v = D
    return (bool(u) and lead(u) == 1 and len(u) - 1 <= GENUS
            and len(v) < len(u)
            and pmod(p, psub(p, pmul(p, v, v), f_of(p)), u) == [])


def combo(p, bs, e):
    acc = ZERO
    for ei, b in zip(e, bs):
        acc = cantor_add(p, acc, smul(p, ei, b))
    return acc


def check_gen(p, N, k, m, W, gen, banked_b):
    """Mirror of Lean checkGen (one big smul)."""
    if N != ELL ** k * m or W != ELL ** (k - 1) * m or m % ELL == 0:
        return False
    f = f_of(p)
    if xgcd(p, FUEL_XGCD, f, deriv(p, f))[0] != [1]:
        return False
    if not valid_pair(p, gen) or not valid_pair(p, banked_b):
        return False
    if xgcd(p, FUEL_XGCD, gen[0], deriv(p, gen[0]))[0] != [1]:
        return False
    return smul(p, W, gen) == banked_b


def check_coeffs(p, bs, coeffs):
    """Mirror of Lean checkCoeffs (small smuls only, h = bs[0])."""
    if len(bs) != 5 or len(coeffs) != 5:
        return False
    if not all(valid_pair(p, b) for b in bs):
        return False
    h = bs[0]
    if h == ZERO or smul(p, ELL, h) != ZERO:
        return False
    return all(b == smul(p, c, h) for b, c in zip(bs, coeffs))


def mat_entry(A, B, i, j):
    """Mirror of Lean matEntry (mod ELL)."""
    acc = 0
    for kk in range(5):
        acc = (acc + A[i][kk] * B[kk][j]) % ELL
    return acc


def check_matrix(C, inv):
    """Mirror of Lean checkMatrix."""
    return all(mat_entry(C, inv, i, j) == (1 if i == j else 0)
               and mat_entry(inv, C, i, j) == (1 if i == j else 0)
               for i in range(5) for j in range(5))


# ---------- exact / external cross-checks ----------
def exact_division(t, u, v):
    f = [1] + [4] * (2 * t - 1)
    num = [-c for c in f]
    for i, a in enumerate(v):
        for j, b in enumerate(v):
            num[i + j] += a * b
    rem = num[:]
    while len(rem) >= len(u) and any(rem):
        c = rem[-1]
        assert c % u[-1] == 0
        c //= u[-1]
        d = len(rem) - len(u)
        for j in range(len(u)):
            rem[d + j] -= c * u[j]
        while rem and rem[-1] == 0:
            rem.pop()
    return not any(rem)


def gp_L(p):
    script = (
        "default(parisize, 268435456);\n"
        "scan(t,p)={\n"
        "  my(f=1+4*sum(i=1,2*t-1,y^i));\n"
        "  my(fm=Mod(f,p));\n"
        "  my(L=hyperellcharpoly(fm));\n"
        "  print(subst(L,x,1),\" \",polcoeff(L,2*t-3,x));\n"
        "};\n"
        f"scan({T},{p});\nquit;\n")
    out = subprocess.run([GP, "-q"], input=script, capture_output=True,
                         text=True, timeout=300)
    parts = out.stdout.split()
    assert len(parts) == 2, (p, out.stdout, out.stderr)
    return int(parts[0]), int(parts[1])


def f_int(a):
    return 1 + 4 * sum(a ** i for i in range(1, 2 * T))


def point_count(p):
    cnt = 1
    for a in range(p):
        fa = f_int(a) % p
        cnt += 1 + (0 if fa == 0
                    else (1 if pow(fa, (p - 1) // 2, p) == 1 else -1))
    return cnt


def random_divisor(p, rng):
    squares = {}
    for y in range(p):
        squares.setdefault(y * y % p, y)
    pts = []
    for a in range(p):
        fa = f_int(a) % p
        if fa in squares:
            pts.append(([(p - a) % p, 1], [squares[fa]]))
    D = ZERO
    for _ in range(7):
        D = cantor_add(p, D, rng.choice(pts))
    return D


def sage_b(rows, banked):
    from sage.rings.finite_rings.finite_field_constructor import GF
    from sage.rings.polynomial.polynomial_ring_constructor import \
        PolynomialRing
    from sage.schemes.hyperelliptic_curves.constructor import \
        HyperellipticCurve
    for p, N, k, m, W in rows:
        R = PolynomialRing(GF(p), "y")
        y = R.gen()
        C = HyperellipticCurve(1 + 4 * sum(y ** i for i in range(1, 2 * T)))
        J = C.jacobian()
        for (name, u, v), b in zip(GENS, banked[p]):
            uu = sum(R(c % p) * y ** i for i, c in enumerate(u))
            vv = sum(R(c % p) * y ** i for i, c in enumerate(v))
            sb = W * J([uu, vv % uu])
            got = (trim([int(c) for c in sb[0].list()]),
                   trim([int(c) for c in sb[1].list()]))
            assert got == b, (p, name, got, b)


def det_mod5(A):
    s = 0
    for perm in itertools.permutations(range(5)):
        inv = sum(1 for i in range(5) for j in range(i + 1, 5)
                  if perm[i] > perm[j])
        prod = 1
        for i in range(5):
            prod *= A[i][perm[i]]
        s += (-1) ** inv * prod
    return s % ELL


def inverse_mod5(A):
    n = 5
    aug = [list(A[i]) + [int(i == j) for j in range(n)] for i in range(n)]
    for col in range(n):
        piv = next(r for r in range(col, n) if aug[r][col] % ELL)
        aug[col], aug[piv] = aug[piv], aug[col]
        iv = pow(aug[col][col], -1, ELL)
        aug[col] = [x * iv % ELL for x in aug[col]]
        for r in range(n):
            if r != col and aug[r][col]:
                fac = aug[r][col]
                aug[r] = [(x - fac * y) % ELL
                          for x, y in zip(aug[r], aug[col])]
    return [row[n:] for row in aug]


def emit_lean(rows, banked, coeffs, inv):
    def pair_lit(b):
        return f"({b[0]}, {b[1]})"
    repl = {}
    for p, N, k, m, W in rows:
        repl[f"__ROW{p}__"] = f"⟨{p}, {N}, {k}, {m}, {W}⟩"
        for i, b in enumerate(banked[p]):
            repl[f"__B{p}_{i}__"] = pair_lit(b)
    repl["__COEFFS__"] = str([coeffs[p] for p, *_ in rows])
    repl["__INV__"] = str(inv)
    body = LEAN_BODY
    for kk, vv in repl.items():
        body = body.replace(kk, vv)
    assert "__" not in body
    assert "sorry" not in body and "native" not in body
    with open("drafts/lane129_5_sat.lean", "w") as fh:
        fh.write(body)
    return body


LEAN_BODY = r'''/-!
  lane129_5_sat.lean -- EMITTED by drafts/lane129_5_sat.py, UNCHECKED
  (no local Lean this lane; serialized main/GHA slot only).
  CAS-only label: the Python mirror of these exact definitions
  (incl. fuel) passes; this file itself has NOT been Lean-checked.

  Finite saturation certificate, slice t=15 (genus 14),
  Gamma=<D0,D3,D6,D9,D15> basis-only (D0: u=y, v=1;
  D3: u=1+y+y^2, v=2y+1; D6: u=1-y+y^2, v=2y^2+1;
  D9: u=1+y^3+y^6, v=2y+1; D15: u=1-y+y^3-y^4+y^5-y^7+y^8,
  v=2y^5+1), ell=5 (Coleman prime at t15).  Shared maximal-order
  witness form (lane128_6 design): per prime p in
  {19,29,37,47,71}, N=#J(F_p)=5^k*m with k=1, 5∤m, W=m,
  banked b_i = W*Dbar_i (checkGen, one big smul per generator --
  25 total, W bitlen 58..84, split into per-generator
  decide+kernel theorems to bound kernel memory; cf. t5
  lane127_6 single certCheck maxRSS 12.5 GB, run 51192351753).
  checkCoeffs: h_p := b_0 is nonzero, 5*h_p=0, and
  b_i = c_{p,i}*h_p for the banked coefficient row c_p in F_5^5.
  checkMatrix: the 5x5 coefficient matrix C=(c_{p,i}) times its
  banked inverse is the identity mod 5, both ways.  Hence every
  nonzero e in F_5^5 has a prime with dot(c_p,e) != 0 (else
  C*e=0 forces e=0), and at that prime
  sum e_i*b_i = dot(c_p,e)*h_p != 0 since h_p has order 5:
  all 781 lines of F_5^5 are covered, with no line enumeration
  in Lean (Python enumerates lines/dots and spot-checks direct
  combos).  Since W*(sum e_i Dbar_i) = sum e_i b_i and
  5*W = N annihilates J(F_p), covered lines give
  Gamma ∩ 5*J(Q) = 5*Gamma, basis-only.

  Transfer (LABELLED, not proved here; fields of SaturationT15):
  Cantor add/mul on valid Mumford pairs is the Jacobian group law
  with ([1],[]) = identity and Mumford uniqueness; reduction
  J(Q)->J(F_p) is a homomorphism sending D0,D3,D6,D9,D15 to the
  named pairs at p in {19,29,37,47,71}; N annihilates J(F_p)
  (i.e. #J(F_p)=N).  Quote only whole; never bare
  "saturation proved in Lean".  This discharges no Coleman
  label, no basis log, and is not a promotion (promotions=0).

  Prelude-only (no imports), decide +kernel only.
  Expected axioms: none/propext only.  Slot: kind=lean,
  target=drafts/lane129_5_sat.lean, inner_timeout_seconds=1800,
  timeout_minutes=60; accept EXIT:0 + axioms subset standard.
  If a theorem OOMs/times out, the per-generator split isolates
  which (p,gen) dies (largest first risk: p=71, W bitlen 84,
  genus 14); do not merge back into one certCheck.
-/

namespace Lane1295Sat

abbrev Poly := List Nat

def trim : Poly → Poly
  | [] => []
  | [x] => if x == 0 then [] else [x]
  | x :: y :: ys =>
      match trim (y :: ys) with
      | [] => if x == 0 then [] else [x]
      | z :: zs => x :: z :: zs

def padd (p : Nat) : Poly → Poly → Poly
  | [], b => trim b
  | a, [] => trim a
  | x :: xs, y :: ys => trim (((x + y) % p) :: padd p xs ys)

def psub (p : Nat) : Poly → Poly → Poly
  | a, [] => trim a
  | [], b => trim (b.map (fun y => (p - y) % p))
  | x :: xs, y :: ys => trim (((x + p - y) % p) :: psub p xs ys)

def pmul (p : Nat) : Poly → Poly → Poly
  | [], _ => []
  | x :: xs, b => padd p (b.map (fun y => (x * y) % p)) (0 :: pmul p xs b)

def lead : Poly → Nat
  | [] => 0
  | [x] => x
  | _ :: y :: ys => lead (y :: ys)

def powmod (p x : Nat) : Nat → Nat
  | 0 => 1 % p
  | e + 1 => (powmod p x e * x) % p

def invmod (p x : Nat) : Nat := powmod p (x % p) (p - 2)

def pdivmod (p : Nat) : Nat → Poly → Poly → Poly × Poly
  | 0, a, _ => ([], a)
  | fuel + 1, a, b =>
      if b == [] || a.length < b.length then ([], trim a)
      else
        let c := lead a * invmod p (lead b) % p
        let d := a.length - b.length
        let a2 := psub p a (List.replicate d 0 ++ b.map (fun y => (c * y) % p))
        let qr := pdivmod p fuel a2 b
        (trim (padd p (List.replicate d 0 ++ [c]) qr.1), qr.2)

def pmod (p : Nat) (a b : Poly) : Poly := (pdivmod p 64 a b).2

def monic (p : Nat) : Poly → Poly
  | [] => []
  | a => trim (a.map (fun x => (invmod p (lead a) * x) % p))

def xgcd (p : Nat) : Nat → Poly → Poly → Poly × Poly × Poly
  | 0, a, _ => (a, [1], [])
  | fuel + 1, a, b =>
      if b == [] then (monic p a, [invmod p (lead a)], [])
      else
        let qr := pdivmod p 64 a b
        let dst := xgcd p fuel b qr.2
        (dst.1, dst.2.2, psub p dst.2.1 (pmul p qr.1 dst.2.2))

def derivAux (p : Nat) : Nat → Poly → Poly
  | _, [] => []
  | i, x :: xs => trim (((i * x) % p) :: derivAux p (i + 1) xs)

def deriv (p : Nat) (a : Poly) : Poly :=
  match derivAux p 0 a with
  | [] => []
  | _ :: xs => trim xs

/-- f_15 = 1 + 4y + ... + 4y^29 reduced mod p. -/
def fOf (p : Nat) : Poly :=
  trim (([1] ++ List.replicate 29 4).map (fun c => c % p))

abbrev Pair := Poly × Poly

def zeroPair : Pair := ([1], [])

def normPair (p : Nat) (D : Pair) : Pair :=
  let u := monic p D.1
  (u, if u.length > 1 then pmod p D.2 u else [])

def reduceLoop (p : Nat) : Nat → Poly → Poly → Pair
  | 0, u, v => normPair p (u, v)
  | fuel + 1, u, v =>
      if u.length - 1 > 14 then
        let u2 := monic p (pdivmod p 64 (psub p (fOf p) (pmul p v v)) u).1
        let v2 := if u2.length > 1
                  then pmod p (v.map (fun x => (p - x) % p)) u2 else []
        reduceLoop p fuel u2 v2
      else normPair p (u, v)

def cantorAdd (p : Nat) (D1 D2 : Pair) : Pair :=
  let d1e := xgcd p 64 D1.1 D2.1
  let dce := xgcd p 64 d1e.1 (padd p D1.2 D2.2)
  let s1 := pmul p dce.2.1 d1e.2.1
  let s2 := pmul p dce.2.1 d1e.2.2
  let s3 := dce.2.2
  let u := (pdivmod p 64 (pmul p D1.1 D2.1) (pmul p dce.1 dce.1)).1
  let num := padd p (padd p (pmul p (pmul p s1 D1.1) D2.2)
                            (pmul p (pmul p s2 D2.1) D1.2))
                    (pmul p s3 (padd p (pmul p D1.2 D2.2) (fOf p)))
  let v := pmod p (pdivmod p 64 num dce.1).1 u
  reduceLoop p 32 u v

def smulAux (p : Nat) : Nat → Nat → Pair → Pair → Pair
  | 0, _, _, acc => acc
  | fuel + 1, n, base, acc =>
      if n == 0 then acc
      else smulAux p fuel (n / 2) (cantorAdd p base base)
             (if n % 2 == 1 then cantorAdd p acc base else acc)

-- Fuel 96: W at p=71 has bit length 84.
def smul (p n : Nat) (D : Pair) : Pair := smulAux p 96 n D zeroPair

-- Mumford validity only; u separability is not required for banked
-- witnesses (b at p=71 has non-separable u).  Generator separability
-- is checked in checkGen, where reduction identification needs it.
def validPair (p : Nat) (D : Pair) : Bool :=
  !(D.1 == []) && lead D.1 == 1 && D.1.length - 1 <= 14
    && D.2.length < D.1.length
    && pmod p (psub p (pmul p D.2 D.2) (fOf p)) D.1 == []

structure PrimeRow where
  p : Nat
  N : Nat
  k : Nat
  m : Nat
  W : Nat

/-- Generators reduced mod p (negative coefficients as p-1). -/
def gen0 (_p : Nat) : Pair := ([0, 1], [1])
def gen1 (_p : Nat) : Pair := ([1, 1, 1], [1, 2])
def gen2 (p : Nat) : Pair := ([1, p - 1, 1], [1, 0, 2])
def gen3 (_p : Nat) : Pair := ([1, 0, 0, 1, 0, 0, 1], [1, 2])
def gen4 (p : Nat) : Pair :=
  ([1, p - 1, 0, 1, p - 1, 1, 0, p - 1, 1], [1, 0, 0, 0, 0, 2])

def row19 : PrimeRow := __ROW19__
def row29 : PrimeRow := __ROW29__
def row37 : PrimeRow := __ROW37__
def row47 : PrimeRow := __ROW47__
def row71 : PrimeRow := __ROW71__

/-- Banked b_i = W * gen_i, per prime (Python own-Cantor + Sage
    verbatim agreement).  h_p = b_{p,0}. -/
def b19_0 : Pair := __B19_0__
def b19_1 : Pair := __B19_1__
def b19_2 : Pair := __B19_2__
def b19_3 : Pair := __B19_3__
def b19_4 : Pair := __B19_4__
def b29_0 : Pair := __B29_0__
def b29_1 : Pair := __B29_1__
def b29_2 : Pair := __B29_2__
def b29_3 : Pair := __B29_3__
def b29_4 : Pair := __B29_4__
def b37_0 : Pair := __B37_0__
def b37_1 : Pair := __B37_1__
def b37_2 : Pair := __B37_2__
def b37_3 : Pair := __B37_3__
def b37_4 : Pair := __B37_4__
def b47_0 : Pair := __B47_0__
def b47_1 : Pair := __B47_1__
def b47_2 : Pair := __B47_2__
def b47_3 : Pair := __B47_3__
def b47_4 : Pair := __B47_4__
def b71_0 : Pair := __B71_0__
def b71_1 : Pair := __B71_1__
def b71_2 : Pair := __B71_2__
def b71_3 : Pair := __B71_3__
def b71_4 : Pair := __B71_4__
def banked19 : List Pair := [b19_0, b19_1, b19_2, b19_3, b19_4]
def banked29 : List Pair := [b29_0, b29_1, b29_2, b29_3, b29_4]
def banked37 : List Pair := [b37_0, b37_1, b37_2, b37_3, b37_4]
def banked47 : List Pair := [b47_0, b47_1, b47_2, b47_3, b47_4]
def banked71 : List Pair := [b71_0, b71_1, b71_2, b71_3, b71_4]

/-- Coefficient matrix C, rows per prime: b_i = C[p][i] * b_{p,0}. -/
def coeffMat : List (List Nat) := __COEFFS__
/-- Inverse of C mod 5. -/
def invMat : List (List Nat) := __INV__

def checkGen (r : PrimeRow) (gen b : Pair) : Bool :=
  r.N == 5 ^ r.k * r.m && r.W == 5 ^ (r.k - 1) * r.m
    && !(r.m % 5 == 0)
    && (xgcd r.p 64 (fOf r.p) (deriv r.p (fOf r.p))).1 == [1]
    && validPair r.p gen && validPair r.p b
    && (xgcd r.p 64 gen.1 (deriv r.p gen.1)).1 == [1]
    && smul r.p r.W gen == b

def checkCoeffs (r : PrimeRow) (bs : List Pair)
    (coeffs : List Nat) : Bool :=
  match bs, coeffs with
  | [b0, b1, b2, b3, b4], [c0, c1, c2, c3, c4] =>
      validPair r.p b0 && validPair r.p b1 && validPair r.p b2
        && validPair r.p b3 && validPair r.p b4
        && !(b0 == zeroPair) && smul r.p 5 b0 == zeroPair
        && b0 == smul r.p c0 b0 && b1 == smul r.p c1 b0
        && b2 == smul r.p c2 b0 && b3 == smul r.p c3 b0
        && b4 == smul r.p c4 b0
  | _, _ => false

def nthNat : List Nat → Nat → Nat
  | [], _ => 0
  | x :: _, 0 => x
  | _ :: xs, n + 1 => nthNat xs n

def nthRow : List (List Nat) → Nat → List Nat
  | [], _ => []
  | x :: _, 0 => x
  | _ :: xs, n + 1 => nthRow xs n

def matEntry (A B : List (List Nat)) (i j : Nat) : Nat :=
  (List.range 5).foldl
    (fun acc kk => (acc + nthNat (nthRow A i) kk
                          * nthNat (nthRow B kk) j) % 5) 0

def checkMatrix : Bool :=
  (List.range 5).all (fun i => (List.range 5).all (fun j =>
    matEntry coeffMat invMat i j == (if i == j then 1 else 0)
      && matEntry invMat coeffMat i j == (if i == j then 1 else 0)))

-- Per-generator theorems: one big smul each (memory bound).
theorem checkGen19_0 : checkGen row19 (gen0 19) b19_0 = true := by decide +kernel
theorem checkGen19_1 : checkGen row19 (gen1 19) b19_1 = true := by decide +kernel
theorem checkGen19_2 : checkGen row19 (gen2 19) b19_2 = true := by decide +kernel
theorem checkGen19_3 : checkGen row19 (gen3 19) b19_3 = true := by decide +kernel
theorem checkGen19_4 : checkGen row19 (gen4 19) b19_4 = true := by decide +kernel
theorem checkGen29_0 : checkGen row29 (gen0 29) b29_0 = true := by decide +kernel
theorem checkGen29_1 : checkGen row29 (gen1 29) b29_1 = true := by decide +kernel
theorem checkGen29_2 : checkGen row29 (gen2 29) b29_2 = true := by decide +kernel
theorem checkGen29_3 : checkGen row29 (gen3 29) b29_3 = true := by decide +kernel
theorem checkGen29_4 : checkGen row29 (gen4 29) b29_4 = true := by decide +kernel
theorem checkGen37_0 : checkGen row37 (gen0 37) b37_0 = true := by decide +kernel
theorem checkGen37_1 : checkGen row37 (gen1 37) b37_1 = true := by decide +kernel
theorem checkGen37_2 : checkGen row37 (gen2 37) b37_2 = true := by decide +kernel
theorem checkGen37_3 : checkGen row37 (gen3 37) b37_3 = true := by decide +kernel
theorem checkGen37_4 : checkGen row37 (gen4 37) b37_4 = true := by decide +kernel
theorem checkGen47_0 : checkGen row47 (gen0 47) b47_0 = true := by decide +kernel
theorem checkGen47_1 : checkGen row47 (gen1 47) b47_1 = true := by decide +kernel
theorem checkGen47_2 : checkGen row47 (gen2 47) b47_2 = true := by decide +kernel
theorem checkGen47_3 : checkGen row47 (gen3 47) b47_3 = true := by decide +kernel
theorem checkGen47_4 : checkGen row47 (gen4 47) b47_4 = true := by decide +kernel
theorem checkGen71_0 : checkGen row71 (gen0 71) b71_0 = true := by decide +kernel
theorem checkGen71_1 : checkGen row71 (gen1 71) b71_1 = true := by decide +kernel
theorem checkGen71_2 : checkGen row71 (gen2 71) b71_2 = true := by decide +kernel
theorem checkGen71_3 : checkGen row71 (gen3 71) b71_3 = true := by decide +kernel
theorem checkGen71_4 : checkGen row71 (gen4 71) b71_4 = true := by decide +kernel
theorem checkCoeffs19 : checkCoeffs row19 banked19 (nthRow coeffMat 0) = true := by decide +kernel
theorem checkCoeffs29 : checkCoeffs row29 banked29 (nthRow coeffMat 1) = true := by decide +kernel
theorem checkCoeffs37 : checkCoeffs row37 banked37 (nthRow coeffMat 2) = true := by decide +kernel
theorem checkCoeffs47 : checkCoeffs row47 banked47 (nthRow coeffMat 3) = true := by decide +kernel
theorem checkCoeffs71 : checkCoeffs row71 banked71 (nthRow coeffMat 4) = true := by decide +kernel
theorem checkMatrix_true : checkMatrix = true := by decide +kernel

/-- Labelled transfer fields.  NO instance is claimed. -/
structure SaturationT15 (J : Nat → Type) (JQ : Type)
    (red : (p : Nat) → JQ → J p)
    (gamma0 gamma1 gamma2 gamma3 gamma4 : JQ)
    (smulJ : Nat → JQ → JQ) (addJ : JQ → JQ → JQ) where
  cantorCorrect : Prop
  reductionHom : Prop
  annihilator : Prop
  saturation : ∀ n0 n1 n2 n3 n4 : Nat,
    (∃ D : JQ, addJ (addJ (addJ (addJ (smulJ n0 gamma0)
                                      (smulJ n1 gamma1))
                                 (smulJ n2 gamma2))
                            (smulJ n3 gamma3))
                       (smulJ n4 gamma4) = smulJ 5 D) →
    5 ∣ n0 ∧ 5 ∣ n1 ∧ 5 ∣ n2 ∧ 5 ∣ n3 ∧ 5 ∣ n4

#print axioms checkGen19_0
#print axioms checkGen71_4
#print axioms checkCoeffs71
#print axioms checkMatrix_true

end Lane1295Sat
'''


def main():
    rng = random.Random(1295)
    for name, u, v in GENS:
        assert exact_division(T, u, v), name
    print("exact_division Z: D0 D3 D6 D9 D15 ok", flush=True)
    # orbit calibration pairs (not basis): D29 (A), D27 (B)
    d29 = ([1] * 29, [1])
    d27 = ([1] + [0] * 8 + [1] + [0] * 8 + [1], [1, 2])
    assert exact_division(T, d29[0], d29[1])
    assert exact_division(T, d27[0], d27[1])
    print("exact_division Z: D27 D29 (calibration) ok", flush=True)

    rows, banked, coeffs = [], {}, {}
    for p in PRIMES:
        N, c1 = gp_L(p)
        assert point_count(p) == p + 1 + c1, (p, point_count(p), c1)
        k, m = 0, N
        while m % ELL == 0:
            m //= ELL
            k += 1
        assert k >= 1, (p, N)
        W = ELL ** (k - 1) * m
        rows.append((p, N, k, m, W))
        gens = [norm(p, ([c % p for c in u], [c % p for c in v]))
                for _, u, v in GENS]
        # orbit relations mod p: D0+D29=0, 3D0+D3+D9+D27=0
        D = {name: g for (name, _, _), g in zip(GENS, gens)}
        r29 = norm(p, ([c % p for c in d29[0]], d29[1]))
        r27 = norm(p, ([c % p for c in d27[0]], d27[1]))
        assert cantor_add(p, D["D0"], r29) == ZERO, (p, "relA")
        rel_b = cantor_add(p, cantor_add(p, smul(p, 3, D["D0"]), D["D3"]),
                           cantor_add(p, D["D9"], r27))
        assert rel_b == ZERO, (p, "relB")
        assert smul(p, N, random_divisor(p, rng)) == ZERO, (p, "N*R")
        bs = [smul(p, W, g) for g in gens]
        banked[p] = bs
        for g, b in zip(gens, bs):
            assert check_gen(p, N, k, m, W, g, b), (p, g)
        h = bs[0]
        assert h != ZERO and smul(p, ELL, h) == ZERO, p
        mults = [ZERO]
        for _ in range(1, ELL):
            mults.append(cantor_add(p, mults[-1], h))
        assert len({(tuple(u), tuple(v)) for u, v in mults}) == ELL, p
        row = []
        for b in bs:
            assert b in mults, (p, b)
            row.append(mults.index(b))
        coeffs[p] = row
        assert check_coeffs(p, bs, row), p
        print(f"prime p={p} N={N} k={k} m={m} W={W} "
              f"bitlenW={W.bit_length()} coeff_row={row} "
              f"b_zero={[b == ZERO for b in bs]}", flush=True)
        for (name, _, _), b in zip(GENS, bs):
            print(f"  b[{p}][{name}]={b}", flush=True)

    C = [coeffs[p] for p in PRIMES]
    det = det_mod5(C)
    inv = inverse_mod5(C)
    assert det != 0 and check_matrix(C, inv), (C, det, inv)
    print(f"coeff_matrix={C} det_mod5={det} inverse={inv} "
          f"rank=5/5 checkMatrix=1", flush=True)

    # all 781 lines of F_5^5: first covering prime by dot product
    lines = []
    for e in itertools.product(range(ELL), repeat=5):
        if all(x == 0 for x in e):
            continue
        first = next(x for x in e if x)
        if first != 1:
            continue
        lines.append(e)
    assert len(lines) == 781, len(lines)
    assigned = {p: 0 for p in PRIMES}
    for e in lines:
        dots = [sum(c * x for c, x in zip(coeffs[p], e)) % ELL
                for p in PRIMES]
        assert any(dots), e
        assigned[PRIMES[next(i for i, d in enumerate(dots) if d)]] += 1
    assert sum(assigned.values()) == 781
    print(f"lines covered=781/781 assigned_first_cover={assigned}",
          flush=True)

    # direct combo spot checks: seeded sample of lines, exact Cantor
    sample = rng.sample(lines, 25)
    for e in sample:
        dots = [sum(c * x for c, x in zip(coeffs[p], e)) % ELL
                for p in PRIMES]
        i = next(i for i, d in enumerate(dots) if d)
        p = PRIMES[i]
        got = combo(p, banked[p], e)
        assert got != ZERO and got == smul(p, dots[i], banked[p][0]), (p, e)
    print("direct_combo_spotcheck lines=25 combo=dot*h!=0 ok", flush=True)

    sage_b(rows, banked)
    print("sage_crosscheck b_i verbatim 25/25", flush=True)

    # mutations, each must be DETECTED
    p, N, k, m, W = rows[0]
    gens19 = [norm(p, ([c % p for c in u], [c % p for c in v]))
              for _, u, v in GENS]
    # M1: W+1 breaks checkGen binding (banked b no longer W*gen);
    # arithmetic side also fails since W+1 != 5^(k-1)*m, so recompute
    # the smul directly to show the binding itself breaks.
    m1 = (not check_gen(p, N, k, m, W + 1, gens19[0], banked[p][0])
          and smul(p, W + 1, gens19[0]) != banked[p][0])
    # M2: coefficient flip breaks checkCoeffs; matrix entry flip
    # breaks the inverse check.
    bad_row = list(coeffs[p])
    bad_row[2] = (bad_row[2] + 1) % ELL
    bad_C = [list(r) for r in C]
    bad_C[0][2] = (bad_C[0][2] + 1) % ELL
    m2 = (not check_coeffs(p, banked[p], bad_row)
          and not check_matrix(bad_C, inv))
    # M3: generator v flip breaks exact division + validity.
    m3 = (not exact_division(T, GENS[1][1], [1, 3])
          and not valid_pair(37, ([1, 1, 1], [1, 3])))
    # M4: banked b coefficient flip breaks checkGen (p=37);
    # wrong k breaks the row arithmetic.
    p4, N4, k4, m4_, W4 = rows[2]
    b0 = banked[p4][1]
    flipped = (trim([b0[0][0] + 1] + b0[0][1:]), b0[1])
    gen37 = norm(p4, ([c % p4 for c in GENS[1][1]],
                      [c % p4 for c in GENS[1][2]]))
    m4 = (not check_gen(p4, N4, k4, m4_, W4, gen37, flipped)
          and not check_gen(p4, N4, k4 + 1, m4_, W4, gen37, b0))
    print(f"mutations M1_Wplus1={int(m1)} M2_coeff_or_matrix_flip={int(m2)} "
          f"M3_v_mut={int(m3)} M4_banked_flip_or_k={int(m4)}", flush=True)
    assert m1 and m2 and m3 and m4

    body = emit_lean(rows, banked, coeffs, inv)
    n_thm = body.count("\ntheorem ")
    print(f"lean_emitted drafts/lane129_5_sat.lean theorems={n_thm} "
          f"big_smuls=25 unchecked=1 decide_kernel=1", flush=True)
    print("RESULT lane129_5_sat t15:s5,Gamma_D0_D3_D6_D9_D15,"
          "coleman_ell5,sat5_witness_form=1(rank5/5,det_mod5="
          f"{det},lines781of781,primes{PRIMES},all_k1,"
          "Wbitlen58_66_71_76_84,shared_b_coeff_matrix,25_big_smuls),"
          "lean_cert_emitted_unchecked=1,sage_crosscheck=25of25,"
          "mutations=4/4_detected delta_paid=0 promotions=0 closes=0",
          flush=True)
    print("EXIT:0", flush=True)


if __name__ == "__main__":
    main()
