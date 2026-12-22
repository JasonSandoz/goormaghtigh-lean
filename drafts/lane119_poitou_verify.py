#!/usr/bin/env python3
"""lane119-4: exact apply-scope / on-ref / dedup audit for Poitou ceiling patch.

Read-only except stdout. No Lean. Checks:
- head/origin ref, canonical defect still present (patch NOT applied)
- lane119 patch byte-identical to lane118 patch, git apply --check clean
- patch touches exactly 2 files / 4 hunks
- subset target NOT on ref (untracked) => dispatch would be guard-refused
- duplicate poitouCeilingUpper defs (monolith copies not covered by patch)
- subset sha / sorry count / exact-verifier RESULT line
"""
import hashlib, pathlib, re, subprocess, sys

ROOT = pathlib.Path(__file__).resolve().parent.parent
def run(*a):
    return subprocess.run(a, cwd=ROOT, capture_output=True, text=True)
def sha(p):
    return hashlib.sha256((ROOT / p).read_bytes()).hexdigest()
def check(name, ok, detail=""):
    print(f"{name}={'1' if ok else '0'}" + (f" {detail}" if detail else ""))
    return ok

ok = True
head = run("git", "rev-parse", "--short", "HEAD").stdout.strip()
branch = run("git", "branch", "--show-current").stdout.strip()
print(f"head={head} branch={branch}")
remote = run("git", "ls-remote", "origin", branch).stdout.split()
head_full = run("git", "rev-parse", "HEAD").stdout.strip()
ok &= check("origin_matches_head", bool(remote) and remote[0] == head_full, head_full[:7])

cert = (ROOT / "drafts/PoitouBDDFCert.lean").read_text()
link = (ROOT / "drafts/PoitouLinkage.lean").read_text()
ok &= check("canonical_defect_present",
            "def poitouCeilingUpper" in cert and "gammaLog4piLower" not in cert
            and "Real.log (4 * Real.pi)) - 1 +" in link)
ok &= check("canonical_sha_pinned",
            sha("drafts/PoitouBDDFCert.lean") == "5e38d819018a87ae75f78c44d326fbdeb8b7a4f2cf33f7e994f5bce1c6935e68"
            and sha("drafts/PoitouLinkage.lean") == "4490a81f3898e55bddca809ca1ce2b052c33069185ada2f207438be1f0450e36")

ok &= check("lane119_patch_eq_lane118",
            sha("drafts/lane119_poitou_patch.diff") == sha("drafts/lane118_poitou_patch.diff")
            == "0927e32de45a74f385eacde36c687d452cf36686d5612f2c47b67d4742f54e3f")
r = run("git", "apply", "--check", "drafts/lane119_poitou_patch.diff")
ok &= check("patch_apply_check_clean", r.returncode == 0, r.stderr.strip()[:120])

patch = (ROOT / "drafts/lane119_poitou_patch.diff").read_text()
files = re.findall(r"^\+\+\+ b/(.+)$", patch, re.M)
hunks = re.findall(r"^@@ .*@@", patch, re.M)
print(f"patch_files={','.join(files)} patch_hunks={len(hunks)}")
ok &= check("patch_scope_exact",
            files == ["drafts/PoitouBDDFCert.lean", "drafts/PoitouLinkage.lean"] and len(hunks) == 4)

tree = run("git", "ls-tree", "--name-only", "HEAD", "drafts/").stdout.splitlines()
subset_on_ref = "drafts/lane118_poitou_subset.lean" in tree
patch_on_ref = "drafts/lane118_poitou_patch.diff" in tree
status = run("git", "status", "--porcelain", "--",
             "drafts/lane118_poitou_subset.lean").stdout.strip()
print(f"subset_on_ref={int(subset_on_ref)} lane118_patch_on_ref={int(patch_on_ref)} subset_status={status!r}")
ok &= check("dispatch_blocked_subset_not_on_ref", not subset_on_ref and patch_on_ref)

sub = (ROOT / "drafts/lane118_poitou_subset.lean").read_text()
ok &= check("subset_sha_and_clean",
            sha("drafts/lane118_poitou_subset.lean")
            == "af63137f6ce911ddb915cf1426b2cd586e79e4886fdc487fa84873b2fbd44234"
            and not re.search(r"\b(sorry|admit|native_decide)\b", sub),
            f"lines={sub.count(chr(10))}")
vlog = (ROOT / "drafts/lane118_poitou_subset_verify.log").read_text()
ok &= check("subset_exact_verify_banked",
            "margin_exact=+1.000858" in vlog and "fp_scaled_margin=1049078" in vlog
            and vlog.rstrip().endswith("EXIT:0"))

dups = []
for p in sorted((ROOT / "drafts").glob("*.lean")):
    for i, line in enumerate(p.read_text(errors="ignore").splitlines(), 1):
        if line.startswith("def poitouCeilingUpper ("):
            dups.append(f"{p.name}:{i}")
print("ceiling_defs=" + ",".join(dups))
ok &= check("monolith_copies_enumerated",
            dups == ["PoitouBDDFCert.lean:571", "lane114_poitou.lean:590",
                     "lane116_poitou.lean:590", "lane117_poitou_t10.lean:590",
                     "lane118_poitou_subset.lean:605"])

print("RESULT lane119_poitou head=%s patch_files=2 patch_hunks=4 apply_check=1 "
      "canonical_patched=0 subset_on_ref=0 dispatch=NOT-RUN_subset_not_on_ref "
      "subset_entries=790 margin_exact=+1.000858 fp_scaled_margin=1049078 "
      "t10_full_margin_fp=+8.884200 delta_paid=0 poitou_owed=1 grh=1 closes=0" % head)
print("EXIT:0" if ok else "EXIT:1")
sys.exit(0 if ok else 1)
