#!/usr/bin/env python3
"""t16 Selmer v4 dispatch: toy + exporter + verifier + mutation, one slot.

Scope: this file only. No git/Lean/heavy CAS run by the author.
One reduction at a time: R1.H2.R1.H1 (Branch A) first. Nothing
solved/uploadable from this dispatcher.

State quotable whole (labels ride every number): t16 Branch A
(y=0 mod 12, genus 15, deg-31 field g=x^31+4*sum_{i<31}x^i):
GRH-conditional (certifyMode=0/certifyResult=0), v3 kerDim=3,
isoUsed=2 ALGEBRAIC-B2a, kerDimUpper=5, threshold13, honest
slack B=8 vs kerDimUpper, cond1=1, sigma_rank=33/33, clgp
trivial computed. Bare kerDim=3 is NOT exact s while isoUsed>0.
v4 = exact-component ideallog cert (factorpadic prec40, per-
component even valuation + ideallog even mod pr^(2e+1)) applied
only at p=2 on Hensel failure, exactTests budget <=120.
Exactness stays exporter-asserted; verifier recomputes shape +
norm-square necessary condition only.

Why a dispatcher: acceptance is a same-slot bundle (toy RESULT
+ exporter RESULT + export JSON sha256 + verifier PASS on the
new JSON + mutation rejected), workflow runs one target.
kind=python installs apt pari-gp, so gp + python3 verifier run
in one slot; workflow cp drafts/*.json slot-out/ artefacts the
export. A bare kind=gp dispatch of the exporter (e.g. run
50854548692) can produce RESULT+JSON but NOT the verifier half;
score it partial, never full acceptance.

Frozen slot (never raised in-slot; expiry is a finding):
toy cap120, exporter cap900, verifier+mutation allowance 300,
workflow inner_timeout_seconds=1200, timeout_minutes=60
(install headroom only). Runner apt GP version != Sage-env
2.17.4; version printed in-slot. Parallel per-target OK.

Dispatch (main-held, after commit+push):
  python3 drafts/t16_v4_dispatch.py --print
  gh workflow run heavy-slot.yml \\
    --ref Goormaghtigh.goormaghtigh_conjecture.R1.H2 \\
    -f kind=python -f target=drafts/t16_v4_dispatch.py \\
    -f args="--run-slot" \\
    -f inner_timeout_seconds=1200 -f timeout_minutes=60

Pre-registered outcomes (impl_iso_t16_v4.md section 7):
  full:    exactCertAccepted>=2, isoUsed=0, kerDim<=5 exact,
           verifier PASS, no ALGEBRAIC-B2a warning; bare kerDim
           then quotable as exact s, GRH label still applies,
           cond2 halving unlocks (separate slot).
  partial: isoUsed=1, kerDimUpper=kerDim+1; stop, quote upper.
  none:    exactCertAccepted=0, isoUsed=2; candidates genuinely
           non-squares, keep kerDimUpper quoting. A result.
Reject run if: toy fails; RESULT missing anywhere (GP exits 0
on syntax error/missing file); cond1/sigma_rank/clgp drift vs
v3 (cond1=1, sigma 33/33, clgp=[1, [], []]); kerDim>5;
exactTests>120; verifier FAIL; mutation accepted; pins drift.
delta_class<=8, Coleman, cond2, Lean/LTS untouched by PASS.

Exit: 0 print/check/self-test ok or slot bundle valid (any
outcome tier); 2 refusal; 1 slot failure. Last line always
RESULT t16_v4_dispatch ...
"""

import hashlib
import json
import os
import subprocess
import sys
import tempfile
import time
from pathlib import Path

ROOT = Path(__file__).resolve().parent.parent
EXPORTER = ROOT / "drafts" / "t16_selmer_fast_v4.gp"
VERIFIER = ROOT / "drafts" / "verify_t16_v4.py"
V3_JSON = ROOT / "drafts" / "t16_selmer_fast_v3.json"
OUT = ROOT / "drafts" / "t16_selmer_fast_v4.json"
BRANCH = "Goormaghtigh.goormaghtigh_conjecture.R1.H2"
PRIMES = "2,3,7,101,107,8651143,3093114177462977494686107993820441047204845537"

PINS = {
    # exporter pin updated 2026-12-21: getwalltime timing fix
    # (gettime resets per call; swarm111_t17_iso_failure_diag S3)
    EXPORTER: "12b96c51fded234827f7a5f938520cd17f774a63c04f0504847f0c708c037979",
    VERIFIER: "b0970c542a4b42ea37a96c625dc03f8bea73c1d7e360f5ada07640be0e1ffacd",
    V3_JSON: "dc65c5c4fe9f9ca309f719a1c59afaf7f5806b2c76dac3cd864b2ff0e28bbe3a",
}

TOY_CAP = 120
EXPORTER_CAP = 900          # frozen; never raised in-slot
INNER_TIMEOUT = 1200        # 900 exporter + 300 toy/verifier/mutation
TIMEOUT_MINUTES = 60        # install headroom only


def result(mode, ok, fail="none", extra=""):
    print(f"RESULT t16_v4_dispatch mode={mode} ok={ok} "
          f"fail={fail}{extra}", flush=True)


def sha256(path):
    return hashlib.sha256(path.read_bytes()).hexdigest()


def preflight():
    """Light checks only: pins, out-absent. No GP, no heavy CAS."""
    for path, pin in PINS.items():
        if not path.exists():
            return f"{path.relative_to(ROOT)} absent"
        got = sha256(path)
        print(f"pin {path.relative_to(ROOT)} sha256={got}", flush=True)
        if got != pin:
            return (f"pin drift {path.relative_to(ROOT)}: "
                    f"{got} != {pin}; STOP, re-pin deliberately")
    # Stale-JSON trap: artefact bundles carry every drafts/*.json;
    # a v4 JSON already in tree makes slot provenance ambiguous
    # (exporter rm+rewrites, so existence proves nothing).
    if OUT.exists():
        return (f"{OUT.relative_to(ROOT)} already exists; land/"
                f"rename deliberately before redispatch, so the "
                f"slot JSON is provably fresh")
    return None


def parse_fields(stdout, prefix):
    """Last RESULT line with prefix as dict, or None."""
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


def exporter_accepted(stdout):
    """(fields, error). Missing RESULT = failure at any exit."""
    if "RESULT t16_selmer FAIL" in stdout:
        return None, "exporter RESULT FAIL line present"
    f = parse_fields(stdout, "RESULT t16_selmer ")
    if not f:
        return None, "missing RESULT t16_selmer"
    want = {"cert": "exact-component-v4", "schemaVersion": "2",
            "threshold": "13", "certifyMode": "0",
            "certifyResult": "0", "sigma_rank": "33/33",
            "cond1": "1", "g0ok": "1", "depUsed": "0",
            "json": "drafts/t16_selmer_fast_v4.json"}
    for k, v in want.items():
        if f.get(k) != v:
            return f, f"exporter RESULT {k}={f.get(k)} != {v} (drift vs v3)"
    if "clgp=[1," not in stdout:
        return f, "clgp drift vs v3 trivial [1, [], []]"
    try:
        ker = int(f["kerDim"]); iso = int(f["isoUsed"])
        upper = int(f["kerDimUpper"]); acc = int(f["exactCertAccepted"])
        tests = int(f["exactTests"])
    except (KeyError, ValueError):
        return f, "exporter RESULT numeric field missing/non-int"
    if upper != ker + iso:
        return f, f"kerDimUpper={upper} != kerDim+isoUsed={ker}+{iso}"
    if ker > 5:
        return f, f"kerDim={ker} > 5 (v3 kerDimUpper ceiling)"
    if tests > 120:
        return f, f"exactTests={tests} > 120 budget"
    if acc > tests:
        return f, f"exactCertAccepted={acc} > exactTests={tests}"
    return f, None


def outcome_tier(f):
    iso = int(f["isoUsed"]); acc = int(f["exactCertAccepted"])
    if iso == 0 and acc >= 2:
        return "full"
    if iso == 1:
        return "partial"
    if iso == 2 and acc == 0:
        return "none"
    return f"unregistered_iso{iso}_acc{acc}"


def print_dispatch():
    print("gh workflow run heavy-slot.yml "
          f"--ref {BRANCH} "
          "-f kind=python -f target=drafts/t16_v4_dispatch.py "
          "-f args=\"--run-slot\" "
          f"-f inner_timeout_seconds={INNER_TIMEOUT} "
          f"-f timeout_minutes={TIMEOUT_MINUTES}", flush=True)
    print(f"toy_cap={TOY_CAP} exporter_cap={EXPORTER_CAP} "
          f"GRH=1 cert=exact-component-v4 "
          f"out=drafts/t16_selmer_fast_v4.json", flush=True)


def run_capture(cmd, timeout, env=None):
    print("+ " + " ".join(cmd), flush=True)
    t0 = time.time()
    try:
        proc = subprocess.run(cmd, cwd=ROOT, capture_output=True,
                              text=True, timeout=timeout, env=env,
                              stdin=subprocess.DEVNULL)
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
    print(f"rc={proc.returncode} elapsed_s={time.time()-t0:.1f}",
          flush=True)
    return proc.returncode, proc.stdout + proc.stderr


def run_slot():
    err = preflight()
    if err:
        result("run-slot", 0, fail="preflight")
        print(err, flush=True)
        return 2
    gp = os.environ.get("GP_BIN") or "gp"
    rc, out = run_capture([gp, "--version"], 30)
    if rc != 0:
        result("run-slot", 0, fail="gp_absent")
        return 1
    # Toy gate first: failure = no production run.
    env = dict(os.environ, T16V4_TOY="1")
    rc, out = run_capture(
        [gp, "-q", "drafts/t16_selmer_fast_v4.gp"], TOY_CAP, env=env)
    toy = parse_fields(out, "RESULT t16_v4_toy ")
    if rc != 0 or not toy or toy.get("pass") != "1" \
            or "stage " in out:
        result("run-slot", 0, fail="toy_gate")
        return 1
    # Production exporter.
    rc, out = run_capture(
        [gp, "-q", "drafts/t16_selmer_fast_v4.gp"], EXPORTER_CAP)
    f, err = exporter_accepted(out)
    if rc != 0 or err:
        result("run-slot", 0, fail="exporter",
               extra=f" rc={rc} detail={err}")
        return 1
    if not OUT.exists():
        result("run-slot", 0, fail="json_absent")
        return 1
    print(f"json drafts/t16_selmer_fast_v4.json "
          f"sha256={sha256(OUT)}", flush=True)
    data = json.loads(OUT.read_text())
    for k, v in (("t", 16), ("schemaVersion", 2),
                 ("kerDim", int(f["kerDim"])),
                 ("isoUsed", int(f["isoUsed"])),
                 ("kerDimUpper", int(f["kerDimUpper"]))):
        if data.get(k) != v:
            result("run-slot", 0, fail="json_result_mismatch",
                   extra=f" field={k}")
            return 1
    # Verifier same slot, exact branch included.
    rc, vout = run_capture(
        [sys.executable, "-u", "drafts/verify_t16_v4.py",
         "--expect-t", "16", "--expect-primes", PRIMES,
         "drafts/t16_selmer_fast_v4.json"], 300)
    if rc != 0 or ": PASS" not in vout:
        result("run-slot", 0, fail="verifier", extra=f" rc={rc}")
        return 1
    tier = outcome_tier(f)
    if tier == "full" and "ALGEBRAIC-B2a" in vout:
        result("run-slot", 0, fail="full_but_algebraic_warning")
        return 1
    # Mutation: kerDim+1 copy must be rejected by the verifier.
    mut = json.loads(OUT.read_text())
    mut["kerDim"] = int(mut["kerDim"]) + 1
    with tempfile.NamedTemporaryFile(
            "w", suffix=".json", dir="/tmp", delete=False) as fh:
        json.dump(mut, fh)
        mut_path = fh.name
    rc, mout = run_capture(
        [sys.executable, "-u", "drafts/verify_t16_v4.py",
         "--expect-t", "16", mut_path], 300)
    if rc == 0 or ": FAIL" not in mout:
        result("run-slot", 0, fail="mutation_accepted")
        return 1
    result("run-slot", 1,
           extra=(f" outcome={tier} kerDim={f['kerDim']} "
                  f"isoUsed={f['isoUsed']} "
                  f"kerDimUpper={f['kerDimUpper']} "
                  f"exactCertAccepted={f['exactCertAccepted']} "
                  f"exactTests={f['exactTests']} cond1=1 "
                  f"GRH=1 verifier=PASS mutation=rejected "
                  f"json_sha256={sha256(OUT)}"))
    return 0


def self_test():
    """Light: pins, parse/acceptance fixtures, tier logic. No GP."""
    err = preflight()
    if err:
        print(f"self-test preflight: {err}", flush=True)
        # OUT-exists is a dispatch refusal, not a code failure;
        # pins drift is. Distinguish by message.
        if "already exists" not in err:
            result("self-test", 0, fail="preflight")
            return 1
    good = ("RESULT t16_selmer cert=exact-component-v4 "
            "schemaVersion=2 rank=53 kerDim=3 threshold=13 "
            "slack=10 kerDimUpper=3 gate=PASS Md0ok=1 kerEqD0=0 "
            "certOk=1 certifyMode=0 certifyResult=0 "
            "sigma_rank=33/33 cond1=1 g0ok=1 isoUsed=0 depUsed=0 "
            "exactCertAccepted=2 exactTests=40 exactMs=10 "
            "clgp=[1, [], []] json=drafts/t16_selmer_fast_v4.json\n")
    f, err = exporter_accepted(good)
    assert err is None and outcome_tier(f) == "full", (f, err)
    partial = good.replace("isoUsed=0", "isoUsed=1").replace(
        "kerDimUpper=3", "kerDimUpper=4").replace(
        "exactCertAccepted=2", "exactCertAccepted=1")
    f, err = exporter_accepted(partial)
    assert err is None and outcome_tier(f) == "partial", (f, err)
    none = good.replace("isoUsed=0", "isoUsed=2").replace(
        "kerDimUpper=3", "kerDimUpper=5").replace(
        "exactCertAccepted=2", "exactCertAccepted=0")
    f, err = exporter_accepted(none)
    assert err is None and outcome_tier(f) == "none", (f, err)
    for bad, why in (
            ("", "missing RESULT"),
            (good.replace("cond1=1", "cond1=0"), "cond1 drift"),
            (good.replace("kerDim=3", "kerDim=6").replace(
                "kerDimUpper=3", "kerDimUpper=6"), "kerDim>5"),
            (good.replace("exactTests=40", "exactTests=121"),
             "budget"),
            ("RESULT t16_selmer FAIL boom\n" + good, "FAIL line")):
        f, err = exporter_accepted(bad)
        assert err is not None, why
    print_dispatch()
    result("self-test", 1, extra=" fixtures=8 tiers=full,partial,none")
    return 0


def main(argv):
    if argv[1:] == ["--print"]:
        err = preflight()
        if err:
            print(err, flush=True)
            result("print", 0, fail="preflight")
            return 2
        print_dispatch()
        result("print", 1)
        return 0
    if argv[1:] == ["--run-slot"]:
        return run_slot()
    if argv[1:] in (["--self-test"], ["--check-only"]):
        return self_test()
    print(__doc__.split("Dispatch (main-held")[0].strip())
    result("usage", 0, fail="bad_args")
    return 2


if __name__ == "__main__":
    sys.exit(main(sys.argv))
