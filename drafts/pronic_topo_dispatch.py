#!/usr/bin/env python3
"""Pronic topo dispatch: one-job GHA build of the pronic Lean chain.

Why this file exists: drafts/impl_pronic_topo.py builds 9-12 local
modules in dependency order inside ONE job (fresh runners share no
oleans), but the heavy-slot workflow has no kind that both installs
Lean+Mathlib and runs a python wrapper (kind=lean runs one .lean
file; kind=python installs only pari-gp). This dispatcher closes
that gap without a workflow edit:

  local (default)   --print       print the exact gh dispatch command
                    --check-only  light preflight, build nothing
  on GHA            --run-slot    bootstrap elan Lean v4.34.1 +
                                  Mathlib d13f23b7 cache (same pins
                                  as workflow kind=lean), set
                                  LEAN_PATH, then run impl_pronic_topo

Dispatch (main-held, after commit+push of this file):
  gh workflow run heavy-slot.yml --ref <R1.H2 branch> \
    -f kind=python -f target=drafts/pronic_topo_dispatch.py \
    -f args="--run-slot" -f inner_timeout_seconds=10800 \
    -f timeout_minutes=240
Add --include-composite to args only after core 9/9 green
(inner 13500, timeout_minutes=300). h2_pronic_bridge.lean is
ABSENT at writing, so --include-bridge must not be dispatched.

Caps frozen: per-module caps live in impl_pronic_topo.TOPO
(hensel_split/composite_certs 1800, others 900); inner timeout
above = bootstrap allowance 1800 + sum of selected caps. Never
extend in-slot; expiry is a finding, priced for Jason.

Acceptance: artefact slot-out/slot.log with EXIT:0 AND last RESULT
  RESULT pronic_topo upto=<n> ok=<n>/<n> fail=none
plus per-module BUILD lines, lean version, head sha. Missing
RESULT = failure even at EXIT:0. PASS proves elaboration only;
it does not discharge pronic_large_t, BHV (OPEN-PUBLISHED), or
close any curve/leaf. H2 remains open.

Exit: 0 print/check ok or topo ok; 2 refusal; else topo rc.
Last line always RESULT pronic_topo_dispatch ...
"""

import argparse
import hashlib
import os
import shutil
import subprocess
import sys
from pathlib import Path

ROOT = Path(__file__).resolve().parent.parent
IMPL = ROOT / "drafts" / "impl_pronic_topo.py"
LEAN_TOOLCHAIN = "leanprover/lean4:v4.34.1"
MATHLIB_REV = "d13f23b723b8a846827a245b89c10fc7d3f11612"
BOOTSTRAP_ALLOWANCE = 1800

CORE = ["quad_ideal_bridge", "hensel_split", "small_bases_3_4_7",
        "qadic_aligned_jay", "h2_free_kills", "h2_trackB_engine",
        "h2_trackB_ruleB", "h2_trackB_helpers", "h2_trackB_closed"]
COMPOSITE = ["composite_helpers", "composite_certs"]
CAPS = {"hensel_split": 1800, "composite_certs": 1800}  # else 900


def result(mode, ok, fail="none"):
    print(f"RESULT pronic_topo_dispatch mode={mode} ok={ok} fail={fail}",
          flush=True)


# Tactic -> providing Mathlib module(s). Run 50854066306 burned
# the 96s bootstrap then died at module 1/9: quad_ideal_bridge
# uses linear_combination 6x but imported only NormNum/Linarith/
# Ring/Parity (unknown tactic :329/:368/:426/:453). Run
# 50854757312 (quad import fixed, modules 1-2 green) then died
# at module 3/9: small_bases_3_4_7 uses ring 15x but imports
# only Nat.Prime/NormNum/Linarith/LinearCombination (unknown
# tactic :54/:57/:60/...). Lint in preflight, before bootstrap/
# build, with the exact one-line remedy. A tactic counts as
# provided if imported directly or via a local module imported
# (transitively) by the file. Only tactics proven NOT to arrive
# transitively via the other Mathlib imports in these files are
# listed (ext/norm_num do arrive that way; listing them would
# false-refuse quad_ideal_bridge/h2_free_kills).
TACTIC_IMPORTS = {
    "linear_combination": ("Mathlib.Tactic.LinearCombination",),
    "ring": ("Mathlib.Tactic.Ring", "Mathlib.Tactic.Ring.Basic"),
}


def tactic_import_lint(modules):
    import re
    def imports_of(mod, seen=None):
        seen = set() if seen is None else seen
        src = ROOT / f"{mod}.lean"
        if mod in seen or not src.exists():
            return set()
        seen.add(mod)
        out = set()
        for imp in re.findall(r"^import (\S+)", src.read_text(), re.M):
            out.add(imp)
            if "." not in imp:  # local module
                out |= imports_of(imp, seen)
        return out
    for mod in modules:
        text = (ROOT / f"{mod}.lean").read_text()
        have = imports_of(mod)
        for tactic, providers in TACTIC_IMPORTS.items():
            if (re.search(rf"\b{tactic}\b", text)
                    and not any(p in have for p in providers)):
                return (f"{mod}.lean uses {tactic} but neither it nor "
                        f"its local imports import {providers[0]}; add "
                        f"`import {providers[0]}` to {mod}.lean "
                        f"(runs 50854066306/50854757312 root cause)")
    return None


def preflight(modules):
    """Light checks only: files, patch state, impl presence. No Lean."""
    err = tactic_import_lint(modules)
    if err:
        return err
    if not IMPL.exists():
        return "drafts/impl_pronic_topo.py absent"
    for mod in modules:
        src = ROOT / f"{mod}.lean"
        if not src.exists():
            return f"{mod}.lean absent"
        print(f"pin {mod}.lean sha256="
              f"{hashlib.sha256(src.read_bytes()).hexdigest()}", flush=True)
    for mod in ("h2_trackB_ruleB", "composite_helpers", "composite_certs"):
        if "import qadic_aligned\n" in (ROOT / f"{mod}.lean").read_text():
            return f"{mod}.lean still imports qadic_aligned (patch missed)"
    if "import quad_ideal_bridge" not in (ROOT / "hensel_split.lean").read_text():
        return "hensel_split.lean lacks quad_ideal_bridge import"
    return None


def inner_timeout(modules):
    return BOOTSTRAP_ALLOWANCE + sum(CAPS.get(m, 900) for m in modules)


def print_dispatch(modules, extra_args):
    inner = inner_timeout(modules)
    minutes = inner // 60 + 60  # job headroom over inner cap
    args = "--run-slot" + (f" {extra_args}" if extra_args else "")
    print("gh workflow run heavy-slot.yml "
          "--ref Goormaghtigh.goormaghtigh_conjecture.R1.H2 "
          "-f kind=python -f target=drafts/pronic_topo_dispatch.py "
          f"-f args=\"{args}\" -f inner_timeout_seconds={inner} "
          f"-f timeout_minutes={minutes}", flush=True)
    print(f"modules={len(modules)} caps_sum="
          f"{inner - BOOTSTRAP_ALLOWANCE} bootstrap={BOOTSTRAP_ALLOWANCE}",
          flush=True)


def run(cmd, **kw):
    print("+ " + " ".join(cmd), flush=True)
    return subprocess.run(cmd, **kw).returncode


def bootstrap():
    """Install elan+Mathlib exactly as workflow kind=lean. GHA only."""
    home = Path.home()
    elan_bin = home / ".elan" / "bin"
    if shutil.which("lean") is None and not (elan_bin / "lean").exists():
        rc = run(["bash", "-c",
                  "curl -sSf https://raw.githubusercontent.com/"
                  "leanprover/elan/master/elan-init.sh | "
                  f"sh -s -- -y --default-toolchain {LEAN_TOOLCHAIN}"])
        if rc:
            return rc
    os.environ["PATH"] = f"{elan_bin}:{os.environ['PATH']}"
    mathlib = home / "mathlib4"
    if not mathlib.exists():
        rc = run(["git", "clone", "--filter=blob:none",
                  "https://github.com/leanprover-community/mathlib4",
                  str(mathlib)])
        if rc:
            return rc
        rc = run(["git", "-C", str(mathlib), "checkout", MATHLIB_REV])
        if rc:
            return rc
        rc = run([str(elan_bin / "lake"), "exe", "cache", "get"],
                 cwd=mathlib)
        if rc:
            return rc
    deps = sorted(str(p) for p in
                  mathlib.glob(".lake/packages/*/.lake/build/lib/lean"))
    os.environ["LEAN_PATH"] = ":".join(
        [str(ROOT), str(mathlib / ".lake/build/lib/lean")] + deps)
    print(f"LEAN_PATH={os.environ['LEAN_PATH']}", flush=True)
    return run(["lean", "--version"])


def main(argv=None):
    ap = argparse.ArgumentParser(description=__doc__)
    ap.add_argument("--print", action="store_true", dest="print_cmd",
                    help="print gh dispatch command (default)")
    ap.add_argument("--check-only", action="store_true",
                    help="light preflight only, build nothing")
    ap.add_argument("--run-slot", action="store_true",
                    help="GHA only: bootstrap Lean/Mathlib, run topo")
    ap.add_argument("--include-composite", action="store_true")
    ap.add_argument("--include-bridge", action="store_true",
                    help="refused while h2_pronic_bridge.lean absent")
    args = ap.parse_args(argv)

    modules = list(CORE) + (COMPOSITE if args.include_composite else [])
    if args.include_bridge:
        modules.append("h2_pronic_bridge")

    err = preflight(modules)
    if err:
        print(f"REFUSE {err}", flush=True)
        result("preflight", 0, "preflight")
        return 2
    if args.check_only:
        result("check_only", 1)
        return 0
    if not args.run_slot:
        extra = " ".join(f for f, on in
                         [("--include-composite", args.include_composite),
                          ("--include-bridge", args.include_bridge)] if on)
        print_dispatch(modules, extra)
        result("print", 1)
        return 0
    if os.environ.get("GITHUB_ACTIONS") != "true":
        print("REFUSE --run-slot is GHA-only (local VM balloon; "
              "Lean checks serialized main-held)", flush=True)
        result("run_slot", 0, "not_gha")
        return 2
    rc = bootstrap()
    if rc:
        result("run_slot", 0, "bootstrap")
        return rc
    topo_args = []
    if args.include_composite:
        topo_args.append("--include-composite")
    if args.include_bridge:
        topo_args.append("--include-bridge")
    rc = run([sys.executable, "-u", str(IMPL)] + topo_args, cwd=ROOT)
    result("run_slot", 1 if rc == 0 else 0,
           "none" if rc == 0 else "topo")
    return rc


if __name__ == "__main__":
    sys.exit(main())

# Friction footer
# - Friction: topo wrapper sat undispatched because no workflow
#   kind installs Lean AND runs python; sheets re-derived this.
#   Rule: dispatch cards name the exact workflow kind + target +
#   inner timeout, verified against heavy-slot.yml at writing;
#   if no kind fits, ship a self-bootstrapping dispatcher in the
#   same slot instead of another design sheet.
# - Friction: h2_pronic_bridge in topo table but file absent.
#   Rule: topo tables re-grep module existence at dispatch;
#   absent module = refused flag, not a queued failure.
# Measure: next pronic artefact = slot.log RESULT 9/9 (or dated
# failure), 0 new pronic prep sheets.
