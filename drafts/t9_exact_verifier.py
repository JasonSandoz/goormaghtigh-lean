#!/usr/bin/env python3
"""t9 enlarged-Gamma exact-stage verifier (standalone).

Spec: drafts/gate_t9_verifier_exec.md step 2 + toy gate step 3/4.
Labels, quotable only whole: t9 v3 GRH-conditional, kerDim s=4 /
threshold 6 / slack 2, cond1=0, kerSigmaDim=1, isoUsed=0,
clgp order 2, verifier PASS, export sha256 7158fdee...21944.
Repair iff coords(D1) in {T1=(1,0,1,1), T2=(0,0,1,0)};
off-target = finite-index exit, never cond1 repair. A verified
D1 alone closes nothing (delta_class<=2 + theory fields owed);
no LTS upload from this lane.

verify_candidate(u_coeffs[, v_coeffs]) recomputes, exactly:
  (a) Mumford identity v^2 = 4*f9+1 (mod u) over Q,
      f9 = y+...+y^17. If v is not supplied it is constructed:
      GP factor(u) over Q, per irreducible factor p^e the root
      of h/p^t mod p via nffactor in Q[y]/(p) (t = p-adic
      valuation of h; t odd < e is an exact identity failure,
      no root is an exact identity failure), Hensel lift to
      p^(e-t), CRT across factors. The constructed v is then
      re-checked by exact rational polynomial division.
  (b) delta-coords: delta = (-1)^d * u(1/z) in K = Q[z]/(g),
      g = z^17 + 4*(1+z+...+z^16). Ambient exponent vector
      e in F2^32 against the pinned export's ambient generators
      is solved from bnfsunit discrete logs (delta and every
      generator, same enlarged S-unit basis; ambient gens
      need not be S-units, measured gen11 norm -3/23), then certified exactly:
      delta / prod a_i^{e_i} must be a square in K, with the
      square root returned by GP nffactor and re-verified by
      exact rational arithmetic mod g in this file. The bnf
      step is therefore only a solver; the certificate check
      does not trust it. Coords c in F2^4 solve
      kernelBasis * c = e exactly over F2.

GP discipline: generated scripts are single-line statements
inside main(), per-row assignments, definitions-load RESULT
printed first, script ends quit;. GP exits 0 on syntax error,
so missing RESULT = failure at any EXIT.

Toy gate (default run, light): u=y => coords (1,0,0,1)
(alpha-sign anchor), u=y^2 => coords 0, planted u0=y with
v=-1 => planted coords (1,0,0,1), mutated u=y+1 => exact
identity failure (never silently (1,0,0,1)), mutated v =>
identity failure, refusals: non-monic, deg>8, float coeff,
drifted export sha. No search box opens until this passes.
"""
import hashlib, json, os, shutil, subprocess, sys
from fractions import Fraction
from pathlib import Path

EXPORT = Path("drafts/t9_selmer_fast_v3.json")
EXPORT_SHA256 = "7158fdeed7a26e31b9d76d8a582a68ae8c85eb6c061512a6cd0512bd43521944"
S_FIN = [2, 3, 71, 131, 9311, 32939, 548201]
T1, T2 = (1, 0, 1, 1), (0, 0, 1, 0)
KERNEL_COL_SUPPORT = [{1, 2}, {3}, {0, 4}, {1, 5, 6, 8}]
D0_SUPPORT = {2, 5, 6, 8}
GP_TIMEOUT = 120


class Refusal(Exception):
    """Input refused: RESULT line + rc != 0 at the CLI."""


class VerifierError(Exception):
    """Exact-stage failure (GP/RESULT/certificate), never a pass."""


# ---------- pinned export ----------

def load_pinned(export_path=EXPORT, expected_sha=EXPORT_SHA256):
    raw = Path(export_path).read_bytes()
    if hashlib.sha256(raw).hexdigest() != expected_sha:
        raise Refusal("export_sha_drift")
    d = json.loads(raw)
    if not (d["kerDim"] == 4 and d["threshold"] == 6 and d["slack"] == 2
            and d["isoUsed"] == 0 and d["clgpOrder"] == 2
            and d["d0Coords"] == [1, 0, 0, 1]
            and d["descentPrimes"] == S_FIN
            and len(d["ambientGeneratorCoeffs"]) == 32
            and len(d["kernelBasis"]) == 32):
        raise Refusal("export_field_drift")
    kb = d["kernelBasis"]
    for c in range(4):
        if {i for i, row in enumerate(kb) if row[c]} != KERNEL_COL_SUPPORT[c]:
            raise Refusal(f"kernel_col{c}_support_drift")
    if {i for i, b in enumerate(d["d0"]) if b} != D0_SUPPORT:
        raise Refusal("d0_support_drift")
    return d


# ---------- exact rational polynomials (coeffs low -> high) ----------

def ptrim(p):
    p = list(p)
    while len(p) > 1 and p[-1] == 0:
        p.pop()
    return p


def padd(a, b):
    n = max(len(a), len(b))
    return ptrim([(a[i] if i < len(a) else Fraction(0)) +
                  (b[i] if i < len(b) else Fraction(0)) for i in range(n)])


def psub(a, b):
    return padd(a, [-c for c in b])


def pmul(a, b):
    if a == [Fraction(0)] or b == [Fraction(0)]:
        return [Fraction(0)]
    out = [Fraction(0)] * (len(a) + len(b) - 1)
    for i, ca in enumerate(a):
        for j, cb in enumerate(b):
            out[i + j] += ca * cb
    return ptrim(out)


def pdivmod(a, b):
    a, b = ptrim(a), ptrim(b)
    if b == [Fraction(0)]:
        raise VerifierError("poly_div_by_zero")
    q = [Fraction(0)] * max(1, len(a) - len(b) + 1)
    r = list(a)
    while len(r) >= len(b) and r != [Fraction(0)]:
        k = len(r) - len(b)
        c = r[-1] / b[-1]
        q[k] = c
        for j in range(len(b)):
            r[k + j] -= c * b[j]
        r = ptrim(r)
    return ptrim(q), r


def ppow(a, e):
    out = [Fraction(1)]
    for _ in range(e):
        out = pmul(out, a)
    return out


def pinv_mod(a, mod):
    """Inverse of a modulo mod over Q[y] (extended Euclid)."""
    old_r, r = ptrim(a), ptrim(mod)
    old_s, s = [Fraction(1)], [Fraction(0)]
    while r != [Fraction(0)]:
        q, rem = pdivmod(old_r, r)
        old_r, r = r, rem
        old_s, s = s, psub(old_s, pmul(q, s))
    if len(old_r) != 1:
        raise VerifierError("poly_not_invertible_mod")
    inv = [c / old_r[0] for c in old_s]
    return pdivmod(inv, mod)[1]


def pcrt(residues, moduli):
    """CRT for pairwise coprime moduli over Q[y]."""
    x, m = residues[0], moduli[0]
    for r, mod in zip(residues[1:], moduli[1:]):
        # x + m*t = r (mod mod)
        t = pmul(psub(r, x), pinv_mod(m, mod))
        t = pdivmod(t, mod)[1]
        x = padd(x, pmul(m, t))
        m = pmul(m, mod)
        x = pdivmod(x, m)[1]
    return x


H9 = [Fraction(1)] + [Fraction(4)] * 17  # 4*f9+1, f9=y+...+y^17
G17 = [Fraction(4)] * 17 + [Fraction(1)]  # z^17+4*(1+...+z^16)


# ---------- F2 linear algebra ----------

def f2_solve(rows, rhs):
    """Solve rows*c = rhs over F2. Returns (solution, unique) or None."""
    n = len(rows[0]) if rows else 0
    aug = [list(r) + [rhs[i]] for i, r in enumerate(rows)]
    piv, r0 = [], 0
    for c in range(n):
        piv_row = next((i for i in range(r0, len(aug)) if aug[i][c]), None)
        if piv_row is None:
            continue
        aug[r0], aug[piv_row] = aug[piv_row], aug[r0]
        for i in range(len(aug)):
            if i != r0 and aug[i][c]:
                aug[i] = [(a ^ b) for a, b in zip(aug[i], aug[r0])]
        piv.append(c)
        r0 += 1
    for row in aug:
        if not any(row[:n]) and row[n]:
            return None
    sol = [0] * n
    for i, c in enumerate(piv):
        sol[c] = aug[i][n]
    return sol, len(piv) == n


# ---------- GP plumbing ----------

def gp_binary():
    cand = os.environ.get("GP_BIN") or shutil.which("gp") or str(
        Path.home() / "miniforge3/envs/sage/bin/gp")
    if not Path(cand).exists() and shutil.which(cand) is None:
        raise VerifierError(f"gp_binary_missing_{cand}")
    return cand


def run_gp(script, tag):
    proc = subprocess.run([gp_binary(), "-q"], input=script,
                          capture_output=True, text=True,
                          timeout=GP_TIMEOUT)
    out = proc.stdout
    if "RESULT t9_exact_gp definitions_load=1" not in out \
            or "RESULT t9_exact_gp done=1" not in out:
        raise VerifierError(
            f"gp_missing_result_{tag}_exit{proc.returncode}: "
            f"{out[-500:]} {proc.stderr[-500:]}")
    if proc.returncode != 0:
        raise VerifierError(f"gp_exit_{proc.returncode}_{tag}: "
                            f"{proc.stderr[-500:]}")
    return out


def gen_expr(coeffs):
    """Ambient generator as GP Mod(...,g) in variable z, one line."""
    terms = [f"({int(n)}/{int(q)})*z^{k}"
             for k, (n, q) in enumerate(coeffs) if int(n) != 0]
    return "Mod(" + ("+".join(terms) if terms else "0") + ",g)"


def delta_expr(u):
    d = len(u) - 1
    terms = [f"({u[k]})/z^{k}" if k else f"({u[k]})"
             for k in range(d + 1) if u[k] != 0]
    sign = -1 if d % 2 else 1
    return f"Mod({sign}*(" + "+".join(terms) + "),g)"


def gp_stage1(d, u):
    """Factor u, per-factor h-valuation + root, S-unit discrete logs."""
    lines = ["x; y; z;", "main() = {"]
    lines.append('print("RESULT t9_exact_gp definitions_load=1");')
    lines.append("g=z^17+4*sum(i=0,16,z^i);")
    lines.append("u=" + "+".join(f"({c})*y^{k}" for k, c in enumerate(u)
                                  if c != 0) + ";")
    lines.append("h=1+4*sum(i=1,17,y^i);")
    lines.append("fac=factor(u);")
    lines.append('print("NFACTORS ",matsize(fac)[1]);')
    lines.append(
        'for(i=1,matsize(fac)[1],my(p=fac[i,1],e=fac[i,2],hh=h,t=0);'
        'print("FACTOR ",i," ",e," ",poldegree(p)," ",'
        'concat(vector(poldegree(p)+1,k,Str(polcoef(p,k-1)," "))));'
        'while(Mod(hh,p)==0,hh=hh/p;t++);'
        'print("VAL ",i," ",t);'
        'my(ff=nffactor(nfinit(p),x^2-Mod(hh,p)),found=0);'
        'for(j=1,matsize(ff)[1],if(poldegree(ff[j,1])==1&&!found,'
        'found=1;my(rt=lift(-polcoef(ff[j,1],0)));'
        'print("ROOT ",i," ",concat(vector(max(poldegree(p),1),k,'
        'Str(polcoef(rt,k-1)," "))))));'
        'if(!found,print("NOROOT ",i)));')
    lines.append("bnf=bnfinit(g); nf=bnf.nf;")
    lines.append("Sfin=vector(7);")
    for i, p in enumerate(S_FIN, 1):
        lines.append(f"Sfin[{i}]={p};")
    lines.append("SK=[]; for(i=1,7,SK=concat(SK,idealprimedec(nf,Sfin[i])));")
    lines.append(f"delta={delta_expr(u)};")
    lines.append("gens=vector(32);")
    for i, coeffs in enumerate(d["ambientGeneratorCoeffs"], 1):
        lines.append(f"gens[{i}]={gen_expr(coeffs)};")
    # Ambient principal gens need not be S-units (measured:
    # gen11 norm -3/23), and bnfisunit(bnf,gen,bnfunits(bnf,S))
    # returns [] for them even after enlarging S. Solver used
    # instead: enlarge prime set by every prime dividing a gen
    # or delta, bnfsunit generators, valuation-matrix solve for
    # S-unit exponents, plain bnfisunit for the unit remainder.
    # Solver only; square certificate below is the proof.
    lines.append(
        'for(i=0,32,my(el=if(i==0,delta,gens[i]),fa=idealfactor(nf,el));'
        'for(j=1,matsize(fa)[1],my(pr=fa[j,1],seen=0);'
        'for(k=1,#SK,if(SK[k]==pr,seen=1));'
        'if(!seen,SK=concat(SK,[pr]))));')
    lines.append('print("NSPRIMES ",#SK);')
    lines.append("su=bnfsunit(bnf,SK);")
    lines.append("Vmat=matrix(#SK,#su[1],i,j,idealval(nf,su[1][j],SK[i]));")
    lines.append(
        'for(i=0,32,my(el=if(i==0,delta,gens[i]),'
        'vals=vector(#SK,k,idealval(nf,el,SK[k]))~,'
        'exps=Vmat^-1*vals,r=el);'
        'for(j=1,#su[1],r=r/su[1][j]^exps[j]);'
        'my(ue=bnfisunit(bnf,r));'
        'print("EXP ",i," ",concat(vector(#exps,k,Str(exps[k]," "))),"| ",'
        'if(#ue==0,"EMPTY",concat(vector(#ue,k,Str(ue[k]," "))))));')
    lines.append('print("RESULT t9_exact_gp done=1");')
    lines.append("};")
    lines.append("main();")
    lines.append("quit;")
    return run_gp("\n".join(lines) + "\n", "stage1")


def gp_square_cert(d, u, support):
    """Square root of delta/prod a_i (i in support) in K, via nffactor."""
    lines = ["x; y; z;", "main() = {"]
    lines.append('print("RESULT t9_exact_gp definitions_load=1");')
    lines.append("g=z^17+4*sum(i=0,16,z^i);")
    lines.append("gens=vector(32);")
    for i, coeffs in enumerate(d["ambientGeneratorCoeffs"], 1):
        lines.append(f"gens[{i}]={gen_expr(coeffs)};")
    lines.append(f"ratio={delta_expr(u)};")
    for i in support:
        lines.append(f"ratio=ratio/gens[{i + 1}];")
    lines.append("ff=nffactor(nfinit(g),x^2-ratio); found=0;")
    lines.append(
        'for(j=1,matsize(ff)[1],if(poldegree(ff[j,1])==1&&!found,'
        'found=1;my(rt=lift(-polcoef(ff[j,1],0)));'
        'print("SQUARE 1 ",concat(vector(17,k,Str(polcoef(rt,k-1)," "))))));')
    lines.append('if(!found,print("SQUARE 0"));')
    lines.append('print("RESULT t9_exact_gp done=1");')
    lines.append("};")
    lines.append("main();")
    lines.append("quit;")
    out = run_gp("\n".join(lines) + "\n", "square_cert")
    for line in out.splitlines():
        if line.startswith("SQUARE 1 "):
            return [Fraction(s) for s in line.split()[2:]]
        if line.strip() == "SQUARE 0":
            return None
    raise VerifierError("gp_square_cert_no_verdict")


# ---------- identity: construct v ----------

def construct_v(u, factors):
    """factors: [(p_coeffs, e, t, root_coeffs_or_None)] from GP.
    Returns v coeffs, or None for exact identity failure."""
    residues, moduli = [], []
    prod = [Fraction(1)]
    for p, e, t, root in factors:
        prod = pmul(prod, ppow(p, e))
        if t >= e:
            residues.append([Fraction(0)])
            moduli.append(ppow(p, e))
            continue
        if t % 2 == 1 or root is None:
            return None
        hp = H9
        for _ in range(t):
            hp = pdivmod(hp, p)[0]
        w = pdivmod(ptrim(root), p)[1]
        # Hensel lift w^2 = hp (mod p^k), k=1 -> e-t
        for k in range(1, e - t):
            pk = ppow(p, k)
            diff = psub(hp, pmul(w, w))
            q, rem = pdivmod(diff, pk)
            if rem != [Fraction(0)]:
                raise VerifierError("hensel_diff_not_divisible")
            s = pdivmod(pmul(q, pinv_mod([2 * c for c in w], p)), p)[1]
            w = padd(w, pmul(pk, s))
        residues.append(pmul(ppow(p, t // 2), w))
        moduli.append(ppow(p, e))
    if prod != [Fraction(c) for c in u]:
        raise VerifierError("gp_factor_product_mismatch")
    v = pcrt(residues, moduli) if len(residues) > 1 else residues[0]
    return pdivmod(v, [Fraction(c) for c in u])[1]


# ---------- main verifier ----------

def parse_coeffs(coeffs, name):
    out = []
    for c in coeffs:
        if isinstance(c, bool) or isinstance(c, float):
            raise Refusal(f"{name}_coeff_not_integer_{c!r}")
        try:
            out.append(int(c) if not isinstance(c, str) else int(c.strip()))
        except (TypeError, ValueError):
            raise Refusal(f"{name}_coeff_not_integer_{c!r}")
        if isinstance(c, Fraction) and c.denominator != 1:
            raise Refusal(f"{name}_coeff_not_integer_{c!r}")
    return out


def verify_candidate(u_coeffs, v_coeffs=None, export_path=EXPORT,
                     expected_sha=EXPORT_SHA256):
    """Exact verification. Returns dict; raises Refusal on bad input.
    status: ok | identity_fail | ambient_fail |
            off_kernel | square_cert_fail."""
    u = parse_coeffs(u_coeffs, "u")
    while len(u) > 1 and u[-1] == 0:
        u.pop()
    deg = len(u) - 1
    if deg < 1:
        raise Refusal("u_degree_lt_1")
    if deg > 8:
        raise Refusal(f"u_degree_{deg}_gt_8")
    if u[-1] != 1:
        raise Refusal("u_non_monic")
    d = load_pinned(export_path, expected_sha)

    out = gp_stage1(d, u)
    factors, vals, roots = {}, {}, {}
    delta_exp, gen_exps = None, {}
    for line in out.splitlines():
        parts = line.split()
        if not parts:
            continue
        if parts[0] == "FACTOR":
            i, e = int(parts[1]), int(parts[2])
            factors[i] = ([Fraction(s) for s in parts[4:]], e)
        elif parts[0] == "VAL":
            vals[int(parts[1])] = int(parts[2])
        elif parts[0] == "ROOT":
            roots[int(parts[1])] = [Fraction(s) for s in parts[2:]]
        elif parts[0] == "NOROOT":
            roots[int(parts[1])] = None
        elif parts[0] == "EXP":
            if "EMPTY" in parts:
                raise VerifierError(f"unit_remainder_not_unit_exp{parts[1]}")
            bar = parts.index("|")
            exp = [Fraction(s) for s in parts[2:bar]] + \
                [Fraction(s) for s in parts[bar + 1:]]
            if any(x.denominator != 1 for x in exp):
                raise VerifierError(
                    f"noninteger_sunit_exp{parts[1]}:{exp}")
            exp = [int(x) for x in exp]
            if int(parts[1]) == 0:
                delta_exp = exp
            else:
                gen_exps[int(parts[1])] = exp
    if not factors or len(gen_exps) != 32 or delta_exp is None:
        raise VerifierError("gp_stage1_incomplete_output")

    # (a) Mumford identity
    if v_coeffs is not None:
        v = [Fraction(c) for c in parse_coeffs(v_coeffs, "v")]
        if pdivmod(psub(pmul(v, v), H9),
                   [Fraction(c) for c in u])[1] != [Fraction(0)]:
            return {"status": "identity_fail", "u": u, "v": v}
    else:
        fac_list = [(factors[i][0], factors[i][1], vals[i], roots[i])
                    for i in sorted(factors)]
        v = construct_v(u, fac_list)
        if v is None:
            return {"status": "identity_fail", "u": u, "v": None}
        if pdivmod(psub(pmul(v, v), H9),
                   [Fraction(c) for c in u])[1] != [Fraction(0)]:
            raise VerifierError("constructed_v_fails_identity")

    # (b) ambient vector + coords
    n_exp = len(delta_exp)
    rows = [[gen_exps[j + 1][i] % 2 for j in range(32)]
            for i in range(n_exp)]
    solved = f2_solve(rows, [x % 2 for x in delta_exp])
    if solved is None:
        return {"status": "ambient_fail", "u": u, "v": v}
    ambient, ambient_unique = solved
    support = [i for i, b in enumerate(ambient) if b]

    # exact square certificate: w^2 * prod a_i = delta (mod g)
    w = gp_square_cert(d, u, support)
    if w is None:
        return {"status": "square_cert_fail", "u": u, "v": v,
                "ambient": ambient}
    lhs = pdivmod(pmul(w, w), G17)[1]
    for i in support:
        gen = [Fraction(int(n), int(q))
               for n, q in d["ambientGeneratorCoeffs"][i]]
        lhs = pdivmod(pmul(lhs, gen), G17)[1]
    # delta = (-1)^deg u(1/z); compare lhs * z^deg = (-1)^deg * u_rev
    lhs_scaled = pdivmod(pmul(lhs, ppow([Fraction(0), Fraction(1)], deg)),
                         G17)[1]
    sign = -1 if deg % 2 else 1
    rhs = ptrim([sign * Fraction(u[deg - k]) for k in range(deg + 1)])
    if lhs_scaled != rhs:
        raise VerifierError("square_cert_recheck_mismatch")

    kb = d["kernelBasis"]
    solved_c = f2_solve(kb, ambient)
    if solved_c is None:
        return {"status": "off_kernel", "u": u, "v": v,
                "ambient": ambient, "ambient_unique": ambient_unique}
    coords, _ = solved_c
    coords_t = tuple(coords)
    label = "T1" if coords_t == T1 else "T2" if coords_t == T2 else \
        "D0" if coords_t == (1, 0, 0, 1) else \
        "ZERO" if coords_t == (0, 0, 0, 0) else "OFF-TARGET"
    return {"status": "ok", "u": u, "v": v, "ambient": ambient,
            "ambient_unique": ambient_unique, "coords": coords_t,
            "label": label}


# ---------- toy gate ----------

def toy_gate():
    cases = []

    def check(name, cond, detail):
        cases.append((name, bool(cond), detail))
        print(f"RESULT t9_exact_verifier toy {name}="
              f"{'pass' if cond else 'FAIL'} {detail}")

    r = verify_candidate([0, 1])  # u = y, alpha-sign anchor
    check("u_y_coords_1001",
          r["status"] == "ok" and r["coords"] == (1, 0, 0, 1),
          f"status={r['status']} coords={r.get('coords')}")
    r = verify_candidate([0, 0, 1])  # u = y^2, delta a square
    check("u_y2_coords_0",
          r["status"] == "ok" and r["coords"] == (0, 0, 0, 0),
          f"status={r['status']} coords={r.get('coords')}")
    r = verify_candidate([0, 1], v_coeffs=[-1])  # planted u0, v=-1
    check("planted_u0_coords_1001",
          r["status"] == "ok" and r["coords"] == (1, 0, 0, 1),
          f"status={r['status']} coords={r.get('coords')}")
    r = verify_candidate([1, 1])  # mutated coeff: u = y+1, h(-1)=-3
    check("mutated_u_identity_fail", r["status"] == "identity_fail",
          f"status={r['status']}")
    r = verify_candidate([0, 1], v_coeffs=[2])  # mutated v
    check("mutated_v_identity_fail", r["status"] == "identity_fail",
          f"status={r['status']}")
    for name, fn in [
            ("refuse_non_monic", lambda: verify_candidate([0, 2])),
            ("refuse_deg9", lambda: verify_candidate([0] * 9 + [1])),
            ("refuse_float", lambda: verify_candidate([0.0, 1])),
            ("refuse_export_sha_drift",
             lambda: verify_candidate([0, 1], expected_sha="0" * 64))]:
        try:
            fn()
            check(name, False, "no_refusal_raised")
        except Refusal as exc:
            check(name, True, f"refused={exc}")
    ok = all(c for _, c, _ in cases)
    print(f"RESULT t9_exact_verifier toy_gate={'PASS' if ok else 'FAIL'} "
          f"cases={len(cases)} u_y=1001 u_y2=0 planted=1001 "
          f"mutation=identity_fail")
    return 0 if ok else 1


if __name__ == "__main__":
    args = sys.argv[1:]
    try:
        if args in ([], ["--toy"]):
            sys.exit(toy_gate())
        elif args[0] == "--verify" and len(args) in (2, 4):
            u = args[1].split(",")
            v = args[3].split(",") if len(args) == 4 and args[2] == "--v" \
                else None
            if len(args) == 4 and v is None:
                raise Refusal(f"unknown_args_{args}")
            r = verify_candidate(u, v_coeffs=v)
            print(f"RESULT t9_exact_verifier status={r['status']} "
                  f"coords={r.get('coords')} label={r.get('label')}")
            sys.exit(0 if r["status"] == "ok" else 3)
        else:
            raise Refusal(f"unknown_args_{args}")
    except Refusal as exc:
        print(f"RESULT t9_exact_verifier REFUSE {exc}")
        sys.exit(2)

# Friction footer:
# - Trouble: verifier readiness was sheet-shaped twice (never-
#   passing local gate; GP parse-fail EXIT:0 no RESULT). This
#   file therefore generates GP with definitions-load RESULT
#   first, single-line statements in main(), quit; last, and
#   treats missing RESULT as failure at any EXIT.
# - Guessed: nothing numeric. delta convention (-1)^d u(1/z),
#   S_fin, supports, targets carried from the pinned export /
#   gate sheet; u=y sign anchor is checked, not assumed: if
#   the convention were flipped, toy u_y_coords_1001 fails.
# - Rule: bnf discrete logs are a solver, never the proof:
#   ambient vector ships only with the exact square-ratio
#   certificate re-verified over Q mod g. Measure: next t9
#   artefact is boxes filled against this verifier + first
#   slot RESULT; exhaustion never NONE-EXIST.
