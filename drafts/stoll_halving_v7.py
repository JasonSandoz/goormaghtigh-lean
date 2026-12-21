#!/usr/bin/env python3
"""Generic Stoll condition-(2) halving driver (cond2), H2.

Implements drafts/cond2_halving_code_plan.md + drafts/stoll_cond2_c7_design.md,
with halve() per drafts/stoll_51_transcription.md (Stoll Prop. 5.1, true
constant c = 4) and guard checks per drafts/halving_guard_repricing.md
(trust floor T = 2e + 10 checked before any pairing vector is consumed).
Pure Python integers; no Sage, no Coleman, no Lean.  Nothing in this file
claims a cond2 PASS for any real curve: the GP pairing helper is still
unexecuted (see TODO gates below), and a half is accepted only after
certificate verification (halving_verify_fix_spec.md): the Stoll Prop. 5.1
hypotheses (u, v, w, r, s) plus quotient/Bezout witnesses are rechecked by
polynomial multiplication only, residuals certified zero modulo 2^T with
residual abs_prec >= T.  No Cantor double (mumford_double(Q)) is computed
in acceptance or N pricing -- it was the measured precision amplifier
(binding loss on every completed curve); it survives only as a self-test
cross-check.  Identity and squarefree-only halves carry their own
certificates (methods "identity" / "squarefree-only") so the tree can
re-verify every half the same way; see HalfCert.

Model pin (exported in every header):
    C_t: x^2 + x = f_t(y),  f_t(y) = y + y^2 + ... + y^(2t-1),
    W = 2x + 1,  W^2 = g_t(y) := 1 + 4 f_t(y) = 4 R_{2t}(y) - 3,
    genus g = t - 1,  deg g_t = 2t - 1 (odd degree, leading coeff 4,
    NOT monic -- see NOTE below), Mumford variable is `Y`,
    never the coordinate `y`.
    K_2 = Q_2[z] / (g_{2t}(z)), g_{2t} = z^(2t-1) + 4 (z^(2t-2)+...+1),
    e = 2t - 1 totally ramified, theta = 1/z, and g_t(theta) = 0, so
    K_2 ~= Q_2[Y] / (g_t(Y)) via Y |-> theta.
    D0 = i((0,0)) desk, i(P) = [P - infinity]; default Mumford data
    a = Y, b = 1 (W = 1 at y = 0), carried as explicit config and exported,
    never re-derived inside the halving loop from a sign convention.

NOTE on "g_t monic" in the design docs: g_t = 1 + 4y + ... + 4y^(2t-1) has
leading coefficient 4, not 1 (the three design-doc annotations "c = 1,
g_t monic" are wrong; see stoll_51_transcription.md SS0/SS3).  Stoll's
constant c is the leading coefficient of his f, here g_t, so c = 4 exactly
and halve() uses (-4)^(deg a), never (-1)^(deg a) (the two differ by the
square (2^(deg a))^2 in K_2^*/squares, so pairing vectors are unaffected,
but s/u/v normalisation and precision bookkeeping are not).  Cantor
arithmetic only needs an odd-degree model W^2 = g_t(Y) with g_t integral;
reduction divides by the leading coefficient of (g_t - b^2) in Q_2
arithmetic, with precision loss tracked in abs_prec.

Precision discipline (plan SS3 as repriced by halving_guard_repricing.md):
    Trust floor and loss budget are separate numbers.  Trust floor
    T = 2e + 10 trustworthy bits (e = 2t - 1): min_abs_prec >= T is asserted
    BEFORE any pairing vector is consumed -- calibration classes, every
    tree Q and Q + D0 -- and for every half, whose certificate residuals
    are certified zero modulo 2^T with residual abs_prec >= T (strictly
    stronger than the _small_known residual predicate).  A class below T aborts
    before pairing (its pairing_mu lift would export fabricated digits
    above min_abs_prec); the remedy is the pre-registered ladder (rerun
    the whole tree at N += 40, max 2 reruns), never widening tolerance
    and never resuming a tree across N.  Loss budget L = max(N -
    min_abs_prec) over the tree must satisfy N >= T + L; measured Cantor
    loss is N-independent and far above the old guard = 10 (C7 full-genus
    composition ~33 bits, with reduction ~45), so C7 validation is priced
    N = 90 / stability 100, not 40/50 (repricing SS2.1).  `guard` now only
    sets zero_thresh = N - guard for degree/invariant decisions inside
    Cantor arithmetic; it is no longer the pairing-trust criterion (the
    old half-only guard_bits_consumed > guard check, which ran after the
    parent's pairing vector was already consumed and never checked
    Q + D0 or calibration, is replaced by the pre-pairing T check).
    Mumford coefficients are carried as 2-adic numbers with
    absolute-precision tracking (class Padic: value = unit * 2^val, unit
    odd, known modulo 2^(val+prec)); exported as padic coefficient dicts,
    plus integer strings mod 2^N when integral.  pp_trim drops a trailing
    coefficient only when certified zero at guard scale (val >=
    zero_thresh, or zero-at-precision with abs_prec >= zero_thresh;
    halving_invariant_audit.md SS5.1): a zero known only to abs_prec <<
    zero_thresh is kept, never dropped and later padded with exact zero
    (abs_prec = cap).  Degree consumers (_pp_strip_uncertain_trailing)
    strip such a coefficient only when abs_prec >= T, truncating every
    remaining/companion coefficient to that abs_prec so claimed
    precision never exceeds the degree-drop certificate; below T they
    refuse.  (Refusing at zero_thresh would refuse whenever Cantor
    loss exceeds guard, the normal repriced regime.)  Planted P3
    self-test (audit SS6) pins the denominator abs_prec arithmetic,
    the trim boundary, and the strip-cap/refusal boundary at T.
    Why not pure Z/2^N Cantor?  Composition needs gcds whose leading
    coefficients are even in the calibration case itself:
    gcd(Y-4, Y) = -4 and b(P_4) + b(D0) = W_4 + 1 has valuation 1, so
    division by units only (plan SS2.1) cannot even form i(P_4) + D0.
    Padic floating arithmetic with guard accounting is the minimal honest
    strengthening; every division's precision loss is tracked in abs_prec
    and logged per node as guard_bits_consumed.  The mod-2^N polynomial
    layer of plan SS2.1 is implemented separately (padd/psub/pmul/pdivmod/
    pmod/pgcd_ext, unit leading coefficients only, hard error otherwise).

Pairing vectors (plan SS2.3, implementation choice (a) global-lift
nfhilbert): mu(P) = (-1)^d a(theta), d = deg a; pairing_mu() returns a
global representative in K = Q[z]/(g_{2t}) as a coefficient row in the power
basis of z, namely (-1)^d * rev(a)(z) if d even, (-1)^d * z * rev(a)(z) if
d odd (differs from mu by the square z^d resp. z^(d+1); rev = reciprocal
polynomial of the mod-2^N lift of a).  Vector entry convention:
vec[j] = (1 - <gamma_j, mu>_2) / 2 against the Selmer JSON's testCoeffs
verbatim; test elements are never re-selected here.

GP helper protocol (drafts/stoll_halving_hilbert.gp; GpPairingOracle
refuses if it is absent): driver writes a temp GP-syntax batch input file
defining exactly three globals, loaded BEFORE the helper:
    HALV_T = <t>;
    HALV_TESTCOEFFS = [[num/den, ...], ...];  (2t+1 rows x 2t-1 rational
        literals num/den from the Selmer JSON [num, den] pairs, verbatim
        values/order, low-to-high in the power basis of z)
    HALV_MUS = [[c0, ...], ...];  (one row per mu, exactly 2t-1 integer
        coefficients low-to-high; pairing_mu rows are zero-padded to
        2t-1 by generate_gp_input; HALV_MUS = [] is a Newton-only batch)
then runs `gp -q <input.gp> <helper.gp>`.  Helper prints:
    START stoll_halving_hilbert t=<t> nmu=<n> ntest=<2t+1> deg=<2t-1>
    NEWTON stoll_halving_hilbert t=<t> prime=2 nprimes=1 e=<2t-1> f=1
    PAIRVEC idx=<i> vec=[<b1>,...,<b_{2t+1}>]   (i 1-based, input order)
    RESULT stoll_halving_hilbert t=<t> nmu=<n> ntest=<2t+1> e=<2t-1> f=1 nprimes=1 ok=1 elapsed_ms=<ms>
or, on asserted failure, `RESULT stoll_halving_hilbert FAIL <msg>` plus
error().  The NEWTON/RESULT e/f/nprimes data (asserted here: nprimes=1,
e=2t-1, f=1) is the J(Q_2)[2]=0 Newton certificate, exported, not
asserted from memory.  Missing START/NEWTON/RESULT, a FAIL line, wrong
counts, or scrambled/0-based idx = failure (GP can exit 0 on syntax
error).  Calibration vectors go through this same code path as tree
nodes; there is no special-case pairing code.

halve() (Stoll Prop. 5.1, collapsed system; stoll_51_transcription.md SS4):
    Reduced nodes have deg a <= g = t - 1 < 2t - 1 = deg g_t and g_t is
    irreducible over Q_2, so d = gcd(a, g_t) = 1, a_1 = a, f_1 = g_t, the
    third (5.1) congruence is vacuous, and likewise d_f = gcd(d_1, g_t) = 1
    (deg d_1 <= deg w <= g).  halve() therefore: (1) squarefree
    pre-reduction a = a_sq^2 a_sf (mandatory: 2*D0 has a = Y^2), halving
    [a_sf, b] and adding [a_sq, b]; (2) s = sqrt((-4)^(deg a_sf) a_sf(theta))
    in K_2, computed in the z-basis K_2 = Q_2[z]/(h), h = z^e + 4z^(e-1) +
    ... + 4 monic (alpha_z = rev(a_sf)(z) * eta^(deg a_sf), eta = -4/z =
    z^(e-1) + 4z^(e-2) + ... + 4), by pi-adic digit steps while the error
    valuation is below the Hensel threshold 2e + 2k and Newton steps
    (inverse by Padic linear solve, not pp_gcd_ext, which is
    ill-conditioned here) above it, iterated until s^2 matches alpha to
    alpha's own known precision -- stopping earlier would leave s's
    tracked abs_prec overstating its true accuracy; an odd error
    valuation below threshold proves alpha is not a square, i.e. the
    class is not divisible, and halve() refuses rather than guessing;
    s is then converted to the Y-basis representative mod g_t
    (z = -4(1 + Y + ... + Y^(e-1))); (3) the (5.1) system
    v == w s (mod g_t), v == u b (mod a_sf) as a Padic linear system
    under the (5.2) degree bounds, searching deg w = 0, 1, ..., g for the
    first (minimal) degree admitting a solution with w monic, asserting
    (5.3) u^2 g_t = v^2 - (-4)^(deg a_sf) a_sf w^2 at precision;
    (4) d_1 = gcd(u, w), d_a = gcd(d_1, a_sf), r by the CRT congruences
    r u_1 == -v_1 (mod w_1 d_a), r == 0 (mod d_f) (d_f = 1 collapsed, but
    the CRT solver is general), Q = [w, r]; (5) mandatory certificate
    verification (verify_half_cert, method "stoll51-cert-v1"): every
    Prop. 5.1 hypothesis is rechecked as a multiplication-only residual
    (quotient/Bezout witnesses supplied by construction; no gcd, no
    Cantor reduction, no division in the verifier), each residual
    coefficient certified zero modulo 2^T with abs_prec >= T, and
    min_abs_prec >= T for Q; no skip flag and no audit-double flag.
    Minimality of deg w (loop order) and d_f = 1 (degree/irreducibility)
    remain trusted construction invariants recorded in the certificate,
    as does Q = Q_sq + Q_sf when the squarefree wrapper is nontrivial
    (the certificate records the constructed Q and the verifier checks
    the presented Q against it plus the reconstruction/b-congruence
    residuals; it does not re-derive the Cantor sum).  Sign of s flips
    (u, v) -- and the corresponding witnesses -- and leaves Q
    unchanged; uniqueness of halves is J(Q_2)[2] = 0.  The general
    d != 1 system (non-reduced a, Stoll's precision remedy) is NOT
    implemented: reduced input makes it unreachable, and halve() says so
    rather than silently applying the collapsed formulas outside their
    hypotheses.

Export plumbing (c13_q_verify.md SS4 items 1-8, fixed driver-side so a
correct export is not failed on key spellings; legacy keys are kept
alongside the verifier-canonical ones, values identical):
header echoes testLabels AND testCoeffs verbatim; the only header key
containing "sha256" is selmer_json_sha256 (code hash is code_hash +
code_hash_algorithm, so a first-sha256-key lookup cannot pick it);
top-level excluded / terminal_node_indices alias cond2_excluded_in_Y /
nu_terminal_node_indices; newtonCert carries count/nPrimes alongside
nprimes; nodes carry pairingVector and mumfordA/mumfordB (scaled
residues, see _node_to_json -- non-integral nodes are encoded, never
null); partition route exports partitionUsed + partition (keys absent
when constancy holds, so presence is never a false partition claim);
unverified legs use flag spellings that do NOT contain the verified
substrings HALVING-PRECISION-N / J_Q2_2TORSION-ZERO, and the verified
spellings are emitted only when stability is True / the Newton cert
actually has e=2t-1, f=1, one prime.  GRH/iso_used in the header are
derived conservatively from the Selmer provenance when not passed
explicitly (GRH in flags -> true; bnfcertify=1 in flags -> false;
isoUsed field or isoUsed=<n> in flags; otherwise unknown, never 0).

TODO gates (raise TodoGateError, CLI exits 3, no export written):
  * GP-HELPER-UNEXECUTED: drafts/stoll_halving_hilbert.gp exists and
    this file's generator/parser are reconciled to its HALV_*/START/
    NEWTON/PAIRVEC/RESULT grammar, but the helper has never been run
    (no GP run in the reconciliation slot; a heavy CAS job held the
    slot).  First use must be the toy batch (--toy-batch: mu = 1 ->
    zero vec, mu = -z -> sigmaD0, through GpPairingOracle) before any
    tree batch; --calibration-only likewise runs calibration alone
    (repricing price measurement) with no tree and no export.  A
    missing helper file is still a refusal.
  * CONSTANCY-SUBDIVISION: if Y differs across disk representatives, the
    driver refuses a PASS export unless --allow-partition-union is given
    explicitly (then Y is the union over the representatives actually used
    and the partition is exported; Cor. 3.2 is a labelled S1b justification,
    never a computed fact).  Automatic subdivision y mod 2^k is not
    implemented.
  * DEPTH-CAP-EXPORT: a depth-cap hit raises with partial nodes attached;
    writing a FAIL export from the partial tree is future work.  An
    inclusion FAIL (excluded element in Y) IS exported as cond2=false.

Per-node loss logging (t6_halving_exec.md SS4.1 step 1): every tree node
(and calibration class) prints `NODE stage=<pairing|pairing_result|halve|
verify> rep=<y> depth=<d> path=<root[/coset...]> deg_a=<d>
min_abs_prec=<n> loss_from_N=<n>` before the stage consumes or aborts on
the class, and every FAIL raised at a node carries the same fields
(batch pairing failures emit one FAIL line per class); invariant FAILs
also carry a/b coefficient vals/abs_precs.  This is the record N is
repriced from (per-depth loss delta); logging changes no tolerance or
acceptance.  validate_selmer additionally asserts s == top-level kerDim
when exported (a subspace sigma, t6 v2 s=1/kerDim=3, would make
cond1/cond2 vacuous) and len(stollSigma.d0Coords) == s when present;
legacy exports without kerDim (C7) print kerDim=None in preflight.

Tree recursion (plan SS2.5, Lemma 2.4 shape) is implemented generically over
pairing/halve oracles so its logic is unit-tested with synthetic oracles
(labelled synthetic in --self-test output; those tests claim nothing about
any curve).  Real runs use the GP oracle + halve_certified(); they still stop at the
GP-HELPER-UNEXECUTED gate discipline above (toy batch first) and at the
trust-floor check if N is under-priced for the loss actually incurred.

Usage:
    python3 stoll_halving_v7.py --self-test
    python3 stoll_halving_v7.py --toy-batch --t 13 \
        --selmer-json drafts/c13_selmer_export.json --N <priced N> \
        [--gp-helper PATH] [--gp-timeout SECONDS] [--d0-a 0,1 --d0-b 1]
    python3 stoll_halving_v7.py --calibration-only --t 7 \
        --selmer-json drafts/c7_selmer_export.json \
        --disk-mod 8 --disk-residue 4 --disk-reps 4,12,20,28 --N 90
    python3 stoll_halving_v7.py --t 7 --selmer-json drafts/c7_selmer_export.json \
        --disk-mod 8 --disk-residue 4 --disk-reps 4,12,20,28 \
        --N 90 --depth-cap 40 --output drafts/stoll_q_c7_export.json \
        [--branch B] [--validation-only] [--guard 10] [--sqrt-sign 1] \
        [--d0-a 0,1 --d0-b 1] [--gp-helper PATH] [--allow-partition-union] \
        [--force]
Disk congruence + representatives are required config, never a Branch-B
default silently applied to Branch A.  A missing Selmer JSON is a refusal,
never a reason to re-select test elements.
"""

import argparse
import contextlib
import hashlib
import io
import json
import math
import random
import re
import subprocess
import sys
import tempfile
import time
from dataclasses import dataclass, field, replace as dc_replace
from pathlib import Path
from typing import Callable, Dict, List, Optional, Sequence, Tuple

CODE_VERSION = ("stoll_halving_v7.py v7 (halve verified by Stoll 5.1 "
                "hypothesis certificate, multiplication-only residuals "
                "mod 2^T with residual abs_prec>=T, no Cantor double in "
                "acceptance; halve implemented: Stoll 5.1 c=4 collapsed "
                "system, K2 sqrt, minimal monic w, CRT r, identity/"
                "squarefree-only halves also certified; trust-floor "
                "T=2e+10 pre-pairing checks; GP helper protocol "
                "reconciled, helper unexecuted; driver-verifier plumbing "
                "c13_q_verify SS4 1-8 + --toy-batch/--calibration-only; "
                "per-node loss logging rep/depth/path/deg_a/min_abs_prec/"
                "loss_from_N at pairing/halve/verify + FAIL lines, t6 "
                "SS4.1 step 1; validate_selmer asserts s=kerDim; pp_trim "
                "keeps zero-at-precision coeffs with abs_prec<zero_thresh, "
                "never drops them as exact zero; degree consumers strip "
                "them only at abs_prec>=T with coefficients capped at "
                "that abs_prec, refuse below T "
                "(halving_invariant_audit SS5.1) + planted P3 self-test; "
                "export half_verified/half_verification/"
                "cert_residual_min_abs_prec, doubling_verified=false "
                "explicitly -- no double was computed)")
HALVE_IMPLEMENTED = True
STOLL_C = 4  # leading coefficient of g_t; see header / transcription SS3
DEFAULT_GUARD = 10
DEFAULT_DEPTH_CAP = 40


class HalvingError(Exception):
    """Base class; CLI maps subclasses to exit codes."""


class ConfigError(HalvingError):
    pass


class SelmerValidationError(HalvingError):
    pass


class NonUnitError(HalvingError):
    pass


class PrecisionExhaustedError(HalvingError):
    pass


class MumfordInvariantError(HalvingError):
    pass


class CantorError(HalvingError):
    pass


class CalibrationError(HalvingError):
    pass


class PairingError(HalvingError):
    pass


class TodoGateError(HalvingError):
    pass


class DepthCapExceeded(HalvingError):
    def __init__(self, message, nodes=None, y_per_representative=None):
        super().__init__(message)
        self.nodes = nodes or []
        self.y_per_representative = y_per_representative or []


class HalvingVerificationError(HalvingError):
    pass


def _v2_int(x: int) -> int:
    """2-adic valuation of a nonzero integer."""
    assert x != 0
    return (abs(x) & -abs(x)).bit_length() - 1


# ---------------------------------------------------------------------------
# SS2.1 scalar + polynomial layer over Z/2^N (unit leading coefficients only)
# ---------------------------------------------------------------------------

def inv_unit(a: int, N: int, context: str = "") -> int:
    """Inverse of an odd residue mod 2^N.  Even a is a hard error with
    context, never a silent pow() failure."""
    if N <= 0:
        raise ConfigError(f"inv_unit: N must be positive, got {N}")
    a %= 1 << N
    if a % 2 == 0:
        raise NonUnitError(
            f"inv_unit: {a} is not a unit mod 2^{N}"
            + (f" ({context})" if context else ""))
    return pow(a, -1, 1 << N)


def hensel_sqrt_unit(a: int, N: int) -> int:
    """sqrt of a == 1 (mod 8) in Z_2, returned mod 2^N, branch == 1 (mod 4).
    The other branch is the negation; caller records the sign.  Bit-lifting:
    if x^2 == a (mod 2^k), k >= 3, then exactly one of x, x + 2^(k-1)
    squares to a mod 2^(k+1)."""
    if N < 3:
        raise ConfigError(f"hensel_sqrt_unit: N must be >= 3, got {N}")
    a %= 1 << N
    if a % 8 != 1:
        raise ConfigError(f"hensel_sqrt_unit: a={a} is not 1 mod 8")
    x = 1
    for k in range(3, N):
        if (x * x - a) % (1 << (k + 1)) != 0:
            x += 1 << (k - 1)
    x %= 1 << N
    assert (x * x) % (1 << N) == a, "hensel_sqrt_unit internal failure"
    return x


def _ptrim(p: List[int], N: int) -> List[int]:
    mod = 1 << N
    p = [c % mod for c in p]
    while p and p[-1] == 0:
        p.pop()
    return p


def padd(a: Sequence[int], b: Sequence[int], N: int) -> List[int]:
    """Polynomials are coefficient lists low-to-high, mod 2^N."""
    n = max(len(a), len(b))
    return _ptrim([(a[i] if i < len(a) else 0) + (b[i] if i < len(b) else 0)
                   for i in range(n)], N)


def psub(a: Sequence[int], b: Sequence[int], N: int) -> List[int]:
    n = max(len(a), len(b))
    return _ptrim([(a[i] if i < len(a) else 0) - (b[i] if i < len(b) else 0)
                   for i in range(n)], N)


def pmul(a: Sequence[int], b: Sequence[int], N: int) -> List[int]:
    if not a or not b:
        return []
    out = [0] * (len(a) + len(b) - 1)
    for i, ca in enumerate(a):
        for j, cb in enumerate(b):
            out[i + j] += ca * cb
    return _ptrim(out, N)


def pdivmod(a: Sequence[int], b: Sequence[int], N: int,
            context: str = "") -> Tuple[List[int], List[int]]:
    """Division mod 2^N; divisor leading coefficient must be a unit."""
    a = _ptrim(list(a), N)
    b = _ptrim(list(b), N)
    if not b:
        raise NonUnitError(f"pdivmod: zero divisor ({context})")
    lc_inv = inv_unit(b[-1], N, context or "pdivmod leading coefficient")
    if len(a) < len(b):
        return [], a
    mod = 1 << N
    q = [0] * (len(a) - len(b) + 1)
    r = a[:]
    for k in range(len(a) - len(b), -1, -1):
        coeff = (r[len(b) - 1 + k] * lc_inv) % mod
        q[k] = coeff
        for j in range(len(b)):
            r[j + k] = (r[j + k] - coeff * b[j]) % mod
    return _ptrim(q, N), _ptrim(r, N)


def pmod(a: Sequence[int], b: Sequence[int], N: int,
         context: str = "") -> List[int]:
    return pdivmod(a, b, N, context)[1]


def pgcd_ext(a: Sequence[int], b: Sequence[int], N: int,
             context: str = "") -> Tuple[List[int], List[int], List[int]]:
    """Extended gcd mod 2^N: returns (d, u, v), d monic, u*a + v*b == d.
    Only valid while every Euclid divisor has unit leading coefficient;
    otherwise NonUnitError with context (over Z/2^N gcd is not generally
    defined -- Cantor arithmetic uses the Padic layer below instead)."""
    old_r, r = _ptrim(list(a), N), _ptrim(list(b), N)
    old_s, s = [1], []
    old_t, t = [], [1]
    if not old_r and not r:
        raise NonUnitError(f"pgcd_ext: gcd(0,0) undefined ({context})")
    while r:
        q, rem = pdivmod(old_r, r, N, context or "pgcd_ext Euclid step")
        old_r, r = r, rem
        old_s, s = s, psub(old_s, pmul(q, s, N), N)
        old_t, t = t, psub(old_t, pmul(q, t, N), N)
    lc_inv = inv_unit(old_r[-1], N, context or "pgcd_ext normalisation")
    scale = lambda p: _ptrim([c * lc_inv for c in p], N)
    return scale(old_r), scale(old_s), scale(old_t)


# ---------------------------------------------------------------------------
# 2-adic floating arithmetic with absolute-precision tracking.
# Value = unit * 2^val (unit odd), known modulo 2^(val+prec); abs_prec =
# val+prec.  Zero-at-precision: val is None, true valuation >= abs_prec.
# cap bounds abs_prec so integers stay O(cap) bits; cap = N + 32 in context.
# ---------------------------------------------------------------------------

@dataclass(frozen=True)
class Padic:
    val: Optional[int]
    unit: int
    prec: int
    cap: int
    abs_prec_zero: Optional[int] = None

    @property
    def abs_prec(self) -> int:
        if self.val is None:
            assert self.abs_prec_zero is not None
            return self.abs_prec_zero
        return self.val + self.prec

    @classmethod
    def zero(cls, cap: int, abs_prec: int) -> "Padic":
        return cls(None, 0, 0, cap, min(abs_prec, cap))

    @classmethod
    def _make(cls, val: int, unit: int, prec: int, cap: int) -> "Padic":
        if prec <= 0:
            return cls.zero(cap, val + prec)
        unit %= 1 << prec
        if unit == 0:
            return cls.zero(cap, val + prec)
        v = _v2_int(unit)
        if v:
            val += v
            unit >>= v
            prec -= v
        if val + prec > cap:
            prec = cap - val
            if prec <= 0:
                return cls.zero(cap, cap)
            unit %= 1 << prec
            if unit == 0:
                return cls.zero(cap, cap)
        return cls(val, unit, prec, cap)

    @classmethod
    def from_int(cls, x: int, cap: int) -> "Padic":
        """Exact integer, truncated only by cap."""
        if x == 0:
            return cls.zero(cap, cap)
        val = _v2_int(x)
        return cls._make(val, x >> val, cap - val, cap)

    @classmethod
    def from_residue(cls, r: int, N: int, cap: int) -> "Padic":
        """Residue mod 2^N: known modulo 2^N exactly, no more."""
        r %= 1 << N
        if r == 0:
            return cls.zero(cap, N)
        val = _v2_int(r)
        return cls._make(val, r >> val, N - val, cap)

    def truncate_abs(self, abs_target: int) -> "Padic":
        if self.abs_prec <= abs_target:
            return self
        if self.val is None:
            return Padic.zero(self.cap, abs_target)
        prec = abs_target - self.val
        if prec <= 0:
            return Padic.zero(self.cap, abs_target)
        return Padic._make(self.val, self.unit, prec, self.cap)

    def is_small(self, thresh: int) -> bool:
        """True if valuation >= thresh is certified at current precision."""
        if self.val is None:
            return self.abs_prec >= thresh
        return self.val >= thresh

    def __neg__(self) -> "Padic":
        if self.val is None:
            return self
        return Padic._make(self.val, -self.unit, self.prec, self.cap)

    def __add__(self, other: "Padic") -> "Padic":
        cap = min(self.cap, other.cap)
        abs_target = min(self.abs_prec, other.abs_prec, cap)
        terms = [p for p in (self, other) if p.val is not None]
        if not terms:
            return Padic.zero(cap, abs_target)
        m = min(p.val for p in terms)
        exponent = abs_target - m
        if exponent > cap + 128:
            raise PrecisionExhaustedError(
                f"Padic add: valuation spread too large (m={m}, "
                f"abs_target={abs_target}); guard exhausted")
        if exponent <= 0:
            return Padic.zero(cap, abs_target)
        mod = 1 << exponent
        total = 0
        for p in terms:
            total = (total + (p.unit << (p.val - m))) % mod
        if total == 0:
            return Padic.zero(cap, abs_target)
        v = _v2_int(total)
        return Padic._make(m + v, total >> v, abs_target - (m + v), cap)

    def __sub__(self, other: "Padic") -> "Padic":
        return self + (-other)

    def __mul__(self, other: "Padic") -> "Padic":
        cap = min(self.cap, other.cap)
        if self.val is None or other.val is None:
            if self.val is None and other.val is None:
                return Padic.zero(cap, min(self.abs_prec, other.abs_prec))
            z, o = (self, other) if self.val is None else (other, self)
            return Padic.zero(cap, z.abs_prec + o.val)
        prec = min(self.prec, other.prec)
        return Padic._make(self.val + other.val, self.unit * other.unit,
                           prec, cap)

    def __truediv__(self, other: "Padic") -> "Padic":
        cap = min(self.cap, other.cap)
        if other.val is None:
            raise CantorError("Padic division by zero-at-precision element")
        if self.val is None:
            return Padic.zero(cap, self.abs_prec - other.val)
        prec = min(self.prec, other.prec)
        inv = pow(other.unit % (1 << prec), -1, 1 << prec)
        return Padic._make(self.val - other.val, self.unit * inv, prec, cap)

    def approx_eq(self, other: "Padic", thresh: int) -> bool:
        return (self - other).is_small(thresh)

    def to_residue(self, N: int) -> int:
        """Representative in [0, 2^N); trustworthy modulo 2^abs_prec.
        Non-integral values are a hard error here; callers that need a
        global representative must clear denominators by a square factor
        first (see pairing_mu), and export uses padic coefficient data."""
        if self.is_small(N):
            return 0
        if self.val is None:
            # Zero at abs_prec: 0 is a representative trustworthy
            # modulo 2^abs_prec; lift ambiguity above abs_prec is
            # the caller's stability assert (pairing_mu), same as
            # for integral coefficients known only to abs_prec.
            return 0
        if self.val < 0:
            raise CantorError(
                f"to_residue: non-integral padic (val={self.val}, "
                f"abs_prec={self.abs_prec}) cannot be exported mod 2^{N}")
        return (self.unit << self.val) % (1 << N)


@dataclass(frozen=True)
class CurveContext:
    """Per-curve, per-precision context.  No global precision anywhere."""
    t: int
    N: int
    guard: int = DEFAULT_GUARD

    def __post_init__(self):
        if self.t < 2:
            raise ConfigError(f"t must be >= 2, got {self.t}")
        if self.guard < 1 or self.N <= self.guard + 3:
            raise ConfigError(
                f"need N > guard + 3, got N={self.N}, guard={self.guard}")

    @property
    def genus(self) -> int:
        return self.t - 1

    @property
    def e(self) -> int:
        return 2 * self.t - 1

    @property
    def cap(self) -> int:
        return self.N + 32

    @property
    def zero_thresh(self) -> int:
        """Degree/invariant decisions inside Cantor arithmetic are made
        modulo 2^(N-guard).  This is NOT the pairing-trust criterion;
        see trust_floor."""
        return self.N - self.guard

    @property
    def trust_floor(self) -> int:
        """T = 2e + 10 trustworthy bits (halving_guard_repricing.md SS2):
        min_abs_prec >= T is required before a class's pairing vector is
        consumed, and for every half (certificate residuals mod 2^T).  Decoupled from
        `guard`, which conflated this floor with the Cantor loss budget
        (measured loss >> 10; N must cover T + L, repricing SS2.1/SS2.2)."""
        return 2 * self.e + 10

    @property
    def precision_floor(self) -> int:
        return max(2 * self.e + self.guard, self.trust_floor)

    def f_coeffs_int(self) -> List[int]:
        """g_t(Y) = 1 + 4Y + ... + 4Y^(2t-1), low-to-high, exact."""
        return [1] + [4] * (2 * self.t - 1)

    def f_poly(self) -> List[Padic]:
        return [Padic.from_int(c, self.cap) for c in self.f_coeffs_int()]

    def padic_int(self, x: int) -> Padic:
        return Padic.from_int(x, self.cap)

    def padic_residue(self, r: int) -> Padic:
        return Padic.from_residue(r, self.N, self.cap)


def g_t_eval_int(t: int, y: int) -> int:
    """Exact integer g_t(y) = 1 + 4 (y + ... + y^(2t-1))."""
    return 1 + 4 * sum(y ** i for i in range(1, 2 * t))


# --- polynomials over Padic (internal Cantor layer) -------------------------

def _is_small_known(c: Padic, ctx: CurveContext) -> bool:
    """Zero modulo 2^(N-guard), or zero to the precision actually known
    if that is lower (guard consumption is logged / checked separately;
    this predicate only asserts the algebraic cancellation happened)."""
    return c.is_small(min(ctx.zero_thresh, c.abs_prec))


def pp_trim(p: List[Padic], ctx: CurveContext) -> List[Padic]:
    """Drop trailing coefficients only when certified zero at guard
    scale: val >= zero_thresh, or zero-at-precision (val is None) with
    abs_prec >= zero_thresh (halving_invariant_audit.md SS5.1).

    A zero-at-precision coefficient with abs_prec < zero_thresh asserts
    only true valuation >= abs_prec (e.g. abs_prec = -50 asserts almost
    nothing).  The old trim dropped it regardless of abs_prec, and any
    later padding of the shortened polynomial used pp_zero (abs_prec =
    cap, exact zero), fabricating cap - abs_prec bits and poisoning
    degree decisions in pp_gcd_ext / _cantor_reduce / _squarefree_decomp
    / the invariant remainder.  Such a coefficient is now KEPT, so the
    polynomial length visibly carries the uncertainty and min_abs_prec
    accounting sees it; consumers that need a genuine leading
    coefficient (pp_divmod divisor, _pp_monic, Cantor reduction,
    Mumford.create) refuse on val is None instead of consuming a
    fabricated exact zero.  Exact zeros (abs_prec = cap) and zeros known
    to guard precision still trim, so exact/residue arithmetic is
    unchanged.  Degree consumers do not consume the kept coefficient as
    a leading coefficient: _pp_strip_uncertain_trailing either refuses
    (abs_prec < trust floor T: degree not certified at the scale every
    acceptance gate uses) or strips it while truncating every remaining
    coefficient to that abs_prec, so the degree-drop uncertainty is
    carried in the claimed precision instead of being padded away.
    (Refusing at zero_thresh instead would refuse whenever Cantor loss
    exceeds guard -- the normal repriced regime, e.g. loss 33 at the
    C7 6-point sum -- and breaks halve calibration; zero_thresh is
    N-scaled, T is the correctly scaled trust gate, audit SS3.)"""
    p = list(p)
    while p:
        c = p[-1]
        if c.val is None:
            if c.abs_prec < ctx.zero_thresh:
                break
        elif c.val < ctx.zero_thresh:
            break
        p.pop()
    return p


def _pp_strip_uncertain_trailing(p, ctx: CurveContext, context: str = ""):
    """Degree decision for a polynomial whose trailing coefficient(s)
    pp_trim kept as zero-at-precision with abs_prec < zero_thresh.

    Returns (p_stripped, cap): cap is None if no uncertain coefficient
    was stripped; otherwise cap = min abs_prec of the stripped zeros
    and every remaining coefficient is truncate_abs(cap), so downstream
    tracked abs_prec (and min_abs_prec / trust-floor checks) can never
    claim more precision than the degree drop was certified at.  The
    caller must likewise cap any companion polynomial whose claimed
    precision depends on this degree decision (Mumford.create caps b,
    Cantor reduction caps b, gcd caps the Bezout coefficients).

    Stripping is allowed only when cap >= trust floor T = 2e + 10, the
    scale of every acceptance gate (pairing trust, certificate residuals
    mod 2^T, _small_known residuals): the dropped coefficient is then certified
    zero modulo 2^T.  Below T the degree is genuinely uncertain at
    trust scale and this refuses (PrecisionExhaustedError) rather than
    guessing a degree -- the pre-audit trim guessed it at any abs_prec,
    including -50, and padded with exact zero."""
    p = pp_trim(list(p), ctx)
    cap = None
    while p and p[-1].val is None and p[-1].abs_prec < ctx.zero_thresh:
        A = p[-1].abs_prec
        if A < ctx.trust_floor:
            raise PrecisionExhaustedError(
                f"{context or '_pp_strip_uncertain_trailing'}: leading "
                f"coefficient is zero at precision (abs_prec={A} < "
                f"trust_floor T={ctx.trust_floor} < zero_thresh="
                f"{ctx.zero_thresh}, deg_nominal={len(p) - 1}); degree "
                f"uncertain below trust floor -- raise N / guard, do "
                f"not drop it as exact zero")
        cap = A if cap is None else min(cap, A)
        p.pop()
    if cap is not None:
        p = [c.truncate_abs(cap) for c in p]
        # Truncation can turn a high-valuation trailing coefficient
        # into zero-at-cap; dropping it is certified at the same cap,
        # and the remaining coefficients are already capped.
        while p and p[-1].val is None and p[-1].abs_prec < ctx.zero_thresh:
            p.pop()
    return p, cap


def pp_zero(ctx: CurveContext) -> Padic:
    return Padic.zero(ctx.cap, ctx.cap)


def pp_add(a, b, ctx):
    n = max(len(a), len(b))
    z = pp_zero(ctx)
    return pp_trim([(a[i] if i < len(a) else z) + (b[i] if i < len(b) else z)
                    for i in range(n)], ctx)


def pp_sub(a, b, ctx):
    n = max(len(a), len(b))
    z = pp_zero(ctx)
    return pp_trim([(a[i] if i < len(a) else z) - (b[i] if i < len(b) else z)
                    for i in range(n)], ctx)


def pp_neg(a, ctx):
    return pp_trim([-c for c in a], ctx)


def pp_mul(a, b, ctx):
    if not a or not b:
        return []
    out = [pp_zero(ctx) for _ in range(len(a) + len(b) - 1)]
    for i, ca in enumerate(a):
        for j, cb in enumerate(b):
            out[i + j] = out[i + j] + ca * cb
    return pp_trim(out, ctx)


def pp_scale(a, s: Padic, ctx):
    return pp_trim([c * s for c in a], ctx)


def pp_divmod(a, b, ctx, context=""):
    # Degree decisions: uncertain trailing zeros (kept by pp_trim,
    # audit SS5.1) are stripped only at trust-floor certification with
    # all remaining coefficients capped at the stripped abs_prec
    # (_pp_strip_uncertain_trailing), so quotient/remainder tracked
    # abs_prec propagates the degree-drop uncertainty through the
    # division instead of padding with exact zero.  Below T it refuses.
    a, _cap_a = _pp_strip_uncertain_trailing(
        a, ctx, f"pp_divmod dividend ({context})")
    b, cap_b = _pp_strip_uncertain_trailing(
        b, ctx, f"pp_divmod divisor ({context})")
    if not b:
        if cap_b is not None:
            raise PrecisionExhaustedError(
                f"pp_divmod: divisor leading coefficient is zero at "
                f"precision (abs_prec={cap_b}, stripped to zero "
                f"polynomial; {context}); cannot divide by a divisor "
                f"known only to be 0 modulo 2^{cap_b} -- raise N")
        raise CantorError(f"pp_divmod: zero divisor ({context})")
    if not a and _cap_a is not None:
        # Dividend known only to be 0 modulo 2^cap_a: quotient and
        # remainder are zero at that precision, not exact zero.
        z = Padic.zero(ctx.cap, _cap_a)
        return [z], [z]
    if len(a) < len(b):
        return [], a
    q = [pp_zero(ctx) for _ in range(len(a) - len(b) + 1)]
    r = a[:]
    for k in range(len(a) - len(b), -1, -1):
        # Pad r to the expected degree; missing coeffs are exact zeros.
        while len(r) < len(b) + k:
            r.append(pp_zero(ctx))
        coeff = r[len(b) - 1 + k] / b[-1]
        q[k] = coeff
        sub = [pp_zero(ctx)] * k + [coeff * c for c in b]
        r = pp_sub(r, sub, ctx)
        if len(r) > len(b) - 1 + k:
            # Leading term must have cancelled at guard precision.
            if not _is_small_known(r[-1], ctx):
                raise PrecisionExhaustedError(
                    f"pp_divmod: leading term did not cancel mod "
                    f"2^{ctx.zero_thresh} ({context}); guard exhausted")
            r = pp_trim(r[:len(b) - 1 + k], ctx)
    return pp_trim(q, ctx), pp_trim(r, ctx)


def pp_mod(a, b, ctx, context=""):
    return pp_divmod(a, b, ctx, context)[1]


def pp_div_exact(a, b, ctx, context=""):
    q, r = pp_divmod(a, b, ctx, context)
    if any(not _is_small_known(c, ctx) for c in r):
        raise CantorError(
            f"pp_div_exact: nonzero remainder at known precision "
            f"({context}); vals={[c.val for c in r]}, "
            f"abs_precs={[c.abs_prec for c in r]}; if abs_precs are below "
            f"guard threshold this is precision exhaustion in Cantor "
            f"arithmetic -- rerun at higher N")
    if r:
        # Exactness was certified only to the remainder coefficients'
        # abs_prec (a zero-at-precision remainder with abs_prec A
        # asserts true remainder valuation >= A, audit SS5.1 shape);
        # cap the quotient there so claimed precision never exceeds
        # the exact-division certificate.
        cap_r = min(c.abs_prec for c in r)
        q = pp_trim([c.truncate_abs(cap_r) for c in q], ctx)
    return q


def pp_gcd_ext(a, b, ctx, context=""):
    """Extended gcd over Q_2 (approximate): (d, u, v), d monic,
    u*a + v*b == d at guard precision.  Degree decisions: uncertain
    trailing zeros kept by pp_trim are stripped only at trust-floor
    certification with coefficients capped at the stripped abs_prec
    (_pp_strip_uncertain_trailing, audit SS5.1), in pp_divmod at every
    Euclid step and here for the inputs/final gcd; precision loss from
    even leading coefficients is tracked in the coefficients' abs_prec."""
    old_r, _cap_a = _pp_strip_uncertain_trailing(
        a, ctx, f"pp_gcd_ext a ({context})")
    r, _cap_b = _pp_strip_uncertain_trailing(
        b, ctx, f"pp_gcd_ext b ({context})")
    one = [ctx.padic_int(1)]
    old_s, s = one[:], []
    old_t, t = [], one[:]
    if not old_r and not r:
        raise CantorError(f"pp_gcd_ext: gcd(0,0) undefined ({context})")
    # A side stripped to zero was known only to be 0 modulo 2^cap:
    # the gcd is the other side, capped at that certificate.
    cap_final = None
    if not old_r:
        old_r, r = r, []
        old_s, old_t = s, t
        cap_final = _cap_a
    elif not r:
        cap_final = _cap_b
    while r:
        # Euclid remainder entirely zero-at-precision (e.g. gcd(a,a)
        # remainder a-a, coeffs zero at abs_prec ~74): that terminates
        # Euclid with gcd = old_r capped at the remainder certificate,
        # it is not a divisor to divide by next.
        r, cap_r = _pp_strip_uncertain_trailing(
            r, ctx, f"pp_gcd_ext remainder ({context})")
        if not r:
            cap_final = cap_r
            break
        q, rem = pp_divmod(old_r, r, ctx, context or "pp_gcd_ext Euclid")
        old_r, r = r, rem
        old_s, s = s, pp_sub(old_s, pp_mul(q, s, ctx), ctx)
        old_t, t = t, pp_sub(old_t, pp_mul(q, t, ctx), ctx)
    old_r, cap_d = _pp_strip_uncertain_trailing(
        old_r, ctx, f"pp_gcd_ext gcd ({context})")
    caps = [c for c in (cap_final, cap_d) if c is not None]
    if caps:
        cap_all = min(caps)
        old_r = [c.truncate_abs(cap_all) for c in old_r]
        old_r, _cap_again = _pp_strip_uncertain_trailing(
            old_r, ctx, f"pp_gcd_ext gcd capped ({context})")
        old_s = [c.truncate_abs(cap_all) for c in old_s]
        old_t = [c.truncate_abs(cap_all) for c in old_t]
    if not old_r:
        raise PrecisionExhaustedError(
            f"pp_gcd_ext: gcd leading coefficient is zero at precision "
            f"(abs_prec={cap_d}, stripped to zero polynomial; "
            f"{context}); degree uncertain -- raise N")
    lc = old_r[-1]
    inv_lc = ctx.padic_int(1) / lc
    return (pp_scale(old_r, inv_lc, ctx), pp_scale(old_s, inv_lc, ctx),
            pp_scale(old_t, inv_lc, ctx))


# --- Mumford layer ----------------------------------------------------------

@dataclass(frozen=True)
class Mumford:
    """Reduced divisor class [a, b] on W^2 = g_t(Y): a monic,
    deg b < deg a <= genus, b^2 == g_t (mod a) modulo 2^(N-guard).
    Construct via Mumford.create (asserts the invariant); identity is
    a = [1], b = []."""
    ctx: CurveContext
    a: Tuple[Padic, ...]
    b: Tuple[Padic, ...]

    @classmethod
    def create(cls, ctx, a, b, verify=True) -> "Mumford":
        # Degree decision on a (audit SS5.1): an uncertain trailing
        # zero kept by pp_trim is stripped only at trust-floor
        # certification, capping a and b coefficients at its abs_prec;
        # below T it refuses -- in particular a lone
        # [zero-at-low-precision] is NOT the identity and
        # [.., zero-at-low-precision] is not monic.
        a, cap_a = _pp_strip_uncertain_trailing(
            a, ctx, "Mumford.create a")
        b = pp_trim(list(b), ctx)
        if cap_a is not None:
            b = pp_trim([c.truncate_abs(cap_a) for c in b], ctx)
        if not a or len(a) == 1:
            # Degree 0: identity.  A constant a must be a unit approx 1
            # after normalisation by caller; here accept any nonzero
            # constant as identity only if it is small-perturbation of a
            # unit -- reduced degree-0 divisor is identity regardless.
            # If the degree-0 decision stripped an uncertain zero, the
            # identity coefficient is capped at that abs_prec so
            # min_abs_prec does not claim exactness it does not have.
            if cap_a is not None:
                return cls(ctx, (Padic._make(0, 1, cap_a, ctx.cap),), ())
            return cls(ctx, (ctx.padic_int(1),), ())
        if len(a) - 1 > ctx.genus:
            raise MumfordInvariantError(
                f"Mumford.create: deg a = {len(a)-1} > genus {ctx.genus}; "
                f"reduce first")
        lc = a[-1]
        if not _is_small_known(lc - ctx.padic_int(1), ctx):
            raise MumfordInvariantError(
                f"Mumford.create: a is not monic at guard precision "
                f"(lc val={lc.val}, abs_prec={lc.abs_prec})")
        if lc.val != 0 or lc.unit != 1:
            inv_lc = ctx.padic_int(1) / lc
            a = pp_scale(a, inv_lc, ctx)
            a[-1] = ctx.padic_int(1)
        if len(b) >= len(a):
            b = pp_mod(b, a, ctx, "Mumford.create b mod a")
        obj = cls(ctx, tuple(a), tuple(b))
        if verify:
            obj.check_invariant()
        return obj

    @classmethod
    def identity(cls, ctx) -> "Mumford":
        return cls(ctx, (ctx.padic_int(1),), ())

    @property
    def deg_a(self) -> int:
        return len(self.a) - 1

    def check_invariant(self) -> None:
        ctx = self.ctx
        if self.deg_a == 0:
            return
        rem = pp_mod(pp_sub(pp_mul(list(self.b), list(self.b), ctx),
                            ctx.f_poly(), ctx),
                     list(self.a), ctx, "Mumford invariant b^2-g_t mod a")
        bad = [c for c in rem if not _is_small_known(c, ctx)]
        if bad:
            # a/b coefficient vals+abs_precs, not just the remainder:
            # repricing from per-depth loss (t6_halving_exec.md SS4.1)
            # needs to tell a denominator-valuation term in the
            # remainder accounting from genuine coefficient loss.
            coeff = (f"deg_a={self.deg_a} "
                     f"a_vals={[c.val for c in self.a]} "
                     f"a_abs_precs={[c.abs_prec for c in self.a]} "
                     f"b_vals={[c.val for c in self.b]} "
                     f"b_abs_precs={[c.abs_prec for c in self.b]} "
                     f"min_abs_prec={self.min_abs_prec()} "
                     f"loss_from_N={self.loss_from_N()}")
            if min(c.abs_prec for c in rem) < ctx.zero_thresh:
                raise PrecisionExhaustedError(
                    f"Mumford invariant cannot be verified at guard "
                    f"precision: remainder vals={[c.val for c in rem]}, "
                    f"abs_precs={[c.abs_prec for c in rem]}; {coeff}; "
                    f"Cantor arithmetic lost precision (ill-conditioned "
                    f"Mumford coordinates, e.g. near degree drop) -- "
                    f"rerun at higher N, do not widen tolerance")
            raise MumfordInvariantError(
                f"Mumford invariant fails mod 2^{ctx.zero_thresh}: "
                f"remainder vals={[c.val for c in rem]}, "
                f"abs_precs={[c.abs_prec for c in rem]}; {coeff}")

    def min_abs_prec(self) -> int:
        coeffs = list(self.a) + list(self.b)
        return min(c.abs_prec for c in coeffs) if coeffs else self.ctx.cap

    def guard_bits_consumed(self) -> int:
        return max(0, self.ctx.N - self.min_abs_prec())

    def loss_from_N(self) -> int:
        """Loss budget accounting (repricing SS1.2/SS4 step 1): bits lost
        below the working precision N.  Same value as
        guard_bits_consumed; named for the N >= T + L budget, where the
        comparison that matters is min_abs_prec against trust_floor T,
        not loss against `guard`."""
        return self.guard_bits_consumed()

    def approx_eq(self, other: "Mumford",
                  thresh: Optional[int] = None) -> bool:
        if (self.ctx.t, self.ctx.N) != (other.ctx.t, other.ctx.N):
            raise ConfigError("approx_eq across different t/N")
        if self.deg_a != other.deg_a:
            return False
        if thresh is None:
            thresh = self.ctx.zero_thresh
        z = pp_zero(self.ctx)
        for i in range(max(len(self.a), len(other.a))):
            x = self.a[i] if i < len(self.a) else z
            y = other.a[i] if i < len(other.a) else z
            if not x.approx_eq(y, thresh):
                return False
        for i in range(max(len(self.b), len(other.b))):
            x = self.b[i] if i < len(self.b) else z
            y = other.b[i] if i < len(other.b) else z
            if not x.approx_eq(y, thresh):
                return False
        return True

    def a_residues(self) -> List[int]:
        return [c.to_residue(self.ctx.N) for c in self.a]

    def b_residues(self) -> List[int]:
        return [c.to_residue(self.ctx.N) for c in self.b]

    def is_integral(self) -> bool:
        return all(c.val is None or c.val >= 0
                   for c in list(self.a) + list(self.b))

    @staticmethod
    def _coeff_dict(c: Padic) -> dict:
        return {"val": c.val, "unit": str(c.unit), "prec": c.prec,
                "abs_prec": c.abs_prec}

    def a_coeff_dicts(self) -> List[dict]:
        return [self._coeff_dict(c) for c in self.a]

    def b_coeff_dicts(self) -> List[dict]:
        return [self._coeff_dict(c) for c in self.b]


def _cantor_reduce(ctx, a, b):
    """Reduction while deg a > genus: a' = (g_t - b^2)/a made monic,
    b' = -b mod a'.  Exact division asserted at guard precision.
    Uncertain trailing zeros kept by pp_trim (audit SS5.1) are stripped
    only at trust-floor certification with a/b coefficients capped at
    the stripped abs_prec; below T the degree decision refuses."""
    a, cap_a = _pp_strip_uncertain_trailing(a, ctx, "Cantor reduction a")
    b = pp_trim(b, ctx)
    if cap_a is not None:
        b = pp_trim([c.truncate_abs(cap_a) for c in b], ctx)
        if not a:
            # a known only to be 0 modulo 2^cap_a: keep that
            # certificate for Mumford.create instead of exact zero.
            return [Padic.zero(ctx.cap, cap_a)], b
    for _ in range(200):
        if len(a) - 1 <= ctx.genus:
            return a, b
        if len(b) >= len(a):
            b = pp_mod(b, a, ctx, "Cantor reduction b mod a")
        numer = pp_sub(ctx.f_poly(), pp_mul(b, b, ctx), ctx)
        a_new = pp_div_exact(numer, a, ctx, "Cantor reduction (g_t-b^2)/a")
        a_new, cap_new = _pp_strip_uncertain_trailing(
            a_new, ctx, "Cantor reduction a'")
        if not a_new:
            raise PrecisionExhaustedError(
                f"Cantor reduction: leading coefficient of a' is zero "
                f"at precision (abs_prec={cap_new}, stripped to zero "
                f"polynomial); raise N / guard")
        if cap_new is not None:
            b = pp_trim([c.truncate_abs(cap_new) for c in b], ctx)
        lc = a_new[-1]
        # lc valuation is unrestricted: reduced data need not be integral
        # on this model at 2.  Dividing by lc makes a' monic over Q_2;
        # precision loss is tracked in abs_prec / guard consumption.
        inv_lc = ctx.padic_int(1) / lc
        a_new = pp_scale(a_new, inv_lc, ctx)
        b_new = pp_mod(pp_neg(b, ctx), a_new, ctx,
                       "Cantor reduction -b mod a'")
        a, b = a_new, b_new
    raise CantorError("Cantor reduction did not terminate in 200 steps")


def mumford_add(P: Mumford, Q: Mumford) -> Mumford:
    """Cantor composition + reduction for W^2 = g_t(Y) (h = 0).
    Composition: d1 = gcd(a1,a2) = e1 a1 + e2 a2;
    d = gcd(d1, b1+b2) = c1 d1 + c2 (b1+b2); a = a1 a2 / d^2;
    b = (c1 e1 a1 b2 + c1 e2 a2 b1 + c2 (g_t + b1 b2)) / d  (mod a).
    Result invariant is asserted in Mumford.create."""
    if (P.ctx.t, P.ctx.N, P.ctx.guard) != (Q.ctx.t, Q.ctx.N, Q.ctx.guard):
        raise ConfigError("mumford_add across different contexts")
    ctx = P.ctx
    a1, b1 = list(P.a), list(P.b)
    a2, b2 = list(Q.a), list(Q.b)
    d1, e1, e2 = pp_gcd_ext(a1, a2, ctx, "Cantor gcd(a1,a2)")
    d, c1, c2 = pp_gcd_ext(d1, pp_add(b1, b2, ctx), ctx,
                           "Cantor gcd(d1,b1+b2)")
    a_comp = pp_div_exact(pp_mul(a1, a2, ctx), pp_mul(d, d, ctx), ctx,
                          "Cantor a1*a2/d^2")
    term1 = pp_mul(pp_mul(pp_mul(c1, e1, ctx), a1, ctx), b2, ctx)
    term2 = pp_mul(pp_mul(pp_mul(c1, e2, ctx), a2, ctx), b1, ctx)
    term3 = pp_mul(c2, pp_add(ctx.f_poly(), pp_mul(b1, b2, ctx), ctx), ctx)
    b_comp = pp_div_exact(pp_add(pp_add(term1, term2, ctx), term3, ctx),
                          d, ctx, "Cantor b numerator / d")
    if len(a_comp) > 1:
        b_comp = pp_mod(b_comp, a_comp, ctx, "Cantor b mod a")
    else:
        b_comp = []
    a_red, b_red = _cantor_reduce(ctx, a_comp, b_comp)
    return Mumford.create(ctx, a_red, b_red)


def mumford_neg(P: Mumford) -> Mumford:
    return Mumford.create(P.ctx, list(P.a), pp_neg(list(P.b), P.ctx))


def mumford_double(P: Mumford) -> Mumford:
    return mumford_add(P, P)


def representative_point(ctx: CurveContext, y: int,
                         sqrt_sign: int = 1) -> Tuple[Mumford, int]:
    """i(P_y) = [Y - y, W_y], W_y = sqrt(g_t(y)) in Z_2 mod 2^N.
    Requires g_t(y) == 1 (mod 8) (true for even y); branch recorded via
    sqrt_sign relative to the hensel_sqrt_unit branch (== 1 mod 4).
    Returns (Mumford, W_y residue)."""
    if sqrt_sign not in (1, -1):
        raise ConfigError(f"sqrt_sign must be +1 or -1, got {sqrt_sign}")
    gval = g_t_eval_int(ctx.t, y)
    if gval % 8 != 1:
        raise ConfigError(
            f"representative y={y}: g_t(y) mod 8 = {gval % 8} != 1; "
            f"no Z_2 point with this y at the pinned branch -- disk "
            f"representative is wrong for t={ctx.t}")
    W = hensel_sqrt_unit(gval % (1 << ctx.N), ctx.N)
    if sqrt_sign == -1:
        W = (-W) % (1 << ctx.N)
    assert (W * W - gval) % (1 << ctx.N) == 0
    P = Mumford.create(ctx,
                       [ctx.padic_int(-y), ctx.padic_int(1)],
                       [ctx.padic_residue(W)])
    return P, W


def d0_mumford(ctx: CurveContext, a_coeffs: Sequence[int] = (0, 1),
               b_coeffs: Sequence[int] = (1,)) -> Mumford:
    """D0 from explicit config coefficients (exact integers).  Default
    a = Y, b = 1 is i((0,0)) desk on W^2 = g_t(Y)."""
    return Mumford.create(
        ctx,
        [ctx.padic_int(c) for c in a_coeffs],
        [ctx.padic_int(c) for c in b_coeffs])


def pairing_mu(P: Mumford) -> List[int]:
    """Global representative row for mu(P) = (-1)^d a(theta) in
    K = Q[z]/(g_{2t}), power basis of z, from the padic lift of a.
    d even: rev(a)(z); d odd: -z * rev(a)(z) (differs from mu by the square
    z^d resp. z^(d+1)).  Coefficients of a may be non-integral (reduced
    data on this model at 2 need not be integral); denominators are
    cleared by multiplying the whole row by 2^s with s even, s >= -min val,
    i.e. by the square (2^(s/2))^2, which does not move the square class.
    Entries are signed lifts modulo 2^(N+s); the lift choice is part of
    the export and N -> N+10 stability is the empirical assert that lift
    ambiguity (multiples of 2^(N+s)) does not move the square class
    (plan SS2.2)."""
    ctx = P.ctx
    d = P.deg_a
    rev = list(reversed(P.a))
    if d % 2 == 0:
        row = rev[:]
    else:
        row = [pp_zero(ctx)] + [-c for c in rev]
    vals = [c.val for c in row if c.val is not None]
    min_val = min(vals) if vals else 0
    s_exp = 0 if min_val >= 0 else 2 * ((-min_val + 1) // 2)
    scale = ctx.padic_int(1 << s_exp)
    modulus = 1 << (ctx.N + s_exp)
    out = []
    for c in row:
        residue = (c * scale).to_residue(ctx.N + s_exp)
        if residue > modulus // 2:
            residue -= modulus
        out.append(residue)
    while len(out) > 1 and out[-1] == 0:
        out.pop()
    return out


# ---------------------------------------------------------------------------
# Trust-floor guard (halving_guard_repricing.md SS2/SS4 step 1) and
# halve_certified(): Stoll Prop. 5.1, c = 4, collapsed d = 1 system
# (stoll_51_transcription.md SS4/SS6).  See module header for the summary.
# ---------------------------------------------------------------------------

def assert_trustworthy(P: Mumford, context: str) -> Mumford:
    """Refuse a class whose coefficients are known to fewer than
    T = 2e + 10 trustworthy bits, BEFORE its pairing vector is consumed
    (calibration, tree Q and Q + D0, GP batch) or it is used as a half.  pairing_mu exports a lift modulo 2^(N+s) regardless of
    min_abs_prec; below T the digits above min_abs_prec are fabricated
    and the square class / pairing vector is untrustworthy.  The remedy
    is the repricing ladder (rerun the whole tree at higher N), never
    widening tolerance or pairing the class anyway."""
    T = P.ctx.trust_floor
    if P.min_abs_prec() < T:
        raise PrecisionExhaustedError(
            f"trust floor violated ({context}): min_abs_prec="
            f"{P.min_abs_prec()} < T=2e+10={T} (t={P.ctx.t}, "
            f"N={P.ctx.N}, loss_from_N={P.loss_from_N()}); refusing "
            f"before pairing consumption -- abort and rerun the whole "
            f"tree at higher N (repricing ladder N += 40, max 2 reruns), "
            f"do not widen tolerance and do not resume across N")
    return P


# --- per-node loss logging (t6_halving_exec.md SS4.1 step 1) ---------------
# Every tree node logs rep/depth/path/deg_a/min_abs_prec/loss_from_N at
# pairing, halve, and double-back, BEFORE the stage consumes/aborts on the
# class, and every FAIL raised at a node carries the same fields.  Without
# this, a trust-floor/guard abort cannot be attributed to a node or depth,
# so per-depth loss delta -- the quantity N must be repriced from -- is
# simply not in the record (the t6 N=100/140/180 ladder bought no curve).
# `path` is the coset choices descended to reach the node ("root",
# "root/0", "root/D0/0", ...); calibration uses path="calibration".
# Logging only: no tolerance, trust-floor, or acceptance change.

def _node_fields(rep, depth, path, P: Mumford) -> str:
    return (f"rep={rep} depth={depth} path={path} deg_a={P.deg_a} "
            f"min_abs_prec={P.min_abs_prec()} "
            f"loss_from_N={P.loss_from_N()}")


def _log_node(stage: str, rep, depth, path, P: Mumford,
              extra: str = "") -> None:
    print(f"NODE stage={stage} {_node_fields(rep, depth, path, P)}"
          + (f" {extra}" if extra else ""), flush=True)


def _fail_at_node(exc: HalvingError, stage: str, rep, depth, path,
                  P: Mumford) -> HalvingError:
    """Annotate exc's message in place with the node fields (preserving
    its type -- hence CLI exit code -- and any attached partial tree),
    unless a deeper annotation already carries them.  Caller re-raises."""
    msg = str(exc)
    if "rep=" not in msg or "loss_from_N=" not in msg:
        exc.args = (f"FAIL stage={stage} "
                    f"{_node_fields(rep, depth, path, P)} :: {msg}",)
    return exc


def _small_known(c: Padic, ctx: CurveContext) -> bool:
    """Zero at the precision that matters: valuation >= T, or zero to the
    precision actually known if that is lower (the caller separately
    enforces min_abs_prec >= T on classes; equation residuals are judged
    against T, not against N - guard)."""
    return c.is_small(min(ctx.trust_floor, c.abs_prec))


def _cert_small(c: Padic, ctx: CurveContext) -> bool:
    """Certificate residual predicate (halving_verify_fix_spec.md SS3):
    certified zero modulo 2^T AND known to abs_prec >= T.  Strictly
    stronger than _small_known, which accepts a residual known only to
    abs_prec << T (e.g. 6): a half-certificate residual must not be
    accepted on precision it does not have."""
    return c.abs_prec >= ctx.trust_floor and c.is_small(ctx.trust_floor)


def _check_cert_residual(name: str, poly, ctx: CurveContext,
                         expected_len: int = 0) -> Tuple[int, int]:
    """Assert every coefficient of a certificate residual polynomial is
    _cert_small; return (residual_min_val, residual_min_abs_prec), where
    a zero-at-precision coefficient contributes its abs_prec as its
    certified valuation bound.  The residual is padded to expected_len
    with Padic.zero(cap, zero_thresh): pp_trim dropped trailing
    coefficients only when certified zero at zero_thresh scale, so the
    padding is honest only under the precondition zero_thresh >= T,
    which is enforced here (all priced runs have N - guard >> T; the
    check makes it explicit and fail-closed)."""
    T = ctx.trust_floor
    if ctx.zero_thresh < T:
        raise PrecisionExhaustedError(
            f"half cert residual {name}: zero_thresh={ctx.zero_thresh} "
            f"< trust floor T={T}; trimmed residual coefficients are "
            f"certified zero only at zero_thresh scale, so certificate "
            f"verification at mod 2^T would pad with uncertified zeros "
            f"-- raise N / lower guard")
    coeffs = list(poly)
    if len(coeffs) < expected_len:
        coeffs += [Padic.zero(ctx.cap, ctx.zero_thresh)] * \
            (expected_len - len(coeffs))
    if not coeffs:
        coeffs = [Padic.zero(ctx.cap, ctx.zero_thresh)]
    bad = [c for c in coeffs if not _cert_small(c, ctx)]
    if bad:
        raise HalvingVerificationError(
            f"half cert residual {name} not certified zero mod 2^T "
            f"with abs_prec >= T={T}: vals={[c.val for c in coeffs]}, "
            f"abs_precs={[c.abs_prec for c in coeffs]}; refusing the "
            f"half -- precision exhaustion or a wrong/sign-flipped "
            f"witness, never widen tolerance")
    return (min(c.val if c.val is not None else c.abs_prec
                for c in coeffs),
            min(c.abs_prec for c in coeffs))


def _solve_linear_padic(A, rhs, ctx: CurveContext, context: str):
    """Solve A x = rhs over Q_2 (Padic Gauss-Jordan, pivot = smallest
    valuation in column).  Returns (solution, null_dim), or (None, info)
    if inconsistent at trust-floor precision: a residual row with all
    coefficients small-known but rhs not small-known.  Free variables are
    set to 0 in the particular solution; null_dim is reported so callers
    can see non-uniqueness instead of having it hidden."""
    m = len(A)
    n = len(A[0]) if m else 0
    if len(rhs) != m or any(len(row) != n for row in A):
        raise HalvingError(f"_solve_linear_padic ({context}): bad shape")
    M = [list(A[i]) + [rhs[i]] for i in range(m)]
    piv_cols: List[int] = []
    row = 0
    for col in range(n):
        cand = [r for r in range(row, m) if M[r][col].val is not None]
        if not cand:
            continue
        piv = min(cand, key=lambda r: (M[r][col].val, -M[r][col].abs_prec))
        M[row], M[piv] = M[piv], M[row]
        pv = M[row][col]
        M[row] = [x / pv for x in M[row]]
        for r in range(m):
            if r != row and M[r][col].val is not None:
                factor = M[r][col]
                M[r] = [x - factor * y for x, y in zip(M[r], M[row])]
        piv_cols.append(col)
        row += 1
        if row == m:
            break
    for r in range(m):
        if all(_small_known(M[r][c], ctx) for c in range(n)) \
                and not _small_known(M[r][n], ctx):
            return None, (f"inconsistent row {r}: residual rhs val="
                          f"{M[r][n].val} abs_prec={M[r][n].abs_prec} "
                          f"(T={ctx.trust_floor})")
    sol = [pp_zero(ctx)] * n
    for i, col in enumerate(piv_cols):
        sol[col] = M[i][n]
    return sol, n - len(piv_cols)


# --- K_2 in the z-basis: K_2 = Q_2[z]/(h), h monic, theta = 1/z -----------
# Valuation: v_K(sum c_i z^i) = min_i (e*v2(c_i) + 2i), no ties for
# 0 <= i < e (e odd), so the minimum is the exact valuation and the
# leading digit is in the residue field F_2 (hence 1 when nonzero).
# The z-basis is used for the square root because h is monic (reduction
# never divides by 4, unlike the Y-basis modulus g_t); s is converted to
# the Y-basis representative only once, for the (5.1) system.

def _h_poly(ctx: CurveContext) -> List[Padic]:
    """h(z) = z^e + 4z^(e-1) + ... + 4z + 4, low-to-high."""
    return [ctx.padic_int(4)] * ctx.e + [ctx.padic_int(1)]


def _kz_mul(a, b, ctx: CurveContext):
    return pp_mod(pp_mul(a, b, ctx), _h_poly(ctx), ctx, "K2 z-basis mul")


def _kz_val(a, ctx: CurveContext) -> Optional[int]:
    vals = [ctx.e * c.val + 2 * i for i, c in enumerate(a)
            if c.val is not None]
    return min(vals) if vals else None


def _kz_monomial(m: int, ctx: CurveContext):
    """2^p z^q with e*p + 2q = m, 0 <= q < e: an element of K_2 of
    valuation exactly m and leading digit 1."""
    e = ctx.e
    for q in range(e):
        if (m - 2 * q) % e == 0:
            p = (m - 2 * q) // e
            coeff = (ctx.padic_int(1 << p) if p >= 0
                     else ctx.padic_int(1) / ctx.padic_int(1 << (-p)))
            return [pp_zero(ctx)] * q + [coeff]
    raise HalvingError(f"_kz_monomial: no monomial of valuation {m}")


def _kz_inv(a, ctx: CurveContext):
    """Inverse in K_2 by Padic linear solve (multiplication-by-a matrix
    in the z-basis).  pp_gcd_ext(a, h) is ill-conditioned here: Euclid
    degree decisions at zero_thresh misread remainders whose leading
    coefficients are small but nonzero, and it returned a degree-7
    'gcd' for the C7 calibration s during development."""
    # Uncertain trailing zero kept by pp_trim (audit SS5.1): cap all
    # coefficients at its abs_prec (refuse below T) so the inverse's
    # tracked precision cannot exceed the input certificate.
    a, _cap_a = _pp_strip_uncertain_trailing(a, ctx, "K2 inverse input")
    e = ctx.e
    cols = []
    for j in range(e):
        basis = [pp_zero(ctx)] * j + [ctx.padic_int(1)]
        prod = _kz_mul(a, basis, ctx)
        cols.append(prod + [pp_zero(ctx)] * (e - len(prod)))
    A = [[cols[j][i] for j in range(e)] for i in range(e)]
    rhs = [ctx.padic_int(1)] + [pp_zero(ctx)] * (e - 1)
    sol, info = _solve_linear_padic(A, rhs, ctx, "K2 inverse")
    if sol is None:
        raise PrecisionExhaustedError(
            f"K2 inverse linear solve failed ({info}); raise N")
    return pp_trim(sol, ctx)


def _sqrt_in_K2(alpha, ctx: CurveContext):
    """sqrt(alpha) in K_2 (z-basis), or refuse if alpha is not a square.

    Digit steps below the Hensel threshold: with s of valuation k and
    err = alpha - s^2 of valuation v < 2e + 2k, a square alpha forces v
    even (odd v = not divisible, refuse), and adding the monomial of
    valuation v/2 (leading digit 1, the only nonzero residue digit)
    raises v, since delta^2 dominates the cross term 2s*delta
    (valuation e + k + v/2 > v).  Above threshold, Newton steps
    s -= err/(2s) converge quadratically.  Iteration continues until
    s^2 matches alpha to alpha's own known precision
    (v >= e*(min_abs_prec(alpha) + 2) + 2k): stopping at the trust
    floor alone would leave s's tracked abs_prec overstating its true
    coefficient accuracy, which the (5.1) solve then amplifies."""
    # Uncertain trailing zero kept by pp_trim (audit SS5.1): cap all
    # alpha coefficients at its abs_prec (refuse below T) so alpha_abs
    # and s's tracked precision reflect the certificate actually held.
    alpha, _cap_alpha = _pp_strip_uncertain_trailing(
        alpha, ctx, "sqrt in K2 alpha")
    e = ctx.e
    V = _kz_val(alpha, ctx)
    if V is None:
        raise HalvingError(
            "sqrt in K2: alpha is zero at working precision; a divisible "
            "class has alpha != 0 -- precision exhausted or wrong node")
    if V % 2 != 0:
        raise HalvingVerificationError(
            f"sqrt in K2: alpha has odd K2-valuation {V}, so alpha is "
            f"not a square in K2 and the class is not divisible by 2 "
            f"(pairing vector should be nonzero); refusing to halve")
    k = V // 2
    alpha_abs = min(c.abs_prec for c in alpha)
    target_v = e * (alpha_abs + 2) + 2 * k
    s = _kz_monomial(k, ctx)
    for _ in range(4 * e + 64):
        err = pp_sub(alpha, _kz_mul(s, s, ctx), ctx)
        v = _kz_val(err, ctx)
        if v is None or v >= target_v:
            return s
        if v < 2 * e + 2 * k:
            if v % 2 != 0:
                raise HalvingVerificationError(
                    f"sqrt in K2: error valuation {v} is odd below the "
                    f"Hensel threshold {2 * e + 2 * k}, so alpha is not "
                    f"a square in K2 and the class is not divisible by "
                    f"2; refusing to halve")
            s = pp_add(s, _kz_monomial(v // 2, ctx), ctx)
        else:
            delta = _kz_mul(err, _kz_inv(pp_scale(s, ctx.padic_int(2),
                                                  ctx), ctx), ctx)
            s = pp_add(s, delta, ctx)
            if all(c.val is None for c in delta):
                return s
    raise PrecisionExhaustedError(
        "sqrt in K2 did not converge within iteration cap; raise N "
        "and rerun (do not accept a truncated s)")


def _alpha_z(a_poly, ctx: CurveContext):
    """alpha = (-4)^(deg a) a(theta) in the z-basis, theta = 1/z:
    a(theta) = z^(-deg a) rev(a)(z), so with eta = -4/z =
    z^(e-1) + 4z^(e-2) + ... + 4 (exact integral polynomial),
    alpha = rev(a)(z) * eta^(deg a).  This is Stoll's s^2 target with
    the true c = 4; using c = 1 would drop the eta factor's 4s and
    rescale s/u/v by 2^(-deg a) (transcription SS3.2)."""
    d = len(a_poly) - 1
    out = list(reversed(a_poly))
    eta = [ctx.padic_int(4)] * (ctx.e - 1) + [ctx.padic_int(1)]
    for _ in range(d):
        out = _kz_mul(out, eta, ctx)
    return out


def _convert_z_to_Y(s_z, ctx: CurveContext):
    """K_2 element from z-basis to the Y-basis representative mod g_t:
    z = 1/Y = -4(1 + Y + ... + Y^(e-1)) mod g_t (exact)."""
    zY = [ctx.padic_int(-4)] * ctx.e
    out: List[Padic] = []
    power = [ctx.padic_int(1)]
    for c in s_z:
        out = pp_add(out, pp_scale(power, c, ctx), ctx)
        power = pp_mod(pp_mul(power, zY, ctx), ctx.f_poly(), ctx,
                       "z-to-Y power")
    return pp_trim(out, ctx)


# --- squarefree pre-reduction (transcription SS2/SS6 step 1) ---------------

def _pp_derivative(a, ctx: CurveContext):
    return pp_trim([c * ctx.padic_int(i) for i, c in enumerate(a)][1:],
                   ctx)


def _pp_monic(a, ctx: CurveContext):
    # Uncertain trailing zero kept by pp_trim (audit SS5.1): stripped
    # only at trust-floor certification with coefficients capped at
    # its abs_prec; below T (or stripped to zero) refuse rather than
    # normalising a fabricated exact-zero truncation.
    a, cap_a = _pp_strip_uncertain_trailing(a, ctx, "_pp_monic")
    if not a:
        if cap_a is not None:
            raise PrecisionExhaustedError(
                f"_pp_monic: leading coefficient is zero at precision "
                f"(abs_prec={cap_a}, stripped to zero polynomial); "
                f"degree uncertain -- raise N / guard")
        raise HalvingError("_pp_monic: zero polynomial")
    inv_lc = ctx.padic_int(1) / a[-1]
    out = pp_scale(a, inv_lc, ctx)
    # Scaled lc is exactly 1 (same lc cancels, audit SS5.4); but for a
    # constant stripped at cap_a that would erase the cap from the
    # only coefficient, so keep its precision at the strip cap there.
    if cap_a is not None and len(out) == 1:
        out[-1] = Padic._make(0, 1, cap_a - a[-1].val, ctx.cap)
    else:
        out[-1] = ctx.padic_int(1)
    return out


def _squarefree_decomp(a, ctx: CurveContext):
    """a = a_sq^2 * a_sf over Q_2 (a monic), classic characteristic-0
    squarefree factorisation via gcd(a, a').  Mandatory before Prop.
    5.1: e.g. 2*D0 has a = Y^2, a_sq = Y, a_sf = 1.  Repeated-factor
    detection is precision-sensitive (roots closer than 2^-zero_thresh
    are indistinguishable from a repeated root); reconstruction is
    asserted with the certificate residual predicate (_cert_small:
    zero mod 2^T with abs_prec >= T), because with no Cantor double in
    acceptance this residual is load-bearing -- the old comment that a
    final doubling verification catches a wrong decomposition is no
    longer true.  It is never exported as data on its own."""
    a, cap_a = _pp_strip_uncertain_trailing(a, ctx, "squarefree a")
    if len(a) <= 1:
        if cap_a is not None:
            capped_one = [Padic._make(0, 1, cap_a, ctx.cap)]
            return capped_one, list(capped_one)
        return [ctx.padic_int(1)], [ctx.padic_int(1)]
    a0, _, _ = pp_gcd_ext(a, _pp_derivative(a, ctx), ctx,
                          "squarefree gcd(a,a')")
    if len(a0) <= 1:
        return [ctx.padic_int(1)], a
    b1 = pp_div_exact(a, a0, ctx, "squarefree a/gcd")
    c1 = pp_div_exact(_pp_derivative(a, ctx), a0, ctx, "squarefree a'/gcd")
    d1 = pp_sub(c1, _pp_derivative(b1, ctx), ctx)
    factors = []  # (multiplicity, monic factor)
    mult = 1
    while True:
        # Degree decision on b1: uncertain trailing zero kept by
        # pp_trim stripped only at trust-floor certification with
        # coefficients capped (audit SS5.1); below T refuse.
        b1, _cap_b1 = _pp_strip_uncertain_trailing(
            b1, ctx, "squarefree b")
        if len(b1) <= 1:
            break
        if mult > len(a):
            raise HalvingError("squarefree factorisation did not terminate")
        ai, _, _ = pp_gcd_ext(b1, d1, ctx, "squarefree gcd(b,d)")
        factors.append((mult, _pp_monic(ai, ctx)))
        b_next = pp_div_exact(b1, ai, ctx, "squarefree b/a_i")
        c_next = pp_div_exact(d1, ai, ctx, "squarefree d/a_i")
        d1 = pp_sub(c_next, _pp_derivative(b_next, ctx), ctx)
        b1 = b_next
        mult += 1
    a_sq = [ctx.padic_int(1)]
    a_sf = [ctx.padic_int(1)]
    for mult, factor in factors:
        for _ in range(mult // 2):
            a_sq = pp_mul(a_sq, factor, ctx)
        if mult % 2:
            a_sf = pp_mul(a_sf, factor, ctx)
    a_sq = _pp_monic(a_sq, ctx)
    a_sf = _pp_monic(a_sf, ctx)
    recon = pp_sub(pp_mul(pp_mul(a_sq, a_sq, ctx), a_sf, ctx), a, ctx)
    try:
        _check_cert_residual("squarefree-reconstruction", recon, ctx,
                             expected_len=len(a))
    except HalvingVerificationError as exc:
        raise PrecisionExhaustedError(
            f"squarefree decomposition does not reconstruct a at "
            f"certificate precision (residual vals="
            f"{[c.val for c in recon]}, abs_precs="
            f"{[c.abs_prec for c in recon]}); repeated-root detection "
            f"is precision-limited here -- rerun at higher N ({exc})")
    return a_sq, a_sf


# --- CRT for r (transcription SS2/SS4) --------------------------------------

def _solve_congruence(coeff, rhs, modulus, ctx: CurveContext,
                      context: str):
    """Solve coeff * x == rhs (mod modulus) over Q_2[Y].  Returns
    (x0, modulus_reduced) with x == x0 (mod modulus_reduced) the full
    solution set; modulus_reduced = modulus / gcd(coeff, modulus).
    Unsolvable at trust-floor precision is a refusal, not a guess."""
    # Degree decision on modulus: uncertain trailing zero kept by
    # pp_trim stripped only at trust-floor certification with
    # coefficients capped (audit SS5.1); below T refuse.  A modulus
    # stripped to zero is not the trivial congruence.
    modulus, cap_mod = _pp_strip_uncertain_trailing(
        modulus, ctx, context + " modulus")
    if not modulus:
        raise PrecisionExhaustedError(
            f"_solve_congruence: modulus leading coefficient is zero "
            f"at precision (abs_prec={cap_mod}, stripped to zero "
            f"polynomial; {context}); degree uncertain -- raise N")
    if len(modulus) <= 1:
        if cap_mod is not None:
            return [], [Padic._make(0, 1, cap_mod - modulus[-1].val,
                                    ctx.cap)]
        return [], [ctx.padic_int(1)]
    g, _, _ = pp_gcd_ext(coeff, modulus, ctx, context + " gcd")
    rem = pp_mod(rhs, g, ctx, context + " rhs mod gcd") if len(g) > 1 \
        else []
    if any(not _small_known(c, ctx) for c in rem):
        raise HalvingVerificationError(
            f"congruence unsolvable ({context}): gcd degree "
            f"{len(g) - 1} does not divide rhs at trust-floor precision "
            f"(remainder vals={[c.val for c in rem]})")
    coeff_red = pp_div_exact(coeff, g, ctx, context + " coeff/gcd") \
        if coeff else []
    mod_red = pp_div_exact(modulus, g, ctx, context + " modulus/gcd")
    rhs_red = pp_div_exact(rhs, g, ctx, context + " rhs/gcd") if rhs else []
    if len(mod_red) <= 1:
        if mod_red and mod_red[-1].val is not None:
            # Keep the reduced modulus coefficient at its tracked
            # precision instead of exact 1 (degree-drop cap, SS5.1).
            return [], [Padic._make(
                0, 1, mod_red[-1].abs_prec - mod_red[-1].val, ctx.cap)]
        return [], [ctx.padic_int(1)]
    _, inv, _ = pp_gcd_ext(coeff_red, mod_red, ctx, context + " inverse")
    x0 = pp_mod(pp_mul(inv, rhs_red, ctx), mod_red, ctx, context + " x0")
    return x0, mod_red


def _crt_r(u1, v1, w1, d_a, d_f, ctx: CurveContext):
    """r with r*u1 == -v1 (mod w1*d_a) and r == 0 (mod d_f), collapsed
    d = 1 (general form: r*u1 == -v1*d (mod w1*d_a)).  Returns
    (r, modulus_degree): r is determined modulo lcm(w1*d_a reduced,
    d_f reduced); if that degree is below deg w the representative is
    still returned and the mandatory certificate verification decides
    (the r congruences are Prop. 5.1 hypotheses, rechecked as residuals
    R4/R8/R9) -- ambiguity is never resolved by guessing."""
    m1 = pp_mul(w1, d_a, ctx)
    r0, m1_red = _solve_congruence(u1, pp_neg(v1, ctx), m1, ctx,
                                   "CRT r*u1=-v1 mod w1*d_a")
    # r = r0 + m1_red * t, need r == 0 (mod d_f).
    t0, df_red = _solve_congruence(m1_red, pp_neg(r0, ctx), d_f, ctx,
                                   "CRT r=0 mod d_f")
    r = pp_add(r0, pp_mul(m1_red, t0, ctx), ctx)
    modulus_deg = (len(m1_red) - 1) + (len(df_red) - 1)
    return pp_trim(r, ctx), modulus_deg


# --- half certificate (halving_verify_fix_spec.md SS2-SS3) -------------------
# Acceptance of a half is verification of the Stoll Prop. 5.1 hypotheses
# from a certificate (u, v, w, r, s) plus quotient/Bezout witnesses, by
# polynomial multiplication only: no mumford_add(Q, Q), no gcd, no Cantor
# reduction, no division by a non-monic leading coefficient in the
# verifier.  Witnesses are computed once in construction with pp_div_exact
# (monic divisors a_sf, w, w1*d_a, ...; k_s/k_ws divide by g_t, leading
# coefficient 4 -- that bounded loss is measured in the self-tests and
# logged as witness_min_abs_prec for N pricing as L_cert; the residuals
# fail closed if it ever eats the trust margin).
#
# Deviation from the spec SS4.3 letter, forced by its SS6: identity and
# squarefree-only halves return a HalfCert too, not None.  halve(2*P_4)
# is squarefree-only, and the synthetic wrong-half tree test (SS6
# preamble) plus the tree-level re-verification (SS4.4) and the
# method/residual threading into NodeRecord/export (SS4.5-SS4.6) all need
# a certificate object for exactly those halves; a None cert would leave
# the wrong half uncaught and the export method unrecorded.  The methods
# are "identity" / "squarefree-only" / "stoll51-cert-v1"; the verifier
# patch (spec SS5, not in this file's scope) must accept all three
# no-double methods, not only stoll51-cert-v1.
#
# Trusted construction invariants (not re-derivable from the certificate,
# stated so nobody over-claims): minimality of deg_w (the loop tries
# deg_w = 0..g in order; the cert records deg_w and how many smaller
# degrees were rejected), d_f = gcd(d_1, g_t) = 1 (deg d_1 <= g < e and
# g_t irreducible over Q_2; the verifier asserts deg d_1 < e and computes
# no gcd with g_t), and -- when the squarefree wrapper is nontrivial --
# Q = Q_sq + Q_sf (the cert records the constructed Q in q_a/q_b and the
# verifier checks the presented Q against it, plus reconstruction and
# b-congruence residuals; re-deriving the Cantor sum would reintroduce
# exactly the amplifier this certificate removes).  Everything else,
# including d_1 = gcd(u, w) and d_a = gcd(d_1, a_sf), is certified by
# Bezout witnesses (R6/R7), so the verifier needs no gcd either.
#
# Finite-precision honesty: this is trust-floor acceptance at the same
# epistemic level as the old double check (exact-arithmetic equivalence
# via Prop. 5.1, strictly stronger residual discipline, amplifier
# removed); it does not prove 2Q = P over Q_2 from approximate data, and
# export wording must not claim it does.

CERT_METHOD_STOLL51 = "stoll51-cert-v1"
CERT_METHOD_SQUAREFREE = "squarefree-only"
CERT_METHOD_IDENTITY = "identity"


@dataclass(frozen=True)
class HalfCert:
    """Certificate that Q is a half of P (see block comment above).
    Polynomials are low-to-high Padic tuples; r is pre-reduction mod w,
    r_red is Q_sf.b.  residual_min_val / residual_min_abs_prec /
    witness_min_abs_prec are filled by verify_half_cert."""
    method: str
    deg_w: int
    smaller_deg_rejected: int = 0
    u: Tuple[Padic, ...] = ()
    v: Tuple[Padic, ...] = ()
    w: Tuple[Padic, ...] = ()
    r: Tuple[Padic, ...] = ()
    s: Tuple[Padic, ...] = ()
    d1: Tuple[Padic, ...] = ()
    d_a: Tuple[Padic, ...] = ()
    w1: Tuple[Padic, ...] = ()
    u1: Tuple[Padic, ...] = ()
    v1: Tuple[Padic, ...] = ()
    r_red: Tuple[Padic, ...] = ()
    # quotient witnesses (verifier multiplies, never divides)
    k_s: Tuple[Padic, ...] = ()    # s^2 - (-4)^da a_sf = g_t * k_s
    k_ws: Tuple[Padic, ...] = ()   # w*s - v = g_t * k_ws
    k_a: Tuple[Padic, ...] = ()    # v - u*sf_b = a_sf * k_a
    k_w: Tuple[Padic, ...] = ()    # v + u*r = w * k_w
    k_r: Tuple[Padic, ...] = ()    # r*u1 + v1 = w1*d_a * k_r
    k_P: Tuple[Padic, ...] = ()    # g_t - sf_b^2 = a_sf * k_P
    k_Q: Tuple[Padic, ...] = ()    # g_t - r_red^2 = w * k_Q
    t_q: Tuple[Padic, ...] = ()    # r - r_red = w * t_q
    bez_d1: Tuple[Tuple[Padic, ...], Tuple[Padic, ...]] = ((), ())
    bez_da: Tuple[Tuple[Padic, ...], Tuple[Padic, ...]] = ((), ())
    fac_a: Tuple[Padic, ...] = ()  # a_sf = d_a * fac_a
    # squarefree wrapper + recorded input/output (tree re-verification
    # catches a half_fn returning a mismatched half for this cert)
    a_sq: Tuple[Padic, ...] = ()
    a_sf: Tuple[Padic, ...] = ()
    sf_b: Tuple[Padic, ...] = ()   # P_sf.b (b reduced mod a_sf)
    sq_b: Tuple[Padic, ...] = ()   # Q_sq.b (b reduced mod a_sq)
    p_a: Tuple[Padic, ...] = ()
    p_b: Tuple[Padic, ...] = ()
    q_a: Tuple[Padic, ...] = ()
    q_b: Tuple[Padic, ...] = ()
    k_b_sq: Tuple[Padic, ...] = ()  # p_b - sq_b = a_sq * k_b_sq
    k_b_sf: Tuple[Padic, ...] = ()  # p_b - sf_b = a_sf * k_b_sf
    k_P_full: Tuple[Padic, ...] = ()  # g_t - p_b^2 = p_a * k_P_full
    k_Q_full: Tuple[Padic, ...] = ()  # g_t - q_b^2 = q_a * k_Q_full
    residual_min_val: Optional[int] = None
    residual_min_abs_prec: Optional[int] = None
    witness_min_abs_prec: Optional[int] = None


def _poly_deg(poly) -> int:
    return len(poly) - 1 if poly else -1


def _poly_min_abs_prec(poly) -> Optional[int]:
    return min((c.abs_prec for c in poly), default=None)


def verify_half_cert(P: Mumford, Q: Mumford, cert: HalfCert) -> HalfCert:
    """Recheck a half certificate by multiplication only (spec SS3,
    residuals R0-R9 for the Stoll case).  Returns the cert with residual
    fields filled; raises HalvingVerificationError on any failed
    residual/shape check and PrecisionExhaustedError on trust-floor /
    zero_thresh precondition failure.  No gcd, no Cantor, no division."""
    ctx = P.ctx
    T = ctx.trust_floor
    if Q.ctx != ctx:
        raise HalvingVerificationError(
            "half cert: P and Q in different contexts")
    if cert.method not in (CERT_METHOD_STOLL51, CERT_METHOD_SQUAREFREE,
                           CERT_METHOD_IDENTITY):
        raise HalvingVerificationError(
            f"half cert: unknown method {cert.method!r}")
    if ctx.zero_thresh < T:
        raise PrecisionExhaustedError(
            f"half cert: zero_thresh={ctx.zero_thresh} < trust floor "
            f"T={T}; certificate residuals cannot be padded honestly "
            f"-- raise N / lower guard")
    assert_trustworthy(P, "half cert input")
    assert_trustworthy(Q, "half cert half")
    if not cert.p_a or not cert.q_a or not cert.a_sq or not cert.a_sf:
        raise HalvingVerificationError(
            "half cert: missing recorded input/output or squarefree "
            "wrapper polynomials")
    mins: List[Tuple[int, int]] = []

    def res(name, poly, expected_len=0):
        mins.append(_check_cert_residual(name, poly, ctx, expected_len))

    def diff(name, lhs, rhs):
        res(name, pp_sub(list(lhs), list(rhs), ctx),
            max(len(lhs), len(rhs)))

    def approx(name, xs, ys):
        n = max(len(xs), len(ys))
        pad = Padic.zero(ctx.cap, ctx.zero_thresh)
        res(name, [(xs[i] if i < len(xs) else pad)
                   - (ys[i] if i < len(ys) else pad) for i in range(n)], n)

    def check_monic(name, poly):
        if not poly:
            raise HalvingVerificationError(f"half cert R0: {name} empty")
        lc = poly[-1]
        if lc.val != 0 or lc.abs_prec < T or \
                not lc.approx_eq(ctx.padic_int(1), T):
            raise HalvingVerificationError(
                f"half cert R0: {name} not monic mod 2^T (lc val="
                f"{lc.val}, abs_prec={lc.abs_prec}, T={T})")

    # Recorded input/output: a cert presented against a different P, or
    # with Q replaced (e.g. Q + D0), fails here even before R1-R9.
    approx("recorded-input-a", cert.p_a, P.a)
    approx("recorded-input-b", cert.p_b, P.b)
    approx("recorded-half-a", cert.q_a, Q.a)
    approx("recorded-half-b", cert.q_b, Q.b)
    # Squarefree wrapper: a = a_sq^2 * a_sf, b congruences mod each leg.
    diff("squarefree-reconstruction",
         pp_mul(pp_mul(list(cert.a_sq), list(cert.a_sq), ctx),
                list(cert.a_sf), ctx), P.a)
    diff("b-congr-a_sq", P.b,
         pp_add(list(cert.sq_b),
                pp_mul(list(cert.a_sq), list(cert.k_b_sq), ctx), ctx))
    diff("b-congr-a_sf", P.b,
         pp_add(list(cert.sf_b),
                pp_mul(list(cert.a_sf), list(cert.k_b_sf), ctx), ctx))
    # Mumford invariants of the presented classes, as residuals.
    f = ctx.f_poly()
    diff("invariant-P", pp_sub(f, pp_mul(list(P.b), list(P.b), ctx), ctx),
         pp_mul(list(P.a), list(cert.k_P_full), ctx))
    diff("invariant-Q", pp_sub(f, pp_mul(list(Q.b), list(Q.b), ctx), ctx),
         pp_mul(list(Q.a), list(cert.k_Q_full), ctx))

    if cert.method == CERT_METHOD_IDENTITY:
        if P.deg_a != 0 or Q.deg_a != 0 or cert.deg_w != 0:
            raise HalvingVerificationError(
                f"half cert R0: identity cert for deg_a(P)={P.deg_a}, "
                f"deg_a(Q)={Q.deg_a}, deg_w={cert.deg_w}")
    elif cert.method == CERT_METHOD_SQUAREFREE:
        if len(cert.a_sf) > 1:
            raise HalvingVerificationError(
                "half cert R0: squarefree-only cert with nontrivial a_sf")
        approx("a_sf-is-one", cert.a_sf, (ctx.padic_int(1),))
        approx("half-a-vs-a_sq", Q.a, cert.a_sq)
        if cert.deg_w != Q.deg_a:
            raise HalvingVerificationError(
                f"half cert R0: deg_w={cert.deg_w} != deg_a(Q)={Q.deg_a}")
    else:
        da = _poly_deg(cert.a_sf)
        if da <= 0:
            raise HalvingVerificationError(
                "half cert R0: stoll51 cert with trivial a_sf")
        # R0 shape/trust.
        if cert.deg_w < 0 or cert.deg_w > ctx.genus:
            raise HalvingVerificationError(
                f"half cert R0: deg_w={cert.deg_w} outside 0..g="
                f"{ctx.genus}")
        if _poly_deg(cert.w) != cert.deg_w:
            raise HalvingVerificationError(
                f"half cert R0: deg w={_poly_deg(cert.w)} != deg_w="
                f"{cert.deg_w}")
        if not (0 <= cert.smaller_deg_rejected <= cert.deg_w):
            raise HalvingVerificationError(
                f"half cert R0: smaller_deg_rejected="
                f"{cert.smaller_deg_rejected} inconsistent with deg_w="
                f"{cert.deg_w} (minimality is a trusted loop-order "
                f"invariant; the recorded count must at least cohere)")
        check_monic("w", cert.w)
        check_monic("d1", cert.d1)
        check_monic("d_a", cert.d_a)
        if cert.u and 2 * _poly_deg(cert.u) >= da:
            raise HalvingVerificationError(
                f"half cert R0: deg u={_poly_deg(cert.u)} violates "
                f"(5.2) 2*deg u < da={da}")
        if _poly_deg(cert.v) > ctx.genus + da // 2:
            raise HalvingVerificationError(
                f"half cert R0: deg v={_poly_deg(cert.v)} violates "
                f"(5.2) deg v <= g + da//2={ctx.genus + da // 2}")
        if _poly_deg(cert.s) >= ctx.e:
            raise HalvingVerificationError(
                f"half cert R0: deg s={_poly_deg(cert.s)} >= e={ctx.e}")
        if _poly_deg(cert.d1) >= ctx.e:
            raise HalvingVerificationError(
                f"half cert R0: deg d1={_poly_deg(cert.d1)} >= e="
                f"{ctx.e}; d_f=1 degree argument unavailable")
        if cert.sf_b and _poly_deg(cert.sf_b) >= da:
            raise HalvingVerificationError(
                "half cert R0: deg sf_b >= deg a_sf")
        if cert.deg_w == 0:
            if cert.r_red:
                raise HalvingVerificationError(
                    "half cert R0: deg_w=0 but r_red nonempty")
        elif _poly_deg(cert.r_red) >= cert.deg_w:
            raise HalvingVerificationError(
                "half cert R0: deg r_red >= deg_w")
        if len(cert.a_sq) <= 1:
            # No wrapper sum: Q itself is [w, r_red].
            approx("half-a-vs-w", Q.a, cert.w)
            approx("half-b-vs-r_red", Q.b, cert.r_red)
        scalar = ctx.padic_int((-STOLL_C) ** da)
        # R1/R2: s and the (5.1a) congruence, mod g_t via witnesses.
        diff("R1-s2", pp_sub(pp_mul(list(cert.s), list(cert.s), ctx),
                             pp_scale(list(cert.a_sf), scalar, ctx), ctx),
             pp_mul(f, list(cert.k_s), ctx))
        diff("R2-ws-v", pp_sub(pp_mul(list(cert.w), list(cert.s), ctx),
                               list(cert.v), ctx),
             pp_mul(f, list(cert.k_ws), ctx))
        # R3: (5.1b) v == u*b (mod a_sf), b = sf_b.
        diff("R3-v-ub", pp_sub(list(cert.v),
                               pp_mul(list(cert.u), list(cert.sf_b), ctx),
                               ctx),
             pp_mul(list(cert.a_sf), list(cert.k_a), ctx))
        # R4: v + u*r == 0 (mod w); implied by R7+R8, kept as the -Q
        # sign tripwire (one multiply).
        diff("R4-v-ur", pp_add(list(cert.v),
                               pp_mul(list(cert.u), list(cert.r), ctx),
                               ctx),
             pp_mul(list(cert.w), list(cert.k_w), ctx))
        # R5: (5.3) u^2 g_t - v^2 + (-4)^da a_sf w^2 == 0; sign/c=4
        # tripwire (a c=1 witness fails R1, and this residual is the
        # equation the construction's cheap _small_known filter saw --
        # acceptance here is the stronger _cert_small).
        r5 = pp_add(pp_sub(pp_mul(pp_mul(list(cert.u), list(cert.u), ctx),
                                  f, ctx),
                           pp_mul(list(cert.v), list(cert.v), ctx), ctx),
                    pp_scale(pp_mul(list(cert.a_sf),
                                    pp_mul(list(cert.w), list(cert.w), ctx),
                                    ctx), scalar, ctx), ctx)
        res("R5-5.3", r5, len(r5))
        # R6 factorisations (u empty => u1 empty, d1 = monic w).
        diff("R6-w", cert.w, pp_mul(list(cert.d1), list(cert.w1), ctx))
        diff("R6-u", cert.u, pp_mul(list(cert.d1), list(cert.u1), ctx))
        diff("R6-v", cert.v, pp_mul(list(cert.d1), list(cert.v1), ctx))
        diff("R6-a_sf", cert.a_sf,
             pp_mul(list(cert.d_a), list(cert.fac_a), ctx))
        # R7 Bezout: with R6, certifies d1 = gcd(u, w), d_a = gcd(d1,
        # a_sf) up to units (monic normalisation asserted in R0).
        alpha, beta = cert.bez_d1
        gamma, delta = cert.bez_da
        diff("R7-bez-d1",
             pp_add(pp_mul(list(alpha), list(cert.u), ctx),
                    pp_mul(list(beta), list(cert.w), ctx), ctx), cert.d1)
        diff("R7-bez-da",
             pp_add(pp_mul(list(gamma), list(cert.d1), ctx),
                    pp_mul(list(delta), list(cert.a_sf), ctx), ctx),
             cert.d_a)
        # R8: the r congruence r*u1 == -v1 (mod w1*d_a).
        diff("R8-r-congr",
             pp_add(pp_mul(list(cert.r), list(cert.u1), ctx),
                    list(cert.v1), ctx),
             pp_mul(pp_mul(list(cert.w1), list(cert.d_a), ctx),
                    list(cert.k_r), ctx))
        # R9 invariants of P_sf / Q_sf and r reduction.
        diff("R9-invariant-Psf",
             pp_sub(f, pp_mul(list(cert.sf_b), list(cert.sf_b), ctx), ctx),
             pp_mul(list(cert.a_sf), list(cert.k_P), ctx))
        diff("R9-invariant-Qsf",
             pp_sub(f, pp_mul(list(cert.r_red), list(cert.r_red), ctx),
                    ctx),
             pp_mul(list(cert.w), list(cert.k_Q), ctx))
        diff("R9-r-reduction", pp_sub(list(cert.r), list(cert.r_red), ctx),
             pp_mul(list(cert.w), list(cert.t_q), ctx))

    witness_precs = [p for p in (_poly_min_abs_prec(cert.u),
                                 _poly_min_abs_prec(cert.v),
                                 _poly_min_abs_prec(cert.s),
                                 _poly_min_abs_prec(cert.k_s),
                                 _poly_min_abs_prec(cert.k_ws))
                     if p is not None]
    return dc_replace(
        cert,
        residual_min_val=min(m[0] for m in mins),
        residual_min_abs_prec=min(m[1] for m in mins),
        witness_min_abs_prec=min(witness_precs) if witness_precs else None)


def half_verification_accepted(node: dict, trust_floor: int) -> bool:
    """Node-row acceptance mirroring the spec SS5 verifier patch (the
    verifier file itself is outside this slot's scope; this helper pins
    the intended logic for the export self-test): accept a non-root node
    iff legacy doubling_verified is True (v6 exports, unchanged meaning)
    or half_verified/halfVerified is True with a no-double certificate
    method and cert_residual_min_abs_prec >= trust_floor when present.
    Reject doubling_verified True together with a no-double cert method
    (contradictory provenance: no double was computed).  Spec SS5 names
    only stoll51-cert-v1; squarefree-only/identity are accepted here for
    the same reason HalfCert carries them -- a tree half can genuinely
    be squarefree-only, and rejecting it would fail a correct export."""
    doubling = node.get("doubling_verified") is True
    half = node.get("halfVerified", node.get("half_verified")) is True
    method = node.get("half_verification")
    if doubling and method in (CERT_METHOD_STOLL51, CERT_METHOD_SQUAREFREE,
                               CERT_METHOD_IDENTITY):
        return False
    if doubling:
        return True
    if half and method in (CERT_METHOD_STOLL51, CERT_METHOD_SQUAREFREE,
                           CERT_METHOD_IDENTITY):
        resid = node.get("cert_residual_min_abs_prec")
        return resid is None or resid >= trust_floor
    return False


def _halve_squarefree(P: Mumford) -> Tuple[Mumford, HalfCert]:
    """Half of a squarefree-a reduced class via collapsed (5.1), with
    its stoll51-cert-v1 certificate.  d = gcd(a, g_t) = 1 and d_f = 1 by
    degree (deg a, deg d_1 <= g < e = deg g_t, g_t irreducible over Q_2);
    the general d != 1 system is unreachable for reduced input and is
    not silently approximated.  Candidate acceptance is
    verify_half_cert (multiplication-only residuals mod 2^T); there is
    no Cantor double anywhere in this path."""
    ctx = P.ctx
    a, b = list(P.a), list(P.b)
    da, g, e = P.deg_a, ctx.genus, ctx.e
    if da == 0:
        Q = Mumford.identity(ctx)
        cert = HalfCert(
            method=CERT_METHOD_IDENTITY, deg_w=0,
            a_sq=(ctx.padic_int(1),), a_sf=(ctx.padic_int(1),),
            p_a=tuple(P.a), p_b=tuple(P.b), q_a=tuple(Q.a),
            q_b=tuple(Q.b), k_b_sq=tuple(P.b), k_b_sf=tuple(P.b),
            k_P_full=tuple(pp_div_exact(
                pp_sub(ctx.f_poly(), pp_mul(b, b, ctx), ctx), a,
                ctx, "identity cert k_P_full")),
            k_Q_full=tuple(ctx.f_poly()))
        return Q, verify_half_cert(P, Q, cert)
    s = _convert_z_to_Y(_sqrt_in_K2(_alpha_z(a, ctx), ctx), ctx)
    # (5.2): deg u < da/2, deg v <= g + da/2, deg w <= g, w monic minimal.
    deg_v_max = g + da // 2
    n_u = (da + 1) // 2
    # ws[j] = (Y^j * s) mod g_t, padded to degree < e.  v == w*s (mod g_t)
    # with deg v <= deg_v_max < e is: coefficients of (w*s mod g_t) above
    # deg_v_max vanish, and v is the truncation.
    ws = []
    for j in range(g + 1):
        wj = [pp_zero(ctx)] * j + [ctx.padic_int(1)]
        prod = pp_mod(pp_mul(wj, s, ctx), ctx.f_poly(), ctx, "w*s mod g_t")
        ws.append(prod + [pp_zero(ctx)] * (e - len(prod)))

    def rem_a(poly):
        r = pp_mod(poly, a, ctx, "remainder mod a") if da else []
        return r + [pp_zero(ctx)] * (da - len(r))

    diagnostics = []
    for deg_w in range(g + 1):
        n = deg_w + n_u
        A, rhs = [], []
        for i in range(deg_v_max + 1, e):
            A.append([ws[j][i] for j in range(deg_w)]
                     + [pp_zero(ctx)] * n_u)
            rhs.append(-ws[deg_w][i])
        v0_rem = rem_a(ws[deg_w][:deg_v_max + 1])
        v_rem = [rem_a(ws[j][:deg_v_max + 1]) for j in range(deg_w)]
        u_rem = [rem_a(pp_mul([pp_zero(ctx)] * kk + [ctx.padic_int(1)],
                              b, ctx)) for kk in range(n_u)]
        for i in range(da):
            A.append([v_rem[j][i] for j in range(deg_w)]
                     + [-u_rem[kk][i] for kk in range(n_u)])
            rhs.append(-v0_rem[i])
        if n == 0:
            if any(not _small_known(r, ctx) for r in rhs):
                diagnostics.append(f"deg_w=0: inconsistent (no unknowns)")
                continue
            sol, null_dim = [], 0
        else:
            sol, info = _solve_linear_padic(
                A, rhs, ctx, f"(5.1) system deg_w={deg_w}")
            if sol is None:
                diagnostics.append(f"deg_w={deg_w}: {info}")
                continue
            null_dim = info
        w = [pp_zero(ctx)] * deg_w + [ctx.padic_int(1)]
        for j in range(deg_w):
            w[j] = sol[j]
        u = pp_trim(sol[deg_w:], ctx)
        v = list(ws[deg_w][:deg_v_max + 1])
        for j in range(deg_w):
            v = pp_add(v, pp_scale(ws[j][:deg_v_max + 1], sol[j], ctx), ctx)
        v, w = pp_trim(v, ctx), pp_trim(w, ctx)
        # (5.3) cheap internal filter at _small_known precision; the
        # acceptance gate is R5's _cert_small residual in
        # verify_half_cert below, never this weaker predicate alone.
        diff53 = pp_sub(
            pp_mul(pp_mul(u, u, ctx), ctx.f_poly(), ctx),
            pp_sub(pp_mul(v, v, ctx),
                   pp_scale(pp_mul(a, pp_mul(w, w, ctx), ctx),
                            ctx.padic_int((-STOLL_C) ** da), ctx), ctx),
            ctx)
        if any(not _small_known(c, ctx) for c in diff53):
            diagnostics.append(
                f"deg_w={deg_w}: (5.3) residual vals="
                f"{[c.val for c in diff53]} (null_dim={null_dim})")
            continue
        try:
            # Keep the Bezout coefficients: they are certificate
            # witnesses R7 (d_1 = gcd(u, w), d_a = gcd(d_1, a)).
            if u:
                d1, alpha, beta = pp_gcd_ext(u, w, ctx, "d1=gcd(u,w)")
            else:
                # u empty: d_1 = monic w, alpha*u + beta*w = d_1 with
                # alpha = 0, beta = 1 (w is already monic).
                d1, alpha, beta = _pp_monic(w, ctx), [], [ctx.padic_int(1)]
            d_a, gamma, delta = pp_gcd_ext(d1, a, ctx, "d_a=gcd(d1,a)")
            # d_f = gcd(d1, g_t) = 1 by degree, as above; _crt_r still
            # runs the general second congruence with d_f = 1.
            d_f = [ctx.padic_int(1)]
            w1 = pp_div_exact(w, d1, ctx, "w1=w/d1")
            u1 = pp_div_exact(u, d1, ctx, "u1=u/d1") if u else []
            v1 = pp_div_exact(v, d1, ctx, "v1=v/d1") if v else []
            r, modulus_deg = _crt_r(u1, v1, w1, d_a, d_f, ctx)
            Q = Mumford.create(ctx, w, r)
            assert_trustworthy(Q, f"half candidate deg_w={deg_w}")
            # Certificate witnesses, computed once here in construction
            # (pp_div_exact; k_s/k_ws divide by g_t, leading coeff 4 --
            # bounded loss, logged via witness_min_abs_prec, residuals
            # fail closed if it eats the margin).  The verifier only
            # multiplies.
            f = ctx.f_poly()
            scalar = ctx.padic_int((-STOLL_C) ** da)
            k_s = pp_div_exact(
                pp_sub(pp_mul(s, s, ctx), pp_scale(a, scalar, ctx), ctx),
                f, ctx, "cert k_s=(s^2-(-4)^da a)/g_t")
            k_ws = pp_div_exact(
                pp_sub(pp_mul(w, s, ctx), v, ctx),
                f, ctx, "cert k_ws=(w*s-v)/g_t")
            k_a = pp_div_exact(
                pp_sub(v, pp_mul(u, b, ctx), ctx),
                a, ctx, "cert k_a=(v-u*b)/a")
            k_w = pp_div_exact(
                pp_add(v, pp_mul(u, r, ctx), ctx),
                w, ctx, "cert k_w=(v+u*r)/w")
            k_r = pp_div_exact(
                pp_add(pp_mul(r, u1, ctx), v1, ctx),
                pp_mul(w1, d_a, ctx), ctx, "cert k_r=(r*u1+v1)/(w1*d_a)")
            k_P = pp_div_exact(
                pp_sub(f, pp_mul(b, b, ctx), ctx),
                a, ctx, "cert k_P=(g_t-b^2)/a")
            r_red = list(Q.b)
            k_Q = pp_div_exact(
                pp_sub(f, pp_mul(r_red, r_red, ctx), ctx),
                w, ctx, "cert k_Q=(g_t-r_red^2)/w")
            t_q = pp_div_exact(
                pp_sub(r, r_red, ctx), w, ctx, "cert t_q=(r-r_red)/w")
            fac_a = pp_div_exact(a, d_a, ctx, "cert fac_a=a/d_a")
            cert = HalfCert(
                method=CERT_METHOD_STOLL51, deg_w=deg_w,
                smaller_deg_rejected=len(diagnostics),
                u=tuple(u), v=tuple(v), w=tuple(w), r=tuple(r),
                s=tuple(s), d1=tuple(d1), d_a=tuple(d_a),
                w1=tuple(w1), u1=tuple(u1), v1=tuple(v1),
                r_red=tuple(r_red),
                k_s=tuple(k_s), k_ws=tuple(k_ws), k_a=tuple(k_a),
                k_w=tuple(k_w), k_r=tuple(k_r), k_P=tuple(k_P),
                k_Q=tuple(k_Q), t_q=tuple(t_q),
                bez_d1=(tuple(alpha), tuple(beta)),
                bez_da=(tuple(gamma), tuple(delta)),
                fac_a=tuple(fac_a),
                a_sq=(ctx.padic_int(1),), a_sf=tuple(a),
                sf_b=tuple(b), sq_b=(),
                p_a=tuple(P.a), p_b=tuple(P.b),
                q_a=tuple(Q.a), q_b=tuple(Q.b),
                k_b_sq=tuple(b), k_b_sf=(),
                k_P_full=tuple(k_P), k_Q_full=tuple(k_Q))
            # Mandatory certificate verification at trust-floor
            # precision (replaces the Cantor double; spec SS4.2).
            cert = verify_half_cert(P, Q, cert)
        except HalvingError as exc:
            diagnostics.append(
                f"deg_w={deg_w}: {type(exc).__name__}: {exc} "
                f"(null_dim={null_dim})")
            continue
        return Q, cert
    raise HalvingVerificationError(
        f"halve: no minimal monic w in deg 0..{g} produced a "
        f"certificate-verified half (deg a={da}, N={ctx.N}, "
        f"T={ctx.trust_floor}); diagnostics: "
        + "; ".join(diagnostics) +
        ".  If the class is divisible (pairing vector 0) this is "
        "precision exhaustion -- rerun at higher N; an unverified "
        "half is never returned.")


def halve_certified(P: Mumford) -> Tuple[Mumford, HalfCert]:
    """Half of a divisible reduced class P with its HalfCert, Stoll
    Prop. 5.1 with the true constant c = 4 (leading coefficient of
    g_t), collapsed d = gcd(a, g_t) = 1 system.  Squarefree
    pre-reduction first: a = a_sq^2 a_sf, half = [a_sq, b] +
    half([a_sf, b]) (the Cantor sum is construction, kept; its loss
    stays in the N budget).  Acceptance is certificate verification
    modulo 2^T (T = 2e + 10, residual abs_prec >= T) with
    min_abs_prec >= T for the half; no Cantor double, no skip flag.
    Identity and squarefree-only halves return their own certificates
    (see HalfCert block comment for why not None).  Non-divisible input
    refuses in the K_2 square root (alpha not a square).  See module
    header for the full algorithm pin."""
    ctx = P.ctx
    assert_trustworthy(P, "halve input")
    f = ctx.f_poly()
    if P.deg_a == 0:
        Q = Mumford.identity(ctx)
        cert = HalfCert(
            method=CERT_METHOD_IDENTITY, deg_w=0,
            a_sq=(ctx.padic_int(1),), a_sf=(ctx.padic_int(1),),
            p_a=tuple(P.a), p_b=tuple(P.b), q_a=tuple(Q.a),
            q_b=tuple(Q.b), k_b_sq=tuple(P.b), k_b_sf=tuple(P.b),
            k_P_full=tuple(pp_div_exact(
                pp_sub(f, pp_mul(list(P.b), list(P.b), ctx), ctx),
                list(P.a), ctx, "identity cert k_P_full")),
            k_Q_full=tuple(f))
        return Q, verify_half_cert(P, Q, cert)
    a_sq, a_sf = _squarefree_decomp(list(P.a), ctx)
    if len(a_sf) <= 1:
        # Squarefree-only (e.g. 2*D0, 2*P_4): Q = [a_sq, b], verified
        # by the reconstruction residual (upgraded to _cert_small in
        # _squarefree_decomp and rechecked in verify_half_cert), the
        # b congruence mod a_sq, and the Mumford invariants.
        Q = Mumford.create(ctx, a_sq, list(P.b))
        assert_trustworthy(Q, "half")
        cert = HalfCert(
            method=CERT_METHOD_SQUAREFREE, deg_w=Q.deg_a,
            a_sq=tuple(a_sq), a_sf=tuple(a_sf),
            sf_b=(), sq_b=tuple(Q.b),
            p_a=tuple(P.a), p_b=tuple(P.b),
            q_a=tuple(Q.a), q_b=tuple(Q.b),
            k_b_sq=tuple(pp_div_exact(
                pp_sub(list(P.b), list(Q.b), ctx), a_sq,
                ctx, "cert k_b_sq=(b-Q.b)/a_sq")),
            k_b_sf=tuple(pp_div_exact(
                list(P.b), a_sf, ctx, "cert k_b_sf=b/a_sf")),
            k_P_full=tuple(pp_div_exact(
                pp_sub(f, pp_mul(list(P.b), list(P.b), ctx), ctx),
                list(P.a), ctx, "cert k_P_full=(g_t-b^2)/a")),
            k_Q_full=tuple(pp_div_exact(
                pp_sub(f, pp_mul(list(Q.b), list(Q.b), ctx), ctx),
                list(Q.a), ctx, "cert k_Q_full=(g_t-Q.b^2)/Q.a")))
        return Q, verify_half_cert(P, Q, cert)
    P_sf = Mumford.create(ctx, a_sf, list(P.b))
    Q_sf, cert = _halve_squarefree(P_sf)
    if len(a_sq) <= 1:
        Q, sq_b = Q_sf, ()
    else:
        Q_sq = Mumford.create(ctx, a_sq, list(P.b))
        Q = mumford_add(Q_sq, Q_sf)
        sq_b = tuple(Q_sq.b)
    assert_trustworthy(Q, "half")
    # Rebind the squarefree-leg certificate to the full input/output:
    # reconstruction + b congruences mod a_sq/a_sf + full invariants are
    # rechecked by verify_half_cert; Q = Q_sq + Q_sf itself is a trusted
    # construction invariant recorded via q_a/q_b (see HalfCert block).
    cert = dc_replace(
        cert, a_sq=tuple(a_sq), a_sf=tuple(a_sf), sq_b=sq_b,
        p_a=tuple(P.a), p_b=tuple(P.b), q_a=tuple(Q.a), q_b=tuple(Q.b),
        k_b_sq=tuple(pp_div_exact(
            pp_sub(list(P.b), list(sq_b), ctx), a_sq,
            ctx, "cert k_b_sq=(b-sq_b)/a_sq")),
        k_b_sf=tuple(pp_div_exact(
            pp_sub(list(P.b), list(cert.sf_b), ctx), a_sf,
            ctx, "cert k_b_sf=(b-sf_b)/a_sf")),
        k_P_full=tuple(pp_div_exact(
            pp_sub(f, pp_mul(list(P.b), list(P.b), ctx), ctx),
            list(P.a), ctx, "cert k_P_full=(g_t-b^2)/a")),
        k_Q_full=tuple(pp_div_exact(
            pp_sub(f, pp_mul(list(Q.b), list(Q.b), ctx), ctx),
            list(Q.a), ctx, "cert k_Q_full=(g_t-Q.b^2)/Q.a")),
        residual_min_val=None, residual_min_abs_prec=None,
        witness_min_abs_prec=None)
    return Q, verify_half_cert(P, Q, cert)


def halve(P: Mumford) -> Mumford:
    """Half of a divisible reduced class P (certificate discarded;
    API wrapper for existing callers/tests -- tree/production code uses
    halve_certified so the half can be re-verified)."""
    return halve_certified(P)[0]


# ---------------------------------------------------------------------------
# F2 helpers (driver-side; verifier recomputes independently, plan SS6)
# ---------------------------------------------------------------------------

BitVec = Tuple[int, ...]


def _check_bitvec(v, length=None, what="vector") -> BitVec:
    v = tuple(int(x) for x in v)
    if any(x not in (0, 1) for x in v):
        raise HalvingError(f"{what}: entries must be 0/1, got {v}")
    if length is not None and len(v) != length:
        raise HalvingError(f"{what}: length {len(v)} != {length}")
    return v


def f2_colspace_basis(matrix_rows: Sequence[Sequence[int]]) -> List[BitVec]:
    """Basis (row-echelon) for colspace of a matrix given by rows."""
    if not matrix_rows:
        return []
    nrows = len(matrix_rows)
    ncols = len(matrix_rows[0])
    cols = [tuple(int(matrix_rows[i][j]) for i in range(nrows))
            for j in range(ncols)]
    basis: List[BitVec] = []
    pivots: List[int] = []
    for col in cols:
        v = list(col)
        for b, p in zip(basis, pivots):
            if v[p]:
                v = [x ^ y for x, y in zip(v, b)]
        piv = next((i for i, x in enumerate(v) if x), None)
        if piv is not None:
            basis.append(tuple(v))
            pivots.append(piv)
    return basis


def f2_in_span(v: BitVec, basis: Sequence[BitVec]) -> bool:
    # Recompute echelon with pivots from basis as given (basis from
    # f2_colspace_basis is already echelon with distinct pivots).
    w = list(v)
    for b in basis:
        piv = next((i for i, x in enumerate(b) if x), None)
        if piv is not None and w[piv]:
            w = [x ^ y for x, y in zip(w, b)]
    return all(x == 0 for x in w)


def cond2_evaluate(Y, sigma_matrix, sigma_d0):
    """Returns (cond2_bool, excluded_list, im_sigma_basis).
    excluded = elements of Y in colspace(sigmaMatrix) \\ {0, sigmaD0}."""
    sigma_d0 = _check_bitvec(sigma_d0, what="sigmaD0")
    zero = tuple(0 for _ in sigma_d0)
    basis = f2_colspace_basis(sigma_matrix)
    excluded = []
    for v in Y:
        v = _check_bitvec(v, len(sigma_d0), "Y vector")
        if v not in (zero, sigma_d0) and f2_in_span(v, basis):
            excluded.append(v)
    return (len(excluded) == 0), excluded, basis


# ---------------------------------------------------------------------------
# Selmer JSON loading / validation (plan SS4 gate 1)
# ---------------------------------------------------------------------------

@dataclass
class SelmerData:
    path: str
    sha256: str
    raw: dict
    sigma: dict
    t: int
    s: int
    ker_sigma_dim: int
    rank_sigma: int
    sigma_matrix: List[List[int]]
    sigma_d0: BitVec
    test_labels: list
    test_coeffs: list
    inherited_flags: List[str] = field(default_factory=list)
    ker_dim: Optional[int] = None   # top-level kerDim, when exported


def load_selmer_json(path) -> Tuple[dict, str]:
    """Load Selmer JSON, stripping a leading `json` header line if present
    (C7 export quirk; the export this driver writes never has one).
    Missing file is a refusal: halving must never re-select test elements."""
    p = Path(path)
    if not p.is_file():
        raise ConfigError(
            f"Selmer JSON not found: {path}. Refusing to run: test "
            f"elements gamma_j must come verbatim from a Selmer export; "
            f"halving code never re-selects them (plan SS0).")
    data_bytes = p.read_bytes()
    sha = hashlib.sha256(data_bytes).hexdigest()
    text = data_bytes.decode("utf-8")
    first, sep, rest = text.partition("\n")
    if first.strip() == "json" and sep:
        text = rest
    try:
        return json.loads(text), sha
    except json.JSONDecodeError as exc:
        raise SelmerValidationError(
            f"Selmer JSON {path} does not parse after stripping optional "
            f"'json' header line: {exc}") from exc


def validate_selmer(data: dict, sha256: str, path: str, t: int) -> SelmerData:
    """Plan SS4 gate 1.  Any failure stops the run before calibration/tree."""
    def fail(msg):
        raise SelmerValidationError(f"Selmer validation ({path}): {msg}")

    if "t" in data and data["t"] != t:
        fail(f"top-level t={data['t']} != config t={t}")
    sigma = data.get("stollSigma")
    if not isinstance(sigma, dict):
        fail("missing stollSigma block")
    dim = 2 * t + 1
    if sigma.get("localDim") != dim:
        fail(f"localDim={sigma.get('localDim')} != 2t+1={dim}")
    if sigma.get("rankAug") != dim:
        fail(f"rankAug={sigma.get('rankAug')} != 2t+1={dim}; divisibility "
             f"test vec==0 would be untrustworthy")
    if sigma.get("complete") is not True:
        fail(f"complete={sigma.get('complete')} is not true")
    if sigma.get("cond1") is not True:
        fail(f"cond1={sigma.get('cond1')} is not true")
    test_labels = sigma.get("testLabels")
    test_coeffs = sigma.get("testCoeffs")
    if not isinstance(test_labels, list) or len(test_labels) != dim:
        fail(f"testLabels length != {dim}")
    if not isinstance(test_coeffs, list) or len(test_coeffs) != dim:
        fail(f"testCoeffs length != {dim}")
    for j, row in enumerate(test_coeffs):
        if not isinstance(row, list) or not row:
            fail(f"testCoeffs[{j}] is not a nonempty coefficient row")
        for pair in row:
            if (not isinstance(pair, list) or len(pair) != 2):
                fail(f"testCoeffs[{j}] entry {pair!r} is not a [num, den] pair")
            try:
                int(pair[0]); den = int(pair[1])
            except (TypeError, ValueError):
                fail(f"testCoeffs[{j}] entry {pair!r} is not integer strings")
            if den == 0:
                fail(f"testCoeffs[{j}] entry {pair!r} has denominator 0")
    matrix = sigma.get("sigmaMatrix")
    if not isinstance(matrix, list) or len(matrix) != dim:
        fail(f"sigmaMatrix must have {dim} rows")
    s = len(matrix[0]) if matrix else 0
    for i, row in enumerate(matrix):
        if not isinstance(row, list) or len(row) != s:
            fail(f"sigmaMatrix row {i} length != s={s}")
        if any(x not in (0, 1) for x in row):
            fail(f"sigmaMatrix row {i} has non-bit entries")
    sigma_d0_raw = sigma.get("sigmaD0")
    if not isinstance(sigma_d0_raw, list) or len(sigma_d0_raw) != dim:
        fail(f"sigmaD0 length != {dim}")
    if any(x not in (0, 1) for x in sigma_d0_raw):
        fail("sigmaD0 has non-bit entries")
    sigma_d0 = tuple(int(x) for x in sigma_d0_raw)
    if all(x == 0 for x in sigma_d0):
        fail("sigmaD0 is zero; cond2 shape Y cap im(sigma) subset "
             "{0, sigmaD0} and both-cosets argument break -- stop and "
             "recheck the export, do not run halving")
    ker = sigma.get("kerSigmaDim")
    if not isinstance(ker, int) or isinstance(ker, bool) \
            or not (0 <= ker <= s):
        fail(f"kerSigmaDim={ker!r} not an integer in [0, s={s}]")
    # Full-kernel gate: s (sigmaMatrix columns) must equal the exported
    # top-level kerDim.  A sigma computed on a proper subspace (t6 v2:
    # s=1 on <d0> with kerDim=3) makes cond1/cond2 vacuous -- im(sigma)
    # = {0, sigmaD0} by construction while the true exclusion set has
    # 2^kerDim - 2 elements -- so refuse here, before any pairing/CAS
    # slot, rather than discovering it in the verifier afterwards.
    # Legacy exports without top-level kerDim (C7) cannot be checked
    # this way and are not silently upgraded: ker_dim stays None and
    # the preflight line prints kerDim=None.
    ker_dim = data.get("kerDim")
    if ker_dim is not None:
        if not isinstance(ker_dim, int) or isinstance(ker_dim, bool):
            fail(f"top-level kerDim={ker_dim!r} is not an integer")
        if s != ker_dim:
            fail(f"sigmaMatrix cols s={s} != kerDim={ker_dim}; sigma "
                 f"was not computed on the full kernel, so cond1/cond2 "
                 f"would be vacuous -- re-export sigma on the full "
                 f"kernel basis, do not run halving on this JSON")
    d0_coords = sigma.get("d0Coords")
    if d0_coords is not None and (not isinstance(d0_coords, list)
                                  or len(d0_coords) != s):
        fail(f"stollSigma.d0Coords length "
             f"{len(d0_coords) if isinstance(d0_coords, list) else d0_coords!r} "
             f"!= s={s} (sigmaMatrix cols"
             + (f" = kerDim={ker_dim}" if ker_dim is not None else "")
             + "); d0 coordinates are not in the sigma basis")
    flags = []
    prov = data.get("provenance")
    if isinstance(prov, dict) and isinstance(prov.get("flags"), str):
        flags.append(prov["flags"])
    if isinstance(sigma.get("flags"), str):
        flags.append(sigma["flags"])
    return SelmerData(
        path=str(path), sha256=sha256, raw=data, sigma=sigma, t=t, s=s,
        ker_sigma_dim=ker, rank_sigma=s - ker,
        sigma_matrix=[[int(x) for x in row] for row in matrix],
        sigma_d0=sigma_d0, test_labels=test_labels,
        test_coeffs=test_coeffs, inherited_flags=flags, ker_dim=ker_dim)


# ---------------------------------------------------------------------------
# Pairing vectors via GP helper (plan SS2.3); parser + input generator are
# unit-tested, GP itself is never run by --self-test.
# ---------------------------------------------------------------------------

def _gp_int(value, what: str) -> int:
    """Strict integer for GP emission: int or decimal string, no bool,
    no float truncation.  Only validated integers reach the GP file."""
    if isinstance(value, bool):
        raise PairingError(f"GP input: {what}={value!r} is not an integer")
    if isinstance(value, int):
        return value
    if isinstance(value, str) and re.fullmatch(r"[+-]?\d+", value.strip()):
        return int(value)
    raise PairingError(f"GP input: {what}={value!r} is not an integer")


def generate_gp_input(t: int, test_coeffs, mu_rows) -> str:
    """GP batch input file content for drafts/stoll_halving_hilbert.gp.

    Emits exactly the helper's three globals HALV_T / HALV_TESTCOEFFS /
    HALV_MUS.  Shapes are asserted here, mirroring the helper, so a bad
    batch refuses before consuming the CAS slot: 2t+1 test rows of
    exactly 2t-1 [num, den] pairs (emitted as num/den rational literals,
    sign normalised to the numerator, never quoted strings), each gamma
    row nonzero; each mu row integer coefficients, zero-padded to
    exactly 2t-1 (pairing_mu returns trimmed rows), nonzero.  An empty
    mu_rows emits HALV_MUS=[]; (Newton-certificate-only batch)."""
    t = _gp_int(t, "t")
    if t < 2:
        raise PairingError(f"GP input: t={t} < 2")
    deg, dim = 2 * t - 1, 2 * t + 1
    test_coeffs = list(test_coeffs)
    if len(test_coeffs) != dim:
        raise PairingError(
            f"GP input: testCoeffs has {len(test_coeffs)} rows, "
            f"expected 2t+1={dim}")
    tc_rows = []
    for j, row in enumerate(test_coeffs):
        row = list(row)
        if len(row) != deg:
            raise PairingError(
                f"GP input: testCoeffs[{j}] has {len(row)} coefficients, "
                f"expected 2t-1={deg}")
        lits, nonzero = [], False
        for i, pair in enumerate(row):
            pair = list(pair)
            if len(pair) != 2:
                raise PairingError(
                    f"GP input: testCoeffs[{j}][{i}]={pair!r} is not a "
                    f"[num, den] pair")
            num = _gp_int(pair[0], f"testCoeffs[{j}][{i}] num")
            den = _gp_int(pair[1], f"testCoeffs[{j}][{i}] den")
            if den == 0:
                raise PairingError(
                    f"GP input: testCoeffs[{j}][{i}] has denominator 0")
            if den < 0:
                num, den = -num, -den
            nonzero = nonzero or num != 0
            lits.append(f"{num}/{den}")
        if not nonzero:
            raise PairingError(
                f"GP input: testCoeffs[{j}] is the zero polynomial; "
                f"helper would FAIL -- refusing before the CAS slot")
        tc_rows.append("[" + ",".join(lits) + "]")
    mu_out = []
    for i, row in enumerate(mu_rows):
        coeffs = [_gp_int(c, f"mu row {i} coeff") for c in row]
        if len(coeffs) > deg:
            raise PairingError(
                f"GP input: mu row {i} has {len(coeffs)} coefficients, "
                f"more than 2t-1={deg}; refusing to truncate a mu")
        coeffs += [0] * (deg - len(coeffs))
        if not any(coeffs):
            raise PairingError(
                f"GP input: mu row {i} is the zero polynomial; helper "
                f"would FAIL -- refusing before the CAS slot")
        mu_out.append("[" + ",".join(str(c) for c in coeffs) + "]")
    return (f"HALV_T={t};\n"
            f"HALV_TESTCOEFFS=[{','.join(tc_rows)}];\n"
            f"HALV_MUS=[{','.join(mu_out)}];\n")


_START_RE = re.compile(
    r"^START stoll_halving_hilbert t=(\d+) nmu=(\d+) ntest=(\d+) "
    r"deg=(\d+)\s*$", re.MULTILINE)
_NEWTON_RE = re.compile(
    r"^NEWTON stoll_halving_hilbert t=(\d+) prime=2 nprimes=(\d+) "
    r"e=(\d+) f=(\d+)\s*$", re.MULTILINE)
_PAIRVEC_RE = re.compile(
    r"^PAIRVEC idx=(\d+) vec=\[([01](?:,[01])*)\]\s*$", re.MULTILINE)
_RESULT_RE = re.compile(
    r"^RESULT stoll_halving_hilbert t=(\d+) nmu=(\d+) ntest=(\d+) "
    r"e=(\d+) f=(\d+) nprimes=(\d+) ok=1 elapsed_ms=(\d+)\s*$",
    re.MULTILINE)
_RESULT_FAIL_RE = re.compile(
    r"^RESULT stoll_halving_hilbert FAIL (.*)$", re.MULTILINE)


def parse_pairing_output(text: str, t: int, expected_count: int):
    """Strict parser for the helper's START/NEWTON/PAIRVEC/RESULT grammar.

    Exactly one START, NEWTON and RESULT ... ok=1 line, in that order
    with PAIRVEC lines between NEWTON and RESULT; PAIRVEC count =
    expected_count, idx 1-based in input order, each vec 2t+1 bits;
    START/NEWTON/RESULT fields checked against t/expected_count and
    the Newton data nprimes=1, e=2t-1, f=1.  A RESULT ... FAIL line,
    or any missing line, is a failure even if gp exited 0.  Returns
    (vecs, newton_dict) with newton_dict = {"nprimes", "e", "f"}."""
    deg, dim = 2 * t - 1, 2 * t + 1
    fail = _RESULT_FAIL_RE.search(text)
    if fail:
        raise PairingError(
            f"GP pairing helper reported FAIL: {fail.group(1).strip()}")
    starts = list(_START_RE.finditer(text))
    newtons = list(_NEWTON_RE.finditer(text))
    results = list(_RESULT_RE.finditer(text))
    pairvecs = list(_PAIRVEC_RE.finditer(text))
    for name, found in (("START", starts), ("NEWTON", newtons),
                        ("RESULT ... ok=1", results)):
        if len(found) != 1:
            raise PairingError(
                f"GP pairing output: {len(found)} {name} lines, expected "
                f"exactly 1; missing RESULT = failure even if gp "
                f"exited 0")
    if not (starts[0].start() < newtons[0].start()
            < results[0].start()):
        raise PairingError(
            "GP pairing output: START/NEWTON/RESULT out of order")
    if any(not (newtons[0].start() < m.start() < results[0].start())
           for m in pairvecs):
        raise PairingError(
            "GP pairing output: PAIRVEC line outside NEWTON..RESULT")
    s_t, s_nmu, s_ntest, s_deg = (int(x) for x in starts[0].groups())
    if (s_t, s_nmu, s_ntest, s_deg) != (t, expected_count, dim, deg):
        raise PairingError(
            f"GP START t={s_t} nmu={s_nmu} ntest={s_ntest} deg={s_deg}; "
            f"expected t={t} nmu={expected_count} ntest={dim} deg={deg}")
    n_t, nprimes, e, f_ = (int(x) for x in newtons[0].groups())
    if (n_t, nprimes, e, f_) != (t, 1, deg, 1):
        raise PairingError(
            f"GP NEWTON t={n_t} nprimes={nprimes} e={e} f={f_}; "
            f"expected t={t} nprimes=1 e={deg} f=1 (totally ramified "
            f"prime above 2).  J(Q_2)[2]=0 / unique halves would be "
            f"unjustified; stop.")
    r_t, r_nmu, r_ntest, r_e, r_f, r_nprimes, _elapsed = (
        int(x) for x in results[0].groups())
    if (r_t, r_nmu, r_ntest, r_e, r_f, r_nprimes) != \
            (t, expected_count, dim, deg, 1, 1):
        raise PairingError(
            f"GP RESULT t={r_t} nmu={r_nmu} ntest={r_ntest} e={r_e} "
            f"f={r_f} nprimes={r_nprimes}; expected t={t} "
            f"nmu={expected_count} ntest={dim} e={deg} f=1 nprimes=1")
    if len(pairvecs) != expected_count:
        raise PairingError(
            f"GP pairing output: {len(pairvecs)} PAIRVEC lines, "
            f"expected nmu={expected_count}")
    vecs: List[BitVec] = []
    for i, m in enumerate(pairvecs):
        idx, vec_s = int(m.group(1)), m.group(2)
        if idx != i + 1:
            raise PairingError(
                f"GP PAIRVEC order scramble: line {i} has idx={idx}, "
                f"expected 1-based idx={i + 1}; refusing to guess the "
                f"permutation")
        vec = tuple(int(x) for x in vec_s.split(","))
        if len(vec) != dim:
            raise PairingError(
                f"GP PAIRVEC idx={idx} vec length {len(vec)} != "
                f"2t+1={dim}")
        vecs.append(vec)
    return vecs, {"nprimes": nprimes, "e": e, "f": f_}


class GpPairingOracle:
    """Batch pairing oracle: one GP call per batch (calibration batch, then
    one per tree level).  This is the CAS slot: one heavy CAS job at a time
    is the caller's scheduling responsibility."""

    def __init__(self, selmer: SelmerData, helper_path,
                 gp_binary=str(Path.home() / "miniforge3/envs/sage/bin/gp"),
                 timeout=3600):
        self.selmer = selmer
        self.helper_path = Path(helper_path)
        self.gp_binary = gp_binary
        self.timeout = timeout
        self.newton_cert = None
        self.pari_version = None

    def __call__(self, classes: List[Mumford]) -> List[BitVec]:
        # Trust floor BEFORE pairing_mu lifts are formed / consumed
        # (repricing SS2): a low-precision class must abort here, not
        # after its pairing vector has been used.
        for i, P in enumerate(classes):
            assert_trustworthy(P, f"GP pairing batch class {i}")
        if not self.helper_path.is_file():
            raise TodoGateError(
                f"TODO GP-HELPER: {self.helper_path} does not exist.  "
                f"Expected helper implementing the HALV_T/HALV_TESTCOEFFS/"
                f"HALV_MUS input and START/NEWTON/PAIRVEC/RESULT output "
                f"grammar in this file's header.  Refusing to substitute "
                f"special-case pairing code.")
        mu_rows = [pairing_mu(P) for P in classes]
        gp_input = generate_gp_input(self.selmer.t, self.selmer.test_coeffs,
                                     mu_rows)
        with tempfile.TemporaryDirectory(prefix="stoll_halving_") as td:
            input_path = Path(td) / "halving_input.gp"
            input_path.write_text(gp_input)
            try:
                proc = subprocess.run(
                    [self.gp_binary, "-q", str(input_path),
                     str(self.helper_path)],
                    capture_output=True, text=True, timeout=self.timeout)
            except FileNotFoundError as exc:
                raise PairingError(
                    f"GP binary {self.gp_binary!r} not found") from exc
            except subprocess.TimeoutExpired as exc:
                raise PairingError(
                    f"GP pairing batch timed out after {self.timeout}s "
                    f"(batch size {len(classes)}); record and diagnose, "
                    f"do not silently extend") from exc
        if proc.returncode != 0:
            raise PairingError(
                f"GP pairing batch exited {proc.returncode}; "
                f"stdout tail: {proc.stdout[-500:]!r}; "
                f"stderr tail: {proc.stderr[-500:]!r}")
        vecs, newton = parse_pairing_output(proc.stdout, self.selmer.t,
                                            len(classes))
        self.newton_cert = newton
        return vecs


# ---------------------------------------------------------------------------
# Calibration (plan SS4 gate 4), tree recursion (SS2.5)
# ---------------------------------------------------------------------------

def calibrate(P_y0: Mumford, y0: int, D0: Mumford, selmer: SelmerData,
              pairing_fn: Callable[[List[Mumford]], List[BitVec]]) -> dict:
    """vec(i(P_y0)) == sigmaD0 (or pairVec4MinusTheta from JSON when present
    and y0 == 4), vec(D0) == sigmaD0, vec(i(P_y0)+D0) == 0, all through the
    production pairing path.  Failure = normalisation/sign/model mismatch:
    fix the declaration, do not run the tree."""
    # Trust floor before pairing consumption; check i(P_y0)/D0 before
    # even forming i(P_y0)+D0, whose Cantor add can fail messily at
    # low precision instead of refusing cleanly.  Per-node logging
    # (SS4.1) at depth=0/path=calibration, before each check, so a
    # calibration abort is attributable like a tree-node abort.
    labels_pre = ["i(P_y0)", "D0", "i(P_y0)+D0"]
    try:
        _log_node("pairing", y0, 0, "calibration", P_y0,
                  "coset=i(P_y0)")
        assert_trustworthy(P_y0, "calibration i(P_y0)")
        _log_node("pairing", y0, 0, "calibration", D0, "coset=D0")
        assert_trustworthy(D0, "calibration D0")
        classes = [P_y0, D0, mumford_add(P_y0, D0)]
        _log_node("pairing", y0, 0, "calibration", classes[2],
                  "coset=i(P_y0)+D0")
        assert_trustworthy(classes[2], "calibration i(P_y0)+D0")
    except HalvingError as exc:
        # Attribute to the last class logged/formed; if the add itself
        # failed, classes[2] does not exist and P_y0 identifies the node
        # (invariant FAILs carry the failing a/b coefficients).
        P_fail = classes[2] if "classes" in locals() else P_y0
        raise _fail_at_node(exc, "pairing", y0, 0, "calibration", P_fail)
    try:
        vecs = pairing_fn(classes)
    except HalvingError as exc:
        for lab, C in zip(labels_pre, classes):
            print(f"FAIL stage=pairing "
                  f"{_node_fields(y0, 0, 'calibration', C)} "
                  f"coset={lab} :: batch pairing failed: {exc}",
                  file=sys.stderr, flush=True)
        raise
    if len(vecs) != 3:
        raise CalibrationError(f"pairing_fn returned {len(vecs)} vecs, want 3")
    vecs = [_check_bitvec(v, 2 * selmer.t + 1, "calibration vec")
            for v in vecs]
    expected_p = selmer.sigma_d0
    expected_p_source = "sigmaD0"
    pair_vec = selmer.sigma.get("pairVec4MinusTheta")
    if y0 == 4 and isinstance(pair_vec, list) and len(pair_vec) == 2 * selmer.t + 1:
        expected_p = _check_bitvec(pair_vec, 2 * selmer.t + 1,
                                   "pairVec4MinusTheta")
        expected_p_source = "pairVec4MinusTheta"
    zero = tuple(0 for _ in range(2 * selmer.t + 1))
    expected = [expected_p, selmer.sigma_d0, zero]
    labels = ["vec(i(P_y0))", "vec(D0)", "vec(i(P_y0)+D0)"]
    failures = [f"{lab}={list(v)} != expected {list(e)}"
                for lab, v, e in zip(labels, vecs, expected) if v != e]
    result = {
        "y0": y0,
        "expected_i_P_source": expected_p_source,
        "vec_i_P": list(vecs[0]), "expected_i_P": list(expected[0]),
        "vec_D0": list(vecs[1]), "expected_D0": list(expected[1]),
        "vec_i_P_plus_D0": list(vecs[2]), "expected_i_P_plus_D0": list(zero),
        "pass": not failures,
    }
    if failures:
        raise _fail_at_node(CalibrationError(
            "calibration FAILED (stop; fix normalisation/sign/model, do "
            "not run tree): " + "; ".join(failures)),
            "pairing", y0, 0, "calibration", P_y0)
    return result


def check_toy_batch(selmer: SelmerData, ctx: CurveContext, D0: Mumford,
                    pairing_fn: Callable[[List[Mumford]], List[BitVec]]
                    ) -> dict:
    """GP-helper toy gate (runbook SS3): mu = 1 -> zero vec, mu = -z ->
    sigmaD0, through the production pairing path.  mu = 1 is the
    identity class and mu = -z is D0 (pairing_mu rows [1] and [0, -1]
    asserted before pairing, so a wrong --d0-a/--d0-b config refuses
    instead of silently testing a different mu).  This must pass
    before any calibration/tree batch on a fresh helper; calibration
    is not a substitute for it."""
    ident = Mumford.identity(ctx)
    mu_rows = [pairing_mu(ident), pairing_mu(D0)]
    if mu_rows != [[1], [0, -1]]:
        raise ConfigError(
            f"toy batch: pairing_mu rows {mu_rows} != [[1], [0, -1]] "
            f"(mu=1, mu=-z); D0 config does not give mu(D0) = -z -- "
            f"fix --d0-a/--d0-b, do not run the toy batch on other mus")
    assert_trustworthy(ident, "toy batch mu=1")
    assert_trustworthy(D0, "toy batch mu=-z")
    vecs = pairing_fn([ident, D0])
    if len(vecs) != 2:
        raise CalibrationError(
            f"toy batch: pairing_fn returned {len(vecs)} vecs, want 2")
    vecs = [_check_bitvec(v, 2 * selmer.t + 1, "toy vec") for v in vecs]
    zero = tuple(0 for _ in range(2 * selmer.t + 1))
    expected = [zero, selmer.sigma_d0]
    labels = ["vec(mu=1)", "vec(mu=-z)"]
    failures = [f"{lab}={list(v)} != expected {list(e)}"
                for lab, v, e in zip(labels, vecs, expected) if v != e]
    result = {
        "mu_rows": mu_rows,
        "vec_mu_1": list(vecs[0]), "expected_mu_1": list(zero),
        "vec_mu_minus_z": list(vecs[1]),
        "expected_mu_minus_z": list(selmer.sigma_d0),
        "pass": not failures,
    }
    if failures:
        raise CalibrationError(
            "toy batch FAILED (stop; GP helper / testCoeffs / pairing "
            "normalisation mismatch, do not run calibration or tree): "
            + "; ".join(failures))
    return result


@dataclass
class NodeRecord:
    index: int
    parent: Optional[int]
    coset: str            # "0" or "D0"
    depth: int
    rep_y: int
    mumford: Mumford
    vec: BitVec
    divisible: bool
    half_verified: bool   # Q at this level was verified as a half
    half_verification: str = "root"  # cert method, or "root" at depth 0
    cert_residual_min_abs_prec: Optional[int] = None
    terminal: bool = False

@dataclass
class TreeResult:
    nodes: List[NodeRecord]
    Y: List[BitVec]                       # sorted, deduped union
    Y_per_representative: List[List[BitVec]]
    depth: int
    terminal_indices: List[int]
    constancy: bool


def run_tree(reps: List[Tuple[int, Mumford]], D0: Mumford,
             pairing_fn: Callable[[List[Mumford]], List[BitVec]],
             halve_fn: Callable[[Mumford], Tuple[Mumford, HalfCert]]
             = halve_certified,
             depth_cap: int = DEFAULT_DEPTH_CAP,
             sigma_d0: Optional[BitVec] = None) -> TreeResult:
    """Lemma 2.4 recursion, level-batched pairing across live branches.
    Start Q = i(P_y); each level contributes vec(Q), vec(Q+D0) to Y;
    descend via the half of the divisible coset; terminate when both
    cosets have nonzero vectors.  halve_fn must return (half, HalfCert);
    the tree re-verifies the certificate against (half_input, half) by
    multiplication only (stage=verify) -- a mismatched or uncertified
    half is a failed node, never exported as data.  Depth-cap hit
    raises DepthCapExceeded with partial nodes (reported FAIL, never
    silently truncated Y)."""
    if not reps:
        raise ConfigError("run_tree: no disk representatives")
    if depth_cap < 0:
        raise ConfigError(f"depth_cap must be >= 0, got {depth_cap}")
    states = [{
        "y": y, "Q": P, "depth": 0, "parent": None, "path": "root",
        "half_verified": False, "half_verification": "root",
        "cert_residual_min_abs_prec": None, "Y": set(), "done": False,
        "terminal_indices": [],
    } for (y, P) in reps]
    nodes: List[NodeRecord] = []
    max_depth = 0
    while any(not st["done"] for st in states):
        live = [st for st in states if not st["done"]]
        # Trust floor BEFORE pairing consumption, for Q and Q + D0 alike
        # (repricing SS1.1/SS2: the old code checked only the half, after
        # the parent's pairing vector was already consumed, and never
        # checked Q + D0 or calibration classes).  Q is checked before
        # forming Q + D0, whose Cantor add can fail messily at low
        # precision instead of refusing cleanly.
        classes: List[Mumford] = []
        for st in live:
            # Per-node loss logging (SS4.1) BEFORE trust check / add /
            # pairing consumption, so every abort below is preceded by
            # (and its FAIL line carries) rep/depth/path/deg_a/
            # min_abs_prec/loss_from_N for the node that tripped it.
            _log_node("pairing", st["y"], st["depth"], st["path"],
                      st["Q"], "coset=0")
            try:
                assert_trustworthy(
                    st["Q"], f"tree Q rep y={st['y']} depth={st['depth']}")
            except HalvingError as exc:
                raise _fail_at_node(exc, "pairing", st["y"], st["depth"],
                                    st["path"], st["Q"])
            classes.append(st["Q"])
            try:
                q_plus = mumford_add(st["Q"], D0)
            except HalvingError as exc:
                # Q+D0 never formed (e.g. invariant unverifiable): Q's
                # fields identify the node; the invariant message
                # carries the failing a/b vals/abs_precs.
                raise _fail_at_node(exc, "pairing", st["y"], st["depth"],
                                    st["path"], st["Q"])
            classes.append(q_plus)
            _log_node("pairing", st["y"], st["depth"], st["path"],
                      q_plus, "coset=D0")
            try:
                assert_trustworthy(
                    q_plus,
                    f"tree Q+D0 rep y={st['y']} depth={st['depth']}")
            except HalvingError as exc:
                raise _fail_at_node(exc, "pairing", st["y"], st["depth"],
                                    st["path"], q_plus)
        try:
            vecs = pairing_fn(classes)
        except HalvingError as exc:
            # Batch failure is not attributable to one node: emit one
            # FAIL line per class in the batch, each with its fields,
            # then re-raise the original error unchanged.
            for i, st in enumerate(live):
                for coset, C in (("0", classes[2 * i]),
                                 ("D0", classes[2 * i + 1])):
                    print(f"FAIL stage=pairing "
                          f"{_node_fields(st['y'], st['depth'], st['path'], C)} "
                          f"coset={coset} :: batch pairing failed: {exc}",
                          file=sys.stderr, flush=True)
            raise
        if len(vecs) != len(classes):
            raise PairingError(
                f"pairing_fn returned {len(vecs)} vecs for "
                f"{len(classes)} classes")
        dim = len(sigma_d0) if sigma_d0 is not None else len(vecs[0])
        vecs = [_check_bitvec(v, dim, "tree pairing vec") for v in vecs]
        for i, st in enumerate(live):
            Q = st["Q"]
            Q_plus = classes[2 * i + 1]
            vec_q, vec_qd = vecs[2 * i], vecs[2 * i + 1]
            _log_node("pairing_result", st["y"], st["depth"], st["path"],
                      Q, f"coset=0 vec={list(vec_q)}")
            _log_node("pairing_result", st["y"], st["depth"], st["path"],
                      Q_plus, f"coset=D0 vec={list(vec_qd)}")
            if sigma_d0 is not None:
                expect = tuple(x ^ y for x, y in zip(vec_q, sigma_d0))
                if vec_qd != expect:
                    raise _fail_at_node(PairingError(
                        f"pairing homomorphism check failed: vec(Q+D0)="
                        f"{list(vec_qd)} != vec(Q)+sigmaD0={list(expect)}; "
                        f"normalisation/coordinate drift -- stop"),
                        "pairing", st["y"], st["depth"], st["path"], Q)
            max_depth = max(max_depth, st["depth"])
            idx_q = len(nodes)
            zero = tuple(0 for _ in range(dim))
            node_q = NodeRecord(
                index=idx_q, parent=st["parent"], coset="0",
                depth=st["depth"], rep_y=st["y"], mumford=Q, vec=vec_q,
                divisible=(vec_q == zero),
                half_verified=st["half_verified"],
                half_verification=st["half_verification"],
                cert_residual_min_abs_prec=
                st["cert_residual_min_abs_prec"])
            node_qd = NodeRecord(
                index=idx_q + 1, parent=st["parent"], coset="D0",
                depth=st["depth"], rep_y=st["y"], mumford=Q_plus,
                vec=vec_qd, divisible=(vec_qd == zero),
                half_verified=st["half_verified"],
                half_verification=st["half_verification"],
                cert_residual_min_abs_prec=
                st["cert_residual_min_abs_prec"])
            nodes.extend([node_q, node_qd])
            st["Y"].add(vec_q)
            st["Y"].add(vec_qd)
            if vec_q != zero and vec_qd != zero:
                node_q.terminal = node_qd.terminal = True
                st["terminal_indices"].extend([idx_q, idx_q + 1])
                st["done"] = True
                continue
            if st["depth"] >= depth_cap:
                raise _fail_at_node(DepthCapExceeded(
                    f"depth cap {depth_cap} hit with a divisible coset "
                    f"(vec(Q)={list(vec_q)}, vec(Q+D0)={list(vec_qd)}, "
                    f"Q+D0 deg_a={Q_plus.deg_a} "
                    f"min_abs_prec={Q_plus.min_abs_prec()} "
                    f"loss_from_N={Q_plus.loss_from_N()}); reported FAIL "
                    f"with partial path, Y not silently truncated",
                    nodes=nodes,
                    y_per_representative=[sorted(s["Y"]) for s in states]),
                    "pairing", st["y"], st["depth"], st["path"], Q)
            if vec_q == zero and vec_qd == zero:
                raise _fail_at_node(PairingError(
                    "both cosets Q and Q+D0 divisible; with sigmaD0 != 0 "
                    "this contradicts vec(Q+D0)=vec(Q)+sigmaD0, so pairing "
                    "coordinates are inconsistent -- stop (if sigmaD0==0 "
                    "the recursion needs a policy this driver does not "
                    "invent)"),
                    "pairing", st["y"], st["depth"], st["path"], Q)
            if vec_q == zero:
                half_input, parent_idx, coset = Q, idx_q, "0"
            else:
                half_input, parent_idx, coset = Q_plus, idx_q + 1, "D0"
            _log_node("halve", st["y"], st["depth"], st["path"],
                      half_input, f"coset={coset} role=input")
            try:
                half, cert = halve_fn(half_input)
            except HalvingError as exc:
                raise _fail_at_node(exc, "halve", st["y"], st["depth"],
                                    st["path"], half_input)
            except (TypeError, ValueError) as exc:
                raise _fail_at_node(HalvingVerificationError(
                    f"halve_fn must return (half, HalfCert), got "
                    f"un-unpackable result ({exc}); an uncertified half "
                    f"is never accepted"), "halve", st["y"], st["depth"],
                    st["path"], half_input)
            _log_node("halve", st["y"], st["depth"], st["path"], half,
                      f"coset={coset} role=half")
            # Mandatory per-node certificate re-verification, no flag to
            # skip (spec SS4.4): multiplication-only residuals mod 2^T,
            # replacing the Cantor double-back whose loss was the
            # binding amplifier.  stage=double no longer exists in logs;
            # pricing sheets must read the binding stage as
            # halve/verify/pairing.
            if not isinstance(cert, HalfCert):
                raise _fail_at_node(HalvingVerificationError(
                    f"halve_fn returned no HalfCert (got "
                    f"{type(cert).__name__}); an unverified half is "
                    f"never exported as data"), "verify", st["y"],
                    st["depth"], st["path"], half)
            _log_node("verify", st["y"], st["depth"], st["path"], half,
                      f"coset={coset} role=half_cert deg_w={cert.deg_w} "
                      f"residual_min_val={cert.residual_min_val} "
                      f"residual_min_abs_prec="
                      f"{cert.residual_min_abs_prec} "
                      f"method={cert.method} witness_min_abs_prec="
                      f"{cert.witness_min_abs_prec}")
            try:
                assert_trustworthy(
                    half, f"tree half rep y={st['y']} "
                          f"depth={st['depth']}")
                cert = verify_half_cert(half_input, half, cert)
            except HalvingError as exc:
                raise _fail_at_node(exc, "verify", st["y"], st["depth"],
                                    st["path"], half)
            st["Q"] = half
            st["parent"] = parent_idx
            st["path"] = f"{st['path']}/{coset}"
            st["depth"] += 1
            st["half_verified"] = True
            st["half_verification"] = cert.method
            st["cert_residual_min_abs_prec"] = \
                cert.residual_min_abs_prec
    Y_per = [sorted(st["Y"]) for st in states]
    Y_union = sorted(set().union(*[set(y) for y in Y_per])) if Y_per else []
    constancy = all(y == Y_per[0] for y in Y_per)
    return TreeResult(
        nodes=nodes, Y=Y_union, Y_per_representative=Y_per,
        depth=max_depth,
        terminal_indices=[i for st in states
                          for i in st["terminal_indices"]],
        constancy=constancy)


# ---------------------------------------------------------------------------
# Export writer (plan SS5).  Plain JSON, no `json` header line; Mumford
# coefficients as padic dicts with unit as string (JSON numbers lose
# precision above 2^53 and N exceeds that from C13 on), plus mod-2^N
# integer strings when the node happens to be integral.
# ---------------------------------------------------------------------------

def _code_sha256() -> str:
    try:
        return hashlib.sha256(Path(__file__).read_bytes()).hexdigest()
    except OSError:
        return "unknown"


def _scaled_residue_strings(coeffs, scale_exp: int, N: int) -> List[str]:
    """String residues in [0, 2^N) of 2^scale_exp * coeff.  Caller picks
    scale_exp >= -min valuation over the node's a and b coefficients, so
    every shifted coefficient is integral; zero-at-precision coefficients
    export as "0" (their padic dict records the abs_prec to which that
    zero is known -- digits above min_abs_prec are never trustworthy,
    for integral rows either)."""
    out = []
    for c in coeffs:
        if c.val is None or c.val + scale_exp >= N:
            out.append("0")
        else:
            out.append(str((c.unit << (c.val + scale_exp)) % (1 << N)))
    return out


def _node_to_json(node: NodeRecord) -> dict:
    """Node row, dual-spelled for the verifier (c13_q_verify.md SS4.6):
    pairingVector alongside pairing_vec, and mumfordA/mumfordB always
    present as string-residue rows -- never null.  Non-integral nodes
    (reduced data at 2 need not be integral) are encoded explicitly:
    mumfordA/mumfordB are residues mod 2^N of 2^mumford_scale_exp times
    the coefficients, with mumford_scale_exp the smallest exponent
    clearing all denominators in a and b (0 iff integral, in which case
    mumfordA == a_coeffs_mod_2N).  The padic coefficient dicts remain
    authoritative; the scaled rows are the verifier-shape encoding and
    are recoverable given mumford_scale_exp + trustworthy_bits."""
    P = node.mumford
    vals = [c.val for c in list(P.a) + list(P.b) if c.val is not None]
    scale_exp = max(0, -min(vals)) if vals else 0
    mumford_a = _scaled_residue_strings(P.a, scale_exp, P.ctx.N)
    mumford_b = _scaled_residue_strings(P.b, scale_exp, P.ctx.N)
    return {
        "index": node.index,
        "parent": node.parent,
        "coset": node.coset,
        "depth": node.depth,
        "rep_y": node.rep_y,
        "a_coeffs_padic": P.a_coeff_dicts(),
        "b_coeffs_padic": P.b_coeff_dicts(),
        "integral": P.is_integral(),
        "mumfordA": mumford_a,
        "mumfordB": mumford_b,
        "mumford_scale_exp": scale_exp,
        "mumford_encoding": ("mumfordA/mumfordB = (2^mumford_scale_exp * "
                             "coeff) mod 2^N as strings; scale_exp=0 iff "
                             "integral; a_coeffs_padic/b_coeffs_padic "
                             "authoritative"),
        "a_coeffs_mod_2N": mumford_a if P.is_integral() else None,
        "b_coeffs_mod_2N": mumford_b if P.is_integral() else None,
        "pairing_vec": list(node.vec),
        "pairingVector": list(node.vec),
        "divisible": node.divisible,
        "half_verified": node.half_verified,
        "halfVerified": node.half_verified,
        "half_verification": node.half_verification,
        "cert_residual_min_abs_prec": node.cert_residual_min_abs_prec,
        # Explicitly false: no Cantor double was computed (v7 cert
        # verification); a true flag would be a false claim to the
        # verifier.  Legacy v6 exports keep their doubling meaning.
        "doubling_verified": False,
        "terminal": node.terminal,
        "guard_bits_consumed": P.guard_bits_consumed(),
        "loss_from_N": P.loss_from_N(),
        "trustworthy_bits": P.min_abs_prec(),
        "trust_floor": P.ctx.trust_floor,
    }


def _newton_cert_ok(newton_cert, t: int) -> bool:
    """True only for an actual Newton cert dict with e=2t-1, f=1 and
    exactly one prime above 2 (any of the count spellings).  A non-None
    but malformed cert is not ok and must not earn the verified flag."""
    if not isinstance(newton_cert, dict):
        return False
    count = next((newton_cert[k] for k in
                  ("nprimes", "nPrimes", "count", "numPrimes")
                  if k in newton_cert), None)
    return (newton_cert.get("e") == 2 * t - 1
            and newton_cert.get("f") == 1 and count == 1)


def _export_newton_cert(newton_cert):
    """Newton cert with every count spelling the verifier accepts
    (SS4.5), values copied from whichever spelling arrived; nothing is
    fabricated when no count is present."""
    if not isinstance(newton_cert, dict):
        return newton_cert
    out = dict(newton_cert)
    count = next((out[k] for k in ("nprimes", "nPrimes", "count",
                                   "numPrimes") if k in out), None)
    if count is not None:
        for k in ("nprimes", "nPrimes", "count", "numPrimes"):
            out[k] = count
    return out


def _derive_grh_iso(selmer: SelmerData):
    """(grh, iso_used) from Selmer provenance, conservatively: GRH in
    inherited flags -> True; bnfcertify=1 in flags (certified field/
    units) -> False; isoUsed integer field (top-level or stollSigma)
    or isoUsed=<n> in flags -> that n.  Anything else -> None
    (unknown in the RESULT line), never a fabricated 0."""
    flags_text = " ".join(selmer.inherited_flags)
    if "GRH" in flags_text:
        grh: Optional[bool] = True
    elif "bnfcertify=1" in flags_text:
        grh = False
    else:
        grh = None
    iso_used = None
    for src in (selmer.raw, selmer.sigma):
        if isinstance(src, dict) and isinstance(src.get("isoUsed"), int) \
                and not isinstance(src.get("isoUsed"), bool):
            iso_used = src["isoUsed"]
            break
    if iso_used is None:
        m = re.search(r"isoUsed=(\d+)", flags_text)
        if m:
            iso_used = int(m.group(1))
    return grh, iso_used


def build_export(*, selmer: SelmerData, branch: str, disk_mod: int,
                 disk_residue: int, reps_y: List[int], sqrt_sign: int,
                 d0: Mumford, N: int, guard: int, depth_cap: int,
                 calibration: dict, tree: TreeResult,
                 newton_cert: Optional[dict],
                 stability: Optional[bool],
                 constancy_at_mod: Optional[int],
                 partition_union_allowed: bool,
                 validation_only: bool,
                 pari_version: Optional[str],
                 runtime_seconds: Optional[float],
                 grh: Optional[bool] = None,
                 iso_used: Optional[int] = None,
                 synthetic: bool = False) -> dict:
    """Assemble the SS5 export dict.  cond2 is recomputed here by F2 code;
    acceptance.overall is False unless calibration, N-stability, constancy
    (or explicitly allowed partition union), depth < cap, Newton cert and
    empty excluded list all hold.  Unknown stability/Newton data is
    exported as unverified, never upgraded."""
    cond2, excluded, basis = cond2_evaluate(tree.Y, selmer.sigma_matrix,
                                            selmer.sigma_d0)
    tag = "q_computed_validation" if validation_only else "q_computed"
    constancy_ok = tree.constancy or partition_union_allowed
    newton_ok = _newton_cert_ok(newton_cert, selmer.t)
    acceptance = {
        "calibration_pass": bool(calibration.get("pass")),
        "N_stability": stability,
        "constancy_or_partition_union": constancy_ok,
        "depth_lt_cap": tree.depth < depth_cap,
        "newton_cert_ok": newton_ok,
        "excluded_empty": len(excluded) == 0,
    }
    acceptance["overall"] = all(
        acceptance[k] is True for k in
        ("calibration_pass", "N_stability", "constancy_or_partition_union",
         "depth_lt_cap", "newton_cert_ok", "excluded_empty"))
    # SS4.8: unverified spellings must not contain the verified
    # substrings, and verified spellings require the leg to actually
    # hold (stability True, not merely not-None; a well-formed Newton
    # cert; constancy at a named modulus) -- a substring-checking
    # verifier must fail these exports, not pass them as verified.
    if tree.constancy and constancy_at_mod is not None:
        constancy_flag = (f"Q-CONSTANCY-COR3.2-labelled "
                          f"constancy_at_mod={constancy_at_mod}")
    elif not tree.constancy:
        constancy_flag = ("Q-PARTITION-UNION representatives-as-partition; "
                          "Cor3.2 S1b labelled, not computed")
    else:
        constancy_flag = ("Q-CONSTANCY-UNVERIFIED constancy claimed "
                          "without a modulus")
    flags = [
        f"HALVING-PRECISION-N={N}/{N+10}" if stability is True
        else f"HALVING-PRECISION-UNVERIFIED N={N}/{N+10} "
             f"stability={stability}",
        constancy_flag,
        "J_Q2_2TORSION-ZERO" if newton_ok
        else "J_Q2_2TORSION-UNVERIFIED",
    ]
    if grh is None or iso_used is None:
        derived_grh, derived_iso = _derive_grh_iso(selmer)
        if grh is None:
            grh = derived_grh
        if iso_used is None:
            iso_used = derived_iso
    if validation_only:
        flags.append("VALIDATION-ONLY-NOT-C7-GATE")
    if synthetic:
        flags.append("SYNTHETIC-SELF-TEST-ONLY-NOT-CURVE-DATA")
    flags.extend(selmer.inherited_flags)  # provenance copied, never upgraded
    export = {
        "header": {
            "t": selmer.t,
            "branch": branch,
            "synthetic": synthetic,
            "model": ("W^2 = g_t(Y), g_t = 1 + 4Y + ... + 4Y^(2t-1) "
                      "= 4R_{2t}(Y) - 3, W = 2x+1, genus g = t-1, "
                      "Mumford variable Y (not coordinate y)"),
            "disk_congruence": f"y == {disk_residue} (mod {disk_mod})",
            "disk_mod": disk_mod,
            "disk_residue": disk_residue,
            "representatives": reps_y,
            "sqrt_sign": sqrt_sign,
            "constancy_at_mod": constancy_at_mod if tree.constancy else None,
            "partition_used": None if tree.constancy else reps_y,
            "d0_mumford_a_coeffs_padic": d0.a_coeff_dicts(),
            "d0_mumford_b_coeffs_padic": d0.b_coeff_dicts(),
            "selmer_json": selmer.path,
            # SS4.2: the ONLY header key containing "sha256", so a
            # first-match sha256 lookup gets the Selmer hash, never the
            # code hash (code_hash below, algorithm named separately).
            "selmer_json_sha256": selmer.sha256,
            "testLabels": selmer.test_labels,
            # SS4.1: verbatim echo, coordinate-drift discipline.
            "testCoeffs": selmer.test_coeffs,
            "hilbert_implementation": "(a) global-lift nfhilbert via GP helper",
            "python_version": sys.version.split()[0],
            "pari_version": pari_version or "not-run",
            "N_pair": [N, N + 10],
            "guard": guard,
            "trust_floor_T": 2 * (2 * selmer.t - 1) + 10,
            "stoll_c": STOLL_C,
            "s_normalisation": ("s^2 = (-4)^(deg a_sf) a_sf(theta) in K2, "
                                "c=4 true (leading coeff of g_t); "
                                "squarefree pre-reduction applied; "
                                "collapsed d=gcd(a,g_t)=1 system"),
            "halve": ("Stoll Prop 5.1 collapsed (5.1), minimal monic w, "
                      "CRT r, hypothesis-certificate verified mod 2^T "
                      "(stoll51-cert-v1, no Cantor double; identity/"
                      "squarefree-only halves carry their own certs; "
                      "full cert witnesses are not exported -- the "
                      "verifier checks the claim's shape, independent "
                      "residual recomputation is future work)"),
            "depth_cap": depth_cap,
            "code_version": CODE_VERSION,
            "code_hash": _code_sha256(),
            "code_hash_algorithm": "sha256",
            "runtime_seconds": runtime_seconds,
            "grh": grh,
            "iso_used": iso_used,
        },
        "sigma": {
            "s": selmer.s,
            "kerSigmaDim": selmer.ker_sigma_dim,
            "rankSigma": selmer.rank_sigma,
            "sigmaMatrix": selmer.sigma_matrix,
            "sigmaD0": list(selmer.sigma_d0),
            "imSigmaBasis": [list(v) for v in basis],
            "pi2Gamma": [[0] * (2 * selmer.t + 1), list(selmer.sigma_d0)],
            "testLabels": selmer.test_labels,
            "testCoeffs": selmer.test_coeffs,
        },
        "newtonCert": _export_newton_cert(newton_cert),
        "calibration": calibration,
        "tree": [_node_to_json(n) for n in tree.nodes],
        "Y": [list(v) for v in tree.Y],
        "Y_per_representative": [[list(v) for v in y]
                                 for y in tree.Y_per_representative],
        "depth": tree.depth,
        "nu_terminal_node_indices": tree.terminal_indices,
        # SS4.4 verifier-canonical alias, identical value.
        "terminal_node_indices": list(tree.terminal_indices),
        "cond2": cond2,
        "cond2_tag": tag,
        "cond2_excluded_in_Y": [list(v) for v in excluded],
        # SS4.3 verifier-canonical alias, identical value.
        "excluded": [list(v) for v in excluded],
        "acceptance": acceptance,
        "provenanceFlags": flags,
    }
    if not tree.constancy:
        # SS4.7: partition keys present ONLY on the partition route --
        # a presence-checking verifier must not read constancy exports
        # as partition exports (or vice versa).
        export["header"]["partitionUsed"] = list(reps_y)
        export["partition"] = list(reps_y)
        export["partitionUsed"] = list(reps_y)
    return export


def write_export(path, export: dict, force: bool = False) -> None:
    p = Path(path)
    if p.exists() and not force:
        raise ConfigError(
            f"output {path} already exists; refusing to overwrite "
            f"without --force")
    p.write_text(json.dumps(export, indent=2, sort_keys=True) + "\n")


def format_result_line(export: dict) -> str:
    """Plan SS5 RESULT tokens.  Unknown GRH/isoUsed/stability are printed
    as `unknown`, never as a fabricated 0/1."""
    h = export["header"]
    acc = export["acceptance"]
    stable = acc["N_stability"]
    constancy = (f"mod{h['constancy_at_mod']}"
                 if h["constancy_at_mod"] is not None
                 else str(len(h["partition_used"] or [])))
    grh = "unknown" if h["grh"] is None else int(bool(h["grh"]))
    iso = "unknown" if h["iso_used"] is None else h["iso_used"]
    return (f"RESULT stoll_q t={h['t']} s={export['sigma']['s']} "
            f"cond2={int(bool(export['cond2']))} tag={export['cond2_tag']} "
            f"depth={export['depth']} |Y|={len(export['Y'])} "
            f"N={h['N_pair'][0]}/{h['N_pair'][1]} "
            f"stable={'unknown' if stable is None else int(bool(stable))} "
            f"constancy={constancy} "
            f"calib={int(bool(acc['calibration_pass']))} "
            f"GRH={grh} isoUsed={iso}")


# ---------------------------------------------------------------------------
# CLI driver
# ---------------------------------------------------------------------------

def _parse_int_list(s: str, what: str) -> List[int]:
    try:
        return [int(x) for x in s.split(",") if x.strip() != ""]
    except ValueError as exc:
        raise ConfigError(f"{what}: expected comma-separated integers, "
                          f"got {s!r}") from exc


def run_driver(args) -> int:
    started = time.time()
    # --- mode discipline (runbook SS3): toy / calibration-only write no
    # export and run no tree; refusing --output there prevents a toy or
    # calibration run being mistaken for a cond2 export. ---
    if args.toy_batch and args.calibration_only:
        raise ConfigError("--toy-batch and --calibration-only are "
                          "mutually exclusive")
    if (args.toy_batch or args.calibration_only) and (
            args.output or args.force or args.allow_partition_union
            or args.validation_only):
        raise ConfigError(
            "--toy-batch/--calibration-only write no export: "
            "--output/--force/--allow-partition-union/--validation-only "
            "must not be given")
    # --- config / Selmer validation (plan SS4 gate 1, SS9 pre-flight) ---
    if args.t is None or not args.selmer_json or args.N is None:
        raise ConfigError(
            "required config: --t --selmer-json --N (plus disk/output "
            "config below for calibration/tree modes)")
    if not args.toy_batch and (not args.disk_reps
                               or args.disk_mod is None
                               or args.disk_residue is None
                               or (not args.calibration_only
                                   and not args.output)):
        raise ConfigError(
            "required config: --t --selmer-json --disk-mod --disk-residue "
            "--disk-reps --N --output (disk is explicit config, never a "
            "Branch-B default silently applied to Branch A; "
            "--calibration-only drops --output, --toy-batch drops disk)")
    data, sha = load_selmer_json(args.selmer_json)
    selmer = validate_selmer(data, sha, args.selmer_json, args.t)
    ctx = CurveContext(t=args.t, N=args.N, guard=args.guard)
    if args.N < ctx.precision_floor:
        raise ConfigError(
            f"N={args.N} below precision floor max(2e+guard,T)="
            f"{ctx.precision_floor} (e={ctx.e}, guard={args.guard}); "
            f"refusing (plan SS3)")
    reps_y = ([] if args.toy_batch
              else _parse_int_list(args.disk_reps, "--disk-reps"))
    if not args.toy_batch and not reps_y:
        raise ConfigError("--disk-reps is empty")
    for y in reps_y:
        if y % args.disk_mod != args.disk_residue % args.disk_mod:
            raise ConfigError(
                f"representative y={y} does not satisfy y == "
                f"{args.disk_residue} (mod {args.disk_mod})")
    d0_a = _parse_int_list(args.d0_a, "--d0-a")
    d0_b = _parse_int_list(args.d0_b, "--d0-b")
    # Representative points + D0 at working precision (gate 3: W_y^2 check
    # is asserted inside representative_point).
    reps = [(y, representative_point(ctx, y, args.sqrt_sign)[0])
            for y in reps_y]
    D0 = d0_mumford(ctx, d0_a, d0_b)
    mode = ("toy_batch" if args.toy_batch
            else "calibration_only" if args.calibration_only else "tree")
    print(f"stoll_q preflight t={args.t} s={selmer.s} "
          f"kerDim={selmer.ker_dim} "
          f"kerSigmaDim={selmer.ker_sigma_dim} "
          f"rankSigma={selmer.rank_sigma} sigmaD0_nonzero=1 "
          f"mode={mode} "
          f"cond2_tag={'q_computed_validation' if args.validation_only else 'q_computed'} "
          f"N={args.N} floor={ctx.precision_floor} reps={reps_y}")
    # --- TODO gates, checked before any CAS slot is consumed ---
    helper = Path(args.gp_helper) if args.gp_helper else \
        Path(__file__).with_name("stoll_halving_hilbert.gp")
    if not helper.is_file():
        raise TodoGateError(
            f"TODO GP-HELPER: {helper} does not exist; pairing vectors "
            f"cannot be computed and calibration/tree must not start.  "
            f"No export written.")
    assert HALVE_IMPLEMENTED
    # GP-HELPER-UNEXECUTED discipline (header): first GP use must be the
    # toy mu=1 / mu=-z batch through GpPairingOracle, not a tree batch.
    # The trust-floor check inside the oracle/calibrate/run_tree aborts
    # before pairing consumption if N is under-priced for actual loss.
    print(f"stoll_q trust_floor T={ctx.trust_floor} N={args.N} "
          f"loss_budget={args.N - ctx.trust_floor} "
          f"(repricing: C7 priced N=90/100, C13 per SS2.2 formula)")
    oracle = GpPairingOracle(selmer, helper, timeout=args.gp_timeout)
    if args.toy_batch:
        toy = check_toy_batch(selmer, ctx, D0, oracle)
        newton = oracle.newton_cert or {}
        print(f"RESULT stoll_q_toy t={args.t} s={selmer.s} "
              f"mu1_zero=1 mu_minus_z_sigmaD0=1 "
              f"newton_e={newton.get('e')} newton_f={newton.get('f')} "
              f"nprimes={newton.get('nprimes')} pass={int(toy['pass'])} "
              f"runtime_seconds={time.time() - started:.3f}")
        return 0
    calibration = calibrate(reps[0][1], reps_y[0], D0, selmer, oracle)
    if args.calibration_only:
        newton = oracle.newton_cert or {}
        print(f"RESULT stoll_q_calibration t={args.t} s={selmer.s} "
              f"y0={reps_y[0]} calib=1 N={args.N} "
              f"newton_e={newton.get('e')} newton_f={newton.get('f')} "
              f"nprimes={newton.get('nprimes')} "
              f"runtime_seconds={time.time() - started:.3f}")
        return 0
    tree = run_tree(reps, D0, oracle, halve_certified,
                    depth_cap=args.depth_cap,
                    sigma_d0=selmer.sigma_d0)
    # N -> N+10 stability rerun (plan SS3): Y, depth, node vecs identical.
    ctx2 = CurveContext(t=args.t, N=args.N + 10, guard=args.guard)
    reps2 = [(y, representative_point(ctx2, y, args.sqrt_sign)[0])
             for y in reps_y]
    D0_2 = d0_mumford(ctx2, d0_a, d0_b)
    calibrate(reps2[0][1], reps_y[0], D0_2, selmer, oracle)
    tree2 = run_tree(reps2, D0_2, oracle, halve_certified,
                     depth_cap=args.depth_cap,
                     sigma_d0=selmer.sigma_d0)
    stability = (tree.Y == tree2.Y and tree.depth == tree2.depth
                 and [n.vec for n in tree.nodes]
                 == [n.vec for n in tree2.nodes])
    if not stability:
        raise HalvingError(
            "precision instability: Y/depth/node vecs differ between "
            f"N={args.N} and N={args.N+10}; raise N once (+20) and rerun "
            "per plan SS7, do not export a PASS")
    if not tree.constancy and not args.allow_partition_union:
        raise TodoGateError(
            "TODO CONSTANCY-SUBDIVISION: Y differs across representatives "
            f"{reps_y}; subdivide the disk or rerun with "
            "--allow-partition-union to export the union over the "
            "partition actually used.  No PASS export written.")
    export = build_export(
        selmer=selmer, branch=args.branch, disk_mod=args.disk_mod,
        disk_residue=args.disk_residue, reps_y=reps_y,
        sqrt_sign=args.sqrt_sign, d0=D0, N=args.N, guard=args.guard,
        depth_cap=args.depth_cap, calibration=calibration, tree=tree,
        newton_cert=oracle.newton_cert, stability=stability,
        constancy_at_mod=args.disk_mod if tree.constancy else None,
        partition_union_allowed=args.allow_partition_union,
        validation_only=args.validation_only,
        pari_version=oracle.pari_version,
        runtime_seconds=time.time() - started)
    write_export(args.output, export, force=args.force)
    print(format_result_line(export))
    return 0 if export["acceptance"]["overall"] else 4


def build_arg_parser() -> argparse.ArgumentParser:
    ap = argparse.ArgumentParser(
        description="Stoll cond2 halving driver (see module header; "
                    "halve: Stoll 5.1 c=4 collapsed; GP helper protocol "
                    "reconciled but helper unexecuted")
    ap.add_argument("--self-test", action="store_true",
                    help="run light unit/self-tests (no GP, no Lean)")
    ap.add_argument("--t", type=int)
    ap.add_argument("--selmer-json")
    ap.add_argument("--disk-mod", type=int)
    ap.add_argument("--disk-residue", type=int)
    ap.add_argument("--disk-reps", help="comma-separated y representatives")
    ap.add_argument("--N", type=int)
    ap.add_argument("--guard", type=int, default=DEFAULT_GUARD)
    ap.add_argument("--depth-cap", type=int, default=DEFAULT_DEPTH_CAP)
    ap.add_argument("--output")
    ap.add_argument("--branch", default="unspecified")
    ap.add_argument("--sqrt-sign", type=int, default=1, choices=[1, -1])
    ap.add_argument("--d0-a", default="0,1")
    ap.add_argument("--d0-b", default="1")
    ap.add_argument("--gp-helper")
    ap.add_argument("--gp-timeout", type=int, default=3600)
    ap.add_argument("--validation-only", action="store_true")
    ap.add_argument("--toy-batch", action="store_true",
                    help="GP-helper toy gate only: mu=1 -> zero vec, "
                         "mu=-z -> sigmaD0 (no disk, no tree, no export)")
    ap.add_argument("--calibration-only", action="store_true",
                    help="calibration batch only (no tree, no export)")
    ap.add_argument("--allow-partition-union", action="store_true")
    ap.add_argument("--force", action="store_true")
    return ap


def main(argv=None) -> int:
    args = build_arg_parser().parse_args(argv)
    if args.self_test:
        return run_self_tests()
    try:
        return run_driver(args)
    except TodoGateError as exc:
        print(f"TODO-GATE: {exc}", file=sys.stderr)
        return 3
    except (ConfigError, SelmerValidationError) as exc:
        print(f"CONFIG/VALIDATION ERROR: {exc}", file=sys.stderr)
        return 2
    except HalvingError as exc:
        print(f"FAIL: {exc}", file=sys.stderr)
        return 4


# ---------------------------------------------------------------------------
# Self-tests (plan SS8, adapted: GP-dependent items test parser/interface
# only; tree logic is tested under synthetic oracles, halve() itself
# labelled synthetic -- no curve claim).  Light Python only, no GP run.
# ---------------------------------------------------------------------------

def _synthetic_selmer_dict(t=7, s_cols=None):
    dim = 2 * t + 1
    sigma_d0 = [0] * dim
    sigma_d0[11] = 1
    if s_cols is None:
        matrix = [[sigma_d0[i]] for i in range(dim)]
        ker = 0
    else:
        matrix = [[col[i] for col in s_cols] for i in range(dim)]
        ker = 0
    s = len(matrix[0])
    return {
        "t": t, "kerDim": s,
        "provenance": {"flags": "SYNTHETIC self-test provenance"},
        "stollSigma": {
            "prime": 2, "localDim": dim, "complete": True, "rankAug": dim,
            "testLabels": [f"synthetic_gamma_{j}" for j in range(dim)],
            "testCoeffs": [[["0", "1"]] * (2 * t - 1) for _ in range(dim)],
            "sigmaMatrix": matrix, "sigmaD0": sigma_d0,
            "d0Coords": [1] + [0] * (s - 1),
            "pairVec4MinusTheta": sigma_d0,
            "kerSigmaDim": ker, "cond1": True,
            "flags": "SYNTHETIC sigma flags",
        },
    }


def run_self_tests() -> int:
    rng = random.Random(20261219)
    passed = []

    def check(name, fn):
        result = fn()
        passed.append(name)
        print(f"SELF-TEST PASS {name}")
        return result

    # 1. Polynomial layer mod 2^40 + inv_unit + non-unit hard error.
    def test_poly():
        N = 40
        for _ in range(50):
            a = [rng.randrange(1 << N) for _ in range(rng.randrange(1, 9))]
            d = [rng.randrange(1 << N) for _ in range(rng.randrange(1, 5))] + [1]
            q, r = pdivmod(a, d, N)
            assert padd(pmul(q, d, N), r, N) == _ptrim(a, N)
            assert len(r) < len(d)
        # pgcd_ext with constructed common factor, monic polys.
        d = [3, 5, 1]
        u = [7, 1]
        v = [11, 13, 1]
        a, b = pmul(d, u, N), pmul(d, v, N)
        g, uu, vv = pgcd_ext(a, b, N)
        assert padd(pmul(uu, a, N), pmul(vv, b, N), N) == g
        assert pmod(a, g, N) == [] and pmod(b, g, N) == []
        for _ in range(50):
            x = rng.randrange(1 << N) | 1
            assert (x * inv_unit(x, N)) % (1 << N) == 1
        try:
            inv_unit(4, N, "test context")
            raise AssertionError("inv_unit(4) did not raise")
        except NonUnitError as exc:
            assert "test context" in str(exc)
        try:
            pdivmod([1, 2], [0, 2], N, "even lc test")
            raise AssertionError("pdivmod even lc did not raise")
        except NonUnitError:
            pass
    check("poly-mod-2N+inv_unit+nonunit-error", test_poly)

    # 2. Hensel sqrt.
    def test_hensel():
        for N in (10, 40, 50):
            for _ in range(20):
                a = (1 + 8 * rng.randrange(1 << (N - 3))) % (1 << N)
                x = hensel_sqrt_unit(a, N)
                assert (x * x) % (1 << N) == a
                assert x % 4 == 1
                assert ((-x) % (1 << N)) % 4 == 3
        try:
            hensel_sqrt_unit(3, 40)
            raise AssertionError("hensel_sqrt_unit(3) did not raise")
        except ConfigError:
            pass
    check("hensel-sqrt-unit+branch", test_hensel)

    # 3. Mumford Cantor on C7 model (t=7, N=40) + generic t=3.
    ctx = CurveContext(t=7, N=40, guard=10)
    P4, W4 = representative_point(ctx, 4)
    P12, _ = representative_point(ctx, 12)
    D0 = d0_mumford(ctx)
    ident = Mumford.identity(ctx)

    def test_mumford():
        assert (W4 * W4 - g_t_eval_int(7, 4)) % (1 << 40) == 0
        # i(P_4) + D0: a = Y(Y-4), b = 1 + ((W_4-1)/4) Y at guard precision.
        S = mumford_add(P4, D0)
        assert S.deg_a == 2
        assert S.a_residues()[1] == (1 << 40) - 4
        assert S.b[0].approx_eq(ctx.padic_int(1), ctx.zero_thresh)
        # Guard consumption from the /4 is tracked, not hidden.
        assert S.guard_bits_consumed() >= 1
        assert mumford_add(S, mumford_neg(D0)).approx_eq(P4)
        assert mumford_add(P4, mumford_neg(P4)).approx_eq(ident)
        two_P4 = mumford_double(P4)
        assert mumford_add(two_P4, mumford_neg(two_P4)).approx_eq(ident)
        # Associativity spot check (all invariants asserted in create()).
        lhs = mumford_add(mumford_add(P4, D0), P12)
        rhs = mumford_add(P4, mumford_add(D0, P12))
        assert lhs.approx_eq(rhs)
        # 2*D0 explicit: a = Y^2, b = 1 + 2Y.
        two_D0 = mumford_double(D0)
        assert two_D0.a_residues() == [0, 0, 1]
        assert two_D0.b_residues() == [1, 2]
        # Generic t: same identities at t=3 (genus 2), N=40.
        ctx3 = CurveContext(t=3, N=40, guard=10)
        p3, _ = representative_point(ctx3, 4)
        d03 = d0_mumford(ctx3)
        s3 = mumford_add(p3, d03)
        assert mumford_add(s3, mumford_neg(d03)).approx_eq(p3)
        assert mumford_add(p3, mumford_neg(p3)).approx_eq(
            Mumford.identity(ctx3))
    check("mumford-cantor-c7+t3-identities", test_mumford)

    # 4. pairing_mu rows (exact / congruent mod 2^N as documented).
    def test_pairing_mu():
        assert pairing_mu(ident) == [1]
        assert pairing_mu(D0) == [0, -1]                    # -z
        assert pairing_mu(P4) == [0, -1, 4]                # -z + 4z^2
        assert pairing_mu(mumford_double(D0)) == [1]        # mu(2D0)=1
        assert pairing_mu(mumford_add(P4, D0)) == [1, -4]  # 1 - 4z
        # Non-integral reduced data (9*D0, coeff valuation -5): row must
        # still be produced, denominators cleared by an even power of 2.
        acc = ident
        for _ in range(9):
            acc = mumford_add(acc, D0)
        assert not acc.is_integral()
        row = pairing_mu(acc)
        assert row and all(isinstance(c, int) for c in row)
    check("pairing-mu-rows", test_pairing_mu)

    # 5. F2 colspace / cond2.
    def test_f2():
        sigma = tuple(1 if i == 11 else 0 for i in range(15))
        matrix = [[sigma[i]] for i in range(15)]
        e0 = tuple(1 if i == 0 else 0 for i in range(15))
        cond2, excluded, basis = cond2_evaluate(
            [tuple([0] * 15), sigma, e0], matrix, sigma)
        assert cond2 and excluded == [] and len(basis) == 1
        # Planted excluded element with s=2.
        matrix2 = [[sigma[i], e0[i]] for i in range(15)]
        cond2, excluded, basis = cond2_evaluate([e0], matrix2, sigma)
        assert not cond2 and excluded == [e0] and len(basis) == 2
    check("f2-colspace-cond2+planted-excluded", test_f2)

    # 6. Selmer loader: strip json header, refuse missing, validate shape;
    #    real C7 JSON read-only if present beside this file.
    def test_selmer_loader():
        with tempfile.TemporaryDirectory() as td:
            p = Path(td) / "synthetic_selmer.json"
            p.write_text("json\n" + json.dumps(_synthetic_selmer_dict()))
            data, sha = load_selmer_json(p)
            sel = validate_selmer(data, sha, str(p), 7)
            assert sel.s == 1 and sel.rank_sigma == 1
            assert sel.sigma_d0[11] == 1 and sum(sel.sigma_d0) == 1
            try:
                load_selmer_json(Path(td) / "absent.json")
                raise AssertionError("missing Selmer JSON did not refuse")
            except ConfigError:
                pass
            bad = _synthetic_selmer_dict()
            bad["stollSigma"]["rankAug"] = 14
            try:
                validate_selmer(bad, sha, str(p), 7)
                raise AssertionError("rankAug mismatch did not raise")
            except SelmerValidationError:
                pass
            # Full-kernel gate: s=1 sigma with kerDim=3 is the t6 v2
            # vacuity shape and must refuse before any pairing slot.
            assert sel.ker_dim == sel.s == 1
            bad2 = _synthetic_selmer_dict()
            bad2["kerDim"] = 3
            try:
                validate_selmer(bad2, sha, str(p), 7)
                raise AssertionError("s != kerDim did not raise")
            except SelmerValidationError as exc:
                assert "s=1 != kerDim=3" in str(exc)
            bad3 = _synthetic_selmer_dict()
            bad3["stollSigma"]["d0Coords"] = [1, 0]
            try:
                validate_selmer(bad3, sha, str(p), 7)
                raise AssertionError("d0Coords length != s did not raise")
            except SelmerValidationError:
                pass
        real = Path(__file__).with_name("c7_selmer_export.json")
        if real.is_file():
            data, sha = load_selmer_json(real)
            sel = validate_selmer(data, sha, str(real), 7)
            assert sel.s == 1 and sel.ker_sigma_dim == 0
            assert sel.sigma_d0 == tuple(
                1 if i == 11 else 0 for i in range(15))
            print("SELF-TEST NOTE real c7_selmer_export.json validated "
                  "read-only (shape only; no pairing/GP run)")
    check("selmer-loader-strip-header+refuse-missing", test_selmer_loader)

    # 7. GP interface: HALV_* input generator + START/NEWTON/PAIRVEC/
    #    RESULT parser, reconciled to stoll_halving_hilbert.gp (no GP
    #    execution; helper itself remains unexecuted).
    def test_gp_interface():
        sel_dict = _synthetic_selmer_dict()
        test_coeffs = [[list(pair) for pair in row]
                       for row in sel_dict["stollSigma"]["testCoeffs"]]
        for j, row in enumerate(test_coeffs):
            row[0] = [str(j + 1), "1"]      # gamma rows must be nonzero
        test_coeffs[0][:3] = [["-1", "1"], ["3", "2"], ["1", "-2"]]
        gp_in = generate_gp_input(7, test_coeffs, [[1], [0, -1]])
        assert gp_in.startswith("HALV_T=7;\nHALV_TESTCOEFFS=[[")
        assert "[-1/1,3/2,-1/2,0/1," in gp_in   # num/den, sign normalised
        assert "halvingT" not in gp_in and "halvingMus" not in gp_in
        # mu rows zero-padded to exactly 2t-1 = 13 coefficients.
        assert ("HALV_MUS=[[" + ",".join(["1"] + ["0"] * 12) + "],["
                + ",".join(["0", "-1"] + ["0"] * 11) + "]];\n") in gp_in
        assert generate_gp_input(7, test_coeffs, []).endswith(
            "HALV_MUS=[];\n")
        bad_inputs = [
            (test_coeffs[:-1], [[1]], "test row count"),
            ([row[:-1] for row in test_coeffs], [[1]], "test row length"),
            ([[["0", "1"]] * 13] + test_coeffs[1:], [[1]], "zero gamma"),
            (test_coeffs, [[0]], "zero mu"),
            (test_coeffs, [[1] * 14], "mu row too long"),
            ([[["1", "0"]] + row[1:] for row in test_coeffs], [[1]],
             "zero denominator"),
        ]
        for bad_tc, bad_mus, why in bad_inputs:
            try:
                generate_gp_input(7, bad_tc, bad_mus)
                raise AssertionError(f"generator accepted {why}")
            except PairingError:
                pass

        def gp_text(nmu=2, e=13, idxs=(1, 2), ok=1, fail=False,
                    drop=()):
            vec0 = "[" + ",".join(["0"] * 15) + "]"
            vec1 = "[" + ",".join(
                "1" if i == 11 else "0" for i in range(15)) + "]"
            lines = {
                "START": f"START stoll_halving_hilbert t=7 nmu={nmu} "
                         f"ntest=15 deg=13",
                "NEWTON": f"NEWTON stoll_halving_hilbert t=7 prime=2 "
                          f"nprimes=1 e={e} f=1",
                "RESULT": f"RESULT stoll_halving_hilbert t=7 nmu={nmu} "
                          f"ntest=15 e={e} f=1 nprimes=1 ok={ok} "
                          f"elapsed_ms=42",
            }
            out = [lines["START"], lines["NEWTON"]]
            for idx, vec in zip(idxs, (vec0, vec1)):
                out.append(f"PAIRVEC idx={idx} vec={vec}")
            out.append("RESULT stoll_halving_hilbert FAIL synthetic"
                       if fail else lines["RESULT"])
            return "\n".join(
                ln for ln in out
                if not any(ln.startswith(d) for d in drop)) + "\n"

        vecs, newton = parse_pairing_output(gp_text(), 7, 2)
        assert vecs[0] == tuple([0] * 15) and vecs[1][11] == 1
        assert newton == {"nprimes": 1, "e": 13, "f": 1}
        vecs0, newton0 = parse_pairing_output(
            gp_text(nmu=0, idxs=()), 7, 0)
        assert vecs0 == [] and newton0["e"] == 13
        for bad_text, why in [
                (gp_text(idxs=(2, 1)), "order scramble"),
                (gp_text(idxs=(0, 1)), "0-based idx"),
                (gp_text(e=12), "wrong e"),
                (gp_text(nmu=3), "wrong nmu"),
                (gp_text(ok=0), "ok=0"),
                (gp_text(fail=True), "FAIL line"),
                (gp_text(drop=("START",)), "missing START"),
                (gp_text(drop=("NEWTON",)), "missing NEWTON"),
                (gp_text(drop=("RESULT",)), "missing RESULT"),
                (gp_text().replace("[0,0,", "[0,"), "short vec")]:
            try:
                parse_pairing_output(bad_text, 7, 2)
                raise AssertionError(f"parser accepted {why}")
            except PairingError:
                pass
    check("gp-halv-input-generator+pairvec-parser-synthetic",
          test_gp_interface)

    # 8. Calibration + tree logic under SYNTHETIC oracles (labelled;
    #    claims nothing about any curve), depth cap.  Tree runs at N=50:
    #    at N=40, 2*P4+D0 has min_abs_prec=35 < T=36 and the trust-floor
    #    check correctly aborts before pairing (repricing; test 13).
    sigma = tuple(1 if i == 11 else 0 for i in range(15))
    zero = tuple([0] * 15)
    e0 = tuple(1 if i == 0 else 0 for i in range(15))
    selmer = validate_selmer(_synthetic_selmer_dict(), "synthetic-sha",
                             "synthetic", 7)

    def test_calibration_and_tree_synthetic():
        def calib_oracle(classes):
            table = [(P4, sigma), (D0, sigma),
                     (mumford_add(P4, D0), zero)]
            out = []
            for C in classes:
                for known, vec in table:
                    if C.approx_eq(known):
                        out.append(vec)
                        break
                else:
                    raise AssertionError("synthetic oracle: unknown class")
            return out
        calib = calibrate(P4, 4, D0, selmer, calib_oracle)
        assert calib["pass"] is True
        try:
            calibrate(P4, 4, D0, selmer,
                      lambda classes: [zero, sigma, zero])
            raise AssertionError("bad calibration did not raise")
        except CalibrationError:
            pass
        # Tree at N=50 (see trust-floor note above): start Q0 = 2*P4
        # (synthetic vec 0), half = P4 (real certificate verification;
        # 2*P4 is squarefree-only, so real_cert method is that),
        # terminal level vec(P4)=e0, vec(P4+D0)=e0+sigma.
        ctx50 = CurveContext(t=7, N=50, guard=10)
        P4_50, _ = representative_point(ctx50, 4)
        D0_50 = d0_mumford(ctx50)
        ident50 = Mumford.identity(ctx50)
        two_P4 = mumford_double(P4_50)
        table = [(two_P4, zero),
                 (mumford_add(two_P4, D0_50), sigma),
                 (P4_50, e0),
                 (mumford_add(P4_50, D0_50), tuple(x ^ y for x, y in
                                                    zip(e0, sigma)))]
        def tree_oracle(classes):
            out = []
            for C in classes:
                for known, vec in table:
                    if C.approx_eq(known):
                        out.append(vec)
                        break
                else:
                    raise AssertionError("synthetic tree oracle: unknown")
            return out
        real_cert = halve_certified(two_P4)[1]
        assert real_cert.method == CERT_METHOD_SQUAREFREE
        def synthetic_halve(node):
            assert node.approx_eq(two_P4)
            return P4_50, real_cert
        tree = run_tree([(4, two_P4)], D0_50, tree_oracle, synthetic_halve,
                        depth_cap=40, sigma_d0=sigma)
        assert tree.depth == 1 and len(tree.nodes) == 4
        assert tree.Y == sorted([zero, sigma, e0,
                                  tuple(x ^ y for x, y in zip(e0, sigma))])
        assert tree.constancy is True
        assert tree.nodes[2].parent == 0
        assert tree.nodes[2].half_verified is True
        assert tree.nodes[2].half_verification == CERT_METHOD_SQUAREFREE
        assert tree.nodes[2].cert_residual_min_abs_prec >= 36
        assert tree.nodes[0].half_verification == "root"
        assert tree.terminal_indices == [2, 3]
        # Depth cap: identity is divisible forever under synthetic oracle.
        def cap_oracle(classes):
            return [zero if C.approx_eq(ident50) else sigma
                    for C in classes]
        ident_cert = halve_certified(ident50)[1]
        try:
            run_tree([(4, ident50)], D0_50, cap_oracle,
                     lambda node: (ident50, ident_cert),
                     depth_cap=2, sigma_d0=sigma)
            raise AssertionError("depth cap did not raise")
        except DepthCapExceeded as exc:
            assert len(exc.nodes) == 6  # depths 0,1,2 recorded, no truncation
        # Wrong half must be caught by mandatory certificate
        # re-verification at stage=verify (real cert, wrong half).
        try:
            run_tree([(4, two_P4)], D0_50, tree_oracle,
                     lambda node: (D0_50, real_cert),
                     depth_cap=40, sigma_d0=sigma)
            raise AssertionError("wrong half was not caught")
        except HalvingVerificationError:
            pass
        # Regression (t6 prod N=610 EXIT:4): run_driver tree mode passed
        # bare halve() (returns Mumford only) as halve_fn, which must
        # return (half, HalfCert).  Synthetic oracles above cannot catch
        # prod wiring, so pin both run_driver call sites (main tree and
        # N+10 stability tree) to halve_certified.
        _src = Path(__file__).read_text()
        _driver = _src.split("def run_driver", 1)[1].split(
            "def build_arg_parser", 1)[0]
        assert _driver.count("oracle, halve_certified,") == 2, (
            "run_driver must pass halve_certified (not halve) to both "
            "run_tree calls")
        assert "oracle, halve," not in _driver
        return calib, tree
    calib, tree = check(
        "calibration+tree-SYNTHETIC-oracles",
        test_calibration_and_tree_synthetic)

    # 9. Export writer synthetic: shape, string coeffs, cond2 recompute,
    #    planted excluded => cond2 false, acceptance never overall-true
    #    with unverified stability/Newton data.
    def test_export_synthetic():
        export = build_export(
            selmer=selmer, branch="B", disk_mod=8, disk_residue=4,
            reps_y=[4], sqrt_sign=1, d0=D0, N=40, guard=10, depth_cap=40,
            calibration=calib, tree=tree, newton_cert=None, stability=None,
            constancy_at_mod=8, partition_union_allowed=False,
            validation_only=True, pari_version=None, runtime_seconds=0.0,
            synthetic=True)
        assert export["header"]["stoll_c"] == 4
        assert export["header"]["trust_floor_T"] == 36
        assert all("loss_from_N" in node for node in export["tree"])
        assert export["cond2"] is True
        # v7 half-verification export shape: cert keys present, no
        # doubling claim anywhere (no double was computed).
        assert "stoll51-cert-v1" in export["header"]["halve"]
        assert "no Cantor double" in export["header"]["halve"]
        for node in export["tree"]:
            assert node["doubling_verified"] is False
            assert node["halfVerified"] == node["half_verified"]
            assert "half_verification" in node
            assert "cert_residual_min_abs_prec" in node
        assert export["tree"][2]["half_verified"] is True
        assert half_verification_accepted(export["tree"][2], 36)
        assert export["cond2_tag"] == "q_computed_validation"
        assert export["acceptance"]["overall"] is False  # unverified legs
        assert "VALIDATION-ONLY-NOT-C7-GATE" in export["provenanceFlags"]
        assert all(isinstance(c["unit"], str)
                   for node in export["tree"]
                   for c in node["a_coeffs_padic"])
        line = format_result_line(export)
        assert line.startswith("RESULT stoll_q t=7 s=1 cond2=1 "
                               "tag=q_computed_validation")
        assert "stable=unknown" in line and "GRH=unknown" in line
        with tempfile.TemporaryDirectory() as td:
            out = Path(td) / "export.json"
            write_export(out, export)
            loaded = json.loads(out.read_text())  # plain JSON, no header
            assert loaded["Y"] == export["Y"]
            try:
                write_export(out, export)
                raise AssertionError("overwrite without force did not refuse")
            except ConfigError:
                pass
        # Planted excluded element: s=2 synthetic, Y contains e0 in colspace.
        selmer2 = validate_selmer(
            _synthetic_selmer_dict(s_cols=[list(sigma), list(e0)]),
            "synthetic-sha", "synthetic", 7)
        export2 = build_export(
            selmer=selmer2, branch="B", disk_mod=8, disk_residue=4,
            reps_y=[4], sqrt_sign=1, d0=D0, N=40, guard=10, depth_cap=40,
            calibration=calib, tree=tree, newton_cert=None, stability=None,
            constancy_at_mod=8, partition_union_allowed=False,
            validation_only=False, pari_version=None, runtime_seconds=0.0,
            synthetic=True)
        assert export2["cond2"] is False
        assert export2["cond2_excluded_in_Y"] == sorted(
            [list(e0), [x ^ y for x, y in zip(e0, sigma)]])
    check("export-writer-SYNTHETIC+planted-excluded", test_export_synthetic)

    # 10. CLI config refusals: missing JSON, N below floor, TODO gate with
    #     no output file created.
    def test_cli_refusals():
        with tempfile.TemporaryDirectory() as td:
            sel_path = Path(td) / "selmer.json"
            sel_path.write_text("json\n" + json.dumps(
                _synthetic_selmer_dict()))
            out = Path(td) / "out.json"
            base = ["--t", "7", "--disk-mod", "8", "--disk-residue", "4",
                    "--disk-reps", "4,12,20,28", "--output", str(out)]
            assert main(base + ["--selmer-json", str(Path(td) / "no.json"),
                                "--N", "40"]) == 2
            assert main(base + ["--selmer-json", str(sel_path),
                                "--N", "30"]) == 2  # below floor 36
            assert main(base + ["--selmer-json", str(sel_path),
                                "--N", "40", "--disk-reps", "5"]) == 2
            rc = main(base + ["--selmer-json", str(sel_path), "--N", "40",
                              "--gp-helper", str(Path(td) / "absent.gp")])
            assert rc == 3 and not out.exists()
    check("cli-refusals-missing-json+floor+todo-gate", test_cli_refusals)


    # 11. Cantor stress: multiples, degree-genus reduction, N stability of
    #     residues (light; still no GP/halving claim).
    def test_cantor_stress():
        # Multiples of D0: exact-rational cross-check (offline, /tmp script
        # during development) confirms coefficient valuations through 11*D0.
        # Mumford coordinates are ill-conditioned near degree drop: guard
        # consumption jumps at 10*D0 (min abs_prec 16 at N=40).  That is
        # precisely what guard accounting + run_tree's guard check exist
        # to catch (abort, rerun higher N); assert the signal, do not
        # demand 20 multiples at N=40.
        acc = ident
        for _ in range(9):
            acc = mumford_add(acc, D0)
        assert not acc.is_integral()          # coeff valuation -5
        acc10 = mumford_add(acc, D0)
        assert acc10.guard_bits_consumed() > ctx.guard
        acc_neg = ident
        for _ in range(8):
            acc_neg = mumford_add(acc_neg, mumford_neg(D0))
        acc8 = ident
        for _ in range(8):
            acc8 = mumford_add(acc8, D0)
        assert mumford_add(acc8, acc_neg).approx_eq(ident)
        # Sum of 6 distinct point classes (y all 0 mod 4) reaches degree
        # genus=6; interpolation denominators make guard consumption ~33
        # bits regardless of N (measured at N=40/60/80/100), so this piece
        # runs at N=100 and compares at the precision actually known.
        # Adding a seventh point forces Cantor reduction.
        ctx100 = CurveContext(t=7, N=100, guard=10)
        pts = [d0_mumford(ctx100)] + [representative_point(ctx100, y)[0]
                                      for y in (4, 12, 20, 28, 36)]
        total = Mumford.identity(ctx100)
        for P in pts:
            total = mumford_add(total, P)
        assert total.deg_a == 6
        assert total.guard_bits_consumed() > ctx100.guard
        p44 = representative_point(ctx100, 44)[0]
        total2 = mumford_add(total, p44)
        assert total2.deg_a <= 6
        back = mumford_add(total2, mumford_neg(total))
        assert back.approx_eq(p44, thresh=40)
        # Residues at N=50 reduce to N=40 residues mod 2^(40-guard).
        ctx50 = CurveContext(t=7, N=50, guard=10)
        P4_50, _ = representative_point(ctx50, 4)
        S50 = mumford_add(P4_50, d0_mumford(ctx50))
        S40 = mumford_add(P4, D0)
        for r50, r40 in zip(S50.b_residues(), S40.b_residues()):
            assert (r50 - r40) % (1 << 30) == 0
    check("cantor-stress-multiples+reduction+N-stability", test_cantor_stress)

    # 12. halve() real (Stoll 5.1, c=4, collapsed): identity, squarefree
    #     pre-reduction (2*D0), non-divisible refusal (D0), the C7
    #     calibration node i(P_4)+D0 at repriced N=90 (half deg g=6,
    #     min_abs_prec >= T, certificate verified mod 2^T, Cantor double
    #     kept here only as a test cross-check; both next-level
    #     cosets non-divisible, i.e. terminal at depth 1 for rep y=4 --
    #     regression value, pairing vectors themselves are GP-side),
    #     halve(2*P_4) = P_4, and the same shape at t=3.  Light Python.
    def test_halve_real():
        for t, N in ((7, 90), (3, 60)):
            ctx_h = CurveContext(t=t, N=N, guard=10)
            T = ctx_h.trust_floor
            P_h, _ = representative_point(ctx_h, 4)
            D_h = d0_mumford(ctx_h)
            assert halve(Mumford.identity(ctx_h)).deg_a == 0
            # Squarefree pre-reduction: a = Y^2 for 2*D0.
            a_sq, a_sf = _squarefree_decomp(
                list(mumford_double(D_h).a), ctx_h)
            assert len(a_sq) - 1 == 1 and len(a_sf) - 1 == 0
            assert halve(mumford_double(D_h)).approx_eq(D_h, thresh=T)
            # D0 is not divisible: alpha not a square in K2, refuse.
            try:
                halve(D_h)
                raise AssertionError("halve(D0) did not refuse")
            except HalvingVerificationError as exc:
                assert "not a square" in str(exc) or \
                    "not divisible" in str(exc)
            S_h = mumford_add(P_h, D_h)
            Q_h = halve(S_h)
            assert Q_h.min_abs_prec() >= T
            assert mumford_double(Q_h).approx_eq(S_h, thresh=T)
            if t == 7:
                assert Q_h.deg_a == 6  # minimal monic w reaches deg g
                for X in (Q_h, mumford_add(Q_h, D_h)):
                    try:
                        halve(X)
                        raise AssertionError(
                            "next-level coset unexpectedly divisible")
                    except HalvingVerificationError:
                        pass
            assert halve(mumford_double(P_h)).approx_eq(P_h, thresh=T)
        # CRT solver general path (d_f nontrivial, not collapsed):
        # r*u1 == -v1 (mod w1*d_a), r == 0 (mod d_f), exact integers.
        ctx_c = CurveContext(t=7, N=90, guard=10)
        ip = lambda coeffs: [ctx_c.padic_int(c) for c in coeffs]
        r_c, mod_deg = _crt_r(ip([1, 1]), ip([3]), ip([0, 0, 1]),
                              ip([1]), ip([-2, 1]), ctx_c)
        assert mod_deg == 3
        rem1 = pp_mod(pp_sub(pp_mul(r_c, ip([1, 1]), ctx_c),
                             ip([-3]), ctx_c), ip([0, 0, 1]), ctx_c)
        rem2 = pp_mod(r_c, ip([-2, 1]), ctx_c)
        assert all(_small_known(c, ctx_c) for c in rem1 + rem2)
    check("halve-stoll-5.1-c4-real+squarefree+crt", test_halve_real)

    # 13. Trust floor T=2e+10 before pairing consumption (repricing
    #     SS2/SS4 step 1): planted low-precision classes are refused
    #     BEFORE the pairing function is called, incl. Q+D0 and
    #     calibration i(P_y0)+D0, and by the GP oracle before pairing_mu.
    def test_trust_floor():
        assert ctx.trust_floor == 36
        # 6-point sum at N=40: min_abs_prec=7 (repricing SS1.2).
        pts = [D0] + [representative_point(ctx, y)[0]
                      for y in (4, 12, 20, 28, 36)]
        total = ident
        for P in pts:
            total = mumford_add(total, P)
        assert total.min_abs_prec() < ctx.trust_floor
        called = []
        def recording_oracle(classes):
            called.append(classes)
            return [zero] * len(classes)
        for thunk, why in (
                (lambda: run_tree([(4, total)], D0, recording_oracle,
                                  halve_certified, sigma_d0=sigma),
                 "tree Q"),
                # Q trustworthy (2*P4 min_abs=39) but Q+D0 not (35):
                (lambda: run_tree([(4, mumford_double(P4))], D0,
                                  recording_oracle, halve_certified,
                                  sigma_d0=sigma), "tree Q+D0"),
                (lambda: calibrate(mumford_double(P4), 4, D0, selmer,
                                   recording_oracle),
                 "calibration i(P_y0)+D0"),
                (lambda: halve(total), "halve input")):
            try:
                thunk()
                raise AssertionError(f"trust floor did not refuse {why}")
            except PrecisionExhaustedError as exc:
                assert "trust floor" in str(exc) and "T=2e+10=36" in str(exc)
        assert called == []  # pairing never consumed for refused classes
        # GP oracle: trust check fires before pairing_mu / helper use.
        oracle = GpPairingOracle(selmer, Path("absent-helper.gp"))
        try:
            oracle([total])
            raise AssertionError("GP oracle did not refuse low precision")
        except PrecisionExhaustedError:
            pass
        # Trustworthy classes pass the check itself.
        assert assert_trustworthy(P4, "test") is P4
        assert P4.loss_from_N() == P4.guard_bits_consumed()
    check("trust-floor-T-pre-pairing+QplusD0+calibration",
          test_trust_floor)

    # 14. Driver-verifier plumbing (c13_q_verify.md SS4 items 1-8) +
    #     toy/calibration-only modes (runbook SS3), all SYNTHETIC:
    #     canonical keys dual-emitted with identical values, sha256-key
    #     uniqueness, non-integral node encoding, partition keys only
    #     on the partition route, UNVERIFIED flags that cannot pass a
    #     substring check, GRH/iso derivation, toy logic under a
    #     synthetic oracle.  No GP run, no curve claim.
    def test_plumbing_synthetic():
        def mk_export(sel=selmer, tr=tree, stability=True,
                      newton={"nprimes": 1, "e": 13, "f": 1},
                      constancy_at_mod=8, partition_allowed=False):
            return build_export(
                selmer=sel, branch="B", disk_mod=8, disk_residue=4,
                reps_y=[4], sqrt_sign=1, d0=D0, N=50, guard=10,
                depth_cap=40, calibration=calib, tree=tr,
                newton_cert=newton, stability=stability,
                constancy_at_mod=constancy_at_mod,
                partition_union_allowed=partition_allowed,
                validation_only=False, pari_version=None,
                runtime_seconds=0.0, synthetic=True)
        exp = mk_export()
        h = exp["header"]
        # 1. testCoeffs/testLabels verbatim echoes (header + sigma).
        assert h["testCoeffs"] == selmer.test_coeffs
        assert h["testLabels"] == selmer.test_labels
        assert exp["sigma"]["testCoeffs"] == selmer.test_coeffs
        # 2. Only one header key contains "sha256": the Selmer hash,
        #    even after sort_keys JSON round-trip (verifier lookup).
        loaded = json.loads(json.dumps(exp, sort_keys=True))
        sha_keys = [k for k in loaded["header"] if "sha256" in k]
        assert sha_keys == ["selmer_json_sha256"], sha_keys
        assert loaded["header"]["selmer_json_sha256"] == selmer.sha256
        assert "code_hash" in h and "code_sha256" not in h
        # 3/4. Excluded + terminal canonical aliases, identical values.
        assert exp["excluded"] == exp["cond2_excluded_in_Y"]
        assert exp["terminal_node_indices"] == \
            exp["nu_terminal_node_indices"] == tree.terminal_indices
        # 5. Newton count spellings.
        assert exp["newtonCert"]["count"] == 1
        assert exp["newtonCert"]["nPrimes"] == 1
        assert exp["newtonCert"]["nprimes"] == 1
        assert exp["acceptance"]["newton_cert_ok"] is True
        # 6. Node canonical rows.
        for node in exp["tree"]:
            assert node["pairingVector"] == node["pairing_vec"]
            assert node["mumford_scale_exp"] == 0  # synthetic integral
            assert node["mumfordA"] == node["a_coeffs_mod_2N"]
            for row in (node["mumfordA"], node["mumfordB"]):
                # Synthetic tree ran at N=50 (export N above matches).
                assert all(isinstance(c, str) and 0 <= int(c) < (1 << 50)
                           for c in row)
        # Non-integral node: scaled encoding, never null mumfordA/B.
        acc = ident
        for _ in range(9):
            acc = mumford_add(acc, D0)
        assert not acc.is_integral()
        row = _node_to_json(NodeRecord(
            index=0, parent=None, coset="0", depth=0, rep_y=4,
            mumford=acc, vec=sigma, divisible=False,
            half_verified=False))
        assert row["mumford_scale_exp"] > 0
        assert row["a_coeffs_mod_2N"] is None
        assert row["mumfordA"][-1] == str(1 << row["mumford_scale_exp"])
        assert all(0 <= int(c) < (1 << 40)
                   for c in row["mumfordA"] + row["mumfordB"])
        assert row["pairingVector"] == list(sigma)
        assert row["half_verified"] is False
        assert row["halfVerified"] is False
        assert row["half_verification"] == "root"
        assert row["cert_residual_min_abs_prec"] is None
        assert row["doubling_verified"] is False
        # 7. Partition keys absent under constancy, present on route.
        assert "partitionUsed" not in h and "partition" not in exp
        part_tree = TreeResult(
            nodes=tree.nodes, Y=tree.Y,
            Y_per_representative=tree.Y_per_representative,
            depth=tree.depth, terminal_indices=tree.terminal_indices,
            constancy=False)
        exp_part = mk_export(tr=part_tree, constancy_at_mod=None,
                             partition_allowed=True)
        assert exp_part["header"]["partitionUsed"] == [4]
        assert exp_part["partition"] == [4]
        assert exp_part["partitionUsed"] == [4]
        assert any("Q-PARTITION-UNION" in f
                   for f in exp_part["provenanceFlags"])
        # 8. Verified flags only when legs hold; unverified spellings
        #    do not contain the verified substrings.
        flag_text = " ".join(exp["provenanceFlags"])
        assert "HALVING-PRECISION-N" in flag_text
        assert "J_Q2_2TORSION-ZERO" in flag_text
        for bad_stability, bad_newton in (
                (None, None), (False, {"nprimes": 1, "e": 13, "f": 1}),
                (True, {"nprimes": 2, "e": 13, "f": 1}),
                (True, {"nprimes": 1, "e": 12, "f": 1})):
            bad = mk_export(stability=bad_stability, newton=bad_newton)
            bad_text = " ".join(bad["provenanceFlags"])
            if bad_stability is not True:
                assert "HALVING-PRECISION-N" not in bad_text
                assert "HALVING-PRECISION-UNVERIFIED" in bad_text
            if not _newton_cert_ok(bad_newton, 7):
                assert "J_Q2_2TORSION-ZERO" not in bad_text
                assert "J_Q2_2TORSION-UNVERIFIED" in bad_text
                assert bad["acceptance"]["newton_cert_ok"] is False
                assert bad["acceptance"]["overall"] is False
        # GRH/iso derivation: synthetic unknown, GRH+isoUsed carried,
        # bnfcertify=1 -> GRH false; never fabricated.
        assert h["grh"] is None and h["iso_used"] is None
        grh_dict = _synthetic_selmer_dict()
        grh_dict["isoUsed"] = 0
        grh_dict["provenance"]["flags"] = "SYNTHETIC GRH-CONDITIONAL"
        exp_grh = mk_export(sel=validate_selmer(
            grh_dict, "synthetic-sha", "synthetic", 7))
        assert exp_grh["header"]["grh"] is True
        assert exp_grh["header"]["iso_used"] == 0
        cert_dict = _synthetic_selmer_dict()
        cert_dict["provenance"]["flags"] = "SYNTHETIC bnfcertify=1"
        exp_cert = mk_export(sel=validate_selmer(
            cert_dict, "synthetic-sha", "synthetic", 7))
        assert exp_cert["header"]["grh"] is False
        assert exp_cert["header"]["iso_used"] is None
        # Toy batch logic, synthetic oracle (mu=1 -> 0, mu=-z -> sigmaD0).
        toy = check_toy_batch(selmer, ctx, D0,
                              lambda classes: [zero, sigma])
        assert toy["pass"] is True and toy["mu_rows"] == [[1], [0, -1]]
        try:
            check_toy_batch(selmer, ctx, D0,
                            lambda classes: [sigma, sigma])
            raise AssertionError("bad toy batch did not raise")
        except CalibrationError:
            pass
        called = []
        try:
            check_toy_batch(selmer, ctx, P4,
                            lambda classes: called.append(classes))
            raise AssertionError("toy batch accepted wrong D0 mus")
        except ConfigError:
            assert called == []  # refused before pairing consumption
        # CLI mode refusals: toy/calibration write no export; absent
        # helper is the TODO gate (exit 3), never a silent tree run.
        with tempfile.TemporaryDirectory() as td:
            sel_path = Path(td) / "selmer.json"
            sel_path.write_text(json.dumps(_synthetic_selmer_dict()))
            absent = str(Path(td) / "absent.gp")
            toy_base = ["--t", "7", "--selmer-json", str(sel_path),
                        "--N", "40", "--gp-helper", absent]
            assert main(toy_base + ["--toy-batch"]) == 3
            assert main(toy_base + ["--toy-batch", "--output",
                                    str(Path(td) / "o.json")]) == 2
            assert main(toy_base + ["--toy-batch",
                                    "--calibration-only"]) == 2
            assert main(toy_base + ["--calibration-only",
                                    "--disk-mod", "8",
                                    "--disk-residue", "4",
                                    "--disk-reps", "4"]) == 3
    check("driver-verifier-plumbing-SS4-1-8+toy-SYNTHETIC",
          test_plumbing_synthetic)

    # 15. Per-node loss logging (t6_halving_exec.md SS4.1 step 1):
    #     NODE lines at pairing/halve/verify and FAIL messages carry
    #     rep/depth/path/deg_a/min_abs_prec/loss_from_N.  Synthetic
    #     oracles only; no curve claim.
    def test_node_logging():
        ctx50 = CurveContext(t=7, N=50, guard=10)
        D0_50 = d0_mumford(ctx50)
        ident50 = Mumford.identity(ctx50)
        ident_cert50 = halve_certified(ident50)[1]
        fields = ("rep=4", "depth=0", "path=root", "deg_a=",
                  "min_abs_prec=", "loss_from_N=")
        # Terminal node: pairing + pairing_result for both cosets.
        buf = io.StringIO()
        with contextlib.redirect_stdout(buf):
            run_tree([(4, ident50)], D0_50,
                     lambda classes: [e0, tuple(x ^ y for x, y in
                                                 zip(e0, sigma))],
                     lambda node: (ident50, ident_cert50),
                     sigma_d0=sigma)
        out = buf.getvalue()
        for stage in ("stage=pairing ", "stage=pairing_result "):
            lines = [ln for ln in out.splitlines()
                     if ln.startswith("NODE " + stage)]
            assert len(lines) == 2, (stage, out)
            for ln in lines:
                assert all(f in ln for f in fields), ln
        assert "coset=0" in out and "coset=D0" in out
        # Divisible identity, wrong half (identity cert, D0 half):
        # halve + verify NODE lines logged, FAIL stage=verify carries
        # the node fields; stage=double must not appear anywhere.
        buf = io.StringIO()
        try:
            with contextlib.redirect_stdout(buf):
                run_tree([(4, ident50)], D0_50,
                         lambda classes: [zero, sigma],
                         lambda node: (D0_50, ident_cert50),
                         sigma_d0=sigma)
            raise AssertionError("wrong half was not caught")
        except HalvingVerificationError as exc:
            assert all(f in str(exc) for f in fields), str(exc)
            assert "FAIL stage=verify" in str(exc)
        out = buf.getvalue()
        assert "NODE stage=halve " in out and "role=input" in out
        assert "role=half" in out
        assert "NODE stage=verify " in out and "role=half_cert" in out
        assert "method=identity" in out
        assert "stage=double" not in out
        # Failure inside halve_fn: annotated with the input node's
        # fields, original type preserved.
        def planted_halve(node):
            raise PrecisionExhaustedError("planted halve failure")
        buf = io.StringIO()
        try:
            with contextlib.redirect_stdout(buf):
                run_tree([(4, ident50)], D0_50,
                         lambda classes: [zero, sigma],
                         planted_halve, sigma_d0=sigma)
            raise AssertionError("planted halve failure did not raise")
        except PrecisionExhaustedError as exc:
            assert "FAIL stage=halve" in str(exc)
            assert all(f in str(exc) for f in fields), str(exc)
            assert "planted halve failure" in str(exc)
        # Depth-cap FAIL carries fields too (partial nodes preserved).
        try:
            with contextlib.redirect_stdout(io.StringIO()):
                run_tree([(4, ident50)], D0_50,
                         lambda classes: [zero, sigma],
                         lambda node: (ident50, ident_cert50),
                         depth_cap=0, sigma_d0=sigma)
            raise AssertionError("depth cap did not raise")
        except DepthCapExceeded as exc:
            assert all(f in str(exc) for f in fields), str(exc)
            assert len(exc.nodes) == 2
    check("node-loss-logging-pairing-halve-verify+FAIL-fields",
          test_node_logging)

    # 16. Planted P3 (halving_invariant_audit.md SS6 P3 + SS5.1 fix):
    #     denominator-only Padic abs_prec arithmetic at the logged
    #     bottleneck precisions, and pp_trim must NOT drop a
    #     zero-at-precision coefficient with abs_prec < zero_thresh as
    #     exact zero (old behaviour fabricated cap-abs_prec bits when
    #     the shortened polynomial was later padded with pp_zero).
    #     Light, no GP, no tree; claims nothing about any curve.
    def test_planted_p3():
        ctx_p3 = CurveContext(t=6, N=90, guard=10)
        cap = ctx_p3.cap
        assert ctx_p3.zero_thresh == 80 and cap == 122
        for D in (10, 40, 80):
            for p in (10, 22, 29):  # logged bottleneck prec values
                x = Padic._make(-D, (1 << p) - 1, p, cap)
                assert x.val == -D and x.prec == p
                assert x.abs_prec == p - D
                x2 = x * x
                assert x2.val == -2 * D and x2.prec == p
                assert x2.abs_prec == p - 2 * D
                assert (x2 / x).abs_prec == p - D
                # Adding a zero known only to abs_prec=-50 caps the sum
                # at min(abs_prec(x), -50); audit SS6's "=-50" is the
                # case abs_prec(x) > -50 (all D=10/40 plants here).
                s = x + Padic.zero(cap, -50)
                assert s.abs_prec == min(p - D, -50)
                if p - D > -50:
                    assert s.abs_prec == -50
        one = ctx_p3.padic_int(1)
        z_low = Padic.zero(cap, -50)
        # The audit plant: kept, with its abs_prec intact -- not
        # trimmed to [1] and later padded with exact zero (cap).
        kept = pp_trim([one, z_low], ctx_p3)
        assert len(kept) == 2 and kept[1].val is None
        assert kept[1].abs_prec == -50
        summed = pp_add([one, z_low], [], ctx_p3)
        assert len(summed) == 2 and summed[1].abs_prec == -50
        summed2 = pp_add([one], [pp_zero(ctx_p3), z_low], ctx_p3)
        assert len(summed2) == 2 and summed2[1].abs_prec == -50
        # Trim boundary at zero_thresh: certified zeros still trim
        # (zero-at-precision abs_prec >= 80, exact zero, val >= 80);
        # anything known only below 80 is kept.
        assert len(pp_trim([one, Padic.zero(cap, 79)], ctx_p3)) == 2
        assert len(pp_trim([one, Padic.zero(cap, 80)], ctx_p3)) == 1
        assert len(pp_trim([one, pp_zero(ctx_p3)], ctx_p3)) == 1
        assert len(pp_trim([one, Padic._make(79, 1, 5, cap)],
                           ctx_p3)) == 2
        assert len(pp_trim([one, Padic._make(80, 1, 5, cap)],
                           ctx_p3)) == 1
        # Stacked trailing zeros: exact top drops, low one still kept;
        # a low zero on top shields everything below it from trimming.
        assert len(pp_trim([one, z_low, pp_zero(ctx_p3)], ctx_p3)) == 2
        assert len(pp_trim([one, Padic.zero(cap, 80), z_low],
                           ctx_p3)) == 3
        # Production-shaped cancellation: y-y is zero known only to
        # abs_prec(y)=50 < zero_thresh, so it survives as a coefficient;
        # a cancellation known to abs_prec=90 >= zero_thresh trims.
        y = Padic._make(0, (1 << 50) - 1, 50, cap)
        cancelled = pp_sub([y], [y], ctx_p3)
        assert len(cancelled) == 1 and cancelled[0].val is None
        assert cancelled[0].abs_prec == 50
        w = Padic._make(0, (1 << 50) - 1, 90, cap)
        assert pp_sub([w], [w], ctx_p3) == []
        # Degree logic sees the uncertainty and refuses, rather than
        # consuming a fabricated exact-zero truncation: divisor /
        # gcd / monic normalisation / Mumford.create (incl. a lone
        # [zero-at-low-precision], which is not the identity).
        for thunk, why in (
                (lambda: pp_divmod([one], [one, z_low], ctx_p3,
                                   "P3 divisor"), "pp_divmod divisor"),
                (lambda: pp_gcd_ext([one], [z_low], ctx_p3,
                                    "P3 gcd"), "pp_gcd_ext"),
                (lambda: _pp_monic([one, z_low], ctx_p3), "_pp_monic"),
                (lambda: Mumford.create(ctx_p3, [one, z_low], []),
                 "Mumford.create deg-uncertain a"),
                (lambda: Mumford.create(ctx_p3, [z_low], []),
                 "Mumford.create lone low zero")):
            try:
                thunk()
                raise AssertionError(f"P3: {why} did not refuse")
            except PrecisionExhaustedError as exc:
                assert "zero at precision" in str(exc), (why, exc)
                assert "abs_prec=-50" in str(exc), (why, exc)
        # Contrast: a zero certified at guard precision trims and the
        # degree-0 identity path is unchanged.
        assert Mumford.create(
            ctx_p3, [one, Padic.zero(cap, 80)], []).deg_a == 0
        # Degree strip at trust-floor certification (T=32 for t=6):
        # a kept zero with T <= abs_prec < zero_thresh is stripped by
        # degree consumers ONLY with every remaining coefficient capped
        # at that abs_prec -- claimed precision never exceeds the
        # degree-drop certificate, and it is never padded exact-zero.
        assert ctx_p3.trust_floor == 32
        z55 = Padic.zero(cap, 55)
        assert len(pp_trim([one, z55], ctx_p3)) == 2  # pp_trim keeps it
        q55, r55 = pp_divmod([one, z55], [one], ctx_p3, "P3 strip-cap")
        assert len(q55) == 1 and q55[0].abs_prec == 55 and r55 == []
        ident55 = Mumford.create(ctx_p3, [one, z55], [])
        assert ident55.deg_a == 0 and ident55.min_abs_prec() == 55
        monic55 = _pp_monic([one, z55], ctx_p3)
        assert len(monic55) == 1 and monic55[0].abs_prec == 55
        # Boundary: abs_prec = T strips with cap T; T-1 refuses.
        q32, _r32 = pp_divmod([one, Padic.zero(cap, 32)], [one],
                              ctx_p3, "P3 strip-cap T")
        assert q32[0].abs_prec == 32
        try:
            pp_divmod([one], [one, Padic.zero(cap, 31)], ctx_p3,
                      "P3 below T")
            raise AssertionError("P3: below-T degree strip did not refuse")
        except PrecisionExhaustedError as exc:
            assert "zero at precision" in str(exc)
            assert "abs_prec=31" in str(exc)
    check("planted-P3-padic-denominator+pp_trim-low-abs_prec",
          test_planted_p3)

    # 17. Half-certificate verification (halving_verify_fix_spec.md SS6):
    #     accept cases at t=7 N=90 / t=3 N=60, no-Cantor-double proof by
    #     monkeypatch counting, planted mutations (sign flips, c=1
    #     witness, precision fabrication, non-monic/degree plants),
    #     symmetry accept, test-only double cross-check, witness-loss
    #     measurement, export/verifier-shape acceptance.  Light Python.
    #     Audit-mode minimality re-run (spec SS6 test 12, optional) is
    #     not implemented: minimality stays a trusted loop-order
    #     invariant recorded in the cert.
    def test_halve_cert_verify_no_cantor_double():
        accept = []  # (ctx, P_in, Q_half, cert)
        for t, N in ((7, 90), (3, 60)):
            ctx_c = CurveContext(t=t, N=N, guard=10)
            T = ctx_c.trust_floor
            P_c, _ = representative_point(ctx_c, 4)
            D_c = d0_mumford(ctx_c)
            S_c = mumford_add(P_c, D_c)  # calibration half input
            Q_c, cert_c = halve_certified(S_c)
            assert cert_c.method == CERT_METHOD_STOLL51
            assert cert_c.residual_min_val >= T
            assert cert_c.residual_min_abs_prec >= T
            assert cert_c.witness_min_abs_prec is not None
            # Witness-loss measurement (spec SS6 test 10): k_s/k_ws
            # divide by g_t (leading coeff 4) in construction only;
            # record the actual loss vs s for N pricing (L_cert).
            s_prec = _poly_min_abs_prec(cert_c.s)
            ks_prec = _poly_min_abs_prec(cert_c.k_s)
            kws_prec = _poly_min_abs_prec(cert_c.k_ws)
            print(f"SELF-TEST NOTE cert witness loss t={t} "
                  f"min_abs_prec s={s_prec} k_s={ks_prec} "
                  f"k_ws={kws_prec} witness_min="
                  f"{cert_c.witness_min_abs_prec} residual_min_val="
                  f"{cert_c.residual_min_val} residual_min_abs_prec="
                  f"{cert_c.residual_min_abs_prec} T={T}")
            assert s_prec - ks_prec < T and s_prec - kws_prec < T
            # Test-only cross-check: cert acceptance and double
            # acceptance agree where both are computable (spec SS6.8).
            assert mumford_double(Q_c).approx_eq(S_c, thresh=T)
            accept.append((ctx_c, S_c, Q_c, cert_c))
            for X, why in ((mumford_double(P_c), "2P4"),
                           (mumford_double(D_c), "2D0")):
                Q_x, cert_x = halve_certified(X)
                assert cert_x.method == CERT_METHOD_SQUAREFREE, why
                assert cert_x.residual_min_val >= T, why
                assert cert_x.residual_min_abs_prec >= T, why
                assert mumford_double(Q_x).approx_eq(X, thresh=T), why
            # Squarefree wrapper with both legs nontrivial:
            # X = 2*D0 + (i(P_4)+D0) has a = a_sq^2 a_sf, deg a_sq=1,
            # deg a_sf=2; cert must verify through the wrapper rebind.
            # No double cross-check here: at t=7 the Cantor double of
            # this half precision-fails in reduction (abs_prec=21 < T)
            # while the cert residual is 50 >= T -- the amplifier this
            # change removes, measured in vitro.
            X_w = mumford_add(mumford_double(D_c), S_c)
            Q_w, cert_w = halve_certified(X_w)
            assert cert_w.method == CERT_METHOD_STOLL51
            if t == 7:  # t=3 reduction collapses a_sq (genus 2)
                assert len(cert_w.a_sq) - 1 == 1
                assert len(cert_w.a_sf) - 1 == 2
            assert cert_w.residual_min_val >= T
            assert cert_w.residual_min_abs_prec >= T
            Q_i, cert_i = halve_certified(Mumford.identity(ctx_c))
            assert cert_i.method == CERT_METHOD_IDENTITY
            assert cert_i.residual_min_abs_prec >= T
        ctx7, S7, Q7, cert7 = accept[0]
        T7 = ctx7.trust_floor
        P7, _ = representative_point(ctx7, 4)
        D7 = d0_mumford(ctx7)

        # No-double proof (spec SS6.2): count mumford_double calls
        # around halve_certified + a synthetic run_tree; must be 0.
        # (Inputs that need a double are built before patching.)
        ctx50 = CurveContext(t=7, N=50, guard=10)
        P4_50, _ = representative_point(ctx50, 4)
        D0_50 = d0_mumford(ctx50)
        two_P4 = mumford_double(P4_50)
        real_cert = halve_certified(two_P4)[1]
        table = [(two_P4, zero), (mumford_add(two_P4, D0_50), sigma),
                 (P4_50, e0),
                 (mumford_add(P4_50, D0_50),
                  tuple(x ^ y for x, y in zip(e0, sigma)))]
        def tree_oracle(classes):
            out = []
            for C in classes:
                for known, vec in table:
                    if C.approx_eq(known):
                        out.append(vec)
                        break
                else:
                    raise AssertionError("synthetic tree oracle: unknown")
            return out
        orig_double = globals()["mumford_double"]
        double_calls = []
        def counting_double(P):
            double_calls.append(P)
            return orig_double(P)
        globals()["mumford_double"] = counting_double
        try:
            Q_nc, cert_nc = halve_certified(S7)
            with contextlib.redirect_stdout(io.StringIO()):
                tree_nc = run_tree(
                    [(4, two_P4)], D0_50, tree_oracle,
                    lambda node: (P4_50, real_cert),
                    depth_cap=40, sigma_d0=sigma)
        finally:
            globals()["mumford_double"] = orig_double
        assert double_calls == [], "Cantor double in acceptance path"
        assert cert_nc.method == CERT_METHOD_STOLL51
        assert tree_nc.nodes[2].half_verified is True

        # Mutations: each must be refused (spec SS6.3/SS6.5/SS6.6).
        def expect_refused(cert_mut, why, P_in=None, Q_in=None):
            try:
                verify_half_cert(P_in if P_in is not None else S7,
                                 Q_in if Q_in is not None else Q7,
                                 cert_mut)
            except HalvingError:
                return
            raise AssertionError(f"cert mutation accepted: {why}")
        one7 = ctx7.padic_int(1)
        assert cert7.r and cert7.w and cert7.u and cert7.v and cert7.s
        expect_refused(dc_replace(
            cert7, r=(cert7.r[0] + one7,) + cert7.r[1:]), "r flip")
        expect_refused(dc_replace(
            cert7, w=(cert7.w[0] + one7,) + cert7.w[1:]), "w flip")
        expect_refused(dc_replace(
            cert7, u=tuple(-c for c in cert7.u)), "u -> -u alone")
        expect_refused(dc_replace(
            cert7, v=tuple(-c for c in cert7.v)), "v -> -v alone")
        expect_refused(dc_replace(
            cert7, s=tuple(-c for c in cert7.s)), "s -> -s alone")
        expect_refused(cert7, "cert against different input P'",
                       P_in=mumford_double(P7))
        expect_refused(cert7, "Q replaced by Q+D0",
                       Q_in=mumford_add(Q7, D7))
        # Historical transcription error (c=1 in place of c=4) must
        # fail R1/R5.  Plant shape matters: recomputing only the
        # quotient k_s from s^2 - (-1)^da a is vacuous -- the
        # difference ((-4)^da - (-1)^da) a has degree da < e, so it
        # lands entirely in the remainder and the quotient is
        # identical (measured: k_s unchanged, remainder 15a at da=2).
        # The genuine c=1-normalised certificate scales (s, u, v) by
        # 2^-da (since (-4)^da = 4^da (-1)^da) with witnesses scaled
        # to match; presented to the c=4 verifier it must fail.
        da7 = _poly_deg(cert7.a_sf)
        half_scale = ctx7.padic_int(2 ** da7)
        def scaled(poly, denom):
            return tuple(c / denom for c in poly)
        alpha7, beta7 = cert7.bez_d1
        expect_refused(dc_replace(
            cert7,
            s=scaled(cert7.s, half_scale),
            u=scaled(cert7.u, half_scale),
            v=scaled(cert7.v, half_scale),
            u1=scaled(cert7.u1, half_scale),
            v1=scaled(cert7.v1, half_scale),
            k_s=scaled(cert7.k_s, ctx7.padic_int(4 ** da7)),
            k_ws=scaled(cert7.k_ws, half_scale),
            k_a=scaled(cert7.k_a, half_scale),
            k_w=scaled(cert7.k_w, half_scale),
            k_r=scaled(cert7.k_r, half_scale),
            bez_d1=(tuple(c * half_scale for c in alpha7), beta7)),
            "c=1-normalised (s,u,v) certificate")
        # Precision fabrication: witness truncated to abs_prec T-1 is
        # refused even though _small_known accepts zero-at-(T-1).
        assert _small_known(Padic.zero(ctx7.cap, T7 - 1), ctx7)
        assert not _cert_small(Padic.zero(ctx7.cap, T7 - 1), ctx7)
        assert cert7.k_a
        expect_refused(dc_replace(
            cert7, k_a=tuple(c.truncate_abs(T7 - 1)
                             for c in cert7.k_a)),
            "k_a truncated to abs_prec T-1")
        # Non-monic / degree plants, refused at R0.
        expect_refused(dc_replace(
            cert7, w=tuple(c * ctx7.padic_int(2) for c in cert7.w)),
            "w scaled by 2")
        expect_refused(dc_replace(cert7, deg_w=ctx7.genus + 1),
                       "deg_w = g+1")
        expect_refused(dc_replace(
            cert7, u=cert7.u + (one7,) * da7), "deg u violates (5.2)")

        # Accept under symmetry (spec SS6.4): (s, u, v) -> (-s, -u, -v)
        # with the same w, r -- and the witnesses that are odd in
        # (u, v) flipped with them (k_ws, k_a, k_w, k_r, u1, v1, Bezout
        # alpha); Q is unchanged and the cert must still verify.
        alpha, beta = cert7.bez_d1
        cert_sym = dc_replace(
            cert7,
            s=tuple(-c for c in cert7.s), u=tuple(-c for c in cert7.u),
            v=tuple(-c for c in cert7.v),
            u1=tuple(-c for c in cert7.u1),
            v1=tuple(-c for c in cert7.v1),
            k_ws=tuple(-c for c in cert7.k_ws),
            k_a=tuple(-c for c in cert7.k_a),
            k_w=tuple(-c for c in cert7.k_w),
            k_r=tuple(-c for c in cert7.k_r),
            bez_d1=(tuple(-c for c in alpha), beta),
            residual_min_val=None, residual_min_abs_prec=None)
        cert_sym = verify_half_cert(S7, Q7, cert_sym)
        assert cert_sym.residual_min_abs_prec >= T7

        # u-empty R6/R7 handling, synthetic polys only (spec SS6.7; no
        # curve claim -- no u=0 calibration case is reachable here):
        # alpha*u + beta*w = d1 with u=[], alpha=[], beta=[1], d1=w,
        # and v = d1*v1 factorisation residuals are _cert_small.
        ctx_u = CurveContext(t=3, N=60, guard=10)
        w_u = [ctx_u.padic_int(-4), ctx_u.padic_int(1)]
        bez_resid = pp_sub(
            pp_add(pp_mul([], [], ctx_u),
                   pp_mul([ctx_u.padic_int(1)], w_u, ctx_u), ctx_u),
            w_u, ctx_u)
        _check_cert_residual("synthetic-u-empty-bez", bez_resid, ctx_u,
                             expected_len=len(w_u))
        v_u = pp_mul(w_u, [ctx_u.padic_int(3)], ctx_u)
        _check_cert_residual(
            "synthetic-u-empty-fac",
            pp_sub(v_u, pp_mul(w_u, [ctx_u.padic_int(3)], ctx_u), ctx_u),
            ctx_u, expected_len=len(v_u))

        # Export / verifier-shape acceptance (spec SS6.11, logic pinned
        # by half_verification_accepted; verifier file not patched in
        # this slot): cert export accepted, half_verified=false and
        # contradictory doubling+cert rejected, legacy v6 doubling
        # accepted, residual below trust floor rejected.
        row = _node_to_json(tree_nc.nodes[2])
        assert row["half_verified"] is True
        assert row["doubling_verified"] is False
        assert half_verification_accepted(row, ctx50.trust_floor)
        bad = dict(row, half_verified=False, halfVerified=False)
        assert not half_verification_accepted(bad, ctx50.trust_floor)
        contra = dict(row, doubling_verified=True)
        assert not half_verification_accepted(contra, ctx50.trust_floor)
        legacy = {"doubling_verified": True}
        assert half_verification_accepted(legacy, ctx50.trust_floor)
        low_resid = dict(row, half_verification=CERT_METHOD_STOLL51,
                         cert_residual_min_abs_prec=
                         ctx50.trust_floor - 1)
        assert not half_verification_accepted(low_resid,
                                              ctx50.trust_floor)
    check("halve-cert-verify-no-cantor-double",
          test_halve_cert_verify_no_cantor_double)

    print(f"RESULT self_test stoll_halving_v7 groups={len(passed)} "
          f"pass={len(passed)} halve=stoll-5.1-c4-cert-v7 gp=not-run "
          f"synthetic_oracles=labelled")
    return 0


if __name__ == "__main__":
    sys.exit(main())

# Friction footer
# - Slowed by: plan SS2.1's unit-only Z/2^N Cantor cannot form the
#   calibration class i(P_4)+D0 itself (gcd(Y-4,Y)=-4, W_4+1 has valuation
#   1), so the Mumford layer needed padic floating arithmetic with guard
#   accounting instead of pure mod-2^N division; design docs also call g_t
#   "monic" while g_t = 1+4Y+...+4Y^(2t-1) has leading coefficient 4, which
#   directly affects the Stoll (5.1) constant c and is a second reason
#   halve() was a TODO gate rather than a from-memory formula until the
#   Prop. 5.1 transcription pinned c=4.  Driver and
#   GP helper were built by parallel agents pinning incompatible protocols
#   (halvingT/RESULT pairing idx=0-based here vs HALV_T/PAIRVEC
#   idx=1-based in stoll_halving_hilbert.gp, plus unpadded mu rows vs the
#   helper's exact 2t-1 shape); reconciled driver-side to the helper's
#   grammar, but with no GP run in the reconciliation slot (heavy CAS
#   running) the helper is still syntax-unexecuted -- first use is the
#   mu=1 / mu=-z toy batch, not a tree batch.
# - Guessed: guard=10 above the 2e floor suffices for Cantor guard
#   consumption at tree depth (calibration-scale adds consume >=1 bit, but
#   multiples of D0 show guard consumption jumping past 10 already at
#   10*D0 at N=40 -- Mumford coordinates are ill-conditioned near degree
#   drop, so C7 validation must measure guard consumption per node and
#   reprice N/depth before C13; run_tree aborts rather than widening
#   tolerance); reduced data is non-integral
#   already at 9*D0, so pairing_mu clears denominators by a square factor
#   and export carries padic coefficients); constancy at the
#   given representatives (driver refuses PASS export otherwise unless
#   partition union is explicitly allowed); GP batch throughput adequate
#   (unmeasured; helper unexecuted as of the protocol reconciliation).
# - Rule that would help: when driver and GP helper are built by parallel
#   swarm agents, the brief pins the batch-file globals, row shapes, and
#   START/NEWTON/PAIRVEC/RESULT tokens (incl. idx base) up front, so
#   neither side invents its own grammar.  Cond2 implementation briefs
#   also pin, up front, the
#   exact model polynomial with leading coefficient, D0 Mumford data, disk
#   congruence+representatives, Selmer JSON path+sha256, N pair from the
#   2e+guard formula, and whether the GP helper / Stoll (5.1) transcription
#   are in scope -- and any agent touching pairing coordinates ships
#   calibration through the production path in the same slot, since
#   coordinate drift is the easiest silent cond2 break.
# - Halve/trust slot (v3): slowed by pp_gcd_ext being ill-conditioned for
#   the K2 inverse (degree-7 'gcd' for the C7 calibration s; inverse is
#   now a Padic linear solve) and by Newton stopping: stopping s at the
#   trust floor left tracked abs_prec overstating true coefficient
#   accuracy (invariant remainder val~24, N-independent), so sqrt now
#   iterates to alpha's own known precision.  Guessed: loss per halve
#   (~17 bits s->w at the C7 calibration node, min_abs_prec 89->73 at
#   N=90) stays within the repriced N=90/100 budget at tree depth --
#   the pre-pairing trust check aborts fail-closed if not, and C7
#   instrumentation must measure per-depth loss before C13 pricing.
#   Rule that would help: any iterative p-adic solver in this repo states
#   its stopping target in coefficient abs_prec terms and truncates /
#   iterates to the input's known precision, since Padic abs_prec alone
#   does not represent truncation error.
# - Plumbing slot (v4): slowed by fix ownership being unpinned (c13_q_verify
#   SS4 suggests verifier aliases, this slot owned only the driver), so all
#   eight fixes landed driver-side as dual-emitted canonical keys -- alias
#   accretion the verify doc warned about, accepted here to unblock the
#   first export without touching the verifier.  Guessed: scaled-residue
#   mumfordA/mumfordB (2^scale_exp * coeff mod 2^N, padic dicts
#   authoritative) is an acceptable non-integral node encoding for a
#   shape-checking verifier; if a future verifier recomputes Mumford
#   arithmetic from the rows it must read mumford_scale_exp.  Rule that
#   would help: driver+verifier briefs pin one canonical key spelling per
#   field plus a shared synthetic export fixture run through the verifier
#   in both self-tests (c13_q_verify friction footer), so plumbing is
#   proved before a CAS slot, not inferred key-by-key.
# - Instrumentation slot (v5, t6 SS4.1 step 1): slowed by FAIL sites that
#   raise inside mumford_add/halve_fn with no rep/depth/path in scope --
#   annotating at the run_tree/calibrate call sites (exception type and
#   partial tree preserved via args rewrite) was the only disjoint-scope
#   option; batch pairing failures are not single-node attributable, so
#   they emit one FAIL line per class instead of picking a culprit.
#   Guessed: path="root[/coset...]" + stage/role tokens are enough to
#   reconstruct L(depth) from the diagnostic log (SS4.1 step 3) without
#   an export-schema change.  Rule that would help: no ladder/diagnostic
#   slot is queued unless the driver version in the log header carries
#   per-node loss logging, and validate_selmer's s=kerDim assert is
#   quoted in the preflight line (kerDim=...) so a subspace sigma is
#   refused by the driver itself, not only by a later verifier.
# - pp_trim slot (v6, halving_invariant_audit SS5.1/SS6-P3): slowed by
#   the literal audit fix shape (keep zero-at-precision coeffs with
#   abs_prec < zero_thresh=N-guard, degree consumers refuse) breaking
#   existing paths whenever Cantor/halve loss exceeds guard=10 -- the
#   normal repriced regime: cantor-stress 6-point sum at N=100 (loss
#   33, cancellation zero abs_prec ~55 < zero_thresh 90, T=36) refused
#   in Cantor reduction, and halve calibration at t=7 N=90 / t=3 N=60
#   produced no verified half.  t6 diag N=260 depth1 rep16 is the same
#   shape at production scale (input loss 66, candidate min_abs_prec
#   46 vs T=32, invariant remainder vals -44..-51 at abs_precs
#   24,-28,-30,-33,-33).  Resolution: pp_trim keeps the coefficient
#   exactly as audited, but degree consumers strip it only when
#   abs_prec >= T, truncating every remaining/companion coefficient
#   to that abs_prec so claimed precision never exceeds the degree-
#   drop certificate; below T they refuse.  Guessed: T (the scale of
#   pairing trust / doubling mod 2^T / _small_known, audit SS3) is the
#   right degree-certification scale, with the cap carrying the
#   uncertainty; a diagnostic rerun must confirm no strip below T and
#   measure how often caps bind min_abs_prec.  Rule that would help:
#   every polynomial-length/degree decision in this driver states the
#   abs_prec it was certified at, and planted P1/P2/P4 (audit SS6)
#   land before the next tree slot so trim refusals vs candidate
#   defects are distinguishable in vitro.
# - Cert slot (v7, halving_verify_fix_spec.md): slowed by the spec's own
#   seams -- SS4.3 returns cert=None for identity/squarefree-only halves,
#   but SS6's synthetic wrong-half test uses halve_certified(2*P_4)[1]
#   (squarefree-only) as the real cert that must catch a wrong half at
#   stage=verify, and SS4.4/SS4.5 thread method/residuals for every
#   descended node; a None cert satisfies none of those.  Resolution:
#   unified HalfCert for all three methods, recorded p_a/p_b/q_a/q_b so
#   tree re-verification catches mismatched halves, and Q = Q_sq + Q_sf
#   stated as a trusted construction invariant alongside minimality and
#   d_f = 1 (re-deriving the sum would reintroduce the amplifier).
#   Guessed: cert residuals clear abs_prec >= T on curves priced for the
#   double (u/v witness precision was never logged before v7; self-test
#   witness-loss notes at t=7/3 are the first measurements, prod curves
#   still need the spec SS7 toy/calib rerun + cross-validation diag
#   before any repricing, and t11 gets no N from this change).  Rule
#   that would help: a verification flag in an export names the method
#   actually run, never the method it replaced (doubling_verified=false
#   explicitly in v7), and any acceptance check more expensive than the
#   construction it verifies justifies itself against a
#   hypothesis-certificate check first.
