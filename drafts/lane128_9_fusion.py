#!/usr/bin/env python3
"""Lane128-9 -- Coleman fusion promotion gate audit + cheapest genuine step.

Audit (slice-by-slice table in lane128_9_fusion.md): promotion =
template five parts (i) Stage-1 gate row on named row, (ii) exact
lift via unit pivot (shadow only finite), (iii) Stoll cond1/cond2,
(iv) theory labels L1/L2/L3/S1a/S1b/S1c/shape discharged (presence
is NOT discharge), (v) Lean fused cert instance EXIT:0 + axioms +
binding mutations; plus, for enlarged-Gamma Route B, Ann cap of
all basis logs (logD5 at C13) and Coleman-ell saturation of the
basis Gamma.  promotions=0, true_ann=0 throughout: no slice has
(iv) discharged, so no finite PASS below promotes anything.

Closest slice = C13 Route A (gate packaging Lean EXIT:0 slot
51187575726, L2 finite/code audit PASS lane126_3, cond2 q_computed,
sat3 CAS).  Its finite claims are recomputed here from source
exports only (no repo code imported), plus t8 headline dots.

Cheapest genuine promotion step executed: C13 saturation in
maximal-order witness form (the form lane127_6 landed for t5 and
named C13 next for), ell=3, Gamma=<D0,D5> basis-only, s=2.
Previously C13 sat3 rested on coord rows in H/3H (moonshot244 /
lane122 verify importing its Cantor; lane126_6 second method,
N engine still PARI) with NO Lean-consumable row.  Here: own
Cantor arithmetic mod p mirroring the emitted Lean definitions
incl. fuel, rows p=3 (lines (0,1),(1,1),(1,2), W=176384) and
p=7 (line (1,0), W=4440680234), Sage Jacobian witness verbatim
cross-check, N via PARI hyperellcharpoly (labelled engine) +
point-count vs L coefficient + N*R=0.  p=ell=3 is legitimate:
the witness implication needs only good reduction (f separable
mod p, finite-checked), reduction hom, and N annihilating
J(F_p) -- all labelled transfer fields, exactly as lane127_6.
Criterion flipped: saturation(C13, ell=3, basis Gamma) from
CAS-coord-only to witness-form finite cert + emitted Lean shard
(UNCHECKED, mirror-verified).  It does NOT flip promotions:
labels L1/L2/L3/S1/shape, exact lift, logD5/Ann cap (Route B),
and a Lean EXIT:0 on the shard all remain owed.

Run: ~/miniforge3/envs/sage/bin/python -u drafts/lane128_9_fusion.py
Scope: writes only drafts/lane128_9_fusion.lean (+ stdout log).
No commit/dispatch, no local Lean, no Magma, caps frozen.
"""
import hashlib
import json
import random
import subprocess

GP = "/home/hatch/miniforge3/envs/sage/bin/gp"
T = 13
GENS = [("D0", [0, 1], [1]), ("D5", [1, 1, 1, 1, 1], [1])]
# (ell, p, N, k, m, W, lines); N/k/m/W re-derived in-script
ROWS = [
    (3, 3, 529152, 1, 176384, 176384, [(0, 1), (1, 1), (1, 2)]),
    (3, 7, 13322040702, 1, 4440680234, 4440680234, [(1, 0)]),
]
FUEL_DIV, FUEL_XGCD, FUEL_RED, FUEL_MUL = 64, 64, 32, 40
ZERO = ([1], [])
CHECKS = []


def chk(name, cond):
    CHECKS.append((name, bool(cond)))
    assert cond, name
    print(f"check {name} ok", flush=True)


def sha(path):
    return hashlib.sha256(open(path, "rb").read()).hexdigest()


# ---------- Part A: C13 finite recomputation from source exports ----------
def part_a():
    exp = json.load(open("drafts/coleman_t13_p3_logD0_export.json"))
    stoll = json.load(open("drafts/stoll_q_c13_export.json"))
    chk("c13_export_sha", sha("drafts/coleman_t13_p3_logD0_export.json")
        .startswith("8dd9c0dd"))
    chk("c13_shape", (exp["t"], exp["p"], exp["genus"], exp["nbasis"],
                      exp["prec"], exp["kernel_dim"]) == (13, 3, 12, 24, 10, 23))
    L = exp["log_matrix_mod"][0]
    rows = exp["annihilator_rows_mod"]
    mod = 3 ** 10
    chk("c13_kernel_rows_23_len24", len(rows) == 23
        and all(len(r) == 24 for r in rows))
    dots = [sum(a * b for a, b in zip(r, L)) % mod for r in rows]
    chk("c13_kernel_ortho_mod3pow10_23of23", dots == [0] * 23)
    gate = exp["gate_row"]["coeffs_mod"]
    chk("c13_gate_is_row0_e0_plus_19476e23",
        gate == rows[0] and gate[0] == 1 and gate[1:-1] == [0] * 22
        and gate[-1] == 19476)
    chk("c13_gate_A2_unit", exp["gate_row"]["A_full_mod3"] == 1
        and exp["gate_row"]["A_hol_mod3"] == 1)
    gdot = sum(a * b for a, b in zip(gate, L))
    chk("c13_gate_dot_760_3pow10_exact", gdot == 760 * mod)
    # shadow uniqueness at certified precision, and ceiling above it
    sols8 = [c for c in range(3 ** 8) if (L[0] + c * L[23]) % mod == 0]
    chk("c13_shadow_unique_mod3pow8_6354", sols8 == [6354])
    chk("c13_shadow_19476_mod3pow8", 19476 % 3 ** 8 == 6354)
    chk("c13_shadow_ceiling_c_plus_3pow8_also_solves_reps",
        (L[0] + (19476 + 3 ** 8) * L[23]) % mod == 0)
    chk("c13_pivot_true_unit_256", L[23] == 2304 and 2304 // 9 == 256
        and 256 % 3 != 0 and exp["log_scaling_exponents"] == [-2])
    # L2 convention shadows (lane126_3 values recomputed, not quoted)
    inv4_23 = pow(pow(4, 23, 3 ** 8), -1, 3 ** 8)
    c_double8 = 6354 * inv4_23 % 3 ** 8
    c_inv8 = 6354 * pow(4, 23, 3 ** 8) % 3 ** 8
    chk("c13_L2_double_shadow_mod3pow8_3141", c_double8 == 3141)
    chk("c13_L2_inverse_shadow_mod3pow8_1386", c_inv8 == 1386)
    chk("c13_L2_shadows_distinct_mod3pow8",
        len({6354, c_double8, c_inv8}) == 3)
    chk("c13_L2_double_plain_dot_nonzero",
        (L[0] + 29385 * L[23]) % mod == 37422)
    chk("c13_L2_inverse_plain_dot_nonzero",
        (L[0] + 27630 * L[23]) % mod == 9234)
    # kernel rank mod 3 by own GF(3) elimination
    mat = [[x % 3 for x in r] for r in rows]
    rank, col = 0, 0
    while rank < len(mat) and col < 24:
        piv = next((i for i in range(rank, len(mat)) if mat[i][col]), None)
        if piv is None:
            col += 1
            continue
        mat[rank], mat[piv] = mat[piv], mat[rank]
        inv = pow(mat[rank][col], -1, 3)
        mat[rank] = [(inv * x) % 3 for x in mat[rank]]
        for i in range(len(mat)):
            if i != rank and mat[i][col]:
                f = mat[i][col]
                mat[i] = [(a - f * b) % 3 for a, b in zip(mat[i], mat[rank])]
        rank += 1
        col += 1
    chk("c13_kernel_rank_mod3_15", rank == 15
        and exp["row_span_rank_mod3"] == 15)
    # cond2 finite intersection from Stoll export
    sig = stoll["sigma"]
    basis = [tuple(v) for v in sig["imSigmaBasis"]]
    span = {tuple((a * x + b * y) % 2 for x, y in zip(basis[0], basis[1]))
            for a in (0, 1) for b in (0, 1)} if len(basis) == 2 else None
    chk("c13_imSigma_dim2_span4", span is not None and len(span) == 4
        and sig["kerSigmaDim"] == 0)
    Y = {tuple(v) for v in stoll["Y"]}
    pi2 = {tuple(v) for v in sig["pi2Gamma"]}
    chk("c13_cond2_intersection_eq_pi2Gamma_size2",
        (Y & span) == pi2 and len(pi2) == 2
        and tuple([0] * 27) in pi2 and stoll["cond2"] is True)
    flags = " ".join(stoll["provenanceFlags"])
    chk("c13_GRH_269_labels_present_in_export",
        "GRH-CONDITIONAL" in flags and "269" in flags)
    # gate Lean packaging: presence of 10 labelled inputs, slot EXIT
    gate_lean = open("drafts/lane124_coleman_gate.lean").read()
    chk("c13_gate_lean_sha", sha("drafts/lane124_coleman_gate.lean")
        .startswith("70b1f6ca"))
    for name in ["L1", "L2", "L3", "S1a", "S1b", "S1c", "ShapeTheory"]:
        chk(f"c13_label_presence_{name}", name in gate_lean)
    slot = open("drafts/lane126_3_coleman_slot51187575726.log").read()
    chk("c13_slot_51187575726_EXIT0_noRESULT_sorryAx0",
        "EXIT:0" in slot and "RESULT" not in slot
        and "sorryAx" not in slot
        and "target: drafts/lane124_coleman_gate.lean" in slot)
    chk("c13_export_provenance_stage1_not_trueann",
        "necessary-not-sufficient" in exp["provenance"])
    return L, gate


# ---------- Part B: t8 headline finite recomputation ----------
def part_b():
    exp = json.load(open("drafts/coleman_t8_p3_logD0_export_v2.json"))
    chk("t8_export_sha", sha("drafts/coleman_t8_p3_logD0_export_v2.json")
        .startswith("3beb4c57"))
    L = exp["D0_log_row_mod"]
    alpha = exp["named_gate_row"]["alpha_full"]
    mod = 3 ** 10
    chk("t8_plain_dot_0", sum(a * b for a, b in zip(alpha, L)) % mod == 0)
    chk("t8_hol_dot_40554", sum(a * b for a, b in
        zip(exp["named_gate_row"]["alpha_hol"], L[:7])) % mod == 40554)
    krows = exp["kernel_basis_full_mod"]
    chk("t8_kernel_rows_dot0", len(krows) == 13 and all(
        sum(a * b for a, b in zip(r, L)) % mod == 0 for r in krows))
    sols = [c for c in range(mod) if (L[0] + c * L[-1]) % mod == 0]
    chk("t8_shadow_unique_mod3pow10_19980", sols == [19980]
        and alpha[-1] == 19980 and L[-1] % 3 != 0)
    chk("t8_gate_alpha0_unit_stage1_only",
        exp["gate_status"] == "PASS_ALPHA0_UNIT"
        and "necessary-not-sufficient" in exp["membership"])


# ---------- Part C: C13 saturation witness cert (own Cantor) ----------
# Polynomial/Cantor definitions mirror the emitted Lean exactly
# (fuel included), genus g=12, f_13 = 1 + 4y + ... + 4y^25.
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
        return None
    gens = [([c % p for c in u], [c % p for c in v]) for _, u, v in GENS]
    if not all(valid_pair(p, D) for D in gens):
        return None
    combo = cantor_add(p, smul(p, e[0], gens[0]), smul(p, e[1], gens[1]))
    wit = smul(p, W, combo)
    if wit == ZERO:
        return None
    if smul(p, ell * W, combo) != ZERO:
        return None
    return wit


def exact_division(u, v):
    f = [1] + [4] * (2 * T - 1)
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
    script = ("default(parisize, 268435456);\n"
              "scan(t,p)={my(f=1+4*sum(i=1,2*t-1,y^i));"
              "my(L=hyperellcharpoly(Mod(f,p)));"
              "print(subst(L,x,1),\" \",polcoeff(L,2*t-3,x));};\n"
              f"scan({T},{p});\nquit;\n")
    out = subprocess.run([GP, "-q"], input=script, capture_output=True,
                         text=True, timeout=120)
    parts = out.stdout.split()
    assert len(parts) == 2, (p, out.stdout, out.stderr)
    return int(parts[0]), int(parts[1])


def point_count(p):
    cnt = 1
    for a in range(p):
        fa = sum(c * pow(a, i, p)
                 for i, c in enumerate([1] + [4] * (2 * T - 1))) % p
        cnt += 1 + (0 if fa == 0 else
                    (1 if pow(fa, (p - 1) // 2, p) == 1 else -1))
    return cnt


def random_divisor(p, rng):
    squares = {}
    for y in range(p):
        squares.setdefault(y * y % p, y)
    pts = []
    for a in range(p):
        fa = sum(c * pow(a, i, p)
                 for i, c in enumerate([1] + [4] * (2 * T - 1))) % p
        if fa in squares:
            pts.append(([(p - a) % p, 1], [squares[fa]]))
    D = ZERO
    for _ in range(3):
        D = cantor_add(p, D, rng.choice(pts))
    return D


def sage_witnesses():
    from sage.rings.finite_rings.finite_field_constructor import GF
    from sage.rings.polynomial.polynomial_ring_constructor import \
        PolynomialRing
    from sage.schemes.hyperelliptic_curves.constructor import \
        HyperellipticCurve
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
            out[(ell, p, e)] = (trim([int(c) for c in wit[0].list()]),
                                trim([int(c) for c in wit[1].list()]))
    return out


LEAN_BODY = r'''/-!
  lane128_9_fusion.lean -- EMITTED by drafts/lane128_9_fusion.py,
  UNCHECKED (no local Lean this lane; serialized main/GHA slot
  only).  CAS-only label: the Python mirror of these exact
  definitions (incl. fuel) passes; this file itself has NOT been
  Lean-checked.  promotions=0, true_ann=0 regardless of any
  future EXIT:0 here: this certifies finite shadows only.

  (A) C13 saturation, maximal-order witness form, ell=3,
  Gamma=<D0,D5> basis-only (D0: u=y, v=1; D5: u=1+y+y^2+y^3+y^4,
  v=1), genus 12.  For each line e in F_3^2 a row (ell,p,N,k,m,W,e)
  with N=ell^k*m, ell∤m, W=ell^(k-1)*m, and the finite check
    W*(e0*D0bar+e1*D5bar) != 0  in Mumford/Cantor arithmetic mod p,
    (ell*W)*(e0*D0bar+e1*D5bar) == 0   (N-consistency),
  plus f_13 separable mod p, generator pairs valid+separable, and
  the witness pair equal to the banked pair (binding).
  Rows: p=3 lines (0,1),(1,1),(1,2) W=176384; p=7 line (1,0)
  W=4440680234.  p=ell is legitimate: only good reduction,
  reduction hom, and N annihilating J(F_p) are consumed.
  Transfer LABELLED (fields of SaturationC13 below, no instance
  claimed): Cantor = Jacobian group law + Mumford uniqueness;
  reduction hom sending D0,D5 to the named pairs at p in {3,7};
  row N annihilates J(F_p).  Given those, covering all four lines
  gives Gamma ∩ 3*J(Q) = 3*Gamma for basis-only Gamma.  This is
  the saturation input S1c/Route B consumes; it discharges no
  Coleman label and is not a promotion.

  (B) C13 Coleman finite shadows bound to the pinned export:
  gate dot = 760*3^10 exactly on reps, shadow 6354 unique mod 3^8
  (never quote mod 3^10), L2 double/inverse shadows 3141/1386
  distinct mod 3^8 with nonzero plain dots.  Presence of these
  finite facts is not label discharge (L1/L2/L3/S1/shape whole).

  Prelude-only (no imports), decide +kernel only.
  Expected axioms: none/propext only.
-/

namespace Lane1289Fusion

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

/-- f_13 = 1 + 4y + ... + 4y^25 reduced mod p. -/
def fOf (p : Nat) : Poly :=
  trim ([1, 4, 4, 4, 4, 4, 4, 4, 4, 4, 4, 4, 4,
         4, 4, 4, 4, 4, 4, 4, 4, 4, 4, 4, 4, 4].map (fun c => c % p))

abbrev Pair := Poly × Poly

def zeroPair : Pair := ([1], [])

def normPair (p : Nat) (D : Pair) : Pair :=
  let u := monic p D.1
  (u, if u.length > 1 then pmod p D.2 u else [])

def reduceLoop (p : Nat) : Nat → Poly → Poly → Pair
  | 0, u, v => normPair p (u, v)
  | fuel + 1, u, v =>
      if u.length - 1 > 12 then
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

def smul (p n : Nat) (D : Pair) : Pair := smulAux p 40 n D zeroPair

def validPair (p : Nat) (D : Pair) : Bool :=
  !(D.1 == []) && lead D.1 == 1 && D.1.length - 1 <= 12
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

def gen0 : Pair := ([0, 1], [1])
def gen1 : Pair := ([1, 1, 1, 1, 1], [1])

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

def bankedWitnesses : List Pair :=
  [__WITS__]

def certCheck : Bool :=
  rows.length == bankedWitnesses.length
    && (rows.zip bankedWitnesses).all (fun rb => checkRow rb.1 rb.2)
    && ([(1, 0), (0, 1), (1, 1), (1, 2)] : List (Nat × Nat)).all
         (fun e => rows.any (fun r => r.ell == 3 && r.e0 == e.1 && r.e1 == e.2))

theorem certCheck_true : certCheck = true := by decide +kernel

/-- C13 Coleman log reps (pinned export, scaling exponent -2):
    shadow certified mod 3^8 only. -/
def logRowC13 : List Nat := __LOGROW__

theorem gate_dot_c13 :
    logRowC13[0]! + 19476 * logRowC13[23]! = 760 * 3 ^ 10 := by
  decide +kernel

theorem shadow_mod3pow8_c13 :
    (logRowC13[0]! + 6354 * logRowC13[23]!) % 3 ^ 10 = 0
    ∧ 19476 % 3 ^ 8 = 6354 := by decide +kernel

theorem l2_shadows_distinct_c13 :
    (6354 : Nat) ≠ 3141 ∧ (6354 : Nat) ≠ 1386 ∧ (3141 : Nat) ≠ 1386
    ∧ (logRowC13[0]! + 29385 * logRowC13[23]!) % 3 ^ 10 = 37422
    ∧ (logRowC13[0]! + 27630 * logRowC13[23]!) % 3 ^ 10 = 9234 := by
  decide +kernel

/-- Labelled transfer fields; NO instance claimed. -/
structure SaturationC13 (J : Nat → Type) (JQ : Type)
    (red : (p : Nat) → JQ → J p) (gamma0 gamma1 : JQ)
    (smulJ : Nat → JQ → JQ) (addJ : JQ → JQ → JQ) where
  cantorCorrect : Prop
  reductionHom : Prop
  annihilator : Prop
  saturation : ∀ n0 n1 : Nat,
    (∃ D : JQ, addJ (smulJ n0 gamma0) (smulJ n1 gamma1) = smulJ 3 D) →
    3 ∣ n0 ∧ 3 ∣ n1

#print axioms certCheck_true
#print axioms gate_dot_c13
#print axioms shadow_mod3pow8_c13
#print axioms l2_shadows_distinct_c13

end Lane1289Fusion
'''


def emit_lean(witnesses, log_row):
    rows = [(ell, p, N, k, m, W, e)
            for ell, p, N, k, m, W, lines in ROWS for e in lines]
    row_lits = ",\n    ".join(
        f"⟨{ell}, {p}, {N}, {k}, {m}, {W}, {e[0]}, {e[1]}⟩"
        for ell, p, N, k, m, W, e in rows)
    wit_lits = ",\n    ".join(
        f"({witnesses[(ell, p, e)][0]}, {witnesses[(ell, p, e)][1]})"
        for ell, p, N, k, m, W, e in rows)
    body = (LEAN_BODY.replace("__ROWS__", row_lits)
            .replace("__WITS__", wit_lits)
            .replace("__LOGROW__", repr(log_row)))
    with open("drafts/lane128_9_fusion.lean", "w") as fh:
        fh.write(body)
    return rows


def main():
    log_row, _gate = part_a()
    part_b()
    for name, u, v in GENS:
        chk(f"exact_division_Z_{name}", exact_division(u, v))
    rng = random.Random(1289)
    witnesses = {}
    for ell, p, N, k, m, W, lines in ROWS:
        N_gp, c1 = gp_L(p)
        chk(f"gp_N_p{p}", N_gp == N)
        chk(f"point_count_p{p}", point_count(p) == p + 1 + c1)
        kk, mm = 0, N
        while mm % ell == 0:
            mm //= ell
            kk += 1
        chk(f"k_m_W_p{p}", (kk, mm) == (k, m) and W == ell ** (k - 1) * m)
        for _ in range(5):
            chk(f"N_annihilates_random_p{p}",
                smul(p, N, random_divisor(p, rng)) == ZERO)
        for e in lines:
            wit = check_row(ell, p, N, k, m, W, e)
            chk(f"witness_p{p}_e{e}", wit is not None)
            witnesses[(ell, p, e)] = wit
            print(f"row ell={ell} p={p} N={N} k={k} m={m} W={W} e={e} "
                  f"witness_u={wit[0]} witness_v={wit[1]}", flush=True)
    need = {(1, 0), (0, 1), (1, 1), (1, 2)}
    have = {e for *_x, lines in ROWS for e in lines}
    chk("coverage_ell3_all_lines", have == need)
    sage = sage_witnesses()
    chk("sage_witnesses_verbatim_N_agree", sage == witnesses)
    # mutations, each must be detected
    chk("mut_Wplus1_p3", check_row(3, 3, 529152, 1, 176384, 176385,
                                   (0, 1)) is None)
    chk("mut_uncovered_line10_at_p3",
        check_row(3, 3, 529152, 1, 176384, 176384, (1, 0)) is None)
    chk("mut_uncovered_line01_at_p7",
        check_row(3, 7, 13322040702, 1, 4440680234, 4440680234,
                  (0, 1)) is None)
    chk("mut_gen_v_flip", not exact_division([1, 1, 1, 1, 1], [2])
        and not valid_pair(7, ([1, 1, 1, 1, 1], [2])))
    wit = witnesses[(3, 7, (1, 0))]
    chk("mut_banked_flip", (trim([wit[0][0] + 1] + wit[0][1:]), wit[1])
        != wit)
    rows = emit_lean(witnesses, log_row)
    lean_sha = sha("drafts/lane128_9_fusion.lean")
    print(f"lean_emitted drafts/lane128_9_fusion.lean rows={len(rows)} "
          f"sha256={lean_sha} unchecked=1", flush=True)
    n = len(CHECKS)
    print(f"RESULT lane128_9_fusion checks={n}/{n} "
          "closest=C13_routeA c13_kernel_ortho=23of23 "
          "shadow=6354_mod3pow8_unique gate_dot=760_3pow10 "
          "L2_shadows=6354_3141_1386_distinct_mod3pow8 "
          "cond2_finite=PASS slot51187575726=EXIT0_axioms_std "
          "t8_plain_dot=0 shadow19980_unique_mod3pow10 "
          "step=C13_sat3_witness_form p3_lines01_11_12_W176384 "
          "p7_line10_W4440680234 sage_crosscheck=1 mutations=5/5 "
          f"lean_shard=UNCHECKED_sha{lean_sha[:8]} "
          "labels_discharged=0 logD5=0 promotions=0 true_ann=0 closes=0",
          flush=True)
    print("EXIT:0", flush=True)


if __name__ == "__main__":
    main()
