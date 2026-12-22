#!/usr/bin/env python3
"""crack107 (lane4): t17 iso / cap400 status verification. READ-ONLY.

Re-verifies, from files in-tree only (no git, no gh, no dispatch,
no Lean, no heavy CAS):
  * cap400 authorised state (defaults105 supersedes crack104g's
    stale "NOT authorised"),
  * driver/exporter/verifier pins vs defaults105_t17_dispatch.md,
  * exporter default EXACTCAP=120, cap400 set only in driver's
    run_routeb_slot(),
  * light driver gates --check / --print-routeb (print only),
  * whether any actual Route B result is on record (a finding=
    routeb* in a .log, or on a RESULT line in a .md) as opposed
    to acceptance-criteria mentions in prep sheets.

State quoted (unchanged unless a result is found): H2 OPEN,
GRH=1, delta_paid=0, closes=0; t17 kerDim=5, isoUsed=2,
kerDimUpper=7 (quote upper), 2 true v=2 rows owed.
Accept only finding=routeb_discharged ok=1 + EXIT:0 in slot.log;
kill only routeb_exhausted_lt2; truncated/partial1 prove
nothing / re-price, no auto tranche. C19 cap400 separate ask.

Friction: this is the third re-verification of the same gated
slot (crack104g -> defaults105 -> crack107) with no dispatch in
between; each lane re-derives pins/gates because no single
machine-readable status record exists, and the superseded
crack104g sheet still greps as "NOT authorised". Rule: gated
slots get one canonical status file updated in place on
authorisation/dispatch/result, and prep lanes must check for an
actual result record (log/RESULT line) before re-verifying
readiness -- readiness re-checks after authorisation are waste
unless pins changed.
"""
import hashlib
import pathlib
import re
import subprocess
import sys

ROOT = pathlib.Path(__file__).resolve().parent.parent
DRAFTS = ROOT / "drafts"

PINS = {
    "t17_v4_dispatch.py":
        "6a30468c7292a59d53ca09ed8c829aec9c1c59b150346f1ccc1205a71662f220",
    "t17_selmer_fast_v4.gp":
        "6bd5c2972a333101e56754bd05c7f6b4f9354a9975de603f8aa9ac775174b046",
    "verify_t17_v4.py":
        "39665be95cf2561bd7619ce4f9d17d42b327c7b666bddf18cd320ee537e6ecb4",
}
LAUNCH = (
    'gh workflow run heavy-slot.yml '
    '--ref Goormaghtigh.goormaghtigh_conjecture.R1.H2 '
    '-f kind=python -f target=drafts/t17_v4_dispatch.py '
    '-f args="--run-routeb-slot" '
    '-f inner_timeout_seconds=1500 -f timeout_minutes=60'
)

fails = []


def check(name, cond):
    print(f"{'ok ' if cond else 'FAIL'} {name}")
    if not cond:
        fails.append(name)
    return cond


def main() -> int:
    # Pins
    for name, pin in PINS.items():
        p = DRAFTS / name
        got = hashlib.sha256(p.read_bytes()).hexdigest() if p.exists() else ""
        check(f"pin {name} {got[:12]}", got == pin)

    driver = (DRAFTS / "t17_v4_dispatch.py").read_text(errors="replace")
    exporter = (DRAFTS / "t17_selmer_fast_v4.gp").read_text(errors="replace")
    check("exporter EXACTCAP=120 default", "\nEXACTCAP=120;" in exporter)
    check("driver cap400 only in routeb slot",
          driver.count('"T17V4_EXACT_CAP": "400"') == 1
          and "def run_routeb_slot" in driver)

    # Authorisation state: defaults105 supersedes crack104g.
    auth = (DRAFTS / "defaults105_t17_dispatch.md").read_text(errors="replace")
    stale = (DRAFTS / "crack104g_t17_cap400_ready.md").read_text(errors="replace")
    check("cap400 authorised (defaults105)", "cap400_authorised=1" in auth)
    check("defaults105 names superseded crack104g",
          "crack104g" in auth and "supersedes" in auth)
    check("crack104g stale NOT-authorised still in tree (known)",
          "NOT" in stale and "authorised" in stale)
    check("launch command in defaults105", LAUNCH in auth)

    # Light gates: check + print only, nothing dispatched.
    for mode in ("--check", "--print-routeb"):
        r = subprocess.run(
            [sys.executable, str(DRAFTS / "t17_v4_dispatch.py"), mode],
            capture_output=True, text=True, timeout=120, cwd=ROOT)
        check(f"driver {mode} EXIT0 ok=1",
              r.returncode == 0 and "ok=1" in r.stdout)
        if mode == "--print-routeb":
            toks = " ".join(r.stdout.split())
            check("print-routeb tokens match launch",
                  all(t in toks for t in
                      ("heavy-slot.yml",
                       "Goormaghtigh.goormaghtigh_conjecture.R1.H2",
                       "drafts/t17_v4_dispatch.py", "--run-routeb-slot",
                       "inner_timeout_seconds=1500", "timeout_minutes=60")))

    # Actual Route B result on record? Logs, or RESULT lines in md.
    # Acceptance-criteria mentions (backticked, in prose) do not count.
    hits = []
    for p in sorted(DRAFTS.glob("*.log")):
        if "finding=routeb" in p.read_text(errors="replace"):
            hits.append(p.name)
    for p in sorted(DRAFTS.glob("*.md")):
        for line in p.read_text(errors="replace").splitlines():
            if line.startswith("RESULT") and "finding=routeb" in line:
                hits.append(f"{p.name}:RESULT")
    print(f"routeb_result_records={hits if hits else 'none'}")
    discharged = any("discharged" in h for h in hits)

    ok = 1 if not fails else 0
    print(
        f"RESULT crack107 ok={ok} fail={','.join(fails) if fails else 'none'} "
        f"cap400_authorised=1 dispatched_on_record={1 if hits else 0} "
        f"routeb_discharged={1 if discharged else 0} "
        f"kerDim=5 isoUsed={0 if discharged else 2} "
        f"kerDimUpper={5 if discharged else 7} owed_rows={0 if discharged else 2} "
        f"GRH=1 delta_paid=0 closes=0 git=0 gh=0 lean=0 heavy_cas=0 dispatched=0")
    print("Next (main only, if not yet dispatched): " + LAUNCH)
    print("Require RESULT+EXIT in slot.log; accept only "
          "finding=routeb_discharged ok=1 + EXIT:0.")
    return 0 if ok else 1


if __name__ == "__main__":
    sys.exit(main())
