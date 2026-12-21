#!/usr/bin/env python3
"""Extract/score a phi t10 Lean check from a heavy-slot artefact log.

Input: artefact slot-out/slot.log from .github/workflows/heavy-slot.yml
(kind=lean), downloaded from the run -- never the workflow conclusion,
never a sibling drafts/*.log copied into the artefact bundle (the
workflow globs ~100 stale logs; slot.log alone is authoritative).

Usage:
    python3 drafts/phi_check_extract.py <slot.log> [--expect-head SHA]
    python3 drafts/phi_check_extract.py --self-test

Why this exists: phi t10 (drafts/h2_phi_t10_bridge.lean, 644 lines,
sha256 e98d6cac...da053, generator --check PASS, import-free) has
burned three venues with zero diagnostic bytes -- local monolith OOM
EXIT:-9, GHA 50845845193 SIGTERM 143 no artefact, GHA 50847253259
VOID (0 artefacts, upload skipped). It is Lean-UNCHECKED. When a real
check (staged cheap-rows then row_ok_4, or axioms scratch) finally
lands, this extractor is the pre-registered scorer, so the verdict
cannot be negotiated after the fact from a green run conclusion.

Acceptance discipline (apply_phi_axioms_card.md Gate 0 + swarm83):
- Parse slot.log only. Run conclusion / EXIT alone accepts nothing.
- PASS_CHECK requires ALL of: kind=lean, target exactly
  drafts/h2_phi_t10_bridge.lean, head sha present (and equal to
  --expect-head when given), Lean version line containing the pin
  4.34.1, elapsed_seconds present, peak RSS present
  (/usr/bin/time -v "Maximum resident set size (kbytes)"), last
  EXIT:0, zero "error:" lines, no sorryAx anywhere.
  EXIT:0 with any of those missing/contradicted = FAIL (false-green
  guard; GP/Lean green without the bundle is failure, not a pass).
- PASS_AXIOMS: target drafts/phi_axioms_scratch.lean (the name on
  disk; the card's phi_t10_axioms_scratch.lean is accepted as alias
  and flagged, name drift must not silently score), same bundle,
  plus axiom prints for exactly the 7 pinned theorems
  inv_ok/ker_trivial/ker_trivial_rows/rows_ok/shape_ok/a0_row_ok/
  constants_ok, each set subset of {propext, Classical.choice,
  Quot.sound} ("does not depend on any axioms" = empty set).
  sorryAx or any other axiom = FAIL. Missing/extra theorem print
  = FAIL (stale inventory; re-grep, do not score a partial list).
- INCONCLUSIVE (not fail, not pass): missing EXIT line (interrupted/
  void, no artefact bytes), EXIT:124 inner timeout, EXIT:143/137
  SIGTERM/SIGKILL. These price nothing about the mathematics and
  must never be quoted as checked or as refuted; fix shape/venue
  before retry, never retry identical shape.
- FAIL_LEAN: EXIT nonzero (other) or error: lines present.
- Shape failure (exit 4): wrong kind/target, head mismatch,
  Lean version pin mismatch, EXIT:0 bundle incomplete.

Ceiling, quoted whole in every RESULT: t10 phi finite layer only;
delta_unit^hi=0 conditional on labelled inputs absent from the file;
delta_class open, honest slack B=5; sigma/cond2 not de-conditioned;
GRH label unmoved; PASS here closes no curve/leaf, uploads nothing;
full gate = check + axioms + M1-M6 mutations + docs fold.

Exit: 0 PASS_*, 1 FAIL_LEAN/FAIL_AXIOMS, 3 INCONCLUSIVE,
4 shape/false-green, 2 usage. RESULT line last on every path.
No git/Lean/heavy run by this script; pure log parsing.
"""

import re
import sys

BRIDGE_TARGET = "drafts/h2_phi_t10_bridge.lean"
AXIOMS_TARGETS = ("drafts/phi_axioms_scratch.lean",
                  "drafts/phi_t10_axioms_scratch.lean")  # 2nd = card alias
LEAN_PIN = "4.34.1"
BRIDGE_SHA256 = ("e98d6cacc17c4861dc8fc97a39ac1d8c35e1a4db3c210a21"
                 "dfa0d8224bfda053")
AXIOM_THEOREMS = ("inv_ok", "ker_trivial", "ker_trivial_rows",
                  "rows_ok", "shape_ok", "a0_row_ok", "constants_ok")
STANDARD_AXIOMS = {"propext", "Classical.choice", "Quot.sound"}
CEILING = ("finite-layer-only delta_class_open slackB=5 "
           "GRH-unmoved cond2-not-deconditioned not-t10-closed")

KIND_RE = re.compile(r"^kind:\s*(\S+)\s*$")
TARGET_RE = re.compile(r"^target:\s*(\S+)\s*$")
HEAD_RE = re.compile(r"^head:\s*([0-9a-f]{40})\s*$")
ELAPSED_RE = re.compile(r"^elapsed_seconds:\s*(\d+)\s*$")
EXIT_RE = re.compile(r"^EXIT:(-?\d+)\s*$")
PEAK_RE = re.compile(r"Maximum resident set size \(kbytes\):\s*(\d+)")
LEAN_VER_RE = re.compile(r"^Lean \(version ([0-9.]+)[,)]")
ERROR_RE = re.compile(r"(^|\s)error:")
AXIOM_LIST_RE = re.compile(
    r"'GoormaghtighH2PhiT10\.(\w+)' depends on axioms:\s*\[([^\]]*)\]")
AXIOM_NONE_RE = re.compile(
    r"'GoormaghtighH2PhiT10\.(\w+)' does not depend on any axioms")


def _first(rx, lines):
    for ln in lines:
        m = rx.match(ln)
        if m:
            return m.group(1)
    return None


def extract(text, expect_head=None):
    lines = text.splitlines()
    kind = _first(KIND_RE, lines)
    target = _first(TARGET_RE, lines)
    head = _first(HEAD_RE, lines)
    elapsed = _first(ELAPSED_RE, lines)
    lean_ver = _first(LEAN_VER_RE, lines)
    exits = [int(m.group(1)) for ln in lines if (m := EXIT_RE.match(ln))]
    peaks = [int(x) for ln in lines for x in PEAK_RE.findall(ln)]
    errors = [ln for ln in lines if ERROR_RE.search(ln)]
    sorry = any("sorryAx" in ln for ln in lines)
    axioms = {}
    for ln in lines:
        m = AXIOM_LIST_RE.search(ln)
        if m:
            axioms[m.group(1)] = {a.strip() for a in m.group(2).split(",")
                                  if a.strip()}
        m = AXIOM_NONE_RE.search(ln)
        if m:
            axioms[m.group(1)] = set()
    mode = ("check" if target == BRIDGE_TARGET else
            "axioms" if target in AXIOMS_TARGETS else None)
    out = dict(kind=kind, target=target, head=head,
               elapsed=int(elapsed) if elapsed is not None else None,
               lean_ver=lean_ver, exit=exits[-1] if exits else None,
               peak_kb=peaks[-1] if peaks else None,
               n_errors=len(errors), sorry_ax=int(sorry),
               axioms=axioms, mode=mode,
               alias=int(target == AXIOMS_TARGETS[1]))

    def verdict(v, why, code):
        out.update(verdict=v, why=why, code=code,
                   ok=int(v.startswith("PASS")))
        return out

    # Inconclusive first: no EXIT bytes = void/interrupted, whatever
    # the run conclusion said. Timeout/signal likewise prices nothing.
    if out["exit"] is None:
        return verdict("INCONCLUSIVE", "missing_exit_no_artefact_bytes", 3)
    if out["exit"] in (124, 143, 137, -9):
        return verdict("INCONCLUSIVE", f"exit_{out['exit']}_timeout_or_signal", 3)
    # Shape / false-green guards.
    if kind != "lean":
        return verdict("FAIL_SHAPE", f"kind_{kind}", 4)
    if mode is None:
        return verdict("FAIL_SHAPE", f"wrong_target_{target}", 4)
    if head is None:
        return verdict("FAIL_SHAPE", "missing_head", 4)
    if expect_head and head != expect_head:
        return verdict("FAIL_SHAPE", "head_mismatch", 4)
    if lean_ver != LEAN_PIN:
        return verdict("FAIL_SHAPE", f"lean_version_{lean_ver}_pin_{LEAN_PIN}", 4)
    if out["exit"] != 0:
        return verdict("FAIL_LEAN", f"exit_{out['exit']}", 1)
    if errors:
        return verdict("FAIL_SHAPE", "exit0_with_error_lines_false_green", 4)
    if out["elapsed"] is None or out["peak_kb"] is None:
        return verdict("FAIL_SHAPE", "exit0_bundle_incomplete_elapsed_or_peak", 4)
    if sorry:
        return verdict("FAIL_AXIOMS", "sorryAx_present", 1)
    if mode == "check":
        if axioms:
            return verdict("FAIL_SHAPE", "axiom_prints_in_bridge_target", 4)
        return verdict("PASS_CHECK", "bundle_complete", 0)
    # Axioms mode: exact inventory, standard sets only.
    if set(axioms) != set(AXIOM_THEOREMS):
        return verdict("FAIL_AXIOMS",
                       f"inventory_got_{sorted(axioms)}", 1)
    bad = {t: sorted(s - STANDARD_AXIOMS)
           for t, s in axioms.items() if s - STANDARD_AXIOMS}
    if bad:
        return verdict("FAIL_AXIOMS", f"nonstandard_{bad}", 1)
    return verdict("PASS_AXIOMS", "bundle_complete_standard_axioms", 0)


def report(name, r):
    print(f"== {name} kind={r['kind']} target={r['target']} "
          f"head={r['head'] or 'absent'} lean={r['lean_ver']} "
          f"exit={r['exit']} elapsed_s={r['elapsed']} "
          f"peak_rss_kb={r['peak_kb']} errors={r['n_errors']} "
          f"sorryAx={r['sorry_ax']}")
    if r["mode"] == "axioms" or r["axioms"]:
        for t in AXIOM_THEOREMS:
            if t in r["axioms"]:
                s = r["axioms"][t]
                print(f"axioms {t}: {sorted(s) if s else 'none'}")
        extra = sorted(set(r["axioms"]) - set(AXIOM_THEOREMS))
        if extra:
            print(f"axioms EXTRA (stale inventory): {extra}")
    if r["alias"]:
        print("WARNING target is card alias phi_t10_axioms_scratch.lean; "
              "on-disk name is phi_axioms_scratch.lean -- fold the drift")
    print(f"RESULT phi_check_extract pass={r['ok']} verdict={r['verdict']} "
          f"why={r['why']} mode={r['mode']} exit={r['exit']} "
          f"elapsed_s={r['elapsed']} peak_rss_kb={r['peak_kb']} "
          f"head={r['head'] or 'absent'} bridge_sha256={BRIDGE_SHA256[:12]} "
          f"{CEILING}")
    return r["code"]


def _fixture(target=BRIDGE_TARGET, exit_=0, elapsed=321, peak=4200000,
             head="a" * 40, ver=LEAN_PIN, extra="", kind="lean"):
    lines = [f"kind: {kind}", f"target: {target}", "args: ",
             f"head: {head}", f"Lean (version {ver}, x86_64-unknown-linux-gnu)"]
    if extra:
        lines.append(extra)
    if peak is not None:
        lines.append(f"\tMaximum resident set size (kbytes): {peak}")
    if elapsed is not None:
        lines.append(f"elapsed_seconds: {elapsed}")
    if exit_ is not None:
        lines.append(f"EXIT:{exit_}")
    return "\n".join(lines) + "\n"


def _axiom_lines(sets):
    out = []
    for t, s in sets.items():
        if s:
            out.append(f"'GoormaghtighH2PhiT10.{t}' depends on axioms: "
                       f"[{', '.join(sorted(s))}]")
        else:
            out.append(f"'GoormaghtighH2PhiT10.{t}' does not depend "
                       "on any axioms")
    return "\n".join(out)


def self_test():
    full = {t: {"propext", "Classical.choice", "Quot.sound"}
            for t in AXIOM_THEOREMS}
    full["constants_ok"] = set()
    full["shape_ok"] = {"propext"}
    cases = [
        ("pass_check", _fixture(), None, "PASS_CHECK"),
        ("pass_axioms", _fixture(AXIOMS_TARGETS[0],
                                 extra=_axiom_lines(full)), None, "PASS_AXIOMS"),
        ("pass_axioms_alias", _fixture(AXIOMS_TARGETS[1],
                                       extra=_axiom_lines(full)), None,
         "PASS_AXIOMS"),
        ("sorryAx", _fixture(AXIOMS_TARGETS[0], extra=_axiom_lines(
            {**full, "inv_ok": {"sorryAx"}})), None, "FAIL_AXIOMS"),
        ("extra_axiom", _fixture(AXIOMS_TARGETS[0], extra=_axiom_lines(
            {**full, "inv_ok": {"Lean.ofReduceBool"}})), None, "FAIL_AXIOMS"),
        ("missing_theorem", _fixture(AXIOMS_TARGETS[0], extra=_axiom_lines(
            {t: s for t, s in full.items() if t != "rows_ok"})), None,
         "FAIL_AXIOMS"),
        ("missing_exit_void", _fixture(exit_=None), None, "INCONCLUSIVE"),
        ("timeout124", _fixture(exit_=124), None, "INCONCLUSIVE"),
        ("sigterm143", _fixture(exit_=143), None, "INCONCLUSIVE"),
        ("lean_fail", _fixture(exit_=1,
                               extra="drafts/x.lean:1:1: error: unsolved goals"),
         None, "FAIL_LEAN"),
        ("exit0_error_false_green", _fixture(extra="x: error: boom"), None,
         "FAIL_SHAPE"),
        ("exit0_no_peak", _fixture(peak=None), None, "FAIL_SHAPE"),
        ("exit0_no_elapsed", _fixture(elapsed=None), None, "FAIL_SHAPE"),
        ("wrong_target", _fixture("drafts/other.lean"), None, "FAIL_SHAPE"),
        ("wrong_kind", _fixture(kind="gp"), None, "FAIL_SHAPE"),
        ("wrong_lean_pin", _fixture(ver="4.33.1"), None, "FAIL_SHAPE"),
        ("head_mismatch", _fixture(), "b" * 40, "FAIL_SHAPE"),
        ("head_match", _fixture(), "a" * 40, "PASS_CHECK"),
        ("axioms_in_bridge", _fixture(extra=_axiom_lines(full)), None,
         "FAIL_SHAPE"),
    ]
    bad = []
    for name, text, expect_head, want in cases:
        got = extract(text, expect_head)["verdict"]
        print(f"case {name}: got={got} want={want} "
              f"{'ok' if got == want else 'MISMATCH'}")
        if got != want:
            bad.append(name)
    ok = int(not bad)
    print(f"RESULT phi_check_extract self_test=1 pass={ok} "
          f"cases={len(cases)} mutations_rejected="
          f"{sum(1 for _, _, _, w in cases if not w.startswith('PASS'))} "
          f"bad={bad or 'none'} {CEILING}")
    return 0 if ok else 4


def main(argv):
    if argv == ["--self-test"]:
        return self_test()
    expect_head = None
    paths = []
    i = 0
    while i < len(argv):
        if argv[i] == "--expect-head" and i + 1 < len(argv):
            expect_head = argv[i + 1]
            i += 2
        elif argv[i].startswith("-"):
            print(f"RESULT phi_check_extract pass=0 why=usage_unknown_{argv[i]} "
                  f"{CEILING}")
            return 2
        else:
            paths.append(argv[i])
            i += 1
    if len(paths) != 1:
        print("usage: phi_check_extract.py <slot.log> [--expect-head SHA] "
              "| --self-test")
        print(f"RESULT phi_check_extract pass=0 why=usage {CEILING}")
        return 2
    try:
        with open(paths[0], encoding="utf-8", errors="replace") as fh:
            text = fh.read()
    except OSError as e:
        print(f"RESULT phi_check_extract pass=0 verdict=INCONCLUSIVE "
              f"why=log_unreadable_{e.errno} {CEILING}")
        return 3
    return report(paths[0], extract(text, expect_head))


if __name__ == "__main__":
    sys.exit(main(sys.argv[1:]))
