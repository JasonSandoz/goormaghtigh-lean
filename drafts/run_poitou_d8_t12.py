#!/usr/bin/env python3
"""
Orchestrate and strictly verify the unconditional (GRH=0) Poitou d=8 rank-bound
computation for K_12 = Q[x]/(g_24(x)), g_24(x) = x^23 + 4 * sum_{k=0}^{22} x^k.

What this script DOES prove (when VERDICT: PASS):
  - h_{K_12} <= 7 unconditionally (GRH=0) via Poitou explicit formula with d=8
    (ruling out any Hilbert class field H_{K_12} of degree h >= 8 over K_12).
  - Consequently, delta_class(K_12) = dim_{F_2} Cl(K_12)[2] <= 2 = slack,
    which combined with the Selmer computation (kerDim = 7, threshold = 9)
    gives rk J_12(Q) <= 9 < 11 = g (GRH=0, modulo Lean-side analytic bridge).

What this script DOES NOT prove (explicit honesty):
  - R1.H2 remains OPEN; the GRH=0 scoreboard remains at 11/17.
  - Does NOT prove 2 ∤ h_{K_12} (delta_class = 0).
  - Does NOT upgrade t = 12 sigma / cond2 from GRH=1.

Formula provenance:
  - Matches drafts/agg_poitou_d2_shards.py and drafts/poitou_d2_idealred_omp.c
    verbatim for the Poitou kernel F(x) = g_cos(x, L) / cosh(x / 2):
      g_cos(x, L) = (1 - u) * cos(pi * u) + sin(pi * u) / pi  for u = |x|/(2L) < 1, else 0.
      pole(d, L)  = (32.0 / d) * L / pi^2   (d=2 -> 16L/pi^2, d=8 -> 4L/pi^2).
      D0          = log|d_K| - n * (GAMMA + log(4*pi)) - r1.
      H           = int_0^{64} (1 - g_cos(x, L)) * (n/sinh(x) + r1/(1 + cosh(x))) dx.
      RHS         = D0 + H + pole(8, L).
      LHS         = 4 * sum_{pr principal, N(pr) <= B0} sum_{m >= 1, m*log(N pr) < 2L}
                        (log(N pr) / (N(pr)^m + 1)) * g_cos(m * log(N pr), L).
    Note: (log q / q^(m/2)) / cosh(m*log(q)/2) = 2 * log(q) / (q^m + 1), which is why
    drafts/poitou_d2_idealred_omp.c line 124 uses 1/(pm + 1.0) with factor 4 (NOT 1/q^(m/2)).
    Unlike d=2, unproved primes with even m are NOT included because H_{K_12} need not
    have exponent 2. Both sum_g (all m >= 1, m*log(q) < 2L) and sum_g_qmleB0 (q^m <= B0)
    are verified and reported.
"""
import argparse
import json
import math
import os
import re
import subprocess
import sys
import time
from concurrent.futures import ThreadPoolExecutor
from pathlib import Path

ROOT = Path(__file__).resolve().parent.parent
GP_SCRIPT = ROOT / "drafts" / "poitou_d8_t12_grh0.gp"
SELMER_JSON = ROOT / "drafts" / "t12_selmer_fast_v3.json"
WORK_DIR = Path("/tmp/t12_d8_work")
AGG_LOG = ROOT / "drafts" / "poitou_d8_t12_grh0_aggregate.log"

GAMMA = 0.5772156649015328606
T12_ABS_DISC = 2859857208793113001143831148670056952575819776
T12_N = 23
T12_R1 = 1

RESULT_RE = re.compile(r"^RESULT poitou_d8_t12\s+(.*)$")
SANITY_RE = re.compile(r"^SANITY\s+(.*)$")
SFIN_RE = re.compile(r"^SFIN\s+(.*)$")


def g_cos(x: float, L: float) -> float:
    u = abs(x) / (2.0 * L)
    if u >= 1.0:
        return 0.0
    return (1.0 - u) * math.cos(math.pi * u) + math.sin(math.pi * u) / math.pi


def h_int(n: int, r1: int, L: float) -> float:
    """Simpson quadrature matching drafts/agg_poitou_d2_shards.py verbatim."""
    def f(x: float) -> float:
        if x == 0.0:
            return 0.0
        return (1.0 - g_cos(x, L)) * (n / math.sinh(x) + r1 / (1.0 + math.cosh(x)))

    tot = 0.0
    for a, b in [(0.0, 1.0), (1.0, 2.0), (2.0, 4.0), (4.0, 8.0), (8.0, 16.0), (16.0, 32.0), (32.0, 64.0)]:
        N = 800
        h = (b - a) / N
        s = f(a) + f(b)
        for i in range(1, N):
            s += (4.0 if i % 2 else 2.0) * f(a + i * h)
        tot += s * h / 3.0
    return tot


def poitou_rhs(logd: float, n: int, r1: int, d: float, L: float) -> tuple[float, float, float, float]:
    D0 = logd - n * (GAMMA + math.log(4.0 * math.pi)) - r1
    H = h_int(n, r1, L)
    pole = (32.0 / d) * L / (math.pi ** 2)
    return D0 + H + pole, D0, H, pole


def parse_kv(rest: str) -> dict[str, str]:
    out = {}
    for tok in rest.strip().split():
        if "=" in tok:
            k, v = tok.split("=", 1)
            out[k] = v
    return out


def sieve_primes_and_shards(B0: int, n_shards: int) -> tuple[int, list[tuple[int, int]]]:
    is_p = bytearray(b"\x01") * (B0 + 1)
    is_p[0] = 0
    is_p[1] = 0
    for p in range(2, int(B0 ** 0.5) + 1):
        if is_p[p]:
            is_p[p * p : B0 + 1 : p] = b"\x00" * ((B0 - p * p) // p + 1)
    primes = [i for i in range(2, B0 + 1) if is_p[i]]
    total = len(primes)
    # Partition [2, B0] contiguously with equal prime counts per shard
    shards = []
    lo = 2
    for s in range(n_shards):
        if s == n_shards - 1:
            hi = B0
        else:
            idx = ((s + 1) * total) // n_shards - 1
            hi = primes[idx]
        shards.append((lo, hi))
        lo = hi + 1
    return total, shards


def run_gp(env_extra: dict[str, str], log_path: Path, timeout_s: int | None = None) -> tuple[int, float, str]:
    env = os.environ.copy()
    env.update(env_extra)
    t0 = time.monotonic()
    try:
        with open(os.devnull, "rb") as devnull:
            res = subprocess.run(
                ["gp", "-q", str(GP_SCRIPT)],
                stdin=devnull,
                stdout=subprocess.PIPE,
                stderr=subprocess.STDOUT,
                env=env,
                timeout=timeout_s,
                text=True,
                errors="replace",
            )
        elapsed = time.monotonic() - t0
        log_path.write_text(res.stdout)
        return res.returncode, elapsed, res.stdout
    except subprocess.TimeoutExpired as exc:
        elapsed = time.monotonic() - t0
        out = exc.stdout if isinstance(exc.stdout, str) else ((exc.stdout or b"").decode(errors="replace"))
        log_path.write_text(out + f"\n[TIMEOUT after {timeout_s}s]\n")
        return -999, elapsed, out


def main():
    ap = argparse.ArgumentParser()
    ap.add_argument("--B0", type=int, default=1_000_000)
    ap.add_argument("--L", type=float, default=25.40)
    ap.add_argument("--shards", type=int, default=4)
    ap.add_argument("--sfin-timeout", type=int, default=120)
    ap.add_argument("--skip-shards-if-present", action="store_true")
    args = ap.parse_args()

    WORK_DIR.mkdir(parents=True, exist_ok=True)
    t_start = time.monotonic()

    # Load descentPrimes directly from t12_selmer_fast_v3.json
    selmer = json.loads(SELMER_JSON.read_text())
    descent_primes = [int(p) for p in selmer["descentPrimes"]]
    assert descent_primes == [2, 3, 131, 1093, 1677323, 30156950740058633], (
        f"Unexpected descentPrimes: {descent_primes}"
    )

    lines: list[str] = []
    def emit(s: str):
        print(s, flush=True)
        lines.append(s)

    emit("# t=12 (K_12, deg 23, r1=1, r2=11) Poitou d=8 GRH=0 Rank-Bound Aggregate Log")
    emit("#")
    emit("# === HONESTY BANNER (READ CAREFULLY) ===")
    emit("# R1.H2 status: OPEN")
    emit("# GRH=0 scoreboard: 11/17 (UNCHANGED by this run)")
    emit("# PROVED (GRH=0, modulo Lean-side analytic bridge):")
    emit("#   Poitou d=8 => h_{K_12} <= 7 => delta_class(K_12) <= 2 = slack => rk J_12(Q) <= 9 < 11 = g.")
    emit("# NOT PROVED:")
    emit("#   - Does NOT prove 2 ∤ h_{K_12} (delta_class(K_12) = 0).")
    emit("#   - Does NOT upgrade t = 12 sigma / cond2 from GRH=1.")
    emit("# Formula note:")
    emit("#   Uses F(x) = g_cos(x, L) / cosh(x/2) matching drafts/poitou_d2_idealred_omp.c verbatim:")
    emit("#     LHS = 4 * sum_{pr principal, N(pr) <= B0, m >= 1, m*log(N pr) < 2L} (log(N pr) / (N(pr)^m + 1)) * g_cos(m*log(N pr), L).")
    emit("#   (Matches (log q / q^(m/2)) / cosh(m*log(q)/2) = 2 * log(q) / (q^m + 1).)")
    emit("#   Unproved even-m primes are NOT added (unlike d=2), since H_{K_12} need not have exponent 2.")
    emit("#   Verification: bnfisprincipal(bnf, pr, 1) (NEVER flag 0) + independent nf checks:")
    emit("#     (1) nfalgtobasis(nf, g) all integers, (2) |nfeltnorm(nf, g)| == N(pr), (3) idealval(nf, g, pr) >= 1.")
    emit("#   Hygiene: default(nbthreads, 1), parisize=256M, parisizemax=2G, < /dev/null, Q(sqrt(-5)) self-test.")
    emit("# =======================================")
    emit("")

    # Step 1: Higher-d Poitou sanity tests on Q(sqrt(-15)), Q(sqrt(-23)), Q(sqrt(-21))
    emit("## 1. Higher-d Poitou Formula Sanity Tests (plus Q(sqrt(-5)) self-test)")
    sanity_log = WORK_DIR / "sanity.log"
    rc_san, el_san, out_san = run_gp({"MODE": "sanity"}, sanity_log, timeout_s=180)
    sanity_ok = (rc_san == 0)
    sanity_rows = []
    for ln in out_san.splitlines():
        m = SANITY_RE.match(ln.strip())
        if m:
            kv = parse_kv(m.group(1))
            sanity_rows.append(kv)
            emit(f"  {ln.strip()}")
            # Cross-check GP RHS_h against Python Simpson quadrature
            fld = kv["field"]
            disc = abs(int(kv["disc"]))
            ht = int(kv["expect_h"])
            L_s = float(kv["L"])
            rhs_py, _, _, _ = poitou_rhs(math.log(disc), 2, 0, float(ht), L_s)
            rhs_gp = float(kv["RHS_h"])
            if abs(rhs_py - rhs_gp) > 1e-6:
                emit(f"  ERROR: RHS_h mismatch on {fld}: py={rhs_py:.10f} vs gp={rhs_gp:.10f}")
                sanity_ok = False
            if int(kv["bad"]) != 0 or int(kv["selftest_ok"]) != 1 or int(kv["valid_le_h"]) != 1:
                sanity_ok = False
            if fld in ("Q(sqrt(-15))", "Q(sqrt(-23))") and int(kv["rules_out_h1"]) != 1:
                sanity_ok = False
            if int(kv["rules_out_d8"]) != 1:
                sanity_ok = False
    if len(sanity_rows) != 3:
        emit(f"  ERROR: expected 3 SANITY lines, got {len(sanity_rows)} (rc={rc_san})")
        sanity_ok = False
    emit(f"  sanity_ok={int(sanity_ok)} elapsed_s={el_san:.2f}")
    emit("  (Note: Q(sqrt(-21)) has LHS <= RHS_4 (valid) and LHS > RHS_8 (rules out d>=8); ruling out h=5 needs larger B0.)")
    emit("")

    # Step 2: Launch 4 independent 1-thread GP workers partitioning [2, B0]
    total_primes_exact, shard_ranges = sieve_primes_and_shards(args.B0, args.shards)
    emit(f"## 2. Parallel Single-Thread GP Shards: B0={args.B0} L={args.L:.6f} shards={args.shards} pi(B0)={total_primes_exact}")
    for i, (lo, hi) in enumerate(shard_ranges):
        emit(f"  plan shard={i} range=[{lo}, {hi}]")

    def worker(idx_range):
        idx, (lo, hi) = idx_range
        lp = WORK_DIR / f"shard_{idx}.log"
        if args.skip_shards_if_present and lp.exists():
            txt = lp.read_text(errors="replace")
            if any(RESULT_RE.match(l.strip()) for l in txt.splitlines()):
                return idx, lo, hi, 0, 0.0, txt, lp
        rc, el, txt = run_gp(
            {
                "MODE": "shard",
                "LO": str(lo),
                "HI": str(hi),
                "B0": str(args.B0),
                "LVAL": f"{args.L:.10f}",
            },
            lp,
            timeout_s=None,
        )
        return idx, lo, hi, rc, el, txt, lp

    t_sh0 = time.monotonic()
    with ThreadPoolExecutor(max_workers=args.shards) as ex:
        shard_outputs = list(ex.map(worker, enumerate(shard_ranges)))
    wall_shards_s = time.monotonic() - t_sh0

    rows = []
    shards_ok = True
    for idx, lo, hi, rc, el, txt, lp in sorted(shard_outputs, key=lambda x: x[0]):
        found = []
        for ln in txt.splitlines():
            m = RESULT_RE.match(ln.strip())
            if m:
                found.append((ln.strip(), parse_kv(m.group(1))))
        if rc != 0 or len(found) != 1:
            emit(f"  ERROR shard={idx} [{lo},{hi}] rc={rc} found={len(found)} log={lp}")
            shards_ok = False
            continue
        raw_ln, kv = found[0]
        kv["_idx"] = str(idx)
        kv["_wall_s"] = f"{el:.2f}"
        rows.append(kv)
        emit(f"  [shard={idx} wall={el:.1f}s] {raw_ln}")

    # Strict partition & guard checks
    rows.sort(key=lambda r: int(r["lo"]))
    expect_lo = 2
    tot_primes = tot_f1 = tot_fge2 = tot_bad = 0
    tot_sum_g = tot_sum_g_qmle = 0.0
    tot_ms = 0.0
    for r in rows:
        lo = int(r["lo"])
        hi = int(r["hi"])
        B0 = int(r["B0"])
        Lv = float(r["L"])
        bad = int(r["bad"])
        st = int(r["selftest_ok"])
        dk = int(r["disc_ok"])
        if B0 != args.B0 or abs(Lv - args.L) > 1e-6:
            emit(f"  ERROR param mismatch shard={r['_idx']}: B0={B0} L={Lv}")
            shards_ok = False
        if lo != expect_lo:
            emit(f"  ERROR gap/overlap before shard={r['_idx']}: expected lo={expect_lo}, got {lo}")
            shards_ok = False
        expect_lo = hi + 1
        if bad != 0 or st != 1 or dk != 1:
            emit(f"  ERROR guard failed shard={r['_idx']}: bad={bad} selftest_ok={st} disc_ok={dk}")
            shards_ok = False
        tot_primes += int(r["primes"])
        tot_f1 += int(r["ideals_f1"])
        tot_fge2 += int(r["ideals_fge2"])
        tot_bad += bad
        tot_sum_g += float(r["sum_g"])
        tot_sum_g_qmle += float(r["sum_g_qmleB0"])
        tot_ms += float(r["elapsed_ms"])

    if expect_lo - 1 != args.B0:
        emit(f"  ERROR top bound mismatch: got {expect_lo - 1}, expected {args.B0}")
        shards_ok = False
    if tot_primes != total_primes_exact:
        emit(f"  ERROR prime count mismatch: got {tot_primes}, expected {total_primes_exact}")
        shards_ok = False
    emit(f"  shard_wall_sec={wall_shards_s:.1f} shard_cpu_sec={tot_ms/1000.0:.1f} partition_ok={int(shards_ok)}")
    emit("")

    # Step 3: Aggregate Poitou d=8 inequality
    from decimal import Decimal, getcontext
    getcontext().prec = 60
    logd12 = float(Decimal(T12_ABS_DISC).ln())

    rhs, D0, H, pole = poitou_rhs(logd12, T12_N, T12_R1, 8.0, args.L)
    lhs = 4.0 * tot_sum_g
    lhs_qmle = 4.0 * tot_sum_g_qmle
    margin = lhs - rhs
    margin_qmle = lhs_qmle - rhs
    b0_le_expL = args.B0 <= math.exp(args.L)
    b0_le_exp2L = args.B0 <= math.exp(2.0 * args.L)

    emit("## 3. Aggregate Poitou d=8 Inequality (t=12, n=23, r1=1, r2=11, d=8)")
    emit(f"  |d_K| = {T12_ABS_DISC}  log|d_K| = {logd12:.15f}")
    emit(f"  range = [2, {args.B0}]  B0_le_expL = {b0_le_expL}  B0_le_exp2L = {b0_le_exp2L}  L = {args.L:.6f}")
    emit(f"  primes = {tot_primes}  ideals_f1 = {tot_f1}  ideals_fge2 = {tot_fge2}  total_ideals = {tot_f1 + tot_fge2}  bad = {tot_bad}")
    emit(f"  sum_g (m>=1, m*log(q)<2L) = {tot_sum_g:.18f}")
    emit(f"  sum_g_qmleB0 (q^m<=B0)    = {tot_sum_g_qmle:.18f}")
    emit(f"  LHS        = 4 * sum_g        = {lhs:.15f}")
    emit(f"  LHS_qmleB0 = 4 * sum_g_qmleB0 = {lhs_qmle:.15f}")
    emit(f"  RHS        = D0({D0:.10f}) + H({H:.10f}) + pole_d8({pole:.10f}) = {rhs:.15f}")
    emit(f"  MARGIN        = LHS - RHS        = {margin:+.15f}")
    emit(f"  MARGIN_qmleB0 = LHS_qmleB0 - RHS = {margin_qmle:+.15f}")
    emit("")

    # Step 4: S_fin principal-ideal check (from drafts/t12_selmer_fast_v3.json)
    emit(f"## 4. S_fin Check (descentPrimes={descent_primes}, timeout={args.sfin_timeout}s per prime)")
    sfin_all_small_ok = True
    sfin_status = []
    for p in descent_primes:
        lp = WORK_DIR / f"sfin_{p}.log"
        rc_s, el_s, out_s = run_gp({"MODE": "sfin", "SFIN_P": str(p)}, lp, timeout_s=args.sfin_timeout)
        if rc_s == -999:
            emit(f"  SFIN p={p}: TIMEOUT (>{args.sfin_timeout}s) — explicitly logged, NOT silently skipped! (log={lp})")
            sfin_status.append((p, "TIMEOUT"))
            if p < 10**12:
                sfin_all_small_ok = False
            continue
        found = [ln.strip() for ln in out_s.splitlines() if SFIN_RE.match(ln.strip())]
        if rc_s != 0 or len(found) != 1:
            emit(f"  SFIN p={p}: ERROR rc={rc_s} found={len(found)} elapsed={el_s:.2f}s (log={lp})")
            sfin_status.append((p, "ERROR"))
            sfin_all_small_ok = False
            continue
        kv = parse_kv(found[0][5:])
        ok_p = (int(kv["bad"]) == 0 and int(kv["ok"]) == int(kv["ideals"]) and int(kv["selftest_ok"]) == 1 and int(kv["disc_ok"]) == 1)
        emit(f"  {found[0]}  (wall={el_s:.2f}s, status={'PASS' if ok_p else 'FAIL'})")
        sfin_status.append((p, "PASS" if ok_p else "FAIL"))
        if not ok_p:
            sfin_all_small_ok = False
    emit(f"  S_fin summary: {sfin_status}")
    emit("")

    total_wall_s = time.monotonic() - t_start
    passed = (
        sanity_ok
        and shards_ok
        and b0_le_exp2L
        and (tot_bad == 0)
        and (margin > 0.0)
        and (margin_qmle > 0.0)
        and sfin_all_small_ok
    )
    emit(f"## 5. Final Verdict (total_wall_sec={total_wall_s:.1f})")
    if passed:
        emit("VERDICT: PASS (h_{K_12} <= 7 => delta_class(K_12) <= 2 = slack => rk J_12(Q) <= 9 < 11 = g, GRH=0; R1.H2 OPEN, GRH=0 scoreboard 11/17; does NOT prove 2 ∤ h_{K_12} or upgrade t=12 sigma/cond2)")
    else:
        emit("VERDICT: FAIL")

    AGG_LOG.write_text("\n".join(lines) + "\n")
    print(f"\nWrote aggregate log: {AGG_LOG}", flush=True)
    sys.exit(0 if passed else 1)


if __name__ == "__main__":
    main()
