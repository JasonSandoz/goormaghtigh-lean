#!/usr/bin/env python3
"""Coleman t6 dispatch: one GHA sage slot, probe -> prod -> validate.

Tuple (first line, per Coleman brief rule): t=6, p=5 (3|t so p=3
bad), genus g=5, Branch A slice y=0 mod 12, kerDim=3=thr t-3
ZERO SLACK, unconditional (bnfcertify=1), cond1=1 cond2=1 s=3.
Gate disks all 3 affine #C6(F5)=3: known (0,+-1), ramified (1,0)
centre P*=(r,0), r=1 mod 5 Hensel root. One row alpha0-unit AND
c0-unit simultaneously, never j0. Stage-1 D0-only, NOT true-Ann;
gate pass closes no curve/leaf, H2 open.

Why a dispatcher: exporter drafts/coleman_t6_export.py needs its
endpoint probe (D0->P* integral unobserved) BEFORE production, and
acceptance is conjunctive (probe RESULT + prod RESULT + export
JSON + validator --strict PASS in the SAME slot). kind=sage runs
one target; this file is that target and sequences the three
stages under frozen caps, failing closed between stages.

Modes:
  (default)/--print  print exact gh dispatch command, run nothing
  --check-only       light preflight (pins, out absent, workflow
                     sage kind), no Sage, no heavy work
  --self-test        parser/preflight mutations, light
  --run-slot         GHA only: probe, prod, validate in-slot

Dispatch (main-held, after commit+push; Sage smoke must be green
first -- order smoke -> t10 -> t5/t6):
  gh workflow run heavy-slot.yml \\
    --ref Goormaghtigh.goormaghtigh_conjecture.R1.H2 \\
    -f kind=sage -f target=drafts/coleman_t6_dispatch.py \\
    -f args="--run-slot" -f inner_timeout_seconds=1500 \\
    -f timeout_minutes=60
--ref is mandatory: without it checkout is the default H1 branch
where targets are absent (false-green history). Verify run
headSha contains this file before scoring.

Caps frozen: probe 300, prod 900 (prec10/guard15/internal-guard8),
validator 120; inner 1500 = caps + overhead. Exporter header's
local timeout 1800 is NOT the GHA cap; expiry EXIT:124 is a
finding priced for Jason, never extended in-slot.

Acceptance (artefact slot-out/slot.log, head sha match):
  EXIT:0 AND last RESULT coleman_t6_dispatch ok=1, with stage
  RESULTs: probe exit=0 probe_endpoint=1; prod exit=0
  kernel_dim=9 stable=1 ortho=1
  status=PASS_ALPHA0_UNIT_C0_UNIT prec=10 guard_prec=15;
  export drafts/coleman_t6_p5_logD0_export.json in artefact
  (workflow copies drafts/*.json) with sha256 logged;
  validator --strict PASS + FULL_STAGE1_EXPORT.
Missing RESULT at any stage = failure (rc4) even at EXIT:0.
Refusal (pin drift / out already in tree) rc2 before Sage starts:
default --out must be ABSENT from tree or exporter refuse-
overwrite false-fails the slot (t8 smoke lesson).
"""
import argparse
import hashlib
import json
import os
import subprocess
import sys
import time
from pathlib import Path

ROOT = Path(__file__).resolve().parent.parent
EXPORTER = ROOT / "drafts" / "coleman_t6_export.py"
VALIDATOR = ROOT / "drafts" / "coleman_t6_validator.py"
WORKFLOW = ROOT / ".github" / "workflows" / "heavy-slot.yml"
OUT_REL = "drafts/coleman_t6_p5_logD0_export.json"
OUT = ROOT / OUT_REL
BRANCH = "Goormaghtigh.goormaghtigh_conjecture.R1.H2"
PINS = {
    "drafts/coleman_t6_export.py":
        "22a82906b8dadc40eafe02584a8700d461d897d411abd07accc0cad63373d9de",
    "drafts/coleman_t6_validator.py":
        "cc718313d5091b3544c098b7812aa78e206da62fa16f099c30e87a390bff744d",
}
PROBE_CAP, PROD_CAP, VALIDATOR_CAP = 300, 900, 120
PREC, GUARD_PREC, INTERNAL_GUARD = 10, 15, 8
KERNEL_DIM = 9  # 2g-1, g=5


def result(mode, ok, fail="none", extra=""):
    print(f"RESULT coleman_t6_dispatch mode={mode} ok={ok} "
          f"fail={fail}{extra}", flush=True)


def sha256(path):
    return hashlib.sha256(Path(path).read_bytes()).hexdigest()


def dispatch_command():
    return ("gh workflow run heavy-slot.yml "
            f"--ref {BRANCH} "
            "-f kind=sage -f target=drafts/coleman_t6_dispatch.py "
            '-f args="--run-slot" -f inner_timeout_seconds=1500 '
            "-f timeout_minutes=60")


def preflight():
    """Return refusal string or None. Light: files/pins/text only."""
    for rel, pin in PINS.items():
        p = ROOT / rel
        if not p.exists():
            return f"missing {rel}"
        got = sha256(p)
        if got != pin:
            return f"pin drift {rel} got={got[:12]} want={pin[:12]}"
    if OUT.exists():
        return (f"{OUT_REL} already in tree; exporter refuse-"
                "overwrite would false-fail slot; land/rename first")
    exp = EXPORTER.read_text()
    for needle in ("T,P,G=6,5,5", "KERDIM,THR=3,3",
                   f'DEFAULT_OUT="{OUT_REL}"', "--probe-endpoint"):
        if needle not in exp:
            return f"exporter missing {needle!r}"
    if not WORKFLOW.exists() or "kind == 'sage'" not in \
            WORKFLOW.read_text():
        return "workflow sage kind absent"
    return None


def parse_result_fields(text):
    """Last RESULT line -> dict of k=v tokens ({} if none)."""
    lines = [ln for ln in text.splitlines()
             if ln.startswith("RESULT ")]
    if not lines:
        return {}
    fields = {}
    for tok in lines[-1].split()[1:]:
        if "=" in tok:
            k, v = tok.split("=", 1)
            fields[k] = v
    return fields


def stage_ok(stage, rc, text):
    if rc != 0:
        return False, f"rc{rc}"
    if stage == "validator":  # validator prints PASS, no RESULT
        ok = "PASS:" in text and "FULL_STAGE1_EXPORT" in text
        return ok, "none" if ok else "bad_validator_PASS"
    f = parse_result_fields(text)
    if not f:
        return False, "missing_RESULT"
    if stage == "probe":
        ok = f.get("exit") == "0" and f.get("probe_endpoint") == "1"
    elif stage == "prod":
        ok = (f.get("exit") == "0" and f.get("t") == "6"
              and f.get("p") == "5"
              and f.get("kernel_dim") == str(KERNEL_DIM)
              and f.get("stable") == "1" and f.get("ortho") == "1"
              and f.get("status") == "PASS_ALPHA0_UNIT_C0_UNIT"
              and f.get("prec") == str(PREC)
              and f.get("guard_prec") == str(GUARD_PREC))
    else:
        ok = False
    return ok, "none" if ok else f"bad_RESULT_{stage}"


def run_stage(stage, argv, cap):
    print(f"stage={stage} cap={cap} argv={' '.join(argv)}",
          flush=True)
    t0 = time.time()
    try:
        proc = subprocess.run(argv, cwd=ROOT, capture_output=True,
                              text=True, timeout=cap)
        out, rc = proc.stdout + proc.stderr, proc.returncode
    except subprocess.TimeoutExpired as e:
        out = (e.stdout or b"")
        out = out.decode() if isinstance(out, bytes) else out
        print(out, flush=True)
        print(f"stage={stage} TIMEOUT cap={cap} "
              f"elapsed={time.time()-t0:.1f}", flush=True)
        return 124, out
    print(out, end="" if out.endswith("\n") else "\n", flush=True)
    print(f"stage={stage} rc={rc} elapsed={time.time()-t0:.1f}",
          flush=True)
    return rc, out


def run_slot():
    refusal = preflight()
    if refusal:
        print(f"REFUSE {refusal}", flush=True)
        result("run-slot", 0, "preflight")
        return 2
    try:
        from sage.version import version as sage_version
        print(f"sage_version={sage_version}", flush=True)
    except Exception as e:
        print(f"Sage missing: {type(e).__name__}: {e}", flush=True)
        result("run-slot", 0, "sage_missing")
        return 2
    py = sys.executable  # sage-env python under kind=sage
    rc, out = run_stage("probe", [py, "-u", str(EXPORTER),
                                  "--probe-endpoint",
                                  "--internal-guard",
                                  str(INTERNAL_GUARD)], PROBE_CAP)
    ok, why = stage_ok("probe", rc, out)
    if not ok:
        result("run-slot", 0, f"probe_{why}")
        return 124 if rc == 124 else 4
    rc, out = run_stage("prod", [py, "-u", str(EXPORTER),
                                 "--prec", str(PREC),
                                 "--guard-prec", str(GUARD_PREC),
                                 "--internal-guard",
                                 str(INTERNAL_GUARD),
                                 "--out", OUT_REL], PROD_CAP)
    ok, why = stage_ok("prod", rc, out)
    if not ok:
        result("run-slot", 0, f"prod_{why}")
        return 124 if rc == 124 else 4
    if not OUT.exists():
        result("run-slot", 0, "export_json_absent")
        return 4
    digest = sha256(OUT)
    exp = json.loads(OUT.read_text())
    shape = (exp.get("t") == 6 and exp.get("p") == 5
             and exp.get("genus") == 5
             and exp.get("kernel_dim") == KERNEL_DIM
             and exp.get("gate_status")
             == "PASS_ALPHA0_UNIT_C0_UNIT"
             and exp.get("guard_stable") is True
             and exp.get("ortho_mod_ok") is True)
    print(f"export_json={OUT_REL} sha256={digest} "
          f"shape_ok={int(shape)}", flush=True)
    if not shape:
        result("run-slot", 0, "export_shape")
        return 4
    rc, out = run_stage("validator",
                        [py, "-u", str(VALIDATOR), "--strict",
                         OUT_REL], VALIDATOR_CAP)
    ok, why = stage_ok("validator", rc, out)
    if not ok:
        result("run-slot", 0, f"validator_{why}")
        return 124 if rc == 124 else 4
    result("run-slot", 1, extra=f" t=6 p=5 kernel_dim={KERNEL_DIM} "
           f"export_sha256={digest} stage1=1 true_ann=0 "
           "unconditional=1 zero_slack=1")
    return 0


def self_test():
    cmd = dispatch_command()
    assert f"--ref {BRANCH}" in cmd and "kind=sage" in cmd
    assert 'args="--run-slot"' in cmd
    assert PROBE_CAP + PROD_CAP + VALIDATOR_CAP < 1500
    good_probe = "RESULT exit=0 t=6 p=5 probe_endpoint=1 vals=[0]"
    assert stage_ok("probe", 0, good_probe)[0]
    good_prod = ("RESULT exit=0 t=6 p=5 gate=alpha0_unit+c0_unit "
                 "kernel_dim=9 prec=10 guard_prec=15 stable=1 "
                 "ortho=1 status=PASS_ALPHA0_UNIT_C0_UNIT")
    assert stage_ok("prod", 0, good_prod)[0]
    # mutations rejected
    assert not stage_ok("prod", 0, "")[0]               # no RESULT
    assert not stage_ok("prod", 0, good_prod.replace(
        "kernel_dim=9", "kernel_dim=8"))[0]
    assert not stage_ok("prod", 0, good_prod.replace(
        "stable=1", "stable=0"))[0]
    assert not stage_ok("prod", 1, good_prod)[0]        # rc
    assert not stage_ok("probe", 0, good_prod)[0]       # wrong stage
    assert stage_ok("validator", 0,
                    "PASS: x FULL_STAGE1_EXPORT")[0]
    assert not stage_ok("validator", 0, "PASS: x GATE_ONLY")[0]
    refusal = preflight()
    print(f"preflight_refusal={refusal}")
    result("self-test", 1, extra=f" preflight_ok={int(not refusal)}")
    return 0


def main(argv=None):
    ap = argparse.ArgumentParser()
    ap.add_argument("--print", action="store_true")
    ap.add_argument("--check-only", action="store_true")
    ap.add_argument("--self-test", action="store_true")
    ap.add_argument("--run-slot", action="store_true")
    args = ap.parse_args(argv)
    if args.self_test:
        return self_test()
    if args.check_only:
        refusal = preflight()
        if refusal:
            print(f"REFUSE {refusal}")
            result("check-only", 0, "preflight")
            return 2
        print(dispatch_command())
        result("check-only", 1, extra=" t=6 p=5 caps=300/900/120")
        return 0
    if args.run_slot:
        return run_slot()
    print(dispatch_command())
    print("acceptance: slot.log EXIT:0 + RESULT "
          "coleman_t6_dispatch ok=1 + export JSON sha256 + "
          "validator --strict FULL_STAGE1_EXPORT; missing RESULT "
          "= failure; Stage-1 not true-Ann, closes nothing")
    result("print", 1)
    return 0


if __name__ == "__main__":
    sys.exit(main())

# Friction footer:
# - Trouble: t8 smoke false-failed on refuse-overwrite vs landed
#   export; t6 default out is absent today, so preflight asserts
#   absence and refuses rc2 before Sage if it ever lands in-tree.
# - Trouble: exporter header local timeout 1800 vs GHA cap900
#   freeze -- stated in header; expiry is a finding, not a retry.
# - Rule: Coleman dispatch = probe+prod+validator conjunctive in
#   one slot, RESULT per stage, kernel_dim=2g-1 pinned; measure
#   by slot.log RESULTs + export sha, 0 new t6 sheets.
