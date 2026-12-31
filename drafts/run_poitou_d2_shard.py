#!/usr/bin/env python3
"""
GHA runner wrapper for drafts/poitou_d2_idealred_omp.c.
Installs libpari-dev (if pari.h is absent), compiles with -O3 -march=native -pthread,
and runs the requested [lo, hi] shard on all available CPU cores (default 4).
"""
import argparse
import os
import subprocess
import sys
from pathlib import Path

ROOT = Path(__file__).resolve().parent.parent
SRC = ROOT / "drafts" / "poitou_d2_idealred_omp.c"
BIN = Path("/tmp/poitou_d2_idealred_omp")


def ensure_libpari():
    if Path("/usr/include/x86_64-linux-gnu/pari/pari.h").exists() or Path("/usr/include/pari/pari.h").exists():
        return
    print("Installing libpari-dev...", flush=True)
    subprocess.run(["sudo", "apt-get", "update", "-qq"], check=True)
    subprocess.run(["sudo", "apt-get", "install", "-y", "-qq", "libpari-dev", "gcc"], check=True)


def compile_bin():
    cmd = [
        "gcc", "-O3", "-march=native", "-Wall", "-Wextra", "-pthread",
        "-I/usr/include/x86_64-linux-gnu",
        str(SRC), "-o", str(BIN), "-lpari", "-lm",
    ]
    print("Compiling:", " ".join(cmd), flush=True)
    subprocess.run(cmd, check=True)


def run_shard(t, shard, lo, hi, B0, L, p_base, threads=None, max_retry=32, spot_every=50000, stack_mb=256):
    if threads is None:
        threads = os.cpu_count() or 4
    ensure_libpari()
    compile_bin()
    cmd = [
        str(BIN),
        "--t", str(t),
        "--shard", str(shard),
        "--lo", str(lo),
        "--hi", str(hi),
        "--B0", str(int(round(B0))),
        "--L", f"{L:.8f}",
        "--p-base", str(p_base),
        "--threads", str(threads),
        "--max-retry", str(max_retry),
        "--spot-every", str(spot_every),
        "--stack-mb", str(stack_mb),
    ]
    print("Running:", " ".join(cmd), flush=True)
    res = subprocess.run(cmd, check=False)
    sys.exit(res.returncode)


def main():
    ap = argparse.ArgumentParser()
    ap.add_argument("--t", type=int, required=True)
    ap.add_argument("--shard", type=int, required=True)
    ap.add_argument("--lo", type=int, required=True)
    ap.add_argument("--hi", type=int, required=True)
    ap.add_argument("--B0", type=float, required=True)
    ap.add_argument("--L", type=float, required=True)
    ap.add_argument("--p-base", type=int, default=1000000)
    ap.add_argument("--threads", type=int, default=0)
    ap.add_argument("--max-retry", type=int, default=32)
    ap.add_argument("--spot-every", type=int, default=50000)
    ap.add_argument("--stack-mb", type=int, default=256)
    args = ap.parse_args()
    threads = args.threads if args.threads > 0 else (os.cpu_count() or 4)
    run_shard(args.t, args.shard, args.lo, args.hi, args.B0, args.L, args.p_base,
              threads=threads, max_retry=args.max_retry, spot_every=args.spot_every,
              stack_mb=args.stack_mb)


if __name__ == "__main__":
    main()
