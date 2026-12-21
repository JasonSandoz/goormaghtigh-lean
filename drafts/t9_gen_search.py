#!/usr/bin/env python3
"""t9 enlarged-Gamma generator search: skeleton + calibration.

Spec: drafts/build_t9_gen_search.md (paircheck PASS GHA 50848701579).
Labels, quotable only whole: t9 v3 GRH-conditional, kerDim 4 /
threshold 6 / slack 2, s=4=kerDim, cond1=0, kerSigmaDim=1,
isoUsed=0, clgp order 2, verifier PASS. Targets T1=(1,0,1,1),
T2=(0,0,1,0); off-target classes are OFF-TARGET, never cond1 repair.
Box exhaustion is evidence, never NONE-EXIST / r=2 proof.

This file is skeleton+calibration only: stage boxes raise
NotImplementedError until main prices/dispatches them (caps frozen:
first slot A-int+B1-B3+E1 cap3600s; no in-slot extension).
Default run = calibration only (light). RESULT line required;
missing RESULT = failure at any EXIT.
"""
import hashlib, json, sys
from pathlib import Path

EXPORT = Path("drafts/t9_selmer_fast_v3.json")
EXPORT_SHA256 = "7158fdeed7a26e31b9d76d8a582a68ae8c85eb6c061512a6cd0512bd43521944"
S_FIN = [2, 3, 71, 131, 9311, 32939, 548201]
T1, T2 = (1, 0, 1, 1), (0, 0, 1, 0)
# ambient supports (build sheet S1); alpha_j = prod a_i, i in support
SUPPORT = {1: (0, 2, 4, 5, 6, 8), 2: (0, 4)}  # T2 alpha = -a4 (sign in mask)
KERNEL_COL_SUPPORT = [{1, 2}, {3}, {0, 4}, {1, 5, 6, 8}]
D0_SUPPORT = {2, 5, 6, 8}

def refuse(msg):
    print(f"RESULT t9_gen_search REFUSE {msg}"); sys.exit(2)

def load_pinned():
    raw = EXPORT.read_bytes()
    if hashlib.sha256(raw).hexdigest() != EXPORT_SHA256:
        refuse("export_sha_drift")
    d = json.loads(raw)
    if not (d["kerDim"] == 4 and d["threshold"] == 6 and d["slack"] == 2
            and d["isoUsed"] == 0 and d["clgpOrder"] == 2
            and d["d0Coords"] == [1, 0, 0, 1]
            and d["descentPrimes"] == S_FIN):
        refuse("export_field_drift")
    kb = d["kernelBasis"]  # ambientDim x 4 rows
    for c in range(4):
        if {i for i, row in enumerate(kb) if row[c]} != KERNEL_COL_SUPPORT[c]:
            refuse(f"kernel_col{c}_support_drift")
    if {i for i, b in enumerate(d["d0"]) if b} != D0_SUPPORT:
        refuse("d0_support_drift")
    # T1/T2 ambient vectors from kernel columns
    def combo(coords):
        return tuple(sum(kb[i][c] for c in range(4) if coords[c]) % 2
                     for i in range(len(kb)))
    if {i for i, b in enumerate(combo(T1)) if b} != set(SUPPORT[1]):
        refuse("T1_support_drift")
    if {i for i, b in enumerate(combo(T2)) if b} != set(SUPPORT[2]):
        refuse("T2_support_drift")
    return d

# model X^2 = 4 f9(y) + 1, f9 = y + ... + y^17; theta = 1/z
def f9(y): return sum(y ** k for k in range(1, 18))
def legendre(a, p):
    a %= p
    if a == 0: return 0
    return 1 if pow(a, (p - 1) // 2, p) == 1 else -1
def primes_below(n):
    sieve = [True] * n
    for i in range(2, int(n ** .5) + 1):
        if sieve[i]:
            sieve[i*i::i] = [False] * len(sieve[i*i::i])
    return [i for i in range(2, n) if sieve[i]]

def ambient_coeffs(d):
    """a_i as (num, den) pairs per ambient generator, coeff of z^k."""
    return [[(int(n), int(q)) for n, q in gen]
            for gen in d["ambientGeneratorCoeffs"]]

def alpha_mod(d, j, r, ell):
    """alpha_j at z = r^-1 mod ell; None if denominator/root issue."""
    if r % ell == 0: return None
    z = pow(r, -1, ell); coeffs = ambient_coeffs(d); val = 1
    for i in SUPPORT[j]:
        s = sum(n * pow(z, k, ell) * pow(q, -1, ell)
                for k, (n, q) in enumerate(coeffs[i]) if q % ell) % ell
        if any(q % ell == 0 for _, q in coeffs[i]): return None
        val = val * s % ell
    return (-val) % ell if j == 2 else val

def aux_conditions(d, need=64):
    """(ell, r, sign1, sign2): ell not in S, f9(r)=0 mod ell,
    sign_j = legendre(alpha_j(r^-1), ell), both nonzero."""
    conds = []
    for bound in (1000, 2000, 5000):
        conds = []
        for ell in primes_below(bound):
            if ell in S_FIN or ell == 2: continue
            for r in range(ell):
                if f9(r) % ell: continue
                a1, a2 = alpha_mod(d, 1, r, ell), alpha_mod(d, 2, r, ell)
                if a1 and a2:
                    conds.append((ell, r, legendre(a1, ell), legendre(a2, ell)))
        if len(conds) >= need: break
    conds.sort(key=lambda c: -c[0])
    return conds[:max(need, 0)] if len(conds) >= need else conds

def sieve_mask(u_coeffs, conds):
    """2-bit mask of targets surviving aux conditions for monic u
    (coeffs low->high). u(r)=0 mod ell => unknown-pass, never reject.
    Required: legendre(u(r),ell) == legendre((-1)^d alpha_j, ell);
    sign_j stored without (-1)^d, applied here."""
    deg = len(u_coeffs) - 1; mask = 0b11
    for ell, r, s1, s2 in conds:
        ur = sum(c * pow(r, k, ell) for k, c in enumerate(u_coeffs)) % ell
        if ur == 0: continue
        lu = legendre(ur, ell); flip = -1 if deg % 2 else 1
        if lu != flip * s1: mask &= ~1
        if lu != flip * s2: mask &= ~2
        if not mask: break
    return mask

def calibrate(d):
    # u=y is D0: coords pinned (1,0,0,1); u=y^2: coords 0 (square).
    assert d["d0Coords"] == [1, 0, 0, 1]
    conds = aux_conditions(d)
    if len(conds) < 64:
        refuse(f"aux_conditions_{len(conds)}_lt_64")
    chash = hashlib.sha256(repr(conds).encode()).hexdigest()[:16]
    # planted-u0 self-test: signs from u0=y (deg1); sieve with those
    # signs as both targets must return u0 (mask nonzero).
    planted = [(ell, r, legendre(r, ell) * -1, legendre(r, ell) * -1)
               for ell, r, _, _ in conds if r % ell]
    if sieve_mask([0, 1], planted) == 0:
        refuse("planted_u0_sieve_fail")
    print(f"RESULT t9_gen_search CALIBRATE_OK aux={len(conds)} "
          f"cond_hash={chash} d0Coords=1001 planted_u0=pass")
    return conds

# --- stage boxes: skeleton only, priced/dispatch by main ---
def stage_a_int(): raise NotImplementedError("A-int cap3600 slot, main dispatch")
def stage_b(deg, H): raise NotImplementedError(f"B d={deg} H={H} unpriced here")
def stage_e(): raise NotImplementedError("E1 unpriced here")

if __name__ == "__main__":
    d = load_pinned()
    if sys.argv[1:] in ([], ["--calibrate"]):
        calibrate(d)
    else:
        refuse(f"unknown_args_{sys.argv[1:]}_stages_not_dispatched")

# Friction footer:
# - Trouble: readiness was sheet-shaped twice (never-passing local
#   gate; GP parse-fail EXIT:0 no RESULT). This skeleton therefore
#   asserts pins/supports and calibrates before any box exists.
# - Guessed: alpha_j evaluation convention (z=r^-1, T2 sign -a4)
#   from build sheet S1/S2; planted-u0 test checks sieve plumbing,
#   not the alpha sign convention against a known D1 (none exists).
#   First dispatched slot must re-verify sign convention vs u=y
#   coords through the verifier, same slot.
# - Rule: no stage runs from an unpinned driver; RESULT+export+
#   verifier same slot; exhaustion never NONE-EXIST.
