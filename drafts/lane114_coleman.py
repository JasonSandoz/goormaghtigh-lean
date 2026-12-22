#!/usr/bin/env python3
"""Lane114 Coleman t8: validate adopted labels 11/11 + fix 2 pin drifts.

Defects (measured at head d1b629d): drafts/gen_t8_promotion.py
--finite-only --check REFUSEs pin-drift on exactly 2 of 18 pins:
  drafts/coleman_t8_export_fix.py  pin 340da923... != actual 9c0d9c6a...
  drafts/gen_cond2_bridge.py       pin b31c30b4... != actual 445129f9...
so the finite layer cannot even regenerate, despite labels_missing=0.

Fix discipline (gen header: "never edit a pin to fit; re-issue against
the new artefact"): a re-pin is emitted ONLY after semantic guards on
the drifted artefacts pass:
  exporter: omega_factor formula, factor applied once to log row (/2),
    kernel taken of the scaled log row, alpha_full unweighted
    (scale in {1,2} only), plain-dot ortho, scaling_exponent, and its
    own --self-test EXIT:0.  L3's cited trace still holds (line nos.
    shifted by the edit; semantics unchanged).
  gen_cond2_bridge: actual sha equals the independently recorded sha
    in drafts/swarm112_t17_cond2_spec.md (enlarged c13/t15/t18
    extension), ENLARGED_ORDER present, and the consumed bridge
    drafts/h2_stoll_cond2_bridge.lean still hashes to its (undrifted)
    pin with 69 theorems incl. cond2_t8 / cond2_t8_excluded.
Any guard failure = STOP, no patched copy written.

Default mode writes ONLY the scope copy
drafts/lane114_coleman.patched.py (exactly 2 lines differ from gen)
and validates it: --finite-only emit to a temp file, --check
byte-identical, and bare run still REFUSEs fused-emission (labels are
presence only; NO promotion claim: true_ann=0, promotions=0).
--apply-main (main only, not run by this lane) applies the same
2-line re-pin to drafts/gen_t8_promotion.py after the same guards.

Labels: MAIN_LABELS(6)+MAIN_DECISIONS(5) parsed by AST, checked
verbatim vs drafts/swarm117_coleman_labels.md section 1 block, key
order, non-empty, no placeholders; OBLIGATIONS rows 87-97 present
once each, OPEN (91 OPEN-PUBLISHED, 93/96/97 records).
"""
import argparse, ast, hashlib, os, re, subprocess, sys, tempfile

HERE = os.path.dirname(os.path.abspath(__file__))
ROOT = os.path.dirname(HERE)
GEN = os.path.join(HERE, "gen_t8_promotion.py")
COPY = os.path.join(HERE, "lane114_coleman.patched.py")
EXPECT_KEYS = ["L1", "L3", "S1a", "S1b", "S1c", "shape",
               "b1_b2_disposition", "fused_field_name_statement",
               "p0_gate_field_name", "build_mechanism",
               "lead_spec_source"]
DRIFT = {  # rel -> (stale pin, actual sha at d1b629d)
    "drafts/coleman_t8_export_fix.py": (
        "340da9239418ea9017cb301328b0defe181bee9367c2b5d135563e9e8de669ad",
        "9c0d9c6a6a4f7e502d2cce3b8f80cca42594b568056c215a8ce759f90813847b"),
    "drafts/gen_cond2_bridge.py": (
        "b31c30b4c8a2d77dd06302a9e915c02e3aedfebd6e4bafb9fb5f1499b8a68395",
        "445129f936c1a6a62e0c459bd8d4e748129d815cbd725cb3bb75187fd4d79b83"),
}

def sha(path):
    return hashlib.sha256(open(path, "rb").read()).hexdigest()

def fail(msg):
    print("STOP lane114_coleman: %s" % msg)
    print("RESULT lane114_coleman ok=0 reason=%s closes=0 EXIT:1"
          % msg.split()[0])
    sys.exit(1)

def parse_gen(src):
    pins, labels = None, {}
    for n in ast.parse(src).body:
        if isinstance(n, ast.Assign) and isinstance(n.targets[0], ast.Name):
            name = n.targets[0].id
            if name == "PINS":
                pins = ast.literal_eval(n.value)
            elif name in ("MAIN_LABELS", "MAIN_DECISIONS"):
                labels[name] = ast.literal_eval(n.value)
    return pins, labels

def main():
    ap = argparse.ArgumentParser()
    ap.add_argument("--apply-main", action="store_true",
                    help="main only: re-pin gen_t8_promotion.py in place")
    args = ap.parse_args()
    src = open(GEN).read()
    pins, labels = parse_gen(src)
    if pins is None or len(labels) != 2:
        fail("gen_shape pins/labels not found")

    # ---- labels 11/11, verbatim vs swarm117 section 1 ----
    merged = dict(labels["MAIN_LABELS"]); merged.update(labels["MAIN_DECISIONS"])
    if list(merged) != EXPECT_KEYS:
        fail("label_keys %r" % list(merged))
    md = open(os.path.join(HERE, "swarm117_coleman_labels.md")).read()
    ns = {}; exec(md.split("```python\n")[1].split("\n```")[0], ns)
    ref = dict(ns["MAIN_LABELS"]); ref.update(ns["MAIN_DECISIONS"])
    for k in EXPECT_KEYS:
        v = merged[k]
        if not (isinstance(v, str) and v.strip()):
            fail("label_empty %s" % k)
        if v != ref[k]:
            fail("label_not_verbatim %s" % k)
        if any(t in v for t in ("<date>", "<head>", "TODO", "TBD")):
            fail("label_placeholder %s" % k)
    # L1 coordinate fix must be the adopted form, never swarm110 bare form
    if "[(0,0) - infinity]" not in merged["L1"] or \
       "D0 = [(0,1)" in merged["L1"]:
        fail("L1_coordinate_fix absent")

    # ---- OBLIGATIONS rows 87-97 ----
    obl = open(os.path.join(ROOT, "OBLIGATIONS.md")).read()
    for r in range(87, 98):
        rows = [l for l in obl.splitlines()
                if l.startswith("| %d |" % r)]
        if len(rows) != 1 or "OPEN" not in rows[0]:
            fail("obligations_row_%d count=%d" % (r, len(rows)))
    if "OPEN-PUBLISHED" not in [l for l in obl.splitlines()
                                if l.startswith("| 91 |")][0]:
        fail("row91 not OPEN-PUBLISHED")

    # ---- pin audit: exactly the 2 known drifts ----
    drifted = {}
    for rel, pin in sorted(pins.items()):
        got = sha(os.path.join(ROOT, rel))
        if got != pin:
            drifted[rel] = (pin, got)
    if drifted != DRIFT:
        fail("pin_drift_set %r != expected 2 defects" % drifted)
    if len(pins) != 18:
        fail("pin_count %d != 18" % len(pins))

    # ---- semantic guards before any re-pin ----
    exp = open(os.path.join(ROOT, "drafts/coleman_t8_export_fix.py")).read()
    for anchor in (
        "return Fraction(2) * Fraction(4) ** (i + 1 - t)",
        "/ K(omega_factor(T, i).denominator) * raw[i] / 2",
        "M = Matrix(K, 1, 2 * G, log_row)",
        "for vec in M.right_kernel().basis():",
        "full = [scale * c for c in row]",
        "sum(r[j] * primary[\"log_row_mod\"][j]",
        "return max(0, -int(mv))",
    ):
        if anchor not in exp:
            fail("exporter_anchor_missing %r" % anchor)
    env = dict(os.environ, PYTHONDONTWRITEBYTECODE="1")
    r = subprocess.run([sys.executable,
                        os.path.join(HERE, "coleman_t8_export_fix.py"),
                        "--self-test"], capture_output=True, text=True,
                       env=env, timeout=120)
    if r.returncode != 0 or "self_test=1" not in r.stdout:
        fail("exporter_selftest rc=%d" % r.returncode)

    spec = open(os.path.join(HERE, "swarm112_t17_cond2_spec.md")).read()
    if DRIFT["drafts/gen_cond2_bridge.py"][1] not in spec:
        fail("gen_cond2_sha not independently recorded in swarm112")
    gen2 = open(os.path.join(ROOT, "drafts/gen_cond2_bridge.py")).read()
    if 'ENLARGED_ORDER = ["c13", "t15", "t18"]' not in gen2:
        fail("gen_cond2 ENLARGED_ORDER anchor missing")
    bridge = os.path.join(ROOT, "drafts/h2_stoll_cond2_bridge.lean")
    if sha(bridge) != pins["drafts/h2_stoll_cond2_bridge.lean"]:
        fail("bridge_lean pin drift (would be a 3rd defect)")
    btxt = open(bridge).read()
    nthm = len(re.findall(r"(?m)^theorem ", btxt))
    if nthm != 69 or "theorem cond2_t8 :" not in btxt \
            or "theorem cond2_t8_excluded :" not in btxt:
        fail("bridge_lean theorems=%d cond2_t8 missing" % nthm)

    # ---- patched text: exactly 2 pin lines change ----
    patched = src
    for rel, (old, new) in DRIFT.items():
        if patched.count(old) != 1:
            fail("stale_pin_count %s" % rel)
        patched = patched.replace(old, new)
    diff = [a for a, b in zip(src.splitlines(), patched.splitlines())
            if a != b]
    if len(diff) != 2 or len(src.splitlines()) != len(patched.splitlines()):
        fail("patched_diff_lines=%d != 2" % len(diff))
    p_pins, p_labels = parse_gen(patched)
    if p_labels != labels:
        fail("patched labels changed (must be pin-only)")
    for rel, pin in p_pins.items():
        if sha(os.path.join(ROOT, rel)) != pin:
            fail("patched_pin_still_drifted %s" % rel)

    target = GEN if args.apply_main else COPY
    with open(target, "w") as fh:
        fh.write(patched)

    # ---- validate patched copy: finite emit + check; fused refuses ----
    with tempfile.TemporaryDirectory() as td:
        out = os.path.join(td, "finite.lean")
        r = subprocess.run([sys.executable, target, "--finite-only",
                            "--out", out], capture_output=True,
                           text=True, env=env, timeout=120)
        if r.returncode != 0:
            fail("patched_finite_emit rc=%d %s" % (r.returncode, r.stderr[:200]))
        r = subprocess.run([sys.executable, target, "--finite-only",
                            "--check", "--out", out],
                           capture_output=True, text=True, env=env,
                           timeout=120)
        if r.returncode != 0 or "CHECK OK" not in r.stdout:
            fail("patched_finite_check rc=%d" % r.returncode)
        r = subprocess.run([sys.executable, target, "--out", out],
                           capture_output=True, text=True, env=env,
                           timeout=120)
        if r.returncode == 0 or "fused-emission-not-implemented" \
                not in r.stderr:
            fail("fused_must_refuse rc=%d" % r.returncode)
    r = subprocess.run([sys.executable,
                        os.path.join(HERE, "coleman_t8_promotion.py"),
                        "--selftest"], capture_output=True, text=True,
                       env=env, timeout=120)
    if r.returncode != 0 or "labels_missing=0" not in r.stdout:
        fail("promotion_selftest rc=%d" % r.returncode)

    print("ADOPTED_BLOCK_OK keys=11 nonempty=11 verbatim_swarm117=11")
    print("RESULT lane114_coleman labels=11/11 rows87-97=11_OPEN "
          "pin_drifts=2_fixed_in_%s pins_ok=18/18 "
          "exporter_selftest=1 gen_cond2_sha_recorded_swarm112=1 "
          "bridge_lean_pin_ok=1 theorems=69 finite_emit_check=OK "
          "fused_refuses=1 labels_missing=0 lean_fused_ready=1 "
          "true_ann=0 promotions=0 closes=0 EXIT:0"
          % ("gen_in_place" if args.apply_main else "scope_copy"))
    return 0

if __name__ == "__main__":
    sys.exit(main())
