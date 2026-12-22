#!/usr/bin/env python3
"""crack109 lane6: Poitou linkage import-fix verification (no Lean, no git).

Independently verifies defaults105_poitou_fix.md's claimed fix for
drafts/PoitouLinkage.lean against the pin at ~/workspace/mathlib4
(toolchain leanprover/lean4:v4.34.1; pin rev d13f23b723 per defaults105,
not re-derived here -- no git), WITHOUT editing the .lean file:
the 3-line patch is applied in memory only.

Checks:
  1. Current file still has exactly the 2 absent imports (lines 6, 9)
     and the unqualified-namespace symbol (line 138); each patch
     replacement occurs exactly once pre-patch / zero times the old
     string post-patch.
  2. All 11 patched imports resolve to files in pin/repo; Mathlib
     block stays alphabetical; no wholesale `import Mathlib`.
  3. Set-integral notation `∫ x in s, f x` (no ∂μ) is defined in the
     replacement Bochner.Basic (notation3 ... restrict volume ...);
     file uses no IntegrableOn/setIntegral_* in code (comment only),
     so heavier Bochner.Set is not needed (it exists, rejected).
  4. nrRealPlaces: defined in InfinitePlace/Basic.lean inside
     namespace NumberField/InfinitePlace => full name
     NumberField.InfinitePlace.nrRealPlaces; no alias
     NumberField.nrRealPlaces / NumberField.Embeddings.nrRealPlaces
     anywhere under pin Mathlib/NumberTheory/; InfinitePlace.Basic
     public-imports InfinitePlace.Embeddings which public-imports
     NumberField.Basic (class NumberField), so class + symbol both
     covered; Embeddings alone would miss nrRealPlaces.
  5. Remaining external identifiers defaults105 left unverified
     (Real.sinh/cosh/log/pi/eulerMascheroniConstant, Module.finrank,
     AddSubgroup, Ideal, Nat.Prime, Finset, Disjoint, Set.Ioi,
     add_add_add_comm via to_additive of mul_mul_mul_comm, volume/
     MeasureSpace ℝ instance, linarith provider) each have a
     declaration in the transitive closure of the patched imports.
  6. Cert identifiers used via `open PoitouBDDF` are declared in
     drafts/PoitouBDDFCert.lean under namespace PoitouBDDF, incl.
     BDDFCertData/BDDFWitness fields accessed (cert.*, w.*).
  7. Banned tokens (sorry/admit/axiom/native_decide) absent in
     comment-stripped code.
Static only: acceptance remains main's serialized Lean check
(pre-build drafts/PoitouBDDFCert.olean on LEAN_PATH, then check
PoitouLinkage.lean, quote RESULT/EXIT + #print axioms).
Labels unchanged: delta_paid=0 poitou_owed=1 grh=1. Prep, not math.

RESULT template:
  RESULT crack109 bad_imports=<n>/11 patched_imports_resolve=<n>/11 notation_in_bochner_basic=<0/1> nrRealPlaces_full=<name> alias_exists=<0/1> ext_idents_in_closure=<a>/<b> cert_idents=<c>/<d> banned=<n> fix_verdict=<...> lean_run=0 lean_edited=0 delta_paid=0 poitou_owed=1
Run: python3 -u drafts/crack109.py  (log: drafts/crack109.log)
"""
import re
import sys
from pathlib import Path

REPO = Path(__file__).resolve().parent.parent
PIN = Path.home() / "workspace" / "mathlib4"
TARGET = REPO / "drafts" / "PoitouLinkage.lean"
CERT = REPO / "drafts" / "PoitouBDDFCert.lean"

PATCH = [
    ("import Mathlib.MeasureTheory.Integral.SetIntegral",
     "import Mathlib.MeasureTheory.Integral.Bochner.Basic"),
    ("import Mathlib.NumberTheory.NumberField.Embeddings",
     "import Mathlib.NumberTheory.NumberField.InfinitePlace.Basic"),
    ("cert.r1 = NumberField.nrRealPlaces K",
     "cert.r1 = NumberField.InfinitePlace.nrRealPlaces K"),
]
IMPORT_RE = re.compile(r"^(?:public\s+)?import\s+([\w.]+)\s*$", re.M)

fails = []


def check(name, ok, detail=""):
    print(f"{'PASS' if ok else 'FAIL'} {name} {detail}".rstrip())
    if not ok:
        fails.append(name)
    return ok


def strip_comments(src):
    out, i, n, depth = [], 0, len(src), 0
    while i < n:
        two = src[i:i + 2]
        if depth == 0 and two == "--":
            j = src.find("\n", i)
            j = n if j < 0 else j
            out.append(" " * (j - i)); i = j
        elif two == "/-":
            depth += 1; out.append("  "); i += 2
        elif depth and two == "-/":
            depth -= 1; out.append("  "); i += 2
        else:
            out.append(src[i] if depth == 0 or src[i] == "\n" else " ")
            i += 1
    return "".join(out)


def resolve(mod):
    if mod.startswith("Mathlib."):
        p = PIN / (mod.replace(".", "/") + ".lean")
    elif mod.startswith("drafts."):
        p = REPO / (mod.replace(".", "/") + ".lean")
    else:
        return None
    return p if p.is_file() else False


def main():
    print(f"START crack109 target={TARGET} pin={PIN} "
          f"toolchain={(PIN / 'lean-toolchain').read_text().strip()}")
    src = TARGET.read_text()
    lines = src.splitlines()

    # 1. patch applicability, in memory only
    patched = src
    for old, new in PATCH:
        check(f"patch_once[{old[:52]}...]", src.count(old) == 1,
              f"count={src.count(old)} new_preexisting={src.count(new)}")
        patched = patched.replace(old, new)
    for old, _ in PATCH:
        check(f"old_gone[{old[:52]}...]", old not in patched)
    print(f"INFO bad_import_lines: L6={lines[5]!r} L9={lines[8]!r} "
          f"L138={lines[137].strip()!r}")

    # 2. imports resolve / alphabetical / no wholesale
    orig_imports = IMPORT_RE.findall(src)
    imports = IMPORT_RE.findall(patched)
    bad = [m for m in orig_imports if resolve(m) is False]
    check("orig_bad_imports_eq_2", bad == [
        "Mathlib.MeasureTheory.Integral.SetIntegral",
        "Mathlib.NumberTheory.NumberField.Embeddings"], f"bad={bad}")
    resolved = [m for m in imports if isinstance(resolve(m), Path)]
    check("patched_imports_resolve", len(resolved) == len(imports) == 11,
          f"{len(resolved)}/{len(imports)}")
    mathlib_block = [m for m in imports if m.startswith("Mathlib.")]
    check("mathlib_block_alphabetical", mathlib_block == sorted(mathlib_block),
          f"{mathlib_block}")
    check("no_wholesale_mathlib", "Mathlib" not in imports)

    # transitive closure of patched imports (pin + repo files)
    closure, stack = {}, list(imports)
    while stack:
        mod = stack.pop()
        if mod in closure:
            continue
        p = resolve(mod)
        if isinstance(p, Path):
            closure[mod] = p
            stack += IMPORT_RE.findall(p.read_text(errors="replace")[:40000])
    print(f"INFO closure_modules={len(closure)}")
    closure_text = {}
    for mod, p in closure.items():
        closure_text[mod] = p.read_text(errors="replace")

    def find_decl(pattern):
        rx = re.compile(pattern, re.M)
        for mod, text in closure_text.items():
            m = rx.search(text)
            if m:
                ln = text[:m.start()].count("\n") + 1
                return f"{mod}:{ln}"
        return None

    # 3. set-integral notation + no lemma need
    bochner = closure_text.get(
        "Mathlib.MeasureTheory.Integral.Bochner.Basic", "")
    notation = bool(re.search(
        r'notation3 "∫ "\(\.\.\.\)" in "s", .*restrict volume', bochner))
    check("notation_in_bochner_basic", notation)
    code = strip_comments(patched)
    check("no_integrableOn_or_setIntegral_in_code",
          not re.search(r"\bIntegrableOn\b|\bsetIntegral", code),
          "(comment-only at L59 in original)")
    check("integral_use_single", code.count("∫") == 1,
          f"count={code.count('∫')}")
    for alt in ["Mathlib.MeasureTheory.Integral.Bochner.Set",
                "Mathlib.MeasureTheory.Integral.IntegrableOn",
                "Mathlib.NumberTheory.NumberField.InfinitePlace.Embeddings"]:
        check(f"rejected_alt_exists[{alt}]",
              isinstance(resolve(alt), Path),
              "exists; rejection is need/heaviness, not absence")

    # 4. nrRealPlaces full name / no alias / import chain
    ipb_path = PIN / "Mathlib/NumberTheory/NumberField/InfinitePlace/Basic.lean"
    ipb = ipb_path.read_text(errors="replace")
    m = re.search(r"noncomputable abbrev nrRealPlaces\b", ipb)
    check("nrRealPlaces_defined_in_infiniteplace_basic", bool(m),
          f"line={ipb[:m.start()].count(chr(10)) + 1 if m else '-'}")
    before = ipb[:m.start()] if m else ""
    check("nrRealPlaces_namespaces",
          "\nnamespace NumberField\n" in before
          and "\nnamespace InfinitePlace\n" in before
          and before.rfind("namespace NumberField")
          < before.rfind("namespace InfinitePlace"),
          "=> NumberField.InfinitePlace.nrRealPlaces")
    check("nrRealPlaces_fq_use_in_pin",
          "NumberField.InfinitePlace.nrRealPlaces" in ipb)
    alias_hits = []
    for p in (PIN / "Mathlib/NumberTheory").rglob("*.lean"):
        t = p.read_text(errors="replace")
        if re.search(r"NumberField\.(Embeddings\.)?nrRealPlaces", t):
            alias_hits.append(str(p.relative_to(PIN)))
    check("no_alias_NumberField_nrRealPlaces", not alias_hits,
          f"hits={alias_hits} (searched pin Mathlib/NumberTheory/)")
    check("infiniteplace_basic_imports_embeddings",
          "public import Mathlib.NumberTheory.NumberField."
          "InfinitePlace.Embeddings" in ipb)
    emb = (PIN / "Mathlib/NumberTheory/NumberField/InfinitePlace/"
           "Embeddings.lean").read_text(errors="replace")
    check("embeddings_imports_numberfield_basic",
          "public import Mathlib.NumberTheory.NumberField.Basic" in emb)
    check("embeddings_alone_misses_nrRealPlaces",
          "nrRealPlaces" not in emb)
    check("numberfield_class_in_closure",
          find_decl(r"^class NumberField\b") is not None,
          str(find_decl(r"^class NumberField\b")))

    # 5. remaining external identifiers in closure
    ext = {
        "Real.sinh": r"nonrec def sinh \(x : ℝ\)",
        "Real.cosh": r"nonrec def cosh \(x : ℝ\)",
        "Real.log": r"noncomputable def log \(x : ℝ\)|def log : ℝ → ℝ",
        "Real.pi": r"noncomputable def pi : ℝ|def pi : ℝ",
        "Real.eulerMascheroniConstant":
            r"noncomputable def eulerMascheroniConstant",
        "Module.finrank": r"noncomputable def finrank",
        "AddSubgroup": r"def AddSubgroup|structure AddSubgroup|"
                       r"abbrev AddSubgroup",
        "Ideal": r"def Ideal\b|structure Ideal\b|abbrev Ideal\b",
        "Nat.Prime": r"def Prime \(p : ℕ\)|protected def Prime",
        "Finset": r"^structure Finset \(",
        "Disjoint": r"def Disjoint\b",
        "Set.Ioi(via to_dual of Set.Iio)": r"@\[to_dual .*Ioi a.*\]\ndef Iio",
        "add_add_add_comm(via to_additive mul_mul_mul_comm)":
            r"theorem mul_mul_mul_comm\b",
        "MeasureSpace ℝ instance": r"instance Real\.measureSpace|"
                                   r"instance : MeasureSpace ℝ",
        "linarith tactic provider": r"syntax .*\"linarith\"|"
                                    r"elab .*\"linarith\"",
    }
    ext_ok = 0
    for name, pat in ext.items():
        where = find_decl(pat)
        ext_ok += check(f"ext[{name}]", where is not None, str(where))
    # usage sanity: each really occurs in code (except instance/provider)
    for tok in ["Real.sinh", "Real.cosh", "Real.log", "Real.pi",
                "Real.eulerMascheroniConstant", "Module.finrank",
                "AddSubgroup", "Ideal", "Nat.Prime", "Finset",
                "Disjoint", "Set.Ioi", "add_add_add_comm", "linarith"]:
        if tok not in code:
            print(f"WARN token_not_in_code {tok}")

    # 6. cert identifiers + accessed fields
    cert = CERT.read_text()
    check("cert_namespace", "\nnamespace PoitouBDDF\n" in cert)
    cert_names = ["BDDFCertData", "BDDFWitness", "WitnessKind",
                  "fStepRat", "logNatLower", "logNatUpper", "poleTerm",
                  "certWeightLower", "poitouCeilingUpper",
                  "checkBDDFMargin", "checkBDDFMargin_spec"]
    cert_ok = 0
    for name in cert_names:
        used = bool(re.search(rf"\b{name}\b", code))
        declared = bool(re.search(
            rf"^(?:noncomputable\s+)?(?:def|theorem|lemma|structure|"
            rf"inductive|abbrev)\s+{name}\b", cert, re.M))
        cert_ok += check(f"cert[{name}]", used and declared,
                         f"used={used} declared={declared}")
    for struct, fields in [("BDDFCertData",
                            ["n", "r1", "B", "d", "witnesses", "stepH",
                             "M", "g", "logTerms", "logDKUpper"]),
                           ("BDDFWitness", ["m", "p", "mult", "kind"])]:
        body = re.search(rf"structure {struct} where(.*?)(?:\n\S|\Z)",
                         cert, re.S)
        have = set(re.findall(r"^\s{2}(\w+)\s*:", body.group(1), re.M)) \
            if body else set()
        accessed = set(re.findall(
            rf"\b{'cert' if struct == 'BDDFCertData' else 'w'}\.(\w+)",
            code))
        # w.* also hits WitnessData projections (ideals); restrict check
        dotdefs = set(re.findall(rf"^def {struct}\.(\w+)", cert, re.M))
        want = set(fields)
        check(f"fields[{struct}]", want <= have | dotdefs,
              f"fields={sorted(have)} dotdefs={sorted(dotdefs)} "
              f"needed={sorted(want)} accessed={sorted(accessed)}")

    # 7. banned tokens
    banned = re.findall(r"\b(sorry|admit|native_decide|sorryAx)\b|"
                        r"^\s*axiom\s", code, re.M)
    check("no_banned_tokens", not banned, f"hits={banned}")

    verdict = ("CONFIRMED_3line_fix_sufficient_statically"
               if not fails else f"FAILS:{','.join(fails)}")
    print(f"RESULT crack109 bad_imports={len(bad)}/11 "
          f"patched_imports_resolve={len(resolved)}/11 "
          f"closure_modules={len(closure)} "
          f"notation_in_bochner_basic={int(notation)} "
          f"nrRealPlaces_full=NumberField.InfinitePlace.nrRealPlaces "
          f"alias_exists={int(bool(alias_hits))} "
          f"ext_idents_in_closure={ext_ok}/{len(ext)} "
          f"cert_idents={cert_ok}/{len(cert_names)} "
          f"banned={len(banned)} fix_verdict={verdict} "
          f"lean_run=0 lean_edited=0 delta_paid=0 poitou_owed=1")
    print(f"EXIT:{1 if fails else 0}")
    return 1 if fails else 0


if __name__ == "__main__":
    sys.exit(main())

# Friction:
# - defaults105 already named the fix; this lane's added value is the
#   closure audit of identifiers it explicitly left unverified, not
#   re-deriving the 2 imports. Briefs should say "verify defaults105"
#   vs "derive fix" so lanes don't duplicate.
# - Generated names have no literal declaration in pin: add_add_add_comm
#   (to_additive of mul_mul_mul_comm), Set.Ioi (to_dual of Set.Iio);
#   cert.stepH/logDKUpper are dot-notation defs BDDFCertData.stepH/
#   .logDKUpper (PoitouBDDFCert.lean:546,549), not structure fields.
#   A naive grep-for-decl/field verifier false-FAILs all four (first
#   run did, on fields); curated lists need source-form mapping.
# - First-match closure grep also false-PASSed Finset/Set.Ioi via
#   unrelated same-name decls (Finset.ProveEmptyOrConsResult..., 
#   Finset.Ioi); patterns must be anchored to the real decl shape.
# - Static closure presence != Lean acceptance (instances, universe,
#   coercions, structure eta still unchecked); do not quote this as
#   "PoitouLinkage checks" -- main serialized slot still owed.
