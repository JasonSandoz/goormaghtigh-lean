#!/usr/bin/env python3
"""lane129_2: generate + mirror-verify UNCHECKED fallback & apply patches.
No Lean run. Mirror = git apply on copies in /tmp + structural counts."""
import difflib, pathlib, re, shutil, subprocess, sys
ROOT = pathlib.Path(__file__).resolve().parent.parent
ASM = ROOT / "drafts/lane123_7_assembly.lean"
BRIDGE = ROOT / "h2_spectral_bridge_full.lean"
OUT = ROOT / "drafts"
asm = ASM.read_text(); bridge = BRIDGE.read_text()
fails = []
def chk(name, cond):
    print(("PASS " if cond else "FAIL ") + name)
    if not cond: fails.append(name)

# ---------- fallback: avoid simp-unfold of 323-list ----------
old_simp = ("  simp only [smallBases, List.mem_cons, List.not_mem_nil,\n"
            "    or_false] at hmem\n")
new_simp = ("  -- lane129_2 fallback (UNCHECKED): no simp-unfold of the\n"
            "  -- 323-entry list (51195960781 simp maxRecDepth + looping\n"
            "  -- smallBases.eq_1). Delta-unfold once, then rewrite one\n"
            "  -- List.mem_cons layer at a time; rcases shape unchanged.\n"
            "  unfold smallBases at hmem\n"
            "  repeat rw [List.mem_cons] at hmem\n"
            "  rw [List.not_mem_nil, or_false] at hmem\n")
chk("fallback_anchor_unique", asm.count(old_simp) == 1)
asm_fb = asm.replace(old_simp, new_simp)
chk("fallback_no_simp_smallBases", "simp only [smallBases" not in asm_fb)
chk("fallback_keeps_maxRecDepth", "set_option maxRecDepth 10000 in" in asm_fb)
fb_patch = "".join(difflib.unified_diff(
    asm.splitlines(keepends=True), asm_fb.splitlines(keepends=True),
    "a/drafts/lane123_7_assembly.lean", "b/drafts/lane123_7_assembly.lean"))
(OUT / "lane129_2_assembly_simpavoid.patch").write_text(
    "# UNCHECKED speed variant (no Lean run by lane129_2). NOT first choice:\n"
    "# 51197619657 elaborated the simp proof clean (std axioms, sorryAx=0,\n"
    "# 567s); only use if 9.5min elaboration is unacceptable.\n" + fb_patch)

# ---------- fallback (primary): doc-comment/set_option parse fix ----------
# 51197619657 sole error :81:55 unexpected 'set_option' after doc comment;
# theorem still elaborated, all axioms std, sorryAx=0. Move set_option
# above the doc comment; proof body byte-identical.
old_doc = ("/-- `BridgeInputs.closed_small_assembly`, discharged\n"
           "unconditionally modulo the imported pieces checking. -/\n"
           "set_option maxRecDepth 10000 in\n")
new_doc = ("set_option maxRecDepth 10000 in\n"
           "/-- `BridgeInputs.closed_small_assembly`, discharged\n"
           "unconditionally modulo the imported pieces checking. -/\n")
chk("parsefix_anchor_unique", asm.count(old_doc) == 1)
asm_pf = asm.replace(old_doc, new_doc)
pf_patch = "".join(difflib.unified_diff(
    asm.splitlines(keepends=True), asm_pf.splitlines(keepends=True),
    "a/drafts/lane123_7_assembly.lean", "b/drafts/lane123_7_assembly.lean"))
(OUT / "lane129_2_assembly_fallback.patch").write_text(
    "# UNCHECKED as a file, but proof body byte-identical to 51197619657\n"
    "# @b456dad which elaborated EXIT:1 sole parse error :81:55, axioms std,\n"
    "# sorryAx=0 (567s). Apply + redispatch same shape; expect EXIT:0.\n"
    + pf_patch)

# ---------- apply: BridgeInputs 6 -> 5 (only after target EXIT:0) ----------
# assembly body: smallBases def .. end of closed_small_assembly_of_rawSol
start = asm.index("/-- The 323 even bases")
end = asm.index("/-- The five `BridgeInputs` fields")
body = asm[start:end].rstrip() + "\n\n"
# fix doc/set_option parse bug (51197619657 :81:55) in inlined body too
body = body.replace(
    "/-- `BridgeInputs.closed_small_assembly`, discharged\n"
    "unconditionally modulo the imported pieces checking. -/\n"
    "set_option maxRecDepth 10000 in\n",
    "set_option maxRecDepth 10000 in\n"
    "/-- `BridgeInputs.closed_small_assembly`, discharged\n"
    "unconditionally modulo the imported pieces checking. -/\n")
chk("body_branches_323", body.count("rw [h] at hsum") == 323)
chk("body_no_BridgeInputs5", "BridgeInputs5" not in body)
b = bridge
anchor_imp = "import h2_y_mod4_eq2_kill\n"
chk("bridge_import_anchor_unique", b.count(anchor_imp) == 1)
b = b.replace(anchor_imp, anchor_imp +
    "import h2_frontier_62_to_2000_rq\n"
    "import h2_closed_small_52\n"
    "import h2_trackB_closed\n")
field = """  /-- Small base, assembly half: `y ≤ 2000` forces a pronic
  survivor at `t % 2520 = 1`. Conclusion is NOT `False`.
  Discharge: `h2_closed_small_assembly.lean` (absent; coverage
  970/970 script-verified only) — delete field and supply the
  theorem at the use site once it checks. -/
  closed_small_assembly : ∀ s : RawSol, s.y ≤ 2000 →
    s.t % 2520 = 1 ∧ s.y ∈ pronic19
"""
chk("bridge_field_anchor_unique", b.count(field) == 1)
b = b.replace(field, "")
anchor5 = "/-! ## 5. Full dispatch\n"
chk("bridge_sec5_anchor_unique", b.count(anchor5) == 1)
b = b.replace(anchor5,
    "/-! ## 4b. closed_small_assembly discharged (lane123_7,\n"
    "inlined verbatim; formerly a BridgeInputs field). -/\n\n"
    + body + anchor5)
use = "obtain ⟨hmod, hpronic⟩ := H.closed_small_assembly s hsmall"
chk("bridge_use_anchor_unique", b.count(use) == 1)
b = b.replace(use,
    "obtain ⟨hmod, hpronic⟩ := closed_small_assembly_of_rawSol s hsmall")
apply_patch = "".join(difflib.unified_diff(
    bridge.splitlines(keepends=True), b.splitlines(keepends=True),
    "a/h2_spectral_bridge_full.lean", "b/h2_spectral_bridge_full.lean"))
(OUT / "lane129_2_assembly_apply.patch").write_text(
    "# UNCHECKED apply patch (no Lean run by lane129_2). Coordinator applies\n"
    "# ONLY after drafts/lane123_7_assembly.lean target EXIT:0, sorryAx=0,\n"
    "# std axioms (GHA 51197619657 @b456dad or fallback redispatch).\n"
    "# Effect: BridgeInputs 6->5, theorem inlined before sec.5 dispatch.\n"
    + apply_patch)

# ---------- mirror-verify both patches on /tmp copies ----------
tmp = pathlib.Path("/tmp/lane129_2_mirror")
shutil.rmtree(tmp, ignore_errors=True)
(tmp / "drafts").mkdir(parents=True)
shutil.copy(ASM, tmp / "drafts/lane123_7_assembly.lean")
shutil.copy(BRIDGE, tmp / "h2_spectral_bridge_full.lean")
for p in ["lane129_2_assembly_simpavoid.patch",
          "lane129_2_assembly_apply.patch"]:
    # strip leading #-comment header lines before git apply
    lines = (OUT / p).read_text().splitlines(keepends=True)
    body_lines = lines[next(i for i, l in enumerate(lines)
                           if l.startswith("--- a/")):]
    pf = tmp / p; pf.write_text("".join(body_lines))
    r = subprocess.run(["git", "apply", "--check", str(pf)],
                       cwd=tmp, capture_output=True, text=True)
    chk(f"mirror_check_{p}", r.returncode == 0)
    r = subprocess.run(["git", "apply", str(pf)],
                       cwd=tmp, capture_output=True, text=True)
    chk(f"mirror_apply_{p}", r.returncode == 0)

m_asm = (tmp / "drafts/lane123_7_assembly.lean").read_text()
m_br = (tmp / "h2_spectral_bridge_full.lean").read_text()
chk("mirror_asm_no_simp_unfold", "simp only [smallBases" not in m_asm
    and "repeat rw [List.mem_cons] at hmem" in m_asm)
chk("mirror_asm_branches_323", m_asm.count("rw [h] at hsum") == 323)
rc = re.search(r"rcases hmem with((?: h \|)+ h)\n", m_asm)
chk("mirror_asm_rcases_323", bool(rc) and rc.group(1).count("h") == 323)
lst = re.search(r"def smallBases : List ℕ :=\n  \[(.*?)\n  \]", m_asm, re.S)
chk("mirror_asm_list_323", bool(lst)
    and len(re.findall(r"\d+", lst.group(1))) == 323)
struct = re.search(r"structure BridgeInputs where\n(.*?)\n/-!", m_br, re.S)
fields = re.findall(r"^  (\w+) :", struct.group(1), re.M) if struct else []
print("mirror BridgeInputs fields:", fields)
chk("mirror_bridge_fields_5", fields == ["hg", "pronic_large_t",
    "closed_small_t", "curve_A", "curve_B"])
chk("mirror_bridge_no_field_use", "H.closed_small_assembly" not in m_br)
chk("mirror_bridge_no_parse_bug",
    "-/\nset_option maxRecDepth" not in m_br)
chk("mirror_bridge_theorem_present",
    "theorem closed_small_assembly_of_rawSol" in m_br
    and m_br.count("rw [h] at hsum") == 323)
chk("mirror_bridge_imports", all(f"import {m}\n" in m_br for m in
    ["h2_frontier_62_to_2000_rq", "h2_closed_small_52", "h2_trackB_closed"]))
# no import cycle: new deps must not import the bridge
for m in ["h2_frontier_62_to_2000_rq", "h2_closed_small_52",
          "h2_trackB_closed"]:
    chk(f"no_cycle_{m}", "h2_spectral_bridge_full"
        not in (ROOT / f"{m}.lean").read_text())
# placement: deps of theorem defined before it, theorem before no_rawSol
chk("mirror_order", m_br.index("theorem closed_mod4_of_rawSol")
    < m_br.index("theorem closed_small_assembly_of_rawSol")
    < m_br.index("theorem no_rawSol "))
chk("mirror_parsefix_order", asm_pf.index("set_option maxRecDepth 10000 in")
    < asm_pf.index("/-- `BridgeInputs.closed_small_assembly`")
    < asm_pf.index("theorem closed_small_assembly_of_rawSol"))
chk("mirror_parsefix_body_identical",
    asm_pf.replace(new_doc, old_doc) == asm)
print("RESULT lane129_2_mirror fails=%d" % len(fails), fails)
print("EXIT:%d" % (1 if fails else 0))
sys.exit(1 if fails else 0)
