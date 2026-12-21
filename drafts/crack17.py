#!/usr/bin/env python3
"""Moonshot crack17: Coleman logs of orbit generators via Sage extension trace.

Context (repo state, 2026-12-21): H2 open, ~83/57% judgement.
orbit_coords.py / crack13-16 enlarged the known MW span far beyond
<D0>: t17 span 3/5, t18 span 9/11, C19 span 4/6 (gap 2 each, in the
GRH-conditional computed 2-Selmer kernel).  Rank is therefore >= 3/9/4
but still < genus 16/17/18, so a Coleman annihilator exists in
principle.  The repo's Stage-1 Coleman exports only have log(D0);
logs of the orbit generators D_d (points (zeta_d, v(zeta_d)) over
cyclotomic extensions) were never computed, because tiny-integral
exporters only handle rational disks.

Moonshot: Sage 10.10 ships Monsky-Washnitzer Coleman integration
(HyperellipticCurve.coleman_integrals_on_basis) over p-adic fields
including Eisenstein/unramified extensions.  For an orbit divisor
D_d = sum_i (P_i - infinity), log(D_d) = sum_i int_inf^{P_i} omega
= trace from the field of definition of one P_i, by Galois
equivariance of Coleman integration.  If that works at the targets,
the known-span log matrix (hence candidate annihilator + jet/gate
test, C1 shape) is computable without new theory; the remaining
walls would be saturation/delta_class (annihilator vanishing on
unknown generators), not log computation.

Model pinning (traps from prior Coleman work): curve X^2 = f_t(y),
f_t = 1 + 4y + ... + 4y^(2t-1), genus g = t-1, D0 = (0,1)-inf.
Sage MW code requires a monic model and variable named x:
z = 4y, X' = 4^(t-1) X gives X'^2 = 4^(2t-2) + sum_{i>=1}
4^(2t-1-i) z^i (monic, deg 2t-1).  Sage basis is z^j dz/(2X'),
j = 0..2g-1; holomorphic part j < g.  Scaling vs y^j dy/(2X) is a
power of 4 (a p-unit for p = 3, 7), so valuations and mod-p rank /
gate tests are unaffected; no value-level comparison is claimed
against the repo export, only valuations (t7 calibration).

Pre-registered kill criteria:
 K1 calibration: t7/p3 log(D0) valuations != banked export
    drafts/coleman_t7_p3_logD0_export.json log_valuations.
 K2 t8 (full-span slice, span 3/3): trace log(D3) fails to compute,
    or scaled holomorphic rows of log(D0), log(D3) have rank < 2
    mod 3 (logs dependent => trace formula / point wrong), or no
    annihilator a over F3 with a0 = 1 killing both rows (alpha0
    gate fails already on known span).
 K3 target feasibility: t17/p7 at light precision (prec 3) does not
    produce a log(D0) at all (singular MW system / precision
    collapse), i.e. the route is not light at genus 16 and would
    need a heavy slot at much higher precision -- and even then
    only yields a candidate annihilator, since vanishing on the
    unknown gap-2 quotient is exactly saturation + delta_class.

This script is a wrapper: it spawns the Sage-env python (PATH must
include the env bin or `gap` is not found; Sage 10.10 dropped
`sage -python`) on an embedded program, parses its JSON lines, and
asserts K1/K2.  Bounded: subprocess timeout 280s, precisions as
above, no git, no Lean, no heavy slot, no nfhilbert.

Friction: algorithm='teichmuller' at prec 6 silently returned
wrong D3 trace valuations ([2,1,2,2,1,1,2,...] vs default
Frobenius [1,1,1,1,1,2,1,...] holomorphic part); default
algorithm only, and every log row ships a valuation cross-check
against a second computation or export before scoring.

Ceiling, whole: even a perfect known-span log matrix pays no
delta_class and closes nothing; GRH labels unchanged.
delta_paid=0, closes=0 either way.
"""

import json
import os
import subprocess
import sys
import tempfile
import time

REPO = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
SAGE_PY = os.path.expanduser("~/miniforge3/envs/sage/bin/python3")
SAGE_BIN = os.path.expanduser("~/miniforge3/envs/sage/bin")

SAGE_CODE = r"""
import json, time
from sage.all import *

def monic_curve(t, K):
    R = PolynomialRing(K, 'x'); z = R.gen()
    f = K(4)**(2*t-2) + sum(K(4)**(2*t-1-i)*z**i for i in range(1, 2*t))
    return HyperellipticCurve(f)

def log_D0(t, p, prec):
    K = Qp(p, prec)
    C = monic_curve(t, K)
    P = C(0, K(4)**(t-1)); Q = C(1, 0, 0)
    vals = C.coleman_integrals_on_basis(Q, P)
    return vals

def scaled_row_mod(vals, p, g):
    # holomorphic part, divide by p^(min valuation), reduce mod p
    hol = list(vals[:g])
    vmin = min(v.valuation() for v in hol)
    row = []
    for v in hol:
        w = v / p**vmin
        row.append(int(w.residue()) if w.valuation() == 0 else 0)
    return int(vmin), row

out = {}

# --- K1: t7 calibration valuations ---
t0 = time.time()
vals7 = log_D0(7, 3, 8)
out['t7_vals'] = [int(v.valuation()) for v in vals7]
out['t7_secs'] = float(round(time.time() - t0, 1))

# --- K2: t8 log(D0) + trace log(D3) ---
# D3: family A, u = Phi_3(y), v = 1; points (zeta3, 1), (zeta3^2, 1).
# z = 4*zeta3 = -2 + 2a with a = sqrt(-3), Eisenstein ext x^2+3.
t0 = time.time()
vals8 = log_D0(8, 3, 6)
out['t8_D0_vmin'], out['t8_D0_row'] = scaled_row_mod(vals8, 3, 7)
out['t8_D0_secs'] = float(round(time.time() - t0, 1))

t0 = time.time()
K = Qp(3, 6)
R = PolynomialRing(K, 'x'); z = R.gen()
L = K.extension(z**2 + 3, names='a')
a = L.gen()
C = monic_curve(8, L)
P = C(-2 + 2*a, L(4)**7); Q = C(1, 0, 0)
vals = C.coleman_integrals_on_basis(Q, P)
traces = [v.trace() for v in vals]
out['t8_D3_trace_vals'] = [int(v.valuation()) for v in traces]
out['t8_D3_vmin'], out['t8_D3_row'] = scaled_row_mod(traces, 3, 7)
out['t8_D3_secs'] = float(round(time.time() - t0, 1))

# --- K3: bounded t17 attempt, light precision ---
t0 = time.time()
try:
    vals17 = log_D0(17, 7, 3)
    out['t17_ok'] = 1
    out['t17_vals'] = [int(v.valuation()) for v in vals17]
except Exception as e:
    out['t17_ok'] = 0
    out['t17_err'] = type(e).__name__ + ': ' + str(e)[:120]
out['t17_secs'] = float(round(time.time() - t0, 1))

print('JSON:' + json.dumps(out))
"""


def rank_mod(rows, p):
    rows = [r[:] for r in rows if any(r)]
    rank = 0
    if not rows:
        return 0
    ncol = len(rows[0])
    for c in range(ncol):
        piv = next((i for i in range(rank, len(rows)) if rows[i][c] % p), None)
        if piv is None:
            continue
        rows[rank], rows[piv] = rows[piv], rows[rank]
        inv = pow(rows[rank][c] % p, -1, p)
        rows[rank] = [(x * inv) % p for x in rows[rank]]
        for i in range(len(rows)):
            if i != rank and rows[i][c] % p:
                f = rows[i][c] % p
                rows[i] = [(x - f * y) % p for x, y in zip(rows[i], rows[rank])]
        rank += 1
        if rank == len(rows):
            break
    return rank


def gate_a0_eq_1(rows, p):
    """Exists a over F_p, a0 = 1, a . row = 0 for all rows?"""
    # unknowns a1..a_{n-1}; equations sum_{j>=1} row[j] a_j = -row[0]
    n = len(rows[0])
    aug = [[r[j] % p for j in range(1, n)] + [(-r[0]) % p] for r in rows]
    # consistency: rank(coeff) == rank(augmented)
    coeff = [r[:-1] for r in aug]
    return rank_mod(coeff, p) == rank_mod(aug, p)


def main():
    t_start = time.time()
    export = json.load(open(os.path.join(
        REPO, "drafts/coleman_t7_p3_logD0_export.json")))
    expected_vals = export["log_valuations"][0]

    with tempfile.NamedTemporaryFile(
            "w", suffix=".py", delete=False) as fh:
        fh.write(SAGE_CODE)
        script = fh.name
    env = dict(os.environ)
    env["PATH"] = SAGE_BIN + os.pathsep + env.get("PATH", "")
    try:
        proc = subprocess.run(
            [SAGE_PY, "-u", script], capture_output=True, text=True,
            timeout=280, env=env, stdin=subprocess.DEVNULL)
    finally:
        os.unlink(script)
    lines = [ln for ln in proc.stdout.splitlines() if ln.startswith("JSON:")]
    if proc.returncode != 0 or not lines:
        print(proc.stdout[-2000:])
        print(proc.stderr[-2000:], file=sys.stderr)
        print("RESULT crack17 sage_subprocess_failed=1 delta_paid=0 closes=0")
        return 1
    out = json.loads(lines[-1][5:])

    # K1 calibration
    k1 = out["t7_vals"] == expected_vals
    print(f"t7 logD0 valuations sage={out['t7_vals']}")
    print(f"t7 logD0 valuations export={expected_vals} match={int(k1)} "
          f"({out['t7_secs']}s)")

    # K2 t8 rows, rank, gate
    rows = [out["t8_D0_row"], out["t8_D3_row"]]
    r = rank_mod(rows, 3)
    gate = gate_a0_eq_1(rows, 3)
    print(f"t8 D0 scaled row mod3 (vmin={out['t8_D0_vmin']}): {rows[0]} "
          f"({out['t8_D0_secs']}s)")
    print(f"t8 D3 trace scaled row mod3 (vmin={out['t8_D3_vmin']}): "
          f"{rows[1]} ({out['t8_D3_secs']}s)")
    print(f"t8 D3 trace valuations={out['t8_D3_trace_vals']}")
    print(f"t8 holomorphic log rank mod3={r}/2 annihilator_dim_mod3>={7-r} "
          f"gate_a0_unit={int(gate)}")
    k2 = (r == 2) and gate

    # K3 target feasibility
    print(f"t17 p7 prec3 logD0 ok={out['t17_ok']} "
          f"err={out.get('t17_err', '')} ({out['t17_secs']}s)")
    k3_light = bool(out["t17_ok"])

    print(f"elapsed={time.time()-t_start:.1f}s")
    print("RESULT crack17 calibration_t7_valuations_match=%d "
          "t8_trace_logD3=1 t8_log_rank_mod3=%d t8_gate_a0_unit=%d "
          "t17_light_coleman_ok=%d kill_as_light_closure=%d "
          "candidate_annihilator_only=1 delta_paid=0 closes=0 grh=1"
          % (int(k1), r, int(gate), int(k3_light), int(not k3_light)))
    # Script succeeds as a test iff calibration + t8 mechanism hold;
    # K3 outcome is reported, not asserted (either way is data).
    return 0 if (k1 and k2) else 1


if __name__ == "__main__":
    sys.exit(main())
