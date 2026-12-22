#!/usr/bin/env python3
"""Lane128-6 saturation: t5 Lean HARVEST + next slice t8 witness cert.

Harvest (evidence in .md/.log): lane127_6_sat.lean ran on GHA
51192351753 @4f2a21e, EXIT:0, 73s, certCheck_true axioms [propext],
maxRSS 12527132 kB.  That memory figure drives this lane's design.

Next slice t8 (queued in lane127_6 md; CAS sat3=1 already lane126_6,
basis D0/D3/D5, Coleman ell=3, s=3, genus 7): maximal-order witness
form, but SHARED per prime.  For b_i = W*Dbar_i (W=ell^(k-1)*m,
N=#J(F_p)=ell^k*m), a line e is covered iff sum e_i b_i != 0, since
W*(sum e_i Dbar_i) = sum e_i b_i and ell*b_i = N*Dbar_i = 0.
Cert therefore does 3 big smuls per prime (one per generator), not
one per line (13 lines), and the Lean file splits decide+kernel
into per-generator theorems (9) + per-prime line theorems (3) +
coverage, bounding kernel memory vs t5's single certCheck
(30 big smuls, 12.5 GB RSS).  Primes 11/19/37 (lane126 essential
primes; p=13 row is all-zero, dropped): each covers 9/13 lines,
union 13/13.  Scan p<=61 in-script context is NOT rerun; rows are
re-derived (gp N, k, m, W) and coverage recomputed exactly.

Own Cantor arithmetic mirroring emitted Lean incl. fuel
(div/xgcd 64, reduction 16, mul 48 -- W at p=37 has bitlen 35,
t5's fuel 32 would exhaust).  Cross-checks: Sage Jacobian b_i
verbatim + N; gp hyperellcharpoly N (labelled engine) + direct
#X(F_p) vs L coefficient + N*R=0 random divisors + orbit relations
D0+D3+D5+D15=0, 3D0+D13=0 mod p + exact u|v^2-f_8 over Z.
Mutations M1-M4 must be detected.  Lean emitted UNCHECKED
(serialized main/GHA slot owed); transfer labelled in Lean file.

Run: PYTHONDONTWRITEBYTECODE=1 ~/miniforge3/envs/sage/bin/python -u drafts/lane128_6_sat.py
Scope only drafts/lane128_6_sat.*; no commit/dispatch/local Lean.
"""
import random
import subprocess
import sys
sys.dont_write_bytecode = True

GP = "/home/hatch/miniforge3/envs/sage/bin/gp"
T, ELL = 8, 3
GENS = [("D0", [0, 1], [1]), ("D3", [1, 1, 1], [1]),
        ("D5", [1, 1, 1, 1, 1], [1])]
# (p, N, k, m, W) re-derived in-script, not trusted
PRIMES = [(11, 21561804, 2, 2395756, 7187268),
          (19, 1041527808, 4, 12858368, 347175936),
          (37, 100755096240, 1, 33585032080, 33585032080)]
FUEL_DIV, FUEL_XGCD, FUEL_RED, FUEL_MUL = 64, 64, 16, 48
ZERO = ([1], [])
LINES13 = [(0, 0, 1), (0, 1, 0), (0, 1, 1), (0, 1, 2), (1, 0, 0),
           (1, 0, 1), (1, 0, 2), (1, 1, 0), (1, 1, 1), (1, 1, 2),
           (1, 2, 0), (1, 2, 1), (1, 2, 2)]


# ---------- polynomials over F_p, mirroring the Lean definitions ----------
def trim(a):
    a = list(a)
    while a and a[-1] == 0:
        a.pop()
    return a


def padd(p, a, b):
    if not a:
        return trim(b)
    if not b:
        return trim(a)
    return trim([(a[0] + b[0]) % p] + padd(p, a[1:], b[1:]))


def psub(p, a, b):
    if not b:
        return trim(a)
    if not a:
        return trim([(p - x) % p for x in b])
    return trim([(a[0] + p - b[0]) % p] + psub(p, a[1:], b[1:]))


def pmul(p, a, b):
    if not a:
        return []
    return padd(p, [(a[0] * y) % p for y in b], [0] + pmul(p, a[1:], b))


def lead(a):
    return a[-1] if a else 0


def powmod(p, x, e):
    r = 1 % p
    for _ in range(e):
        r = (r * x) % p
    return r


def invmod(p, x):
    return powmod(p, x % p, p - 2)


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
    f, g = f_of(p), T - 1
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
    u, v = D
    return (bool(u) and lead(u) == 1 and len(u) - 1 <= T - 1
            and len(v) < len(u)
            and pmod(p, psub(p, pmul(p, v, v), f_of(p)), u) == []
            and xgcd(p, FUEL_XGCD, u, deriv(p, u))[0] == [1])


def combo(p, bs, e):
    """Mirror of Lean combo: e0*b0 + e1*b1 + e2*b2, banked b_i."""
    return cantor_add(p, cantor_add(p, smul(p, e[0], bs[0]),
                                    smul(p, e[1], bs[1])),
                      smul(p, e[2], bs[2]))


def check_gen(p, N, k, m, W, gen, banked_b):
    """Mirror of Lean checkGen (one big smul)."""
    if N != ELL ** k * m or W != ELL ** (k - 1) * m or m % ELL == 0:
        return False
    f = f_of(p)
    if xgcd(p, FUEL_XGCD, f, deriv(p, f))[0] != [1]:
        return False
    if not valid_pair(p, gen) or not valid_pair(p, banked_b):
        return False
    return smul(p, W, gen) == banked_b


def check_lines(p, bs, lines):
    """Mirror of Lean checkLines (no big smul: banked b_i only)."""
    if not all(valid_pair(p, b) for b in bs):
        return False
    if not all(smul(p, ELL, b) == ZERO for b in bs):
        return False
    return all(combo(p, bs, e) != ZERO for e in lines)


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


def point_count(p):
    cnt = 1
    for a in range(p):
        fa = sum(c * pow(a, i, p) for i, c in enumerate([1] + [4] * 15)) % p
        cnt += 1 + (0 if fa == 0 else (1 if pow(fa, (p - 1) // 2, p) == 1
                                       else -1))
    return cnt


def random_divisor(p, rng):
    squares = {}
    for y in range(p):
        squares.setdefault(y * y % p, y)
    pts = []
    for a in range(p):
        fa = sum(c * pow(a, i, p) for i, c in enumerate([1] + [4] * 15)) % p
        if fa in squares:
            pts.append(([(p - a) % p, 1], [squares[fa]]))
    D = ZERO
    for _ in range(3):
        D = cantor_add(p, D, rng.choice(pts))
    return D


def sage_b():
    from sage.rings.finite_rings.finite_field_constructor import GF
    from sage.rings.polynomial.polynomial_ring_constructor import PolynomialRing
    from sage.schemes.hyperelliptic_curves.constructor import HyperellipticCurve
    out = {}
    for p, N, k, m, W in PRIMES:
        R = PolynomialRing(GF(p), "y")
        y = R.gen()
        C = HyperellipticCurve(1 + 4 * sum(y ** i for i in range(1, 2 * T)))
        J = C.jacobian()
        assert int(C.zeta_function().numerator()(1)) == N, (p, N)
        for name, u, v in GENS:
            uu = sum(R(c % p) * y ** i for i, c in enumerate(u))
            vv = sum(R(c % p) * y ** i for i, c in enumerate(v))
            b = W * J([uu, vv % uu])
            out[(p, name)] = (trim([int(c) for c in b[0].list()]),
                              trim([int(c) for c in b[1].list()]))
    return out


def emit_lean(banked, assigned):
    def pair_lit(b):
        return f"({b[0]}, {b[1]})"
    repl = {}
    for p, N, k, m, W in PRIMES:
        repl[f"__ROW{p}__"] = f"⟨{p}, {N}, {k}, {m}, {W}⟩"
        for i, b in enumerate(banked[p]):
            repl[f"__B{p}_{i}__"] = pair_lit(b)
        repl[f"__L{p}__"] = str(assigned[p]).replace("'", "")
    body = LEAN_BODY
    for kk, vv in repl.items():
        body = body.replace(kk, vv)
    assert "__" not in body
    with open("drafts/lane128_6_sat.lean", "w") as fh:
        fh.write(body)


LEAN_BODY = r'''/-!
  lane128_6_sat.lean -- EMITTED by drafts/lane128_6_sat.py, UNCHECKED
  (no local Lean this lane; serialized main/GHA slot only).
  CAS-only label: the Python mirror of these exact definitions
  (incl. fuel) passes; this file itself has NOT been Lean-checked.

  Finite saturation certificate, slice t=8 (genus 7),
  Gamma=<D0,D3,D5> (D0: u=y, D3: u=1+y+y^2, D5: u=1+y+y^2+y^3+y^4,
  all v=1), ell=3 (Coleman prime at t8).  Shared maximal-order
  witness form: per prime p in {11,19,37}, N=#J(F_p)=3^k*m, 3∤m,
  W=3^(k-1)*m, banked b_i = W*Dbar_i (checkGen, one big smul per
  generator -- 9 total, split into per-generator decide+kernel
  theorems to bound kernel memory; cf. t5 lane127_6 single
  certCheck: EXIT:0 in 73s but maxRSS 12.5 GB, run 51192351753).
  checkLines: 3*b_i=0 (N-consistency) and sum e_i*b_i != 0 for
  each assigned line e; assigned lines over the three primes are
  all 13 lines of F_3^3 (coverageCheck).  Since
  W*(sum e_i Dbar_i) = sum e_i b_i, a covered line gives
  sum e_i D_i ∉ 3*J(Q) (else reduce and scale by W: N*Dbar=0);
  all lines covered gives Gamma ∩ 3*J(Q) = 3*Gamma, basis-only.

  Transfer (LABELLED, not proved here; fields of SaturationT8):
  Cantor add/mul on valid Mumford pairs is the Jacobian group law
  with ([1],[]) = identity and Mumford uniqueness; reduction
  J(Q)->J(F_p) is a homomorphism sending D0,D3,D5 to the named
  pairs at p in {11,19,37}; N annihilates J(F_p) (i.e. #J(F_p)=N).
  Quote only whole; never bare "saturation proved in Lean".

  Prelude-only (no imports), decide +kernel, never native_decide.
  Expected axioms: none/propext only.  Slot: kind=lean,
  target=drafts/lane128_6_sat.lean, inner_timeout_seconds=900,
  timeout_minutes=30; accept EXIT:0 + axioms subset standard,
  sorryAx = fail.  If OOM/timeout, the per-generator split already
  isolates which (p,gen) theorem dies; do not merge back into one
  certCheck.
-/

namespace Lane1286Sat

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

/-- f_8 = 1 + 4y + ... + 4y^15 reduced mod p. -/
def fOf (p : Nat) : Poly :=
  trim ([1, 4, 4, 4, 4, 4, 4, 4, 4, 4, 4, 4, 4, 4, 4, 4].map (fun c => c % p))

abbrev Pair := Poly × Poly

def zeroPair : Pair := ([1], [])

def normPair (p : Nat) (D : Pair) : Pair :=
  let u := monic p D.1
  (u, if u.length > 1 then pmod p D.2 u else [])

def reduceLoop (p : Nat) : Nat → Poly → Poly → Pair
  | 0, u, v => normPair p (u, v)
  | fuel + 1, u, v =>
      if u.length - 1 > 7 then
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
  reduceLoop p 16 u v

def smulAux (p : Nat) : Nat → Nat → Pair → Pair → Pair
  | 0, _, _, acc => acc
  | fuel + 1, n, base, acc =>
      if n == 0 then acc
      else smulAux p fuel (n / 2) (cantorAdd p base base)
             (if n % 2 == 1 then cantorAdd p acc base else acc)

/-- Fuel 48: W at p=37 has bit length 35 (t5's 32 would exhaust). -/
def smul (p n : Nat) (D : Pair) : Pair := smulAux p 48 n D zeroPair

def validPair (p : Nat) (D : Pair) : Bool :=
  !(D.1 == []) && lead D.1 == 1 && D.1.length - 1 <= 7
    && D.2.length < D.1.length
    && pmod p (psub p (pmul p D.2 D.2) (fOf p)) D.1 == []
    && (xgcd p 64 D.1 (deriv p D.1)).1 == [1]

structure PrimeRow where
  p : Nat
  N : Nat
  k : Nat
  m : Nat
  W : Nat

/-- Generators reduced mod p (coefficients < p for p ≥ 11). -/
def gen0 : Pair := ([0, 1], [1])
def gen1 : Pair := ([1, 1, 1], [1])
def gen2 : Pair := ([1, 1, 1, 1, 1], [1])

def row11 : PrimeRow := __ROW11__
def row19 : PrimeRow := __ROW19__
def row37 : PrimeRow := __ROW37__

/-- Banked b_i = W * gen_i, per prime (Python own-Cantor + Sage
    verbatim agreement). -/
def b11_0 : Pair := __B11_0__
def b11_1 : Pair := __B11_1__
def b11_2 : Pair := __B11_2__
def b19_0 : Pair := __B19_0__
def b19_1 : Pair := __B19_1__
def b19_2 : Pair := __B19_2__
def b37_0 : Pair := __B37_0__
def b37_1 : Pair := __B37_1__
def b37_2 : Pair := __B37_2__
def banked11 : List Pair := [b11_0, b11_1, b11_2]
def banked19 : List Pair := [b19_0, b19_1, b19_2]
def banked37 : List Pair := [b37_0, b37_1, b37_2]

/-- Lines assigned to each prime (first covering prime). -/
def lines11 : List (Nat × Nat × Nat) := __L11__
def lines19 : List (Nat × Nat × Nat) := __L19__
def lines37 : List (Nat × Nat × Nat) := __L37__

def checkGen (r : PrimeRow) (gen b : Pair) : Bool :=
  r.N == 3 ^ r.k * r.m && r.W == 3 ^ (r.k - 1) * r.m
    && !(r.m % 3 == 0)
    && (xgcd r.p 64 (fOf r.p) (deriv r.p (fOf r.p))).1 == [1]
    && validPair r.p gen && validPair r.p b
    && smul r.p r.W gen == b

def combo (p : Nat) (b0 b1 b2 : Pair) (e : Nat × Nat × Nat) : Pair :=
  cantorAdd p (cantorAdd p (smul p e.1 b0) (smul p e.2.1 b1))
              (smul p e.2.2 b2)

def checkLines (r : PrimeRow) (bs : List Pair)
    (lines : List (Nat × Nat × Nat)) : Bool :=
  match bs with
  | [b0, b1, b2] =>
      validPair r.p b0 && validPair r.p b1 && validPair r.p b2
        && smul r.p 3 b0 == zeroPair
        && smul r.p 3 b1 == zeroPair
        && smul r.p 3 b2 == zeroPair
        && lines.all (fun e => !(combo r.p b0 b1 b2 e == zeroPair))
  | _ => false

def coverageCheck : Bool :=
  ([(0, 0, 1), (0, 1, 0), (0, 1, 1), (0, 1, 2), (1, 0, 0),
    (1, 0, 1), (1, 0, 2), (1, 1, 0), (1, 1, 1), (1, 1, 2),
    (1, 2, 0), (1, 2, 1), (1, 2, 2)] : List (Nat × Nat × Nat)).all
    (fun e => lines11.any (fun x => x == e)
              || lines19.any (fun x => x == e)
              || lines37.any (fun x => x == e))

-- Per-generator theorems: one big smul each (memory bound).
theorem checkGen11_0 : checkGen row11 gen0 b11_0 = true := by decide +kernel
theorem checkGen11_1 : checkGen row11 gen1 b11_1 = true := by decide +kernel
theorem checkGen11_2 : checkGen row11 gen2 b11_2 = true := by decide +kernel
theorem checkGen19_0 : checkGen row19 gen0 b19_0 = true := by decide +kernel
theorem checkGen19_1 : checkGen row19 gen1 b19_1 = true := by decide +kernel
theorem checkGen19_2 : checkGen row19 gen2 b19_2 = true := by decide +kernel
theorem checkGen37_0 : checkGen row37 gen0 b37_0 = true := by decide +kernel
theorem checkGen37_1 : checkGen row37 gen1 b37_1 = true := by decide +kernel
theorem checkGen37_2 : checkGen row37 gen2 b37_2 = true := by decide +kernel
theorem checkLines11 : checkLines row11 banked11 lines11 = true := by decide +kernel
theorem checkLines19 : checkLines row19 banked19 lines19 = true := by decide +kernel
theorem checkLines37 : checkLines row37 banked37 lines37 = true := by decide +kernel
theorem coverage_true : coverageCheck = true := by decide +kernel

/-- Labelled transfer fields.  NO instance is claimed. -/
structure SaturationT8 (J : Nat → Type) (JQ : Type)
    (red : (p : Nat) → JQ → J p) (gamma0 gamma1 gamma2 : JQ)
    (smulJ : Nat → JQ → JQ) (addJ : JQ → JQ → JQ) where
  cantorCorrect : Prop
  reductionHom : Prop
  annihilator : Prop
  saturation : ∀ n0 n1 n2 : Nat,
    (∃ D : JQ, addJ (addJ (smulJ n0 gamma0) (smulJ n1 gamma1))
                     (smulJ n2 gamma2) = smulJ 3 D) →
    3 ∣ n0 ∧ 3 ∣ n1 ∧ 3 ∣ n2

#print axioms checkGen11_0
#print axioms checkGen37_2
#print axioms checkLines37
#print axioms coverage_true

end Lane1286Sat
'''


def main():
    rng = random.Random(1286)
    # exact division over Z: gens + orbit calibration D13 (B), D15 (A)
    orbit = GENS + [("D13", [1] * 13, [1, 2]),
                    ("D15", [1, -1, 0, 1, -1, 1, 0, -1, 1], [1])]
    for name, u, v in orbit:
        assert exact_division(T, u, v), name
    print("exact_division Z: D0 D3 D5 D13 D15 ok", flush=True)

    banked, assigned, covered = {}, {}, set()
    for p, N, k, m, W in PRIMES:
        N_gp, c1 = gp_L(p)
        assert N_gp == N, (p, N_gp, N)
        assert point_count(p) == p + 1 + c1, (p, point_count(p), c1)
        kk, mm = 0, N
        while mm % ELL == 0:
            mm //= ELL
            kk += 1
        assert (kk, mm) == (k, m) and W == ELL ** (k - 1) * m, (p,)
        D = {name: norm(p, ([c % p for c in u], [c % p for c in v]))
             for name, u, v in orbit}
        assert cantor_add(p, cantor_add(p, cantor_add(p, D["D0"], D["D3"]),
                                        D["D5"]), D["D15"]) == ZERO, p
        assert cantor_add(p, smul(p, 3, D["D0"]), D["D13"]) == ZERO, p
        for _ in range(3):
            assert smul(p, N, random_divisor(p, rng)) == ZERO, (p, "N*R")
        gens = [D[name] for name, _, _ in GENS]
        bs = [smul(p, W, g) for g in gens]
        banked[p] = bs
        for g, b in zip(gens, bs):
            assert check_gen(p, N, k, m, W, g, b), (p, g)
        cov = [e for e in LINES13 if combo(p, bs, e) != ZERO]
        assigned[p] = [e for e in cov if e not in covered]
        assert check_lines(p, bs, assigned[p]), p
        covered |= set(cov)
        print(f"prime p={p} N={N} k={k} m={m} W={W} bitlenW={W.bit_length()} "
              f"cov={len(cov)}/13 assigned={assigned[p]} "
              f"b={[ (b[0], b[1]) for b in bs]}", flush=True)
    assert covered == set(LINES13), covered
    print(f"coverage lines=13/13 assigned_counts="
          f"{[len(assigned[p]) for p, *_ in PRIMES]}", flush=True)

    sage = sage_b()
    for p, *_ in PRIMES:
        for (name, _, _), b in zip(GENS, banked[p]):
            assert sage[(p, name)] == b, (p, name)
    print("sage_crosscheck b_i verbatim + N agree", flush=True)

    # mutations, each must be DETECTED
    p, N, k, m, W = PRIMES[0]
    gens11 = [norm(p, (u, v)) for _, u, v in GENS]
    # M1: W+1 breaks checkGen binding (banked b no longer W*gen)
    m1 = not check_gen(p, N, k, m, W + 1, gens11[0], banked[p][0])
    # M2: line (1,2,0) uncovered at p=11 and p=19, covered at p=37
    m2 = (combo(11, banked[11], (1, 2, 0)) == ZERO
          and combo(19, banked[19], (1, 2, 0)) == ZERO
          and combo(37, banked[37], (1, 2, 0)) != ZERO)
    # M3: generator v=1 -> v=2 breaks exact division + validity
    m3 = (not exact_division(T, [1, 1, 1], [2])
          and not valid_pair(37, ([1, 1, 1], [2])))
    # M4: banked b coeff flip breaks checkGen; wrong k breaks arithmetic
    b0 = banked[37][1]
    flipped = (trim([b0[0][0] + 1] + b0[0][1:]), b0[1])
    gen37 = norm(37, (GENS[1][1], GENS[1][2]))
    m4 = (not check_gen(37, PRIMES[2][1], 1, PRIMES[2][3],
                        PRIMES[2][4], gen37, flipped)
          and not check_gen(37, PRIMES[2][1], 2, PRIMES[2][3],
                            PRIMES[2][4], gen37, b0))
    print(f"mutations M1_Wplus1={int(m1)} M2_uncovered_line={int(m2)} "
          f"M3_v_mut={int(m3)} M4_banked_flip_or_k={int(m4)}", flush=True)
    assert m1 and m2 and m3 and m4

    emit_lean(banked, assigned)
    print("lean_emitted drafts/lane128_6_sat.lean theorems=13 "
          "big_smuls=9 unchecked=1 decide_kernel=1 native_decide=0",
          flush=True)
    print("RESULT lane128_6_sat t5_lean_harvest=51192351753_EXIT0_73s_"
          "axioms_propext_maxRSS12.5GB t8:s3,Gamma_D0_D3_D5,sat3_witness_"
          "13of13_lines(p11,19,37,shared_b,9_big_smuls),lean_cert_emitted_"
          "unchecked=1,sage_crosscheck=1,mutations=4/4_detected "
          "delta_paid=0 closes=0", flush=True)
    print("EXIT:0", flush=True)


if __name__ == "__main__":
    main()
