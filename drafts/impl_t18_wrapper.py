#!/usr/bin/env python3
"""t18 subset-diag wrapper for GitHub Actions (heavy-slot) -- SKELETON.

NOT DISPATCHABLE YET. Fails closed (exit 2) until main fills
DIAG_N from the t15 B outcome per drafts/cond2_queue_t15_t18.md
slot 4: reps 16,32, N in 6500-7500 band fixed from t15 result
(shift up by any Lmax excess over 5829; never reuse band blindly),
export DISCARD, cap1800, --gp-timeout 600. Stale N=8660 banned.

Chain when armed (mirror drafts/t15_b_gha_wrapper.py):
toy cap600 -> calib cap600 -> tree cap1800, inner GNU timeout
per step; job timeout_minutes is headroom only, never a cap
extension. GHA-only gp symlink trick as in t15 wrapper (driver
hardcodes ~/miniforge3/envs/sage/bin/gp); refuse if a real file
sits there, so local runs fail closed.

Labels (quote whole with every t18 number): GRH-conditional
(certifyMode=0/certifyResult=0, certify unattempted), cond1=1,
s=kerDim=11, kerSigmaDim=0, isoUsed=0, kerDimUpper=11,
slack=4, e=35, T=80, Stage-1/halving subset-diag reps 16,32,
not true-Ann, export DISCARD, no verifier, no cond2/constancy
claim. EXIT:4 = precision exhaustion, EXIT:124 = inner-timeout
wall; neither is a cond2 failure. Diag EXIT:0 prices prod
Np=ceil10(80+Lmax_own+15) only; it authorises no prod launch.

Exit contract: tree rc verbatim; preflight/gate failures 2;
toy/calib rc propagates; shape mismatches 4. No arguments:
dispatch args can never override N/caps/reps/output.

Friction footer: t18 N is a function of a t15 artefact that had
not landed at skeleton time, so the wrapper ships disarmed with
the arming rule in the docstring instead of a guessed constant;
next artefact must be the t15 B log, then DIAG_N filled by main
in the same commit as dispatch. Pins below recomputed at
skeleton time; re-verify at arming (pin drift = STOP).
"""

import hashlib
import sys
from pathlib import Path

DRIVER = "drafts/stoll_halving_v7.py"
HELPER = "drafts/stoll_halving_hilbert_fast.gp"
SELMER = "drafts/t18_selmer_fast_v3.json"
PINS = {
    DRIVER: "5aacec3dc7600403d1a9bea6e8dc61b61d883af1568629fea246033e3f21a7f9",
    HELPER: "a5143aeb506c4886165052a47919d44dd38332fb78fd14fa449747c9c4e6da07",
    SELMER: "4ae025ab3243c7e11f51ff1558e214041cb7b72a3ac57c5e2ef02b3ae0c40850",
}
DIAG_N = None  # main fills from t15 B outcome; band 6500-7500
REPS = (16, 32)
TOY_CAP = 600
CAL_CAP = 600
TREE_CAP = 1800
GP_TIMEOUT = 600
OUT_JSON = "slot-out/stoll_q_t18_subsetdiag16_32_v7_export_DISCARD.json"


def sha256(path):
    return hashlib.sha256(Path(path).read_bytes()).hexdigest()


def preflight():
    if DIAG_N is None:
        print("GATE FAIL: DIAG_N unset -- skeleton disarmed; "
              "main fixes N from t15 B outcome first", flush=True)
        raise SystemExit(2)
    if not 6500 <= DIAG_N <= 7500:
        print(f"GATE FAIL: DIAG_N={DIAG_N} outside 6500-7500 band; "
              "band shift needs main/Jason decision on record",
              flush=True)
        raise SystemExit(2)
    for path, pin in PINS.items():
        got = sha256(path)
        if got != pin:
            print(f"GATE FAIL: pin drift {path} {got} != {pin}",
                  flush=True)
            raise SystemExit(2)


def main(argv):
    if argv:
        print("GATE FAIL: no arguments accepted", flush=True)
        return 2
    preflight()
    # TODO(main, at arming): port toy/calib/tree chain verbatim
    # from drafts/t15_b_gha_wrapper.py with t18 constants above,
    # OUT_JSON DISCARD, heartbeat + peak-RSS, RESULT extraction
    # (Lmax, Y16==Y32) printed for prod pricing; no verifier.
    print("GATE FAIL: chain not yet ported (skeleton)", flush=True)
    return 2


if __name__ == "__main__":
    sys.exit(main(sys.argv[1:]))
