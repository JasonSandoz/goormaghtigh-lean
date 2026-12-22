#!/usr/bin/env python3
"""lane118 verifier for the emitted Coleman t8 promotion copy.

Adapted by copy from lane116_coleman_verify.py: same 74 checks,
FUSED retargeted to drafts/lane118_coleman_t8_promotion.lean
(byte-identical to lane117/lane116 fused, checked separately by cmp);
generator module remains drafts/lane116_coleman.py.

Python only, no Lean. Independent checks vs lane115's verifier:
cond2 blocks extracted by next-top-level-declaration boundary
(not the generator's blank-line split, so truncation cannot
agree with itself), label/decision digests recomputed from the
generator module, alpha0 row-head binding, hfact calc shape,
corollary non-consumption of gate/label/tail fields asserted
as documented fact. Ceiling: shape/binding audit only; fused
Lean UNCHECKED, promotions=0, true_ann=0.
"""
import ast
import hashlib
import importlib.util
import pathlib
import re
import sys

ROOT = pathlib.Path(__file__).resolve().parent.parent
FUSED = ROOT / "drafts/lane118_coleman_t8_promotion.lean"
FINITE = ROOT / "drafts/h2_coleman_t8_finite.lean"
BRIDGE = ROOT / "drafts/h2_stoll_cond2_bridge.lean"
GEN = ROOT / "drafts/lane116_coleman.py"

checks = []


def check(name, cond):
    checks.append((name, bool(cond)))
    return cond


def block_next_decl(text, kind, name):
    """Block from decl start to next top-level decl/namespace/end."""
    m = re.search(r"(?m)^%s %s\b" % (kind, re.escape(name)), text)
    if not m:
        return None
    rest = text[m.start():]
    nxt = re.search(
        r"(?m)^(def|theorem|structure|namespace|end|/-!|/--)",
        rest[1:])
    end = nxt.start() + 1 if nxt else len(rest)
    return rest[:end].rstrip()


def main():
    fused = FUSED.read_text()
    finite = FINITE.read_text()
    bridge = BRIDGE.read_text()

    body = finite.split("namespace GoormaghtighH2T8Promotion\n", 1)[1]
    body = body.rsplit("\nend GoormaghtighH2T8Promotion", 1)[0]
    check("finite_body_byte_identical", body in fused)

    for kind, name in [("def", n) for n in
                       ("xorVec", "combo", "allCoeffs", "zero17",
                        "sigmaCols8", "sigmaD0_8", "qSet8")] + \
                      [("theorem", n) for n in
                       ("cond2_t8", "cond2_t8_excluded")]:
        b = block_next_decl(bridge, kind, name)
        check("cond2_copy_indep_%s" % name,
              b is not None and b in fused)
        check("cond2_unique_%s" % name,
              len(re.findall(r"(?m)^%s %s\b" % (kind, name),
                             bridge)) == 1)

    for bad in ("native_decide", "sorry", "admit", "axiom", "macro",
                "syntax", "elab", "attribute", "#print", "#check",
                "#eval", "ColemanLogCertA3", "genCount",
                "49707", "11880", ":= True", "trivial"):
        check("absent_%s" % bad, bad not in fused)
    imports = [ln.strip() for ln in fused.splitlines()
               if re.match(r"\s*import\b", ln)]
    check("imports_exactly_two_tactic",
          imports == ["import Mathlib.Tactic.Ring",
                      "import Mathlib.Tactic.Linarith"])

    # Label/decision digests recomputed from the generator module.
    spec = importlib.util.spec_from_file_location("lane116", GEN)
    mod = importlib.util.module_from_spec(spec)
    spec.loader.exec_module(mod)
    n_digest = 0
    for group in (mod.MAIN_LABELS, mod.MAIN_DECISIONS):
        for key, text in group.items():
            d = hashlib.sha256(text.encode("utf-8")).hexdigest()
            check("digest_%s" % key,
                  '("%s", "%s")' % (key, d) in fused)
            n_digest += 1
    check("digests_11", n_digest == 11)
    check("labels_6_decisions_5",
          len(mod.MAIN_LABELS) == 6 and len(mod.MAIN_DECISIONS) == 5
          and all(isinstance(v, str) and v.strip()
                  for v in list(mod.MAIN_LABELS.values())
                  + list(mod.MAIN_DECISIONS.values())))

    # lane116 fixes present; lane115 defects absent as tactics.
    check("alpha0_bound_present", "alpha0_unit_bound" in fused
          and fused.count("alphaFull8.head? = some 1") == 3)
    check("hfact_calc", "_ = 0 := hshape.symm" in fused)
    check("hfact_old_rw_absent",
          not re.search(r"(?m)^\s*rw \[← hshape\]\s*$", fused))
    check("consumption_honesty",
          "consumes ONLY annihilator_vanishes_of_stoll_t8"
          in fused)
    check("rknown_bound", "rKnown8 = 1 /\\" in fused)

    # Corollary non-consumption: documented, asserted so a future
    # edit that starts consuming gate/labels updates the docs.
    cor = fused.split("theorem no_slice_point8_of_fused", 1)[1]
    for field in ("cert.p0_gate_t8", "cert.tail_beats", "cert.l1",
                  "cert.l3", "cert.s1a", "cert.s1b", "cert.s1c",
                  "cert.shape_theory", "cond2_t8"):
        check("corollary_not_consuming_%s" % field,
              field not in cor)
    check("corollary_consumes_vanishes_shape",
          "cert.series_shape" in cor
          and "cert.annihilator_vanishes_of_stoll_t8" in cor)

    # Mutation controls (arithmetic mirrors of the Lean statements).
    mod3 = 3 ** 10
    check("dot_shadow", (40554 + 19980 * 44465) % mod3 == 0)
    for bad in (19981, 49707, 11880):
        check("mutation_shadow_%d" % bad,
              (40554 + bad * 44465) % mod3 != 0)
    check("mutation_pivot", 44466 % 3 == 0)
    # alpha0 head 1->3: bound theorem head? = some 1 fails, and
    # ortho dot shifts by 2*40554 mod 3^10 != 0; the literal
    # alpha0_unit (not 3|1) alone would NOT fail -- lane115 defect.
    check("mutation_alpha0_head_dot",
          (3 * 40554 + 19980 * 44465) % mod3 == 22059)
    check("mutation_alpha0_literal_unbound", 1 % 3 != 0)
    check("gateE_mutation_range_nonempty", 1 < 2 <= 3)
    # series_shape+vanishes bracket: c1 unit, 3|y => contradiction
    # is exactly c1 mod 3 != 0; tail (y*3) factor load-bearing:
    # without the 3, K' could absorb c1 when y is a unit multiple.
    check("bracket_unit", all(c % 3 != 0 for c in (1, -1)))

    failed = [n for n, ok in checks if not ok]
    sha = hashlib.sha256(FUSED.read_bytes()).hexdigest()
    print("RESULT lane118_coleman_verify checks=%d/%d failed=%s "
          "fused_sha256=%s lean_checked=0 promotions=0 EXIT:%d"
          % (len(checks) - len(failed), len(checks),
             ",".join(failed) or "none", sha, 1 if failed else 0))
    return 1 if failed else 0


if __name__ == "__main__":
    sys.exit(main())
