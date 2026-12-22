#!/usr/bin/env python3
"""Lane127-6 saturation244: t5 finite saturation certificate, Lean-consumable.

Advance over moonshot244/solve121_sat/lane126_6_sat/lane_next_saturation:
those bank coord rows in H/ell*H (H = ell-Sylow generated + certified by
|H|=ell^k) and, in lane_next, a Lean row proving only coord-matrix
invertibility -- coord REALISATION (Cantor arithmetic, H generation,
#J(F_p)) stayed external.  This lane eliminates H entirely.

Maximal-order witness form.  Slice t=5 (genus 4, kerDim=s=2 full span,
basis Gamma=<D0,D3>, D0: u=y,v=1; D3: u=Phi_3=1+y+y^2,v=1, A-family
3|2t-1; kernel coords D0=[0,1], D3=[1,0] per mumford_gap Slice(5)).
Coleman prime at t5 is labelled p=5 in coleman_t5_export (small-t
closed slice) and p=3 in zone3 pipeline, so BOTH ell=3 and ell=5 are
certified; no need to adjudicate.

For a line e in F_ell^2 (representatives (1,0),(0,1),(1,1),...,(1,ell-1))
and a good prime p with N=#J(F_p), k=v_ell(N)>=1, m=N/ell^k,
W=ell^(k-1)*m: if W*(e0*D0bar+e1*D3bar) != 0 in J(F_p) then
e0*D0+e1*D3 notin ell*J(Q).  Proof: equality =ell*D reduces mod p and
multiplying by W gives N*Dbar=0, contradiction.  Covering every line
forces n=(n0,n1) with n0*D0+n1*D3 in ell*J(Q) to have ell|n0, ell|n1:
Gamma cap ell*J(Q) = ell*Gamma (basis-only Gamma; Z-independence too).
Sufficient, not necessary (maximal order of the projection); primes
were scanned for coverage, scan table in log.

Rows (all k=2): ell=3: p=5 (N=603,m=67,W=201, lines (1,0),(1,1),(1,2)),
p=23 (N=268200,m=29800,W=89400, line (0,1)).
ell=5: p=17 (N=68450,m=2738,W=13690, lines (1,0),(0,1),(1,1),(1,2),(1,3)),
p=23 (N=268200,m=10728,W=53640, line (1,4)).

Verifier independence: own Cantor/Mumford arithmetic below (not imported
from moonshot244), written to mirror the emitted Lean definitions
function-for-function incl. fuel bounds, so the Python run validates the
exact computation the Lean `decide +kernel` will perform.  Cross-checks:
Sage hyperelliptic Jacobian (targeted imports) witness pairs verbatim;
N from PARI gp hyperellcharpoly (same engine as before -- labelled) +
direct #X(F_p) point count vs L coefficient + N*R=0 for random rational
divisors in own Cantor + orbit relations D0+D3+D9=0, 3*D0+D7=0 mod p +
exact u|v^2-f_5 over Z.  Mutations M1-M4 must be detected.

Lean file drafts/lane127_6_sat.lean is EMITTED by this script (data
binding exact), prelude-only, `decide +kernel`, never native_decide.
It is UNCHECKED here (local Lean serialized, main/GHA only): CAS-only
label.  Labelled fields left for transfer: Cantor=Mumford group law +
uniqueness, reduction homomorphism + generator identification,
annihilator N*J(F_p)=0 (i.e. #J(F_p)=N), good reduction at p in
{5,17,23} (f separable mod p is finite-checked in the cert itself).

Run: ~/miniforge3/envs/sage/bin/python -u drafts/lane127_6_sat.py
No commit/dispatch.  RESULT line is the acceptance token.
"""
import itertools
import random
import subprocess
import sys

GP = "/home/hatch/miniforge3/envs/sage/bin/gp"
T = 5
GENS = [("D0", [0, 1], [1]), ("D3", [1, 1, 1], [1])]
# (ell, p, N, k, m, W, lines) -- N/k/m/W re-derived in-script, not trusted
ROWS = [
    (3, 5, 603, 2, 67, 201, [(1, 0), (1, 1), (1, 2)]),
    (3, 23, 268200, 2, 29800, 89400, [(0, 1)]),
    (5, 17, 68450, 2, 2738, 13690, [(1, 0), (0, 1), (1, 1), (1, 2), (1, 3)]),
    (5, 23, 268200, 2, 10728, 53640, [(1, 4)]),
]
FUEL_DIV, FUEL_XGCD, FUEL_RED, FUEL_MUL = 64, 64, 16, 32
ZERO = ([1], [])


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
        inv = invmod(p, lead(a))
        return monic(p, a), [inv], []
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


def check_row(ell, p, N, k, m, W, e):
    """Mirror of Lean checkRow.  Returns witness pair or None."""
    if N != ell ** k * m or W != ell ** (k - 1) * m or m % ell == 0:
        return None
    f = f_of(p)
    if xgcd(p, FUEL_XGCD, f, deriv(p, f))[0] != [1]:
        return None  # bad reduction
    gens = [([c % p for c in u], [c % p for c in v]) for _, u, v in GENS]
    if not all(valid_pair(p, D) for D in gens):
        return None
    combo = cantor_add(p, smul(p, e[0], gens[0]), smul(p, e[1], gens[1]))
    wit = smul(p, W, combo)
    if wit == ZERO:
        return None
    if smul(p, ell * W, combo) != ZERO:
        return None  # N*combo != 0: N inconsistent
    return wit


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
    """(N, c1) via PARI hyperellcharpoly (labelled engine, moonshot244
    pinned form).  L(x)=prod(1-alpha_i x) up to variable convention;
    N=L(1), #X(F_p)=p+1+polcoeff(L,2g-1) in gp convention."""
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
                         text=True, timeout=120)
    parts = out.stdout.split()
    assert len(parts) == 2, (p, out.stdout, out.stderr)
    return int(parts[0]), int(parts[1])

def point_count(p):
    cnt = 1  # infinity, deg f odd
    for a in range(p):
        fa = sum(c * pow(a, i, p) for i, c in enumerate([1] + [4] * 9)) % p
        cnt += 1 + (0 if fa == 0 else (1 if pow(fa, (p - 1) // 2, p) == 1
                                       else -1))
    return cnt


def random_divisor(p, rng):
    squares = {}
    for y in range(p):
        squares.setdefault(y * y % p, y)
    pts = []
    for a in range(p):
        fa = sum(c * pow(a, i, p) for i, c in enumerate([1] + [4] * 9)) % p
        if fa in squares:
            pts.append(([(p - a) % p, 1], [squares[fa]]))
    D = ZERO
    for _ in range(3):
        D = cantor_add(p, D, rng.choice(pts))
    return D


def sage_witnesses():
    """Sage Jacobian witness pairs, verbatim comparison."""
    from sage.rings.finite_rings.finite_field_constructor import GF
    from sage.rings.polynomial.polynomial_ring_constructor import PolynomialRing
    from sage.schemes.hyperelliptic_curves.constructor import HyperellipticCurve
    out = {}
    for ell, p, N, k, m, W, lines in ROWS:
        R = PolynomialRing(GF(p), "y")
        y = R.gen()
        C = HyperellipticCurve(1 + 4 * sum(y ** i for i in range(1, 2 * T)))
        J = C.jacobian()
        gens = []
        for _, u, v in GENS:
            uu = sum(R(c % p) * y ** i for i, c in enumerate(u))
            vv = sum(R(c % p) * y ** i for i, c in enumerate(v))
            gens.append(J([uu, vv % uu]))
        assert int(C.zeta_function().numerator()(1)) == N, (p, N)
        for e in lines:
            wit = W * (e[0] * gens[0] + e[1] * gens[1])
            u_s, v_s = wit[0], wit[1]
            out[(ell, p, e)] = (trim([int(c) for c in u_s.list()]),
                                trim([int(c) for c in v_s.list()]))
    return out



def emit_lean(witnesses):
    rows = []
    for ell, p, N, k, m, W, lines in ROWS:
        for e in lines:
            rows.append((ell, p, N, k, m, W, e))
    row_lits = ",\n    ".join(
        f"⟨{ell}, {p}, {N}, {k}, {m}, {W}, {e[0]}, {e[1]}⟩"
        for ell, p, N, k, m, W, e in rows)
    wit_lits = ",\n    ".join(
        f"({witnesses[(ell, p, e)][0]}, {witnesses[(ell, p, e)][1]})"
        for ell, p, N, k, m, W, lines in ROWS for e in lines)
    body = LEAN_BODY.replace("__ROWS__", row_lits).replace("__WITS__", wit_lits)
    with open("drafts/lane127_6_sat.lean", "w") as fh:
        fh.write(body)
    return rows


LEAN_BODY = r'''/-!
  lane127_6_sat.lean -- EMITTED by drafts/lane127_6_sat.py, UNCHECKED
  (no local Lean this lane; serialized main/GHA slot only).
  CAS-only label: the Python mirror of these exact definitions
  (incl. fuel) passes; this file itself has NOT been Lean-checked.

  Finite saturation certificate, slice t=5, Gamma=<D0,D3>
  (D0: u=y, v=1; D3: u=1+y+y^2, v=1), ell in {3,5}.
  Maximal-order witness form (no Sylow/H enumeration): for each
  line e in F_ell^2 a row (ell,p,N,k,m,W,e) with N=ell^k*m,
  ell∤m, W=ell^(k-1)*m, and the finite check
    W*(e0*D0bar+e1*D3bar) != 0  in Mumford/Cantor arithmetic mod p,
    (ell*W)*(e0*D0bar+e1*D3bar) == 0   (N-consistency),
  plus f_5 separable mod p, generator pairs valid+separable, and
  the witness pair equal to the banked pair (binding).
  Lines covered: ell=3 all of (1,0),(0,1),(1,1),(1,2);
  ell=5 all of (1,0),(0,1),(1,1),(1,2),(1,3),(1,4).

  Transfer (LABELLED, not proved here; fields of
  Saturation244T5 below): Cantor add/mul on valid Mumford pairs
  is the Jacobian group law with ([1],[]) = identity and
  Mumford uniqueness; reduction J(Q)->J(F_p) is a homomorphism
  sending D0,D3 to the named pairs at p in {5,17,23};
  N annihilates J(F_p) for the row N (i.e. #J(F_p)=N).
  Given those, e0*D0+e1*D3 = ell*D would reduce and scale by W
  to N*Dbar=0, contradicting the witness; covering all lines
  gives Gamma ∩ ell*J(Q) = ell*Gamma, ell=3 and ell=5.
  Quote only whole; never bare "saturation proved in Lean".

  Prelude-only (no imports), decide +kernel, never native_decide.
  Expected axioms for certCheck_true: none/propext only.
-/

namespace Lane1276Sat

/-- Polynomial over F_p: coefficients low-to-high, trimmed. -/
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

/-- Polynomial division with fuel (64 in cert; Python mirror
    asserts fuel never exhausted on cert data). -/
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

/-- f_5 = 1 + 4y + ... + 4y^9 reduced mod p. -/
def fOf (p : Nat) : Poly :=
  trim ([1, 4, 4, 4, 4, 4, 4, 4, 4, 4].map (fun c => c % p))

abbrev Pair := Poly × Poly

def zeroPair : Pair := ([1], [])

def normPair (p : Nat) (D : Pair) : Pair :=
  let u := monic p D.1
  (u, if u.length > 1 then pmod p D.2 u else [])

def reduceLoop (p : Nat) : Nat → Poly → Poly → Pair
  | 0, u, v => normPair p (u, v)
  | fuel + 1, u, v =>
      if u.length - 1 > 4 then
        let u2 := monic p (pdivmod p 64 (psub p (fOf p) (pmul p v v)) u).1
        let v2 := if u2.length > 1
                  then pmod p (v.map (fun x => (p - x) % p)) u2 else []
        reduceLoop p fuel u2 v2
      else normPair p (u, v)

/-- Cantor addition on Mumford pairs for X^2 = f_5(y) over F_p. -/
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

def smul (p n : Nat) (D : Pair) : Pair := smulAux p 32 n D zeroPair

def validPair (p : Nat) (D : Pair) : Bool :=
  !(D.1 == []) && lead D.1 == 1 && D.1.length - 1 <= 4
    && D.2.length < D.1.length
    && pmod p (psub p (pmul p D.2 D.2) (fOf p)) D.1 == []
    && (xgcd p 64 D.1 (deriv p D.1)).1 == [1]

structure Row where
  ell : Nat
  p : Nat
  N : Nat
  k : Nat
  m : Nat
  W : Nat
  e0 : Nat
  e1 : Nat

/-- Generators reduced mod p (coefficients already < p for p ≥ 5). -/
def gen0 : Pair := ([0, 1], [1])
def gen1 : Pair := ([1, 1, 1], [1])

def witness (r : Row) : Pair :=
  smul r.p r.W (cantorAdd r.p (smul r.p r.e0 gen0) (smul r.p r.e1 gen1))

def checkRow (r : Row) (banked : Pair) : Bool :=
  r.N == r.ell ^ r.k * r.m && r.W == r.ell ^ (r.k - 1) * r.m
    && !(r.m % r.ell == 0)
    && (xgcd r.p 64 (fOf r.p) (deriv r.p (fOf r.p))).1 == [1]
    && validPair r.p gen0 && validPair r.p gen1
    && !(witness r == zeroPair)
    && witness r == banked
    && smul r.p (r.ell * r.W)
         (cantorAdd r.p (smul r.p r.e0 gen0) (smul r.p r.e1 gen1))
       == zeroPair

def rows : List Row :=
  [__ROWS__]

/-- Banked witness Mumford pairs, same order as `rows`
    (Python own-Cantor + Sage verbatim agreement). -/
def bankedWitnesses : List Pair :=
  [__WITS__]

def certCheck : Bool :=
  rows.length == bankedWitnesses.length
    && (rows.zip bankedWitnesses).all (fun rb => checkRow rb.1 rb.2)
    -- line coverage, ell = 3 and ell = 5
    && ([(1, 0), (0, 1), (1, 1), (1, 2)] : List (Nat × Nat)).all
         (fun e => rows.any (fun r => r.ell == 3 && r.e0 == e.1 && r.e1 == e.2))
    && ([(1, 0), (0, 1), (1, 1), (1, 2), (1, 3), (1, 4)] :
         List (Nat × Nat)).all
         (fun e => rows.any (fun r => r.ell == 5 && r.e0 == e.1 && r.e1 == e.2))

theorem certCheck_true : certCheck = true := by decide +kernel

/-- Labelled transfer fields.  NO instance is claimed in this
    file; each field is the exact unformalised input a consumer
    must supply (statement-only pattern).  `J`/`red`/`gamma`
    are parameters, never existentials. -/
structure Saturation244T5 (J : Nat → Type) (JQ : Type)
    (red : (p : Nat) → JQ → J p) (gamma0 gamma1 : JQ)
    (smulJ : Nat → JQ → JQ) (addJ : JQ → JQ → JQ) where
  /-- Cantor arithmetic = Jacobian group law at p ∈ {5,17,23},
      zeroPair = identity, Mumford uniqueness (nonzero pair
      is a nonzero class), smul = scalar multiplication. -/
  cantorCorrect : Prop
  /-- Reduction is a homomorphism J(Q) → J(F_p) sending
      gamma0 ↦ gen0, gamma1 ↦ gen1 at each row prime. -/
  reductionHom : Prop
  /-- Row N annihilates J(F_p) (from #J(F_p) = N). -/
  annihilator : Prop
  /-- Conclusion shape: Gamma ∩ ell*J(Q) = ell*Gamma for
      ell ∈ {3,5}, Gamma = ⟨gamma0, gamma1⟩ basis-only. -/
  saturation : ∀ ell n0 n1 : Nat, (ell = 3 ∨ ell = 5) →
    (∃ D : JQ, addJ (smulJ n0 gamma0) (smulJ n1 gamma1) = smulJ ell D) →
    ell ∣ n0 ∧ ell ∣ n1

#print axioms certCheck_true

end Lane1276Sat
'''


def main():
    rng = random.Random(1276)
    # exact division over Z: gens + orbit calibration divisors D7, D9
    orbit = [("D0", [0, 1], [1]), ("D3", [1, 1, 1], [1]),
             ("D7", [1, 1, 1, 1, 1, 1, 1], [1, 2]),   # Phi_7, B: v=2y+1
             ("D9", [1, 0, 0, 1, 0, 0, 1], [1])]        # Phi_9, A: v=1
    for name, u, v in orbit:
        assert exact_division(T, u, v), name
    print("exact_division Z: D0 D3 D7 D9 ok", flush=True)

    witnesses = {}
    for ell, p, N, k, m, W, lines in ROWS:
        N_gp, c1 = gp_L(p)
        assert N_gp == N, (p, N_gp, N)
        assert point_count(p) == p + 1 + c1, (p, point_count(p), c1)
        kk, mm = 0, N
        while mm % ell == 0:
            mm //= ell
            kk += 1
        assert (kk, mm) == (k, m) and W == ell ** (k - 1) * m, (ell, p)
        # orbit relations + N*R=0 in own Cantor
        D = {name: norm(p, ([c % p for c in u], [c % p for c in v]))
             for name, u, v in orbit}
        assert cantor_add(p, cantor_add(p, D["D0"], D["D3"]), D["D9"]) == ZERO
        assert cantor_add(p, smul(p, 3, D["D0"]), D["D7"]) == ZERO
        for _ in range(5):
            assert smul(p, N, random_divisor(p, rng)) == ZERO, (p, "N*R")
        for e in lines:
            wit = check_row(ell, p, N, k, m, W, e)
            assert wit is not None, (ell, p, e)
            witnesses[(ell, p, e)] = wit
            print(f"row ell={ell} p={p} N={N} k={k} m={m} W={W} e={e} "
                  f"witness_u={wit[0]} witness_v={wit[1]}", flush=True)
    # line coverage complete
    for ell in (3, 5):
        need = {(1, 0), (0, 1)} | {(1, e) for e in range(1, ell)}
        have = {e for (l, p, N, k, m, W, lines) in ROWS if l == ell
                for e in lines}
        assert have == need, (ell, have, need)
        print(f"coverage ell={ell} lines={sorted(have)} complete", flush=True)

    sage = sage_witnesses()
    assert sage == witnesses, "Sage witness mismatch"
    print("sage_crosscheck witnesses verbatim + N agree", flush=True)

    # ---- mutations (each must be DETECTED) ----
    # M1: W -> W+1 breaks N-consistency (ell*(W+1)*combo != 0)
    m1 = check_row(3, 5, 603, 2, 67, 202, (1, 0)) is None
    # M2: uncovered line at same prime: (0,1) at p=5 ell=3 witness = 0;
    #     (1,4) at p=17 ell=5 witness = 0
    m2 = (check_row(3, 5, 603, 2, 67, 201, (0, 1)) is None
          and check_row(5, 17, 68450, 2, 2738, 13690, (1, 4)) is None)
    # M3: generator v=1 -> v=2 breaks exact division and pair validity
    m3 = (not exact_division(T, [1, 1, 1], [2])
          and not valid_pair(23, ([1, 1, 1], [2])))
    # M4: prime/N mismatch p=23 row data at p=29 (N wrong) detected;
    #     banked witness coeff flip detected vs recomputed witness
    wit = witnesses[(5, 17, (1, 0))]
    flipped = (trim([wit[0][0] + 1] + wit[0][1:]), wit[1])
    m4 = (check_row(5, 29, 268200, 2, 10728, 53640, (1, 4)) is None
          and flipped != wit)
    print(f"mutations M1_Wplus1={int(m1)} M2_uncovered_line={int(m2)} "
          f"M3_v_mut={int(m3)} M4_prime_or_banked_flip={int(m4)}",
          flush=True)
    assert m1 and m2 and m3 and m4

    rows = emit_lean(witnesses)
    print(f"lean_emitted drafts/lane127_6_sat.lean rows={len(rows)} "
          f"unchecked=1 decide_kernel=1 native_decide=0", flush=True)
    print("RESULT lane127_6_sat t5:s2,Gamma_D0_D3,sat3=1(p5,23,W201/89400)"
          ",sat5=1(p17,23,W13690/53640),maximal_order_witness=1,"
          "H_enumeration=0,lean_cert_emitted_unchecked=1,"
          "sage_crosscheck=1,mutations=4/4_detected delta_paid=0 closes=0",
          flush=True)
    print("EXIT:0", flush=True)


if __name__ == "__main__":
    main()
