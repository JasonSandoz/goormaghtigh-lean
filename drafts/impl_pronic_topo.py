#!/usr/bin/env python3
"""Pronic topo build wrapper skeleton for GitHub Actions (heavy-slot).

Implements the spec in drafts/build_pronic_topo_gha.md S3: build local
Lean modules in dependency (topo) order inside ONE GHA job so dep
oleans persist across steps. Fresh runners share no oleans, so
parallel per-target dispatch cannot build this chain.

Skeleton status: preflight + topo table + caps + RESULT contract are
real; the per-module build loop is present but this file has NOT been
run against Lean (no Lean/git/heavy CAS by author). Main installs /
dispatches only after the pronic patch (hensel rename + qadic import
edits + BHV Q != 0) is applied and pushed, and the workflow gains a
kind that installs Lean+Mathlib then runs this python wrapper.

Labels: PASS proves only that the modules elaborate at Lean v4.34.1 /
Mathlib d13f23b7 with deps built in topo order. It does not discharge
pronic_large_t, close any curve, or move H2 % by itself.

Exit contract: 0 iff every selected module builds; otherwise the
failing module's rc (124 on inner timeout); preflight refusal rc 2.
Last line is always:
  RESULT pronic_topo upto=<n> ok=<k>/<n> fail=<module|none>
Missing RESULT = failure even at EXIT:0.
"""

import argparse
import hashlib
import os
import shutil
import subprocess
import sys
import time
from pathlib import Path

ROOT = Path(__file__).resolve().parent.parent

# Topo order, leaves first (build_pronic_topo_gha.md S1, import-grep
# verified 2026-12-21). Caps frozen here; never extended in-slot.
# (module, cap_seconds, group)  group: core | composite | bridge
TOPO = [
    ("quad_ideal_bridge", 900, "core"),
    ("hensel_split", 1800, "core"),          # post-rename; long pole
    ("small_bases_3_4_7", 900, "core"),
    ("qadic_aligned_jay", 900, "core"),
    ("h2_free_kills", 900, "core"),
    ("h2_trackB_engine", 900, "core"),
    ("h2_trackB_ruleB", 900, "core"),
    ("h2_trackB_helpers", 900, "core"),
    ("h2_trackB_closed", 900, "core"),
    ("composite_helpers", 900, "composite"),
    ("composite_certs", 1800, "composite"),  # decide cost is the risk
    ("h2_pronic_bridge", 900, "bridge"),     # only after 1-9 green
]

# Importers that must say qadic_aligned_jay after patch B2-B4.
QADIC_IMPORTERS = ["h2_trackB_ruleB", "composite_helpers", "composite_certs"]

EXPECTED_LEAN = "4.34.1"


def sha256(path: Path) -> str:
    h = hashlib.sha256()
    h.update(path.read_bytes())
    return h.hexdigest()


def refuse(msg: str) -> int:
    print(f"REFUSE {msg}", flush=True)
    print("RESULT pronic_topo upto=0 ok=0/0 fail=preflight", flush=True)
    return 2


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


def preflight(selected):
    """Return error string or None. Pins ride the log; drift = stop."""
    err = tactic_import_lint([m for m, _c, _g in selected])
    if err:
        return err
    if not (ROOT / "hensel_split.lean").exists():
        return "hensel_split.lean absent (rename patch B not applied)"
    for mod in QADIC_IMPORTERS:
        src = ROOT / f"{mod}.lean"
        if src.exists() and "import qadic_aligned\n" in src.read_text():
            return f"{mod}.lean still imports qadic_aligned (patch B2-B4 missed)"
    lean = shutil.which("lean")
    if lean is None:
        return "lean not on PATH (workflow kind must install Lean first)"
    ver = subprocess.run([lean, "--version"], capture_output=True, text=True)
    print(f"lean_version: {ver.stdout.strip()}", flush=True)
    if EXPECTED_LEAN not in ver.stdout:
        return f"lean version is not v{EXPECTED_LEAN}"
    for mod, _cap, _grp in selected:
        src = ROOT / f"{mod}.lean"
        if not src.exists():
            return f"{mod}.lean absent"
        print(f"pin {mod}.lean sha256={sha256(src)}", flush=True)
    return None


def build_one(mod: str, cap: int) -> int:
    """Build one module olean; heartbeat + peak RSS via /usr/bin/time -v."""
    cmd = [
        "/usr/bin/time", "-v",
        "timeout", str(cap),
        "lean", "-j1", "-s65536", "-R", ".",
        "-o", f"{mod}.olean", f"{mod}.lean",
    ]
    print(f"BUILD start {mod} cap={cap}", flush=True)
    t0 = time.time()
    rc = subprocess.run(cmd, cwd=ROOT, env=os.environ.copy()).returncode
    print(f"BUILD end {mod} rc={rc} elapsed={time.time() - t0:.1f}s", flush=True)
    return rc


def main(argv=None) -> int:
    ap = argparse.ArgumentParser(description=__doc__)
    ap.add_argument("--upto", type=int, default=9,
                    help="build first N core modules (default 9)")
    ap.add_argument("--include-composite", action="store_true",
                    help="also build composite_helpers/certs (10-11)")
    ap.add_argument("--include-bridge", action="store_true",
                    help="also build h2_pronic_bridge (12)")
    ap.add_argument("--check-only", action="store_true",
                    help="preflight + pins only; build nothing")
    args = ap.parse_args(argv)

    selected = [row for row in TOPO[: args.upto] if row[2] == "core"]
    if args.include_composite:
        selected += [row for row in TOPO if row[2] == "composite"]
    if args.include_bridge:
        selected += [row for row in TOPO if row[2] == "bridge"]
    n = len(selected)

    err = preflight(selected)
    if err:
        return refuse(err)
    if args.check_only:
        print(f"RESULT pronic_topo upto={n} ok=0/{n} fail=none check_only=1",
              flush=True)
        return 0

    ok = 0
    for mod, cap, _grp in selected:
        rc = build_one(mod, cap)
        if rc != 0:
            print(f"RESULT pronic_topo upto={n} ok={ok}/{n} fail={mod}",
                  flush=True)
            return rc
        ok += 1
    print(f"RESULT pronic_topo upto={n} ok={ok}/{n} fail=none", flush=True)
    return 0


if __name__ == "__main__":
    sys.exit(main())

# Friction footer
# - Friction: topo chains queued as parallel per-target GHA dispatch;
#   fresh runners share no oleans, so dependency order must live
#   inside one job. Rule: multi-module Lean briefs name where dep
#   oleans are built/persist, or returned unstaffed.
# - Friction: patch-not-applied state rediscovered per sheet. Rule:
#   build cards open with dated artefact-existence check; next
#   pronic artefact is the applied patch push or the topo log.
# - Friction: skeleton wrappers risk being dispatched as if tested.
#   Rule: skeleton header states not-run status + install gate;
#   first dispatch is --check-only, RESULT required.
