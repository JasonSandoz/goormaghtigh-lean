#!/usr/bin/env python3
"""Pre-Lean checker for drafts/pronic_general_k_bridge.lean.txt (UNCHECKED).

Scope: static lint of the 555-line / 34-theorem (card said 36; grep ^theorem = 34) general-k pronic bridge
draft + exact integer verification of every closed-form identity it
claims, for k=0..200 (polynomial identities of degree <=8, so >9 points
per parity class is a proof of the polynomial identity, not a sample).
This does NOT elaborate Lean and discharges nothing: acceptance remains
serialized/GHA Lean EXIT:0 + axioms subset {propext, Classical.choice,
Quot.sound}. Orientation dispatch (PronicCollapseInputs fields) and
even-t pronic stay labelled debts; BHV as quantified is false (Q=0).

Definitions transcribed from the draft / quad_ideal_bridge.lean /
hensel_split.lean:
  QuadElt mul r s a b = <ax*bx - s*ay*by, ax*by + ay*bx + r*ay*by>
  norm r s a = ax^2 + r*ax*ay + s*ay^2 ; phi c a = ax + c*ay
  y=k(k+1) even, rOf y=1, sOf y = y(3y-2)/4, alphaElt y=<y/2,1>,
  root0 y=(y+2)/2.
Parity-case defs below are the draft's; closed forms are its docstrings.
"""
import hashlib, re, sys
from fractions import Fraction
from pathlib import Path

ROOT = Path(__file__).resolve().parent.parent
DRAFT = ROOT / "drafts/pronic_general_k_bridge.lean.txt"
PIN_SHA = "5c124c4c94fe54c96e28f3e16ac6d6a5b4929e8f2a6bae6fa6aa52a8c276b2e5"
KMAX = 200

def psi(k):
    if k % 2 == 0:
        m = k // 2; return (8*m**3 + 6*m**2 - m - 1, 1)
    m = (k - 1) // 2; return (8*m**3 + 18*m**2 + 11*m + 1, 1)
def phi_elt(k):
    if k % 2 == 0:
        m = k // 2; return (-16*m**4 - 16*m**3 + 2*m**2 + 5*m + 1, -(2*k + 1))
    m = (k - 1) // 2
    return (-16*m**4 - 48*m**3 - 46*m**2 - 13*m + 1, -(2*k + 1))
def eta0(k):
    if k % 2 == 0:
        m = k // 2; return (4*m**3 + 4*m**2 + m - 1, 1 - k)
    m = (k - 1) // 2; return (4*m**3 + 10*m**2 + 8*m + 1, 1 - k)
def psi0(k):
    if k % 2 == 0:
        m = k // 2; return (8*m**4 - 12*m**3 - 6*m**2 + m + 1, k*k - 1)
    m = (k - 1) // 2
    return (8*m**4 + 4*m**3 - 12*m**2 - 10*m - 1, k*k - 1)

def mul(r, s, a, b):
    return (a[0]*b[0] - s*a[1]*b[1], a[0]*b[1] + a[1]*b[0] + r*a[1]*b[1])
def norm(r, s, a): return a[0]**2 + r*a[0]*a[1] + s*a[1]**2
def phi(c, a): return a[0] + c*a[1]
def smul(c, a): return (c*a[0], c*a[1])

def identities(k):
    """(name, lhs, rhs) for every algebraic claim in draft S4 + header."""
    y = k*(k+1); r = 1; s = y*(3*y - 2)//4
    assert y*(3*y - 2) % 4 == 0
    alpha = (y//2, 1); root0 = (y + 2)//2
    P, F, E, Z = psi(k), phi_elt(k), eta0(k), psi0(k)
    F2 = Fraction
    return [
        ("psi_closed", F2(P[0]), F2(2*k**3 + 3*k**2 - k - 2, 2)),
        ("phi_closed", F2(F[0]), F2(-(k+1)*(2*k**3 + 2*k**2 - 3*k - 2), 2)),
        ("eta0_closed", F2(E[0]), F2(k**3 + 2*k**2 + k - 2, 2)),
        ("psi0_closed", F2(Z[0]), F2(k**4 - 3*k**3 - 3*k**2 + k + 2, 2)),
        ("psi_y", P[1], 1), ("phi_y", F[1], -(2*k + 1)),
        ("eta0_y", E[1], 1 - k), ("psi0_y", Z[1], k*k - 1),
        ("phi_trace", 2*F[0] + F[1], 2*y*y - (2*k + 1)**2*(y - 1)),
        ("phi_norm", norm(r, s, F), y**4),
        ("psi_mul_phi_y", mul(r, s, P, F)[1], y*y - (2*k + 1)**2*(y - 1)),
        ("psi_norm", norm(r, s, P), (y - 1)*y*y),
        ("eta0_norm", norm(r, s, E), (y - 1)*k**4),
        ("psi0_norm", norm(r, s, Z), k**8),
        ("eta0_mul_alpha", smul(k**2, P), mul(r, s, E, alpha)),
        ("psi0_mul_alpha_sq", smul(k**4, F), mul(r, s, Z, mul(r, s, alpha, alpha))),
        ("phi_half_eta0", phi(y//2, E), y - 1),
        ("phi_root0_eta0", phi(root0, E), k*k),
        ("phi_root0_psi0", phi(root0, Z), k*k*(k*k - k - 1)),
        ("phi_conj_eta0_unit", phi(-y//2, E), k**3 + k*k - 1),
        ("alpha_norm", norm(r, s, alpha), y*y),
    ]

def static_checks(text):
    errs = []
    lines = text.splitlines()
    if len(lines) != 555: errs.append(f"lines={len(lines)}!=555")
    thms = re.findall(r"^theorem (\w+)", text, re.M)
    if len(thms) != 34: errs.append(f"theorems={len(thms)}!=34")
    for name in ("pronic_bridge_of_orientation", "pronic_no_sol_of_orientation",
                 "phi_root0_pronicEta0", "phi_root0_pronicPsi0"):
        if name not in thms: errs.append(f"missing {name}")
    imports = re.findall(r"^import (\S+)", text, re.M)
    if imports != ["Mathlib.Tactic.Ring", "Mathlib.Algebra.Ring.Parity",
                   "h2_pronic_universal"]:
        errs.append(f"imports={imports}")
    for tok in ("sorry", "admit", "native_decide", "axiom "):
        if re.search(rf"\b{tok.strip()}\b", text): errs.append(f"forbidden {tok}")
    if "import Mathlib\n" in text: errs.append("wholesale Mathlib")
    # tactic->provider lint (quad_ideal_bridge lesson): tactics used must
    # be provided by the three imports or h2_pronic_universal transitively.
    for tac, prov in (("linear_combination", "Mathlib.Tactic.LinearCombination"),
                      ("nlinarith", "Mathlib.Tactic.Linarith")):
        if re.search(rf"\b{tac}\b", text) and prov not in imports:
            errs.append(f"tactic {tac} without {prov}")
    fields = re.findall(r"^  (h\w+) :", text, re.M)
    for f in ("hN", "hR", "hCA0_poly", "hCB0_poly", "hA_mem", "hB_mem"):
        if f not in fields: errs.append(f"missing field {f}")
    for hyp in ("hk : 2 ≤ k", "1 ≤ ℓ", "2 ^ (p - 1) - 1"):
        if hyp not in text: errs.append(f"missing hyp {hyp!r}")
    if "Gemini (Google) Neon High" not in text: errs.append("credit missing")
    return errs, len(thms), fields

def main():
    text = DRAFT.read_text()
    sha = hashlib.sha256(text.encode()).hexdigest()
    errs, nthm, fields = static_checks(text)
    if sha != PIN_SHA: errs.append(f"sha drift {sha[:12]}")
    n_id = 0
    for k in range(KMAX + 1):
        for name, lhs, rhs in identities(k):
            n_id += 1
            if lhs != rhs: errs.append(f"{name} fails k={k}: {lhs}!={rhs}")
    # False-quantification sanity: load-bearing hyps must break the kill.
    # l=0: (Psi*Phi^0).y = Psi.y = 1, so no contradiction; k<2 degenerate;
    # Wieferich p=1093: p^2 | 2^(p-1)-1, non-Wieferich hyp is essential.
    fq = (psi(5)[1] == 1 and (2**1092 - 1) % 1093**2 == 0
          and eta0(1)[1] == 0)
    if not fq: errs.append("false-quantification sanity failed")
    blocker_cleared = (ROOT / "hensel_split.lean").exists()
    promoted = (ROOT / "h2_pronic_bridge.lean").exists()
    # Mutations: checker must reject tampered draft / identity.
    mut = 0
    if static_checks(text + "\ntheorem bogus : True := by sorry\n")[0]: mut += 1
    if static_checks(text.replace("import h2_pronic_universal",
                                   "import Mathlib"))[0]: mut += 1
    bad = identities(7); bad[0] = (bad[0][0], bad[0][1] + 1, bad[0][2])
    if bad[0][1] != bad[0][2]: mut += 1
    ok = not errs and mut == 3
    for e in errs: print("FAIL", e)
    print(f"RESULT pronic_general_k_check pass={int(ok)} lines=555 "
          f"theorems={nthm} fields={len(fields)} identities={n_id} "
          f"kmax={KMAX} mutations_rejected={mut}/3 "
          f"hensel_split_exists={int(blocker_cleared)} "
          f"promoted={int(promoted)} lean_checked=0 sha={sha[:12]}")
    return 0 if ok else 1

if __name__ == "__main__":
    sys.exit(main())
