#!/usr/bin/env python3
"""swarm94 5/10 -- Coleman Tier C landing prep: t12 + t5 only.

FOLD: Tier C landing unchanged swarm90->93: 0/5 landed,
in-tree Coleman JSONs still exactly C7/C13/C19/t8 (Stage-1
10/16 artefact-counted, 4/16 in-tree, promotions/true-Ann/
closed=0). t12 (run 50855166975 @10b5dbc, p5 prec10/guard15
kernel_dim=21 stable=1 ortho=1 GRH=1, exporter-only) and
t5-poly (run 50856229496 @983bfd9, p5 prec10/guard15
kernel_dim=7 PASS_ALPHA0_C0_POLYGON_V1 c0_v5=1,1 GRH=0
stable=1 ortho=1, exporter-only) are the cleanest Tier C
rows (full sha in hand, no schema/prec caveat) and land
first as the pipeline proof. This script is that landing
slot, prepared ahead of artefact access: given already-
downloaded artefact dirs it sha-verifies the scoped JSON,
runs drafts/coleman_validator_v2.py --strict, runs binding
mutations (each must be REJECTED), and only then (with
--land) copies to the canonical drafts/ name and re-verifies
the landed copy. A validator PASS here is Tier C->A Stage-1
only: stage1=1 true_ann=0, closes no curve/leaf, GRH label
(t12 GRH=1, t5 GRH=0) travels unchanged.
Friction: (1) landing sat at 0/5 across swarm90->93 because
no swarm slot owned the copy -- recount sheets substituted
for it; rule: this script IS the slot, parent runs it the
moment artefact dirs exist, measure Tier C <5 next sheet.
(2) Banked slot logs quote NO sha; full shas below come from
drafts/coleman_results_0920.md (artefact extraction), not
the logs -- exporter RESULT must print JSON sha256 in-slot
(t10 bundle shape) so landing never needs archaeology.
(3) Artefact bundles carry ~377 stale sibling files and
parallel `gh run download` silently truncated 5/6
(coleman_results_0920.md friction): parent downloads
SERIALLY, this script never downloads, and it matches ONLY
the scoped artefact basename per row -- never a glob that
could pick a stale sibling. Sha mismatch = STOP, never
validate/land a substitute JSON under the banked run id.
(4) t5 artefact name carries the _gha2 suffix; canonical
landed name drops it (coleman_t5_dispatch.py OUT_CANON) --
content sha is the identity, filename is not.

Scope: this file only. NO Lean/git/heavy/dispatch/download
by author; self-test is toy-only (tempdir + fake validator).
Parent/main usage (after serial artefact download):
  python3 drafts/swarm94_coleman_land_prep.py --self-test
  python3 drafts/swarm94_coleman_land_prep.py \
      --src-dir <t12-artefact-dir> --src-dir <t5-artefact-dir>
  python3 drafts/swarm94_coleman_land_prep.py --land \
      --src-dir <t12-artefact-dir> --src-dir <t5-artefact-dir>
  # or explicit files: --t12-src PATH --t5-src PATH
  # subset: --only t12 | --only t5
Default (no --land) is check-only: sha + validator +
mutations on the source, nothing copied. Exit 0 iff every
selected row passes (and, with --land, is landed+reverified);
1 = any row missing/mismatch/validator-or-mutation failure;
2 = usage. One RESULT line per row + summary; missing
RESULT = failure. Validator FAIL demotes that row's tier
only -- exporter run stays banked, Stage-1 count unmoved.
"""
import argparse
import copy
import hashlib
import json
import os
import shutil
import subprocess
import sys
import tempfile

REPO = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
DRAFTS = os.path.join(REPO, "drafts")
VALIDATOR = os.path.join(DRAFTS, "coleman_validator_v2.py")

# Banked rows. RESULT triples + full sha: coleman_results_0920.md;
# slot logs drafts/banked_20261221_coleman_50855166975.log (t12),
# drafts/banked_20261221_coleman_t5poly_50856229496.log (t5).
ROWS = {
    "t12": {
        "t": 12, "p": 5, "run": "50855166975", "head": "10b5dbc",
        "artefact_name": "coleman_t12_p5_logD0_export.json",
        "canonical_name": "coleman_t12_p5_logD0_export.json",
        "sha256": ("6c05ad93fa1d4806ce420f09a0aa14b55a052ead4c6906"
                   "195082a252a6d0067d"),
        "prec": 10, "guard_prec": 15, "kernel_dim": 21, "grh": 1,
    },
    "t5": {
        "t": 5, "p": 5, "run": "50856229496", "head": "983bfd9",
        "artefact_name": "coleman_t5_p5_logD0_export_gha2.json",
        "canonical_name": "coleman_t5_p5_logD0_export.json",
        "sha256": ("1f2e994122e088debcc29cc164b4a1f70061a8b3f6c2e"
                   "b18ef0ccdc455358147"),
        "prec": 10, "guard_prec": 15, "kernel_dim": 7, "grh": 0,
    },
}


def sha256_file(path):
    h = hashlib.sha256()
    with open(path, "rb") as f:
        for chunk in iter(lambda: f.read(1 << 20), b""):
            h.update(chunk)
    return h.hexdigest()


def find_source(row, src_dirs, explicit):
    """Scoped-basename search only. Returns (path|None, error|None).
    Multiple hits are OK iff byte-identical (same sha); differing
    hits = ambiguous stale-sibling trap -> error, never guess."""
    if explicit:
        return (explicit, None) if os.path.isfile(explicit) \
            else (None, f"explicit src not a file: {explicit}")
    hits = []
    for d in src_dirs:
        if os.path.isfile(d) and \
                os.path.basename(d) in (row["artefact_name"],
                                        row["canonical_name"]):
            hits.append(d)
            continue
        for root, _dirs, files in os.walk(d):
            for name in files:
                if name in (row["artefact_name"],
                            row["canonical_name"]):
                    hits.append(os.path.join(root, name))
    if not hits:
        return None, (f"no {row['artefact_name']} under src dirs "
                      f"{src_dirs} (artefact not downloaded yet?)")
    by_sha = {}
    for h in hits:
        by_sha.setdefault(sha256_file(h), []).append(h)
    if len(by_sha) > 1:
        return None, (f"AMBIGUOUS: {len(hits)} scoped-name hits with "
                      f"{len(by_sha)} distinct shas {sorted(by_sha)}; "
                      "stop, do not pick a sibling")
    return hits[0], None


def field_errors(row, exp):
    """Identity fields must match the banked run before the
    validator is even consulted (wrong-curve JSON under a
    right-looking name must not reach Tier A)."""
    errs = []
    for k in ("t", "p", "prec", "guard_prec"):
        if exp.get(k) != row[k]:
            errs.append(f"{k}={exp.get(k)!r} != banked {row[k]}")
    if exp.get("schema") != "coleman_d0/v2":
        errs.append(f"schema={exp.get('schema')!r} != coleman_d0/v2")
    kd = exp.get("kernel_dim")
    if kd is None and isinstance(exp.get("kernel_basis_hol_mod"), list):
        kd = len(exp["kernel_basis_hol_mod"])
    if kd != row["kernel_dim"]:
        errs.append(f"kernel_dim={kd!r} != banked {row['kernel_dim']}")
    return errs


def run_validator(validator, path):
    """Returns (ok, result_line, detail). Requires exit 0 AND a
    RESULT line agreeing on pass/verdict/completeness/stage1/
    true_ann -- a bare exit code or a lone pass= field (t10
    anomaly family) is never quoted as the verdict."""
    proc = subprocess.run([sys.executable, validator, "--strict", path],
                          capture_output=True, text=True, timeout=600)
    lines = [ln for ln in proc.stdout.splitlines()
             if ln.startswith("RESULT ")]
    if not lines:
        return False, None, (f"validator exit={proc.returncode}, "
                             "NO RESULT line = failure; tail: "
                             + (proc.stdout + proc.stderr)[-500:])
    result = lines[-1]
    need = ("pass=1", "verdict=PASS_ALL_DISKS",
            "completeness=FULL_STAGE1_EXPORT", "stage1=1", "true_ann=0")
    missing = [n for n in need if n not in result]
    ok = proc.returncode == 0 and not missing
    detail = "" if ok else (f"validator exit={proc.returncode} "
                            f"missing={missing}; " + "\n".join(
                                (proc.stdout + proc.stderr)
                                .splitlines()[-8:]))
    return ok, result, detail


def mutations(exp, p):
    """Binding mutations: each perturbs exported DATA (not just
    labels) so a validator that ignores the data is caught.
    Returns {name: mutated_exp}; caller requires ALL rejected.
    alpha+ p preserves alpha mod p (gate may still pass) but
    breaks combo reproduction mod p^K / alpha_full agreement;
    guard+1 breaks guard stability; combo+1 breaks row+c0
    reproduction; c0+1 breaks combo-c0 (t5 polygon disks)."""
    out = {}
    row = exp.get("named_gate_row", {})
    if isinstance(row.get("alpha_hol"), list) and row["alpha_hol"]:
        m = copy.deepcopy(exp)
        m["named_gate_row"]["alpha_hol"][0] += p
        out["alpha_hol0_plus_p"] = m
    if isinstance(row.get("alpha_hol_guard"), list) \
            and row["alpha_hol_guard"]:
        m = copy.deepcopy(exp)
        m["named_gate_row"]["alpha_hol_guard"][0] += 1
        out["alpha_guard0_plus_1"] = m
    for field in ("combo_coeffs", "combo_coeffs_modp"):
        if isinstance(row.get(field), list) and row[field]:
            m = copy.deepcopy(exp)
            m["named_gate_row"][field][0] += 1
            out[f"{field}0_plus_1"] = m
    c0 = row.get("c0")
    if isinstance(c0, dict) and c0:
        m = copy.deepcopy(exp)
        k = sorted(c0)[0]
        m["named_gate_row"]["c0"][k] += 1
        out["c0_plus_1"] = m
    # Label controls (cheap, must also reject): refuted j0 key,
    # true-Ann membership claim on a Stage-1 export.
    m = copy.deepcopy(exp)
    m.setdefault("named_gate_row", {})["j0"] = 0
    out["j0_key"] = m
    m = copy.deepcopy(exp)
    m["membership"] = "true Ann"
    out["membership_true_ann"] = m
    return out


def check_row(key, row, src, validator, tmpdir):
    """sha -> identity fields -> validator --strict -> mutations.
    Returns (ok, info_dict). No copy happens here."""
    info = {"row": key, "run": row["run"], "src": src}
    got = sha256_file(src)
    info["sha256"] = got
    if got != row["sha256"]:
        info["fail"] = (f"SHA MISMATCH got={got} banked={row['sha256']}"
                        " -- artefact != banked run, STOP; never "
                        "validate a substitute under this run id")
        return False, info
    try:
        with open(src) as f:
            exp = json.load(f)
    except Exception as ex:  # sha matched, so this is corruption
        info["fail"] = f"JSON unreadable despite sha match: {ex}"
        return False, info
    errs = field_errors(row, exp)
    if errs:
        info["fail"] = "identity fields: " + "; ".join(errs)
        return False, info
    ok, result, detail = run_validator(validator, src)
    info["validator_result"] = result
    if not ok:
        info["fail"] = ("validator --strict FAIL (demotes tier only; "
                        f"run stays banked): {detail}")
        return False, info
    muts = mutations(exp, row["p"])
    binding = [n for n in muts if not n.startswith(("j0", "membership"))]
    if len(binding) < 2:
        info["fail"] = (f"only {len(binding)} binding mutations "
                        f"constructible {sorted(muts)}; export shape "
                        "unexpected, do not land on label controls")
        return False, info
    accepted = []
    for name, mexp in sorted(muts.items()):
        mpath = os.path.join(tmpdir, f"{key}_mut_{name}.json")
        with open(mpath, "w") as f:
            json.dump(mexp, f)
        mok, _r, _d = run_validator(validator, mpath)
        if mok:
            accepted.append(name)
    info["mutations_rejected"] = f"{len(muts) - len(accepted)}/{len(muts)}"
    if accepted:
        info["fail"] = (f"mutation(s) ACCEPTED by validator: "
                        f"{accepted} -- validator not binding on "
                        "this export, do not land as Tier A")
        return False, info
    return True, info


def land_row(key, row, src, dest_dir, validator):
    """Copy to canonical name after check_row passes; re-verify
    landed bytes (sha + validator). Refuses to overwrite a
    differing existing file; identical existing = idempotent."""
    dest = os.path.join(dest_dir, row["canonical_name"])
    if os.path.abspath(src) == os.path.abspath(dest):
        return dest, "already-canonical"
    if os.path.exists(dest):
        if sha256_file(dest) == row["sha256"]:
            return dest, "already-landed-identical"
        raise RuntimeError(
            f"{dest} exists with differing sha "
            f"{sha256_file(dest)} != banked {row['sha256']}; "
            "refusing overwrite, resolve by hand")
    fd, tmp = tempfile.mkstemp(dir=dest_dir, suffix=".tmp")
    os.close(fd)
    try:
        shutil.copyfile(src, tmp)
        if sha256_file(tmp) != row["sha256"]:
            raise RuntimeError("copy sha mismatch; dest untouched")
        os.rename(tmp, dest)
    finally:
        if os.path.exists(tmp):
            os.unlink(tmp)
    if sha256_file(dest) != row["sha256"]:
        raise RuntimeError(f"landed {dest} sha mismatch post-copy")
    ok, _r, detail = run_validator(validator, dest)
    if not ok:
        raise RuntimeError(f"landed {dest} fails re-validation: "
                           f"{detail} (file left in place, flagged)")
    return dest, "landed"


def process(keys, src_dirs, explicit, land, dest_dir, validator):
    all_ok = True
    with tempfile.TemporaryDirectory() as tmpdir:
        for key in keys:
            row = ROWS[key]
            src, err = find_source(row, src_dirs, explicit.get(key))
            if err:
                all_ok = False
                print(f"RESULT swarm94_coleman_land row={key} "
                      f"run={row['run']} ok=0 stage=find "
                      f"fail={err!r}")
                continue
            ok, info = check_row(key, row, src, validator, tmpdir)
            landed = "check-only"
            if ok and land:
                try:
                    dest, landed = land_row(key, row, src, dest_dir,
                                            validator)
                    info["dest"] = dest
                except Exception as ex:
                    ok, landed = False, f"LAND-FAIL {ex}"
            all_ok = all_ok and ok
            print(f"RESULT swarm94_coleman_land row={key} t={row['t']} "
                  f"p={row['p']} run={row['run']} head={row['head']} "
                  f"ok={1 if ok else 0} GRH={row['grh']} stage1=1 "
                  f"true_ann=0 sha256={info.get('sha256')} "
                  f"validator={info.get('validator_result')!r} "
                  f"mutations_rejected="
                  f"{info.get('mutations_rejected')} "
                  f"landed={landed} src={src}"
                  + (f" fail={info['fail']!r}" if not ok
                     and "fail" in info else ""))
    print(f"RESULT swarm94_coleman_land summary ok={1 if all_ok else 0} "
          f"rows={','.join(keys)} land={1 if land else 0} "
          "tierC_to_A=pending-until-ok stage1=1 true_ann=0")
    return 0 if all_ok else 1


# ------------------------------------------------------------------ toy
TOY_VALIDATOR = '''#!/usr/bin/env python3
import json, sys
exp = json.load(open(sys.argv[-1]))
row = exp.get("named_gate_row", {})
bad = (exp.get("schema") != "coleman_d0/v2" or "j0" in row
       or "Stage-1" not in str(exp.get("membership", ""))
       or row.get("alpha_hol", [0])[0] % 5 != 1
       or row.get("alpha_hol") != row.get("alpha_hol_guard")
       or row.get("combo_coeffs") != [1]
       or row.get("c0") != {"ramified_y1": 1})
print("RESULT coleman_validator_v2 pass=%d t=%s p=%s "
      "verdict=%s completeness=FULL_STAGE1_EXPORT stage1=1 "
      "true_ann=0" % (0 if bad else 1, exp.get("t"), exp.get("p"),
                      "REJECT" if bad else "PASS_ALL_DISKS"))
sys.exit(1 if bad else 0)
'''


def self_test():
    # Config sanity: full-length shas, scoped names, banked triples.
    for key, row in ROWS.items():
        assert len(row["sha256"]) == 64, key
        assert row["canonical_name"].startswith(f"coleman_{key}_p5_")
    assert ROWS["t5"]["artefact_name"].endswith("_gha2.json")
    assert ROWS["t12"]["kernel_dim"] == 21 and ROWS["t12"]["grh"] == 1
    assert ROWS["t5"]["kernel_dim"] == 7 and ROWS["t5"]["grh"] == 0

    with tempfile.TemporaryDirectory() as td:
        validator = os.path.join(td, "toy_validator.py")
        with open(validator, "w") as f:
            f.write(TOY_VALIDATOR)
        toy = {"schema": "coleman_d0/v2", "t": 12, "p": 5, "prec": 10,
               "guard_prec": 15, "kernel_dim": 21,
               "membership": "Stage-1 toy fixture",
               "named_gate_row": {"alpha_hol": [1, 0],
                                  "alpha_hol_guard": [1, 0],
                                  "combo_coeffs": [1],
                                  "c0": {"ramified_y1": 1}}}
        # Point a copy of the t12 row at the toy bytes.
        src_dir = os.path.join(td, "artefact", "nested")
        os.makedirs(src_dir)
        src = os.path.join(src_dir, ROWS["t12"]["artefact_name"])
        with open(src, "w") as f:
            json.dump(toy, f)
        saved = ROWS["t12"]["sha256"]
        ROWS["t12"]["sha256"] = sha256_file(src)
        dest_dir = os.path.join(td, "drafts")
        os.makedirs(dest_dir)
        try:
            # Happy path: check-only passes, copies nothing.
            assert process(["t12"], [os.path.join(td, "artefact")],
                           {}, False, dest_dir, validator) == 0
            assert os.listdir(dest_dir) == []
            # Land: canonical copy, sha-identical, idempotent rerun.
            assert process(["t12"], [os.path.join(td, "artefact")],
                           {}, True, dest_dir, validator) == 0
            dest = os.path.join(dest_dir,
                                ROWS["t12"]["canonical_name"])
            assert sha256_file(dest) == ROWS["t12"]["sha256"]
            assert process(["t12"], [dest_dir], {}, True,
                           dest_dir, validator) == 0
            # Sha mismatch: STOP before validator/landing.
            bad_dir = os.path.join(td, "bad")
            os.makedirs(bad_dir)
            with open(os.path.join(
                    bad_dir, ROWS["t12"]["artefact_name"]), "w") as f:
                json.dump(dict(toy, kernel_dim=99), f)
            assert process(["t12"], [bad_dir], {}, True,
                           dest_dir, validator) == 1
            # Ambiguous scoped-name hits with differing sha: stop.
            assert process(["t12"], [os.path.join(td, "artefact"),
                                     bad_dir], {}, False,
                           dest_dir, validator) == 1
            # Missing artefact: clean failure, not a crash.
            assert process(["t5"], [td], {}, False,
                           dest_dir, validator) == 1
            # Differing existing dest: refuse overwrite.
            ROWS["t12"]["sha256"] = saved
            with open(src, "w") as f:
                json.dump(toy, f)
            ROWS["t12"]["sha256"] = sha256_file(src)
            with open(dest, "w") as f:
                f.write("{}")
            assert process(["t12"], [os.path.join(td, "artefact")],
                           {}, True, dest_dir, validator) == 1
            assert open(dest).read() == "{}"
        finally:
            ROWS["t12"]["sha256"] = saved
    print("SELF-TEST PASS toy-only: config triples/shas, scoped "
          "find, sha-verify stop, identity fields, validator "
          "RESULT parsing, binding+label mutations all rejected, "
          "check-only copies nothing, land+reverify+idempotent, "
          "ambiguous/missing/differing-dest refusals")
    print("RESULT swarm94_coleman_land self_test=1 pass=1 "
          "toy=1 downloads=0 landed_real=0")
    return 0


def main(argv=None):
    ap = argparse.ArgumentParser(description=__doc__.splitlines()[0])
    ap.add_argument("--self-test", action="store_true")
    ap.add_argument("--land", action="store_true",
                    help="copy to canonical drafts/ name after "
                         "sha+validator+mutations pass")
    ap.add_argument("--src-dir", action="append", default=[],
                    help="already-downloaded artefact dir (repeat); "
                         "searched recursively for scoped basename")
    ap.add_argument("--t12-src", help="explicit t12 JSON path")
    ap.add_argument("--t5-src", help="explicit t5 JSON path")
    ap.add_argument("--only", choices=["t12", "t5"])
    args = ap.parse_args(argv)
    if args.self_test:
        return self_test()
    keys = [args.only] if args.only else ["t12", "t5"]
    explicit = {"t12": args.t12_src, "t5": args.t5_src}
    src_dirs = args.src_dir or [DRAFTS]
    if not os.path.isfile(VALIDATOR):
        print(f"RESULT swarm94_coleman_land ok=0 "
              f"fail='validator missing: {VALIDATOR}'")
        return 1
    return process(keys, src_dirs, explicit, args.land, DRAFTS,
                   VALIDATOR)


if __name__ == "__main__":
    sys.exit(main())
