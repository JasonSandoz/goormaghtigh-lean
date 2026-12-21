#!/usr/bin/env python3
"""t17 Selmer v4 dispatch: exporter + verifier, one GHA slot.

Scope: this file only. No git/Lean/heavy CAS run by the author.
One reduction at a time: R1.H2.R1.H1 (Branch A) first.

State quotable whole: t17 Branch A GRH-conditional, kerDim=5,
kerDimUpper=7, isoUsed=2, threshold=14, slack=9 (honest B=7
vs kerDimUpper), cond1=1, delta_class<=7 open. v4 exporter
(drafts/t17_selmer_fast_v4.gp, exact-component ideallog cert,
Hensel first pass, exact only p=2 Hensel-fail, cap 120 exact
tests) toy PASS; production not run, no v4 JSON.

GATE (fail closed): drafts/verify_t17_v4.py does not exist yet
and generic_selmer_verifier.py has NO exact-component branch
(grep count 0), so it would Hensel-re-search and reject rescued
rows. --print/--run-slot refuse until verify_t17_v4.py lands
with the exact-component branch (mirror verify_t16_v4.py) and
its sha256 is pinned below (VERIFIER_PIN). Exporter-only slot
self-defeats; do not dispatch around this gate.

Frozen slot: toy gate gp cap120 (T17V4_TOY=1, RESULT
t17_v4_toy pass=1, no stage lines), exporter gp cap900 frozen,
verifier cap300, workflow inner_timeout_seconds=1500,
timeout_minutes=60. Dispatch (main, after commit+push):
  gh workflow run heavy-slot.yml \\
    --ref Goormaghtigh.goormaghtigh_conjecture.R1.H2 \\
    -f kind=python -f target=drafts/t17_v4_dispatch.py \\
    -f args="--run-slot" \\
    -f inner_timeout_seconds=1500 -f timeout_minutes=60

Acceptance (all same slot, artefact slot.log): toy RESULT
pass=1 + exporter RESULT t17_selmer cert=exact-component-v4
schemaVersion=2 kerDim<=7 isoUsed=0 exactCertAccepted>0
gate=PASS_threshold + JSON drafts/t17_selmer_fast_v4.json
sha256 printed + verifier PASS. Missing RESULT = failure even
at EXIT:0 (GP false-green). isoUsed>0 or exactCertAccepted=0
= finding, quote kerDimUpper, cond2 halving stays locked.
GRH label unchanged by v4. Closes no leaf.

Exit: 0 ok, 2 refusal, 1 slot failure. RESULT last always.
"""

import argparse
import hashlib
import os
import re
import shutil
import subprocess
import sys
from pathlib import Path

ROOT = Path(__file__).resolve().parent.parent
EXPORTER = ROOT / "drafts" / "t17_selmer_fast_v4.gp"
VERIFIER = ROOT / "drafts" / "verify_t17_v4.py"
OUT = ROOT / "drafts" / "t17_selmer_fast_v4.json"
EXPORTER_PIN = ("9bc59063fab9dabec5567d00bed5030b4e802e20b"
                "7711a2f62408928e30e3c8a")
VERIFIER_PIN = None  # pin when verify_t17_v4.py lands; None = gate shut
TOY_CAP, EXPORTER_CAP, VERIFIER_CAP = 120, 900, 300


def result(mode, ok, fail="none", extra=""):
    print(f"RESULT t17_v4_dispatch mode={mode} ok={ok} "
          f"fail={fail}{extra}", flush=True)


def sha256(p):
    return hashlib.sha256(p.read_bytes()).hexdigest()


def gate():
    """Return refusal string or None. Light checks only."""
    if not EXPORTER.exists():
        return "exporter absent"
    got = sha256(EXPORTER)
    print(f"pin exporter sha256={got}", flush=True)
    if got != EXPORTER_PIN:
        return f"exporter pin drift {got} != {EXPORTER_PIN}; STOP"
    if VERIFIER_PIN is None or not VERIFIER.exists():
        return ("verifier gate shut: drafts/verify_t17_v4.py with "
                "exact-component branch + pin owed; generic verifier "
                "would reject rescued rows")
    got = sha256(VERIFIER)
    print(f"pin verifier sha256={got}", flush=True)
    if got != VERIFIER_PIN:
        return f"verifier pin drift {got} != {VERIFIER_PIN}; STOP"
    if "exact-component" not in VERIFIER.read_text():
        return "verifier lacks exact-component branch; STOP"
    return None


def run(cmd, cap, env=None):
    e = dict(os.environ, **(env or {}))
    p = subprocess.run(cmd, cwd=ROOT, env=e, timeout=cap,
                       stdin=subprocess.DEVNULL,
                       capture_output=True, text=True)
    sys.stdout.write(p.stdout)
    sys.stderr.write(p.stderr)
    return p.returncode, p.stdout


def parse_result(out):
    m = re.findall(r"RESULT t17_selmer .*", out)
    if not m:
        return None
    return dict(re.findall(r"(\w+)=([^\s]+)", m[-1]))


def run_slot():
    bad = gate()
    if bad:
        result("run-slot", 0, bad)
        return 2
    gp = shutil.which("gp")
    if not gp:
        result("run-slot", 0, "gp not on PATH")
        return 2
    rc, out = run([gp, "-q", str(EXPORTER.relative_to(ROOT))],
                  TOY_CAP, {"T17V4_TOY": "1"})
    if rc != 0 or "RESULT t17_v4_toy pass=1" not in out \
            or "stage " in out:
        result("run-slot", 0, f"toy gate rc={rc}")
        return 1
    if OUT.exists():
        OUT.unlink()  # exporter rm -f's too; stale JSON must not pass
    rc, out = run([gp, "-q", str(EXPORTER.relative_to(ROOT))],
                  EXPORTER_CAP)
    f = parse_result(out)
    if rc != 0 or f is None:
        result("run-slot", 0, f"exporter rc={rc} result={bool(f)}")
        return 1
    if not OUT.exists():
        result("run-slot", 0, "JSON absent")
        return 1
    print(f"json sha256={sha256(OUT)}", flush=True)
    ok = (f.get("cert") == "exact-component-v4"
          and int(f.get("isoUsed", 99)) == 0
          and int(f.get("exactCertAccepted", 0)) > 0
          and int(f.get("kerDim", 99)) <= 7
          and f.get("gate") == "PASS_threshold")
    if not ok:
        result("run-slot", 0, f"acceptance fields {f}")
        return 1
    rc, out = run([sys.executable, str(VERIFIER.relative_to(ROOT)),
                   str(OUT.relative_to(ROOT))], VERIFIER_CAP)
    if rc != 0 or "PASS" not in out:
        result("run-slot", 0, f"verifier rc={rc}")
        return 1
    result("run-slot", 1, extra=f" kerDim={f['kerDim']} isoUsed=0"
           f" exactCertAccepted={f['exactCertAccepted']} GRH=1")
    return 0


def self_test():
    fake = ("RESULT t17_selmer cert=exact-component-v4 kerDim=5 "
            "isoUsed=0 exactCertAccepted=3 gate=PASS_threshold\n")
    f = parse_result(fake)
    assert f["isoUsed"] == "0" and f["kerDim"] == "5"
    assert parse_result("no result here") is None
    assert gate() is not None or VERIFIER_PIN is not None
    result("self-test", 1, extra=" mutations=2 gate_checked=1")
    return 0


def main():
    ap = argparse.ArgumentParser()
    ap.add_argument("--print", action="store_true", dest="print_")
    ap.add_argument("--check", action="store_true")
    ap.add_argument("--self-test", action="store_true")
    ap.add_argument("--run-slot", action="store_true")
    a = ap.parse_args()
    if a.self_test:
        return self_test()
    if a.run_slot:
        return run_slot()
    bad = gate()
    if bad:
        result("print" if a.print_ else "check", 0, bad)
        return 2
    if a.print_:
        print("gh workflow run heavy-slot.yml \\\n"
              "  --ref Goormaghtigh.goormaghtigh_conjecture.R1.H2 \\\n"
              "  -f kind=python -f target=drafts/t17_v4_dispatch.py \\\n"
              "  -f args=\"--run-slot\" \\\n"
              "  -f inner_timeout_seconds=1500 -f timeout_minutes=60")
    result("print" if a.print_ else "check", 1)
    return 0


if __name__ == "__main__":
    sys.exit(main())

# Friction footer:
# - Trouble: t17 v4 exporter landed without its verifier; generic
#   verifier has no exact-component branch, so the obvious slot
#   (exporter+generic verifier) would reject exactly the rows v4
#   rescues. Dispatcher gates shut instead of dispatching doomed.
# - Rule: exporter+verifier land in one bundle or dispatcher
#   refuses; acceptance fields parsed from RESULT, never EXIT.
# - Measure: next artefact = verify_t17_v4.py + pin + slot
#   RESULT isoUsed=0, 0 new t17 dispatch sheets.
