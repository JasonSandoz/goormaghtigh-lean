#!/usr/bin/env python3
"""Coleman t10 Stage-1 dispatch: exporter + validator + mutation, one slot.

Scope: this file only. No git/Lean/heavy CAS run by the author.
One reduction at a time: R1.H2.R1.H1 (Branch A) first. Nothing
solved/uploadable from this dispatcher.

State quotable whole (labels ride every number): t10 Branch A
(y=0 mod 12, desk x^2+x+1=R_20(y), genus 9): GRH-conditional,
kerDim=2/threshold7/slack5 (B=5), cond1=1, cond2=1 production
s=2, Q-verifier ok=1, Stage-1 not true-Ann, delta_unit=0,
delta_class<=5 open, isoUsed=0. Coleman Stage-1 export: none
exists yet. Promotions/true-Ann/Coleman-closed: 0.

Why a dispatcher instead of dispatching the exporter directly:
acceptance is a same-slot bundle (exporter RESULT + export JSON
sha256 + validator --strict PASS + mutation spot-check), and the
heavy-slot workflow runs exactly one target. kind=sage runs this
file under micromamba sage-env python3, so sys.executable below
IS the Sage python; the exporter subprocess inherits it, the
validator/mutation run in the same slot, and the workflow's
cp drafts/*.json slot-out/ artefacts the export JSON.

Gate 0 (fail closed, exec_coleman_t10_card.md): no production
dispatch before the Sage-on-GHA t8 smoke PASS log lands
(kernel_dim=13, alpha0 pass rows=1, Sage 10.10). --print refuses
unless the caller passes --smoke-run-id <id> --smoke-verified,
asserting they read that run's slot.log RESULT+EXIT themselves;
the printed command carries the assertion into the slot as env
COLEMAN_T10_SMOKE_OK=1 COLEMAN_SMOKE_RUN=<id>, and --run-slot
refuses without it. This file cannot verify the smoke itself.

Frozen slot (never raised in-slot; expiry/failure is a finding,
priced as a new slot): p=3, gate=alpha0-unit (j0 banned),
prec10/guard-prec15/internal-guard8, exporter subprocess cap900,
workflow inner_timeout_seconds=1200 (900 exporter + 300
validator/mutation allowance), timeout_minutes=60 (install
headroom only). Parallel per-target OK; same target serializes
via workflow concurrency kind+target.

Dispatch (main-held, after commit+push and smoke PASS):
  python3 drafts/coleman_t10_dispatch.py --print \
      --smoke-run-id <smoke_run_id> --smoke-verified
  # then run the printed gh command verbatim, --ref explicit:
  gh workflow run heavy-slot.yml \
    --ref Goormaghtigh.goormaghtigh_conjecture.R1.H2 \
    -f kind=sage -f target=drafts/coleman_t10_dispatch.py \
    -f args="--run-slot" \
    -f env="COLEMAN_T10_SMOKE_OK=1 COLEMAN_SMOKE_RUN=<id>" \
    -f inner_timeout_seconds=1200 -f timeout_minutes=60

Acceptance (all, same slot, artefact slot-out/slot.log):
exporter RESULT exit=0 gate=alpha0-unit GRH=1 stable=1 ortho=1
alpha0_pass_rows>=1 kernel_dim>=1 + JSON sha256 printed +
validator RESULT pass=1 verdict=PASS_ALL_DISKS
completeness=FULL_STAGE1_EXPORT stage1=1 true_ann=0 +
mutation (alpha_hol[0]+=1) rejected pass=0 + final
RESULT coleman_t10_dispatch ok=1 ... Missing RESULT anywhere =
failure even at EXIT:0. Stage-1 PASS is necessary-not-sufficient:
true-Ann intersection, fused Lean emit/check/axioms/mutations
owed before any "t10 Coleman-closed" claim. Gate failure both
disjuncts -> record, p=5 priced as new slot, no claim. No Magma.

Exit: 0 print/check/self-test ok or slot ok; 2 refusal; 1 slot
failure. Last line always RESULT coleman_t10_dispatch ...
"""

import argparse
import hashlib
import json
import os
import subprocess
import sys
import tempfile
import time
from pathlib import Path

ROOT = Path(__file__).resolve().parent.parent
EXPORTER = ROOT / "drafts" / "coleman_t10_export.py"
VALIDATOR = ROOT / "drafts" / "coleman_validator_v2.py"
CONTRACT = ROOT / "drafts" / "coleman_export_contract.md"
CARD = ROOT / "drafts" / "exec_coleman_t10_card.md"
OUT = ROOT / "drafts" / "coleman_t10_p3_logD0_export.json"
BRANCH = "Goormaghtigh.goormaghtigh_conjecture.R1.H2"

# Pins re-hashed at dispatch; drift = STOP (card Gate 0.3).
PINS = {
    EXPORTER: "959a917ea16c697401f0204dc5edbeca140e621e6db304cb863821d79902fc55",
    VALIDATOR: "772477943aa7131c407169116af630d8368f2ce519aafec45665125f82bcd265",
    CONTRACT: "cf4fffdb26e1a289a9266c6b497cda35b8091266a3ca8c0708a917659d1c044a",
    CARD: "0d8d59c7e7d73da910a1aecf827e00f80367edb479086da3168ab58bc0b2f6ae",
}

EXPORTER_CAP = 900          # frozen; never raised in-slot
INNER_TIMEOUT = 1200        # 900 exporter + 300 validator/mutation
TIMEOUT_MINUTES = 60        # install headroom only
EXPORTER_ARGS = ["--prec", "10", "--guard-prec", "15",
                 "--internal-guard", "8",
                 "--out", "drafts/coleman_t10_p3_logD0_export.json"]


def result(mode, ok, fail="none", extra=""):
    print(f"RESULT coleman_t10_dispatch mode={mode} ok={ok} "
          f"fail={fail}{extra}", flush=True)


def sha256(path):
    return hashlib.sha256(path.read_bytes()).hexdigest()


def preflight(run_self_tests=True):
    """Light checks only: pins, out-absent, self-tests. No Sage."""
    for path, pin in PINS.items():
        if not path.exists():
            return f"{path.relative_to(ROOT)} absent"
        got = sha256(path)
        print(f"pin {path.relative_to(ROOT)} sha256={got}", flush=True)
        if got != pin:
            return (f"pin drift {path.relative_to(ROOT)}: "
                    f"{got} != {pin}; STOP, re-pin deliberately")
    # Refuse-overwrite in the exporter is load-bearing; a landed
    # export already in tree would false-fail the slot (t8 smoke
    # 50854319273 lesson). Production out must be absent.
    if OUT.exists():
        return (f"{OUT.relative_to(ROOT)} already exists; exporter "
                f"refuses overwrite -- land/rename deliberately, "
                f"never --force")
    if run_self_tests:
        for script, token in ((EXPORTER, "RESULT exit=0 self_test=1"),
                              (VALIDATOR,
                               "RESULT coleman_validator_v2 "
                               "self_test=1 pass=1")):
            proc = subprocess.run(
                [sys.executable, "-u", str(script), "--self-test"],
                cwd=ROOT, capture_output=True, text=True, timeout=120)
            print(proc.stdout, end="", flush=True)
            if proc.returncode != 0 or token not in proc.stdout:
                return f"{script.name} --self-test failed rc=" \
                       f"{proc.returncode}"
    return None


def parse_result(stdout, prefix="RESULT "):
    """Last RESULT line as dict, or None (missing RESULT=failure)."""
    lines = [ln for ln in stdout.splitlines()
             if ln.startswith(prefix)]
    if not lines:
        return None
    fields = {}
    for tok in lines[-1][len(prefix):].split():
        if "=" in tok:
            k, v = tok.split("=", 1)
            fields[k] = v
    return fields


def exporter_accepted(fields):
    if not fields:
        return "missing RESULT"
    want = {"exit": "0", "schema": "coleman_d0/v2", "t": "10",
            "p": "3", "gate": "alpha0-unit", "GRH": "1",
            "prec": "10", "guard_prec": "15", "stable": "1",
            "ortho": "1"}
    for k, v in want.items():
        if fields.get(k) != v:
            return f"exporter RESULT {k}={fields.get(k)} != {v}"
    for k in ("kernel_dim", "alpha0_pass_rows", "A_hol_pass_rows"):
        try:
            if int(fields.get(k, "0")) < 1:
                return f"exporter RESULT {k}={fields.get(k)} < 1"
        except ValueError:
            return f"exporter RESULT {k}={fields.get(k)} not int"
    if fields.get("alpha0_hol_mod3") not in ("1", "2"):
        return ("exporter RESULT alpha0_hol_mod3="
                f"{fields.get('alpha0_hol_mod3')} not a unit")
    return None


def validator_accepted(fields):
    if not fields:
        return "missing RESULT"
    want = {"pass": "1", "t": "10", "p": "3",
            "verdict": "PASS_ALL_DISKS",
            "completeness": "FULL_STAGE1_EXPORT",
            "stage1": "1", "true_ann": "0"}
    for k, v in want.items():
        if fields.get(k) != v:
            return f"validator RESULT {k}={fields.get(k)} != {v}"
    return None


def print_dispatch(smoke_run_id):
    print("gh workflow run heavy-slot.yml "
          f"--ref {BRANCH} "
          "-f kind=sage -f target=drafts/coleman_t10_dispatch.py "
          "-f args=\"--run-slot\" "
          f"-f env=\"COLEMAN_T10_SMOKE_OK=1 "
          f"COLEMAN_SMOKE_RUN={smoke_run_id}\" "
          f"-f inner_timeout_seconds={INNER_TIMEOUT} "
          f"-f timeout_minutes={TIMEOUT_MINUTES}", flush=True)
    print(f"exporter_cap={EXPORTER_CAP} prec=10 guard_prec=15 "
          f"gate=alpha0-unit GRH=1 stage1=1 true_ann=0 "
          f"out=drafts/coleman_t10_p3_logD0_export.json",
          flush=True)


def run_capture(cmd, timeout):
    print("+ " + " ".join(cmd), flush=True)
    try:
        proc = subprocess.run(cmd, cwd=ROOT, capture_output=True,
                              text=True, timeout=timeout)
    except subprocess.TimeoutExpired as e:
        out = (e.stdout or b"").decode() if isinstance(
            e.stdout, bytes) else (e.stdout or "")
        print(out, end="", flush=True)
        print(f"TIMEOUT after {timeout}s (expiry is a finding; "
              f"cap never raised in-slot)", flush=True)
        return 124, out
    print(proc.stdout, end="", flush=True)
    if proc.stderr:
        print(proc.stderr, end="", file=sys.stderr, flush=True)
    return proc.returncode, proc.stdout


def mutation_spot_check():
    """alpha_hol[0]+=1 must be rejected by validator --strict."""
    exp = json.loads(OUT.read_text())
    row = exp.get("named_gate_row") or {}
    if not row.get("alpha_hol"):
        return "no named_gate_row.alpha_hol to mutate"
    row["alpha_hol"][0] += 1
    with tempfile.NamedTemporaryFile(
            "w", suffix=".json", dir="/tmp", delete=False) as fh:
        json.dump(exp, fh)
        mut_path = fh.name
    try:
        rc, out = run_capture(
            [sys.executable, "-u", str(VALIDATOR), "--strict",
             mut_path], timeout=120)
    finally:
        os.unlink(mut_path)
    fields = parse_result(out, "RESULT coleman_validator_v2 ")
    if rc == 0 or not fields or fields.get("pass") != "0":
        return f"mutation accepted rc={rc} fields={fields}"
    print("mutation alpha_hol[0]+=1 rejected pass=0", flush=True)
    return None


def run_slot():
    if os.environ.get("GITHUB_ACTIONS") != "true":
        print("REFUSE --run-slot is GHA-only (local VM balloon; "
              "heavy CAS main-held)", flush=True)
        result("run_slot", 0, "not_gha")
        return 2
    if os.environ.get("COLEMAN_T10_SMOKE_OK") != "1" or \
            not os.environ.get("COLEMAN_SMOKE_RUN"):
        print("REFUSE Gate 0: Sage t8 smoke PASS not asserted "
              "(COLEMAN_T10_SMOKE_OK=1 + COLEMAN_SMOKE_RUN=<id> "
              "required; read that slot.log RESULT+EXIT first)",
              flush=True)
        result("run_slot", 0, "smoke_gate")
        return 2
    print(f"smoke_run={os.environ['COLEMAN_SMOKE_RUN']} "
          f"asserted_by_dispatcher=1", flush=True)
    err = preflight()
    if err:
        print(f"REFUSE {err}", flush=True)
        result("run_slot", 0, "preflight")
        return 2
    t0 = time.time()
    rc, out = run_capture(
        [sys.executable, "-u", str(EXPORTER)] + EXPORTER_ARGS,
        timeout=EXPORTER_CAP)
    err = exporter_accepted(parse_result(out))
    if rc != 0 or err:
        print(f"FAIL exporter rc={rc} {err or ''}", flush=True)
        result("run_slot", 0, "exporter",
               f" exporter_rc={rc} elapsed={time.time()-t0:.1f}")
        return 1
    if not OUT.exists():
        print("FAIL exporter RESULT ok but JSON absent", flush=True)
        result("run_slot", 0, "json_absent")
        return 1
    digest = sha256(OUT)
    print(f"export_json={OUT.relative_to(ROOT)} sha256={digest}",
          flush=True)
    rc, out = run_capture(
        [sys.executable, "-u", str(VALIDATOR), "--strict",
         str(OUT)], timeout=180)
    err = validator_accepted(
        parse_result(out, "RESULT coleman_validator_v2 "))
    if rc != 0 or err:
        print(f"FAIL validator rc={rc} {err or ''}", flush=True)
        result("run_slot", 0, "validator",
               f" validator_rc={rc} json_sha256={digest}")
        return 1
    err = mutation_spot_check()
    if err:
        print(f"FAIL mutation {err}", flush=True)
        result("run_slot", 0, "mutation",
               f" json_sha256={digest}")
        return 1
    result("run_slot", 1, "none",
           f" json_sha256={digest} validator=pass mutation=rejected"
           f" GRH=1 stage1=1 true_ann=0"
           f" elapsed={time.time()-t0:.1f}")
    return 0


def self_test():
    err = preflight()
    assert err is None, err
    # Acceptance parsers: good bundle passes, drift/missing fail.
    good_exp = parse_result(
        "noise\nRESULT exit=0 schema=coleman_d0/v2 t=10 p=3 "
        "gate=alpha0-unit alpha0_hol_mod3=1 GRH=1 kernel_dim=17 "
        "alpha0_pass_rows=1 A_full_pass_rows=17 A_hol_pass_rows=1 "
        "gate_row=0 prec=10 guard_prec=15 stable=1 ortho=1 "
        "elapsed=1.0\n")
    assert exporter_accepted(good_exp) is None
    assert exporter_accepted(None) == "missing RESULT"
    bad = dict(good_exp, stable="0")
    assert exporter_accepted(bad) is not None
    bad = dict(good_exp, alpha0_pass_rows="0")
    assert exporter_accepted(bad) is not None
    good_val = parse_result(
        "RESULT coleman_validator_v2 pass=1 t=10 p=3 "
        "verdict=PASS_ALL_DISKS completeness=FULL_STAGE1_EXPORT "
        "stage1=1 true_ann=0\n", "RESULT coleman_validator_v2 ")
    assert validator_accepted(good_val) is None
    bad = dict(good_val, completeness="GATE_ONLY")
    assert validator_accepted(bad) is not None
    bad = dict(good_val, true_ann="1")
    assert validator_accepted(bad) is not None
    # Frozen caps / args shape.
    assert EXPORTER_CAP == 900 and INNER_TIMEOUT == 1200
    assert EXPORTER_ARGS[:6] == ["--prec", "10", "--guard-prec",
                                 "15", "--internal-guard", "8"]
    print("self-test: pins, out-absent, exporter+validator "
          "self-tests, acceptance parsers (good/missing/drift/"
          "gate-only/true_ann), frozen caps all OK", flush=True)
    result("self_test", 1)
    return 0


def main(argv=None):
    ap = argparse.ArgumentParser(description=__doc__)
    ap.add_argument("--print", action="store_true", dest="print_cmd",
                    help="print gh dispatch command (default); "
                         "requires smoke assertion")
    ap.add_argument("--check-only", action="store_true",
                    help="light preflight only, dispatch nothing")
    ap.add_argument("--self-test", action="store_true")
    ap.add_argument("--run-slot", action="store_true",
                    help="GHA only: exporter+validator+mutation")
    ap.add_argument("--smoke-run-id", default="",
                    help="GHA run id of PASSed Sage t8 smoke")
    ap.add_argument("--smoke-verified", action="store_true",
                    help="assert you read smoke slot.log "
                         "RESULT+EXIT (kernel_dim=13, Sage 10.10)")
    args = ap.parse_args(argv)

    if args.self_test:
        return self_test()
    if args.run_slot:
        return run_slot()
    err = preflight()
    if err:
        print(f"REFUSE {err}", flush=True)
        result("preflight", 0, "preflight")
        return 2
    if args.check_only:
        result("check_only", 1)
        return 0
    # Default / --print: Gate 0 fail-closed.
    if not args.smoke_run_id or not args.smoke_verified:
        print("REFUSE Gate 0: no t10 production dispatch before "
              "Sage-on-GHA t8 smoke PASS log lands; pass "
              "--smoke-run-id <id> --smoke-verified after reading "
              "its slot.log RESULT+EXIT (kernel_dim=13, alpha0 "
              "pass rows=1, Sage 10.10)", flush=True)
        result("print", 0, "smoke_gate")
        return 2
    print_dispatch(args.smoke_run_id)
    result("print", 1, "none",
           f" smoke_run={args.smoke_run_id}")
    return 0


if __name__ == "__main__":
    sys.exit(main())

# Friction footer
# - Friction: t10 acceptance is a same-slot bundle but the
#   workflow runs one target; dispatching the exporter alone
#   would land JSON with no validator/mutation in the artefact.
#   Rule: bundle-acceptance slots ship a dispatcher as the
#   workflow target, exporter cap frozen inside it.
# - Friction: t8 smoke false-failed on refuse-overwrite against
#   a landed export (50854319273). Rule: preflight asserts the
#   production --out is absent from tree before dispatch.
# - Friction: smoke gate lived only in prose cards. Rule: gated
#   wrappers fail closed on an explicit smoke assertion carried
#   into the slot env, never on sheet state.
# Measure: next t10 artefact = slot.log with exporter RESULT +
# JSON sha256 + validator pass=1 + mutation rejected, or a dated
# failure; 0 new t10 prep sheets.
