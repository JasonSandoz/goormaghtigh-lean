#!/usr/bin/env python3
"""Coleman t5 dispatch card, executable: Sage-on-GHA Stage-1 slot.

Scope: ONLY prints/checks the dispatch for drafts/coleman_t5_export.py
(t=5, p=5, genus 4, kerDim=2=threshold 2 zero-slack, UNCONDITIONAL
ambient bnfcertify=1, cond1=1, cond2=1 s=2 second vector
UNIDENTIFIED, Stage-1 not true-Ann; consumer slice
BridgeInputs.closed_small_t only). It runs no Sage, no Lean, no git,
no heavy CAS, and dispatches nothing itself -- main-held dispatch
after commit+push, per repo rules.

PRECONDITION (exporter header, binding): Sage-on-GHA t8 smoke PASS
first (artefact slot.log EXIT:0 + RESULT + kernel_dim=13). This
script cannot see GHA; --print states the gate, main verifies it
before dispatching. Do not dispatch t5 on an unverified smoke.

Frozen slot: kind=sage, --ref R1.H2 branch explicitly (wrong-ref
dispatches checked out H1 and false-greened), prec10/guard15/
internal-guard8, inner cap900, timeout_minutes=60 (Sage install
headroom; inner cap is the computation cap, never extend in-slot).
Out path is the _gha-suffixed JSON, absent from tree at writing:
the t8 smoke false-failed (50854319273) because default --out
pointed at the landed export and refuse-overwrite correctly fired.
Landing = copy artefact JSON to canonical
drafts/coleman_t5_p5_logD0_export.json, verify sha256/cmp.

Acceptance (all conjunctive, artefact slot.log authoritative --
bundle carries ~100 stale sibling logs/json):
  EXIT:0 AND RESULT exit=0 schema=coleman_d0/v2 t=5 p=5
  gate=alpha0-unit+c0-unit GRH=0 kernel_dim=7 (=2g-1, NOT Selmer
  kerDim=2) stable=1 ortho=1, alpha0_mod5!=0, both c0_mod5!=0
  (one named row, all three functionals -- intersection, never
  per-disk, never j0), prec=10 guard_prec=15;
  + artefact _gha JSON present, sha256 recorded;
  + coleman_validator_v2.py --strict PASS_ALL_DISKS /
    FULL_STAGE1_EXPORT on the landed JSON;
  + one mutation of the JSON rejected by the validator.
Missing RESULT = failure even at EXIT:0. PASS is Stage-1 only:
closes no curve/leaf, H2 open, nothing uploadable.

Usage:
  python3 drafts/coleman_t5_dispatch.py --print
  python3 drafts/coleman_t5_dispatch.py --check-only
  python3 drafts/coleman_t5_dispatch.py --self-test
  python3 drafts/coleman_t5_dispatch.py --accept slot.log
Exit 0 ok, 2 refusal/failure. Last line always RESULT.
"""
import argparse
import ast
import hashlib
import re
import sys
from pathlib import Path

ROOT = Path(__file__).resolve().parent.parent
EXPORTER = ROOT / "drafts" / "coleman_t5_export.py"
VALIDATOR = ROOT / "drafts" / "coleman_validator_v2.py"
EXPORTER_SHA = ("7629ecbbbf2941ab01cf338abc0f929d2cdc88cae"
                "3b9c587e89b171039c19e1d")
VALIDATOR_SHA = ("772477943aa7131c407169116af630d8368f2ce519"
                 "aafec45665125f82bcd265")
REF = "Goormaghtigh.goormaghtigh_conjecture.R1.H2"
OUT_GHA = "drafts/coleman_t5_p5_logD0_export_gha.json"
OUT_CANON = "drafts/coleman_t5_p5_logD0_export.json"
ARGS = ("--prec 10 --guard-prec 15 --internal-guard 8 "
        f"--out {OUT_GHA}")
INNER, TIMEOUT_MIN = 900, 60


def result(mode, ok, fail="none"):
    print(f"RESULT coleman_t5_dispatch mode={mode} ok={ok} "
          f"fail={fail}", flush=True)


def sha256(path):
    return hashlib.sha256(Path(path).read_bytes()).hexdigest()


def exporter_defaults(src):
    """argparse defaults + DEFAULT_OUT from exporter source (AST,
    no execution): {--prec:10, --guard-prec:15, ...}."""
    tree = ast.parse(src)
    out = {}
    for node in ast.walk(tree):
        if isinstance(node, ast.Assign) and len(node.targets) == 1 \
                and isinstance(node.targets[0], ast.Name) \
                and node.targets[0].id == "DEFAULT_OUT":
            out["DEFAULT_OUT"] = ast.literal_eval(node.value)
        if isinstance(node, ast.Call) and isinstance(
                node.func, ast.Attribute) \
                and node.func.attr == "add_argument" and node.args \
                and isinstance(node.args[0], ast.Constant):
            for kw in node.keywords:
                if kw.arg == "default":
                    try:
                        out[node.args[0].value] = \
                            ast.literal_eval(kw.value)
                    except (ValueError, SyntaxError):
                        pass
    return out


def preflight(root=ROOT, exporter_sha=EXPORTER_SHA,
              validator_sha=VALIDATOR_SHA):
    """Light checks; returns list of refusal strings (empty=ok)."""
    errs = []
    exp = root / "drafts" / "coleman_t5_export.py"
    val = root / "drafts" / "coleman_validator_v2.py"
    if not exp.exists():
        errs.append("exporter_missing")
    elif sha256(exp) != exporter_sha:
        errs.append("exporter_sha_drift_review_then_repin")
    else:
        d = exporter_defaults(exp.read_text())
        want = {"--prec": 10, "--guard-prec": 15,
                "--internal-guard": 8, "DEFAULT_OUT": OUT_CANON}
        for k, v in want.items():
            if d.get(k) != v:
                errs.append(f"default_{k}={d.get(k)}!={v}")
    if not val.exists():
        errs.append("validator_missing")
    elif sha256(val) != validator_sha:
        errs.append("validator_sha_drift_review_then_repin")
    if (root / OUT_GHA).exists():
        errs.append("out_gha_exists_in_tree_refuse_overwrite_"
                    "false_failure")
    return errs


def dispatch_command():
    return ("gh workflow run heavy-slot.yml "
            f"--ref {REF} \\\n"
            "  -f kind=sage "
            "-f target=drafts/coleman_t5_export.py \\\n"
            f"  -f args=\"{ARGS}\" \\\n"
            f"  -f inner_timeout_seconds={INNER} "
            f"-f timeout_minutes={TIMEOUT_MIN}")


def parse_acceptance(log):
    """(ok, fail) for artefact slot.log text. RESULT required."""
    if not re.search(r"^EXIT:0$", log, re.M):
        return 0, "exit_not_0"
    m = [ln for ln in log.splitlines()
         if ln.startswith("RESULT exit=")]
    if not m:
        return 0, "missing_RESULT"
    fields = dict(kv.split("=", 1) for kv in m[-1].split()[1:]
                  if "=" in kv)
    want = {"exit": "0", "schema": "coleman_d0/v2", "t": "5",
            "p": "5", "gate": "alpha0-unit+c0-unit", "GRH": "0",
            "kernel_dim": "7", "stable": "1", "ortho": "1",
            "prec": "10", "guard_prec": "15"}
    for k, v in want.items():
        if fields.get(k) != v:
            return 0, f"{k}={fields.get(k)}!={v}"
    if fields.get("alpha0_mod5") in (None, "0", "-1"):
        return 0, "alpha0_not_unit"
    c0 = fields.get("c0_mod5", "").split(",")
    if len(c0) != 2 or any(c in ("0", "-1", "") for c in c0):
        return 0, "c0_not_unit_all_disks"
    return 1, "none"


GOOD_LOG = ("head: abc\nRESULT exit=0 schema=coleman_d0/v2 t=5 "
            "p=5 gate=alpha0-unit+c0-unit alpha0_mod5=1 "
            "c0_mod5=2,3 GRH=0 kernel_dim=7 alpha0_pass_rows=1 "
            "prec=10 guard_prec=15 stable=1 ortho=1 elapsed=1.0\n"
            "EXIT:0\n")


def self_test():
    errs = preflight()
    assert not errs, errs
    # Sha drift is a refusal, not a silent re-pin.
    assert preflight(exporter_sha="0" * 64)
    assert preflight(validator_sha="0" * 64)
    # Frozen defaults are read from the exporter, not assumed.
    d = exporter_defaults(EXPORTER.read_text())
    assert d["--prec"] == 10 and d["--guard-prec"] == 15
    assert d["DEFAULT_OUT"] == OUT_CANON
    cmd = dispatch_command()
    for tok in (f"--ref {REF}", "kind=sage",
                "target=drafts/coleman_t5_export.py", ARGS,
                f"inner_timeout_seconds={INNER}"):
        assert tok in cmd, tok
    # Acceptance parser: good log passes, each mutation fails.
    assert parse_acceptance(GOOD_LOG) == (1, "none")
    for bad in (GOOD_LOG.replace("EXIT:0", "EXIT:1"),
                GOOD_LOG.replace("RESULT exit=", "RESULTX exit="),
                GOOD_LOG.replace("kernel_dim=7", "kernel_dim=2"),
                GOOD_LOG.replace("c0_mod5=2,3", "c0_mod5=2,0"),
                GOOD_LOG.replace("alpha0_mod5=1", "alpha0_mod5=0"),
                GOOD_LOG.replace("stable=1", "stable=0"),
                GOOD_LOG.replace("GRH=0", "GRH=1"),
                GOOD_LOG.replace("prec=10", "prec=8")):
        assert parse_acceptance(bad)[0] == 0, bad
    print("self-test: sha pins, frozen defaults, dispatch tokens, "
          "acceptance good+8 mutations all OK")
    result("self_test", 1)
    return 0


def main(argv=None):
    ap = argparse.ArgumentParser()
    ap.add_argument("--print", action="store_true", dest="print_")
    ap.add_argument("--check-only", action="store_true")
    ap.add_argument("--self-test", action="store_true")
    ap.add_argument("--accept", metavar="SLOT_LOG")
    args = ap.parse_args(argv)
    if args.self_test:
        return self_test()
    if args.accept:
        ok, fail = parse_acceptance(
            Path(args.accept).read_text(errors="replace"))
        print(f"acceptance: ok={ok} fail={fail} "
              "(+ artefact JSON sha + validator --strict + "
              "mutation still owed)")
        result("accept", ok, fail)
        return 0 if ok else 2
    errs = preflight()
    if errs:
        for e in errs:
            print(f"REFUSE {e}")
        result("check" if args.check_only else "print", 0,
               ",".join(errs))
        return 2
    print("preflight ok: exporter/validator sha pins, frozen "
          "prec10/guard15/internal8, _gha out absent")
    if args.check_only:
        result("check", 1)
        return 0
    print("PRECONDITION: Sage t8 smoke PASS verified by main "
          "before dispatch (this script cannot see GHA).")
    print(dispatch_command())
    print("Acceptance: slot.log EXIT:0 + RESULT exit=0 "
          "schema=coleman_d0/v2 t=5 p=5 "
          "gate=alpha0-unit+c0-unit GRH=0 kernel_dim=7 stable=1 "
          "ortho=1 alpha0/c0 units; artefact "
          f"{OUT_GHA} sha256; land to {OUT_CANON}; "
          "validator --strict PASS_ALL_DISKS/FULL_STAGE1; "
          "mutation rejected. Stage-1 only, closes nothing.")
    result("print", 1)
    return 0


if __name__ == "__main__":
    sys.exit(main())

# Friction footer:
# - Trouble: t8 smoke false-failed on refuse-overwrite vs landed
#   export (50854319273); t5 canonical JSON is absent today but
#   will exist after landing, so dispatch --out is _gha-suffixed
#   and preflight refuses if that path is ever in-tree.
# - Trouble: kernel_dim=7 (Coleman, 2g-1) vs Selmer kerDim=2
#   invites a wrong acceptance token; parser pins 7 and the
#   mutation kernel_dim=2 is in the self-test.
# - Rule: dispatch cards are executable (sha pins + frozen
#   defaults read by AST + acceptance parser), never prose-only;
#   smoke precondition stated where main must verify it.
# - Measure: next t5 artefact = GHA slot.log RESULT + JSON sha +
#   validator --strict, 0 new t5 dispatch sheets.
