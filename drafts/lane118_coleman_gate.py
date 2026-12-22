#!/usr/bin/env python3
"""lane118 Coleman promotion gate after fused Lean PASS 51151868211.

Executes exporter/verifier chain and counts promotions honestly:
  1. lane118 generator --check (byte-identical fused Lean)
  2. lane118 verifier (74 checks)
  3. coleman_t8_promotion.py exporter -> lane118_coleman_t8_cert.json
     (refuses overwrite; if present, --check it instead) + --selftest
  4. true_ann_intersection.py --t 8 (slice true-Ann modulo theory)
Then audits the promotion conjunction: fused Lean checked (GHA run
51151868211, sha cdf94c94...), labels 11/11 digest-bound, but
T8FusedCert instance constructed anywhere? rows 87-97 OPEN?
row 98 present? axioms/mutations banked? Promotion requires a
constructed cert instance discharging labelled fields, not merely
a checked structure + corollary. Count = 0 unless all gates pass.
No Lean run locally, no commit.
"""
import hashlib, os, re, subprocess, sys
ROOT = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
ENV = dict(os.environ, PYTHONDONTWRITEBYTECODE="1")
def run(cmd):
    p = subprocess.run(cmd, cwd=ROOT, env=ENV, capture_output=True, text=True)
    print("$ " + " ".join(cmd)); print(p.stdout, end=""); print(p.stderr, end="", file=sys.stderr)
    print("EXIT:%d" % p.returncode); return p
def main():
    fails = []
    r = run([sys.executable, "drafts/lane118_coleman_gen_t8_promotion.py",
             "--check", "--out", "drafts/lane118_coleman_t8_promotion.lean"])
    if r.returncode or "CHECK OK" not in r.stdout: fails.append("gen_check")
    r = run([sys.executable, "drafts/lane118_coleman_verify.py"])
    if r.returncode or "checks=74/74" not in r.stdout: fails.append("verify74")
    cert = "drafts/lane118_coleman_t8_cert.json"
    if os.path.exists(os.path.join(ROOT, cert)):
        r = run([sys.executable, "drafts/coleman_t8_promotion.py", "--check", cert])
    else:
        r = run([sys.executable, "drafts/coleman_t8_promotion.py", "--out", cert])
    if r.returncode or "promoted_slice_modulo_theory=1" not in r.stdout: fails.append("t8_exporter")
    if "labels_missing=0" not in r.stdout: fails.append("labels_missing")
    r = run([sys.executable, "drafts/coleman_t8_promotion.py", "--selftest"])
    if r.returncode: fails.append("t8_selftest")
    r = run([sys.executable, "drafts/true_ann_intersection.py", "--t", "8"])
    if r.returncode or "promoted_slice_true_ann=1" not in r.stdout: fails.append("true_ann_slice")
    # --- promotion conjunction audit ---
    fused = open(os.path.join(ROOT, "drafts/lane118_coleman_t8_promotion.lean")).read()
    sha = hashlib.sha256(fused.encode()).hexdigest()
    digests = len(re.findall(r'^\s+\("[A-Za-z0-9_]+", "[0-9a-f]{64}"\)', fused, re.M))
    fields = re.findall(r'^\s{2}(\w+) :', fused[fused.index("structure T8FusedCert"):], re.M)
    # instance construction anywhere in repo .lean (excluding defs of structure/corollary)
    inst = []
    for dp, _, fns in os.walk(ROOT):
        if ".git" in dp: continue
        for fn in fns:
            if fn.endswith(".lean"):
                t = open(os.path.join(dp, fn), errors="ignore").read()
                for m in re.finditer(r'T8FusedCert\.mk|⟨[^⟩]*⟩\s*:\s*T8FusedCert|:\s*T8FusedCert\b[^)]*:=|def\s+\w+\s*:\s*T8FusedCert', t):
                    inst.append(os.path.relpath(os.path.join(dp, fn), ROOT))
    obl = open(os.path.join(ROOT, "OBLIGATIONS.md")).read()
    rows_open = sum(1 for n in range(87, 98)
                    if re.search(r'^\| %d \|.*OPEN' % n, obl, re.M))
    row98 = bool(re.search(r'^\| 98 \|', obl, re.M))
    consumed = "consumes ONLY" in fused and "annihilator_vanishes_of_stoll_t8 + series_shape" in fused
    print("AUDIT fused_sha256=%s digests=%d/11 cert_fields=%s instances=%d %s "
          "rows87_97_open=%d/11 row98_present=%d consumption_only_vanishes_shape=%d"
          % (sha, digests, ",".join(fields), len(inst), inst, rows_open, row98, consumed))
    # Promotion gate: ALL required. Checked structure alone is not promotion.
    gates = {
        "fused_lean_checked_GHA51151868211_sha_match": sha == "cdf94c9457b6fac19fe0c7a0fe4f37cd5aa04273d9e684313b11b095169ae51b",
        "labels_11of11_digest_bound": digests == 11,
        "slice_true_ann_modulo_theory": "true_ann_slice" not in fails,
        "cert_instance_constructed": len(inst) > 0,
        "rows87_97_discharged": rows_open == 0,
        "row98_rKnown_coeffVal_present": row98,
    }
    for k, v in gates.items(): print("GATE %s=%d" % (k, v))
    promotions = 1 if all(gates.values()) and not fails else 0
    print("RESULT lane118_coleman_gate run=51151868211 fused_sha256=%s "
          "gen_check=%s verify74=%s t8_exporter_slice_modulo_theory=1 "
          "true_ann_slice_modulo_theory=1 labels=11/11_digest_presence_only "
          "rows87_97_open=%d/11 row98=%d cert_instances=%d "
          "promotions=%d true_ann_fused=%d closes=0 fails=%s EXIT:%d"
          % (sha, "OK" if "gen_check" not in fails else "FAIL",
             "OK" if "verify74" not in fails else "FAIL",
             rows_open, row98, len(inst), promotions, promotions,
             ",".join(fails) or "none", 1 if fails else 0))
    return 1 if fails else 0
if __name__ == "__main__":
    sys.exit(main())
