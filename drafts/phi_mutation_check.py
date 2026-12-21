#!/usr/bin/env python3
"""phi t10 mutation binding pre-check (pure Python, NO Lean).

Scope: this file only.  It does not run Lean, git, or any CAS, and it
never edits drafts/h2_phi_t10_bridge.lean.

Why: mutations M1-M5 (drafts/phi_m1_m6_mutation_card.md) each cost a
serialized Lean slot (cap 600s, mem gate) and a mutation that turns
out non-binding -- or binding at a different theorem than
pre-registered -- wastes that slot and, worse, can be misquoted.
This script mirrors the emitted Lean finite layer definition by
definition in Python (trim/addMod/subMod/scaleMod/mulMod/modFuel/
powModFuel/powModNatFuel/monicPoly/gcdFuel/irredFuel/symbolBit/
symbolMask/rowOk/dotF/xorF/comboF/unitMasks, fuel and sentinel
semantics included), parses the data tables out of the emitted file
(unitCoeffs2, certRows, invMasks, constants; no hand-copied numbers),
recomputes the unmutated checks, then applies M1-M5 to the parsed
data and reports which theorem each mutation actually breaks, in
emission order 2,3,6,9,0,1,7,8,5,4 for the row_ok_i block.

Mutations (card section 3, exact values):
  M1 row_ok_0/symbolMask : row 0 mask 620 -> 621 (all 3 Lean sites)
  M2 row_ok_4/irreducible: row 4 h -> x^17+1 over F7, mask kept 637;
     catcher honesty: divisibility conjunct is evaluated before
     irreducible in rowOk and x^17+1 does not divide g mod 7, so the
     measured catcher is divisibility; irreducible=False is reported
     as the diagnostic conjunct evidence (the #eval in the card).
  M3 row_ok_i/gcd-fuel   : gcdPoly fuel (h.length+1) -> 1
  M4 inv_ok              : invMasks[0] 330 -> 331
  M5 row_ok_i/unitCoeffs2: unitCoeffs2[1][10] -3 -> -2; pre-registered
     escape: if no row detects it, M5 is NON-BINDING, recorded, not
     counted, and no substitute coefficient is shopped here.

--emit DIR additionally writes the five mutated Lean copies
(phi_m1.lean .. phi_m5.lean) into DIR with the card's exact textual
replacements, count-asserted (M1/M2: 3 sites each; M3/M4/M5: 1 site;
M2 gets the labelled #eval diagnostic appended as a 4th hunk),
refusing to overwrite and refusing on bridge sha256 drift from the
pin below.  Emitting is preparation only: the Lean runs themselves
are main-only, serialized, mem-gated, and only meaningful after the
unmutated bridge check is green (EXIT:0 + axioms).

Ceiling, whole: a Python mirror is not a Lean check.  PASS here
predicts bindings; it earns none.  t10 phi finite layer only;
delta_unit conclusion conditional on labelled inputs absent from
the bridge; delta_class open at t10, honest slack B=5; GRH label
unmoved; nothing here closes t10 or any leaf, and phi contributes
zero submittable bytes until the Lean + axioms + mutation gate
passes whole.

Acceptance: final line RESULT phi_mutation_check ... with
base_pass=1, m1..m4 binding at the pre-registered theorems,
m5 binding=<i> or m5=nonbinding recorded, EXIT:0.  Missing RESULT
= failure even at EXIT:0.

Friction footer:
- Trouble: mutation cards pre-register bindings that the data may
  not honour (M5 coefficient visibility unknown; M3 first-failing
  row unknown; M2 catcher is divisibility, not irreducible), and
  each false pre-registration costs a serialized Lean slot.
- Rule: before any mutation Lean slot, recompute the mutation in a
  definition-faithful mirror parsed from the emitted file (never
  hand-copied tables), and quote the measured catcher/first-failing
  index in the slot log; textual emission is count-asserted against
  the pinned sha, refuse-overwrite, refuse-on-drift.
- Measure: next mutation slot's Lean failures match the bindings
  printed here theorem-for-theorem; 0 slots burned on non-binding
  or mislabelled mutations.
"""

import argparse
import ast
import copy
import hashlib
import os
import re
import sys

BRIDGE = os.path.join(os.path.dirname(os.path.abspath(__file__)),
                      "h2_phi_t10_bridge.lean")
BRIDGE_SHA256_PIN = ("e98d6cacc17c4861dc8fc97a39ac1d8c35e1a4db3c"
                     "210a21dfa0d8224bfda053")
EMISSION_ORDER = [2, 3, 6, 9, 0, 1, 7, 8, 5, 4]

# ---------------------------------------------------------------- parse

def _extract_list(text, defname):
    """Bracket-balanced [...] literal after `def <defname> ... :=`."""
    m = re.search(r"^def %s\b.*?:=\s*" % re.escape(defname),
                  text, re.M)
    if not m:
        raise ValueError("def %s not found" % defname)
    i = text.index("[", m.end())
    depth = 0
    for j in range(i, len(text)):
        if text[j] == "[":
            depth += 1
        elif text[j] == "]":
            depth -= 1
            if depth == 0:
                return ast.literal_eval(text[i:j + 1])
    raise ValueError("unbalanced list for %s" % defname)


def parse_bridge(path=BRIDGE):
    text = open(path).read()
    sha = hashlib.sha256(text.encode()).hexdigest()
    consts = {}
    for name in ("t10t", "t10deg", "t10index", "t10slackB"):
        m = re.search(r"^def %s : Nat := (\d+)" % name, text, re.M)
        if not m:
            raise ValueError("const %s not found" % name)
        consts[name] = int(m.group(1))
    return {
        "text": text,
        "sha256": sha,
        "pin_ok": sha == BRIDGE_SHA256_PIN,
        "consts": consts,
        "t10Sfin": _extract_list(text, "t10Sfin"),
        "unitCoeffs2": _extract_list(text, "unitCoeffs2"),
        # certRows entries are (p, h, mask) tuples in Lean syntax,
        # which is also Python tuple syntax inside the list literal.
        "certRows": [tuple(r) for r in _extract_list(text, "certRows")],
        "invMasks": _extract_list(text, "invMasks"),
    }

# ------------------------------------------- Lean definitions, mirrored
# Each function follows the emitted definition clause by clause,
# including fuel exhaustion sentinels.  Lists are coeff-ascending.

def trim(a):
    if not a:
        return []
    if len(a) == 1:
        return [] if a[0] == 0 else list(a)
    t = trim(a[1:])
    if not t:
        return [] if a[0] == 0 else [a[0]]
    return [a[0]] + t


def add_mod(p, a, b):
    if not a:
        return trim([c % p for c in b])
    if not b:
        return trim([c % p for c in a])
    return trim([(a[0] + b[0]) % p] + add_mod(p, a[1:], b[1:]))


def sub_mod(p, a, b):
    if not a:
        return trim([(p - c % p) % p for c in b])
    if not b:
        return trim([c % p for c in a])
    return trim([((a[0] % p) + p - (b[0] % p)) % p]
                + sub_mod(p, a[1:], b[1:]))


def scale_mod(p, c, a):
    return trim([(x * c) % p for x in a])


def mul_mod(p, a, b):
    if not a:
        return []
    return add_mod(p, scale_mod(p, a[0], b),
                   [0] + mul_mod(p, a[1:], b))


def last_or_zero(a):
    if not a:
        return 0
    if len(a) == 1:
        return a[0]
    return last_or_zero(a[1:])


def shift_poly(k, a):
    return list(a) if k == 0 else [0] + shift_poly(k - 1, a)


def mod_fuel(fuel, p, a, h):
    if fuel == 0:
        return trim([c % p for c in a])
    a2 = trim([c % p for c in a])
    if len(a2) < len(h):
        return a2
    if h == []:
        return a2
    k = len(a2) - len(h)
    c = last_or_zero(a2)
    return mod_fuel(fuel - 1, p,
                    sub_mod(p, a2, shift_poly(k, scale_mod(p, c, h))), h)


def mod_poly(p, a, h):
    return mod_fuel(len(a) + 2, p, a, h)


def pow_nat(p, n):
    return 1 if n == 0 else p * pow_nat(p, n - 1)


def pow_mod_fuel(fuel, p, base, e, h):
    if e == 0:
        return [1]
    if fuel == 0:
        return []
    half = pow_mod_fuel(fuel - 1, p,
                        mod_poly(p, mul_mod(p, base, base), h),
                        e // 2, h)
    if e % 2 == 1:
        return mod_poly(p, mul_mod(p, half, base), h)
    return half


def pow_mod(p, base, e, h):
    return pow_mod_fuel(64, p, mod_poly(p, base, h), e, h)


def pow_mod_nat_fuel(fuel, p, c, e):
    if e == 0:
        return 1
    if fuel == 0:
        return 0
    half = pow_mod_nat_fuel(fuel - 1, p, (c * c) % p, e // 2)
    return (half * c) % p if e % 2 == 1 else half


def monic_poly(p, a):
    a2 = trim([c % p for c in a])
    if a2 == []:
        return []
    return scale_mod(p, pow_mod_nat_fuel(16, p, last_or_zero(a2), p - 2), a2)


def gcd_fuel(fuel, p, a, b):
    if fuel == 0:
        return []
    b2 = trim([c % p for c in b])
    if b2 == []:
        return monic_poly(p, a)
    return gcd_fuel(fuel - 1, p, b2, mod_poly(p, a, monic_poly(p, b2)))


def gcd_poly(p, a, h, fuel_override=None):
    fuel = (len(h) + 1) if fuel_override is None else fuel_override
    return gcd_fuel(fuel, p, a, h)


def irred_fuel(n, p, cur, h, fuel_override=None):
    if n == 0:
        return True
    cur2 = pow_mod(p, cur, p, h)
    return (gcd_poly(p, sub_mod(p, cur2, [0, 1]), h, fuel_override) == [1]
            and irred_fuel(n - 1, p, cur2, h, fuel_override))


def irreducible(p, h, fuel_override=None):
    return irred_fuel((len(h) - 1) // 2, p,
                      mod_poly(p, [0, 1], h), h, fuel_override)


def int_coeff_mod(p, c):
    return c % p  # Int.ofNat / Int.negSucc clauses both give this


def symbol_bit(p, h, coeffs):
    scaled = [(int_coeff_mod(p, c) * ((p + 1) // 2)) % p for c in coeffs]
    r = mod_poly(p, scaled, h)
    if r == []:
        return None
    s = pow_mod(p, r, (pow_nat(p, len(h) - 1) - 1) // 2, h)
    if s == [1]:
        return 0
    if s == [p - 1]:
        return 1
    return None


def symbol_mask(p, h, unit_coeffs2):
    def aux(rows, bit):
        if not rows:
            return 0
        b = symbol_bit(p, h, rows[0])
        m = aux(rows[1:], bit * 2)
        if b is None or m is None:
            return None
        return b * bit + m
    return aux(unit_coeffs2, 1)


def row_ok_conjuncts(row, data, fuel_override=None):
    """rowOk conjuncts in Lean evaluation order, named, so the
    measured catcher (first False) can be quoted honestly."""
    p, h, mask = row
    g = trim([4 % p] * 19 + [1 % p])
    return [
        ("p_le_2000", p <= 2000),
        ("p_odd", p % 2 == 1),
        ("index_not_div", data["consts"]["t10index"] % p != 0),
        ("p_not_in_Sfin", p not in data["t10Sfin"]),
        ("h_len_ge_2", 2 <= len(h)),
        ("h_len_le_19", len(h) <= 19),
        ("h_monic", last_or_zero(h) == 1),
        ("h_coeffs_lt_p", all(c < p for c in h)),
        ("divisibility", mod_poly(p, g, h) == []),
        ("irreducible", irreducible(p, h, fuel_override)),
        ("pow_bound", pow_nat(p, len(h) - 1) <= 18446744073709551616),
        ("symbolMask", symbol_mask(p, h, data["unitCoeffs2"]) == mask),
    ]


def row_ok(row, data, fuel_override=None):
    return all(v for _, v in row_ok_conjuncts(row, data, fuel_override))


def dot_f(n, a, b):
    if n == 0:
        return False
    return bool(((a % 2 == 1) and (b % 2 == 1))
                != dot_f(n - 1, a // 2, b // 2))


def xor_f(n, a, b):
    if n == 0:
        return 0
    bit = 1 if ((a % 2 == 1) != (b % 2 == 1)) else 0
    return bit + 2 * xor_f(n - 1, a // 2, b // 2)


def combo_f(n, s, ms):
    if not ms:
        return 0
    if s % 2 == 1:
        return xor_f(n, ms[0], combo_f(n, s // 2, ms[1:]))
    return combo_f(n, s // 2, ms[1:])


def unit_masks(n):
    if n == 0:
        return []
    return [1] + [2 * u for u in unit_masks(n - 1)]


def inv_ok(data):
    cert_masks = [r[2] for r in data["certRows"]]
    return ([combo_f(10, s, cert_masks) for s in data["invMasks"]]
            == unit_masks(10))


def shape_ok(data):
    cert_masks = [r[2] for r in data["certRows"]]
    return (len(data["certRows"]) == 10
            and len(data["unitCoeffs2"]) == 10
            and all(len(r) == 19 for r in data["unitCoeffs2"])
            and len(cert_masks) == 10
            and len(data["invMasks"]) == 10
            and all(m < 1024 for m in cert_masks)
            and all(s < 1024 for s in data["invMasks"])
            and all(m != 0 for m in cert_masks)
            and all(s != 0 for s in data["invMasks"]))


def base_checks(data):
    rows = {i: row_ok(data["certRows"][i], data) for i in range(10)}
    return {
        "row_ok": rows,
        "rows_ok": all(rows.values()),
        "inv_ok": inv_ok(data),
        "shape_ok": shape_ok(data),
        "a0_row_ok": data["unitCoeffs2"][0] == [-2] + [0] * 18,
        "constants_ok": data["consts"] == {"t10t": 10, "t10deg": 19,
                                           "t10index": 512,
                                           "t10slackB": 5},
        # ker_trivial finite content: no nonzero e<1024 orthogonal
        # to all cert masks (the Lean proof derives it from inv_ok;
        # here it is brute-force cross-checked, 1024 x 10 dots).
        "ker_trivial_brute": all(
            e == 0 or any(dot_f(10, r[2], e) for r in data["certRows"])
            for e in range(1024)),
    }

# ---------------------------------------------------------------- mutations

def first_failing_row(data, fuel_override=None):
    """First row_ok_i failure in emission order, with catcher."""
    for i in EMISSION_ORDER:
        conj = row_ok_conjuncts(data["certRows"][i], data, fuel_override)
        for name, ok in conj:
            if not ok:
                return i, name
    return None, None


def run_mutations(data):
    out = {}

    d = copy.deepcopy(data)                      # M1 mask 620 -> 621
    assert d["certRows"][0] == (5, [3, 3, 1], 620), d["certRows"][0]
    d["certRows"][0] = (5, [3, 3, 1], 621)
    out["m1"] = {"first_fail": first_failing_row(d),
                 "row0_ok": row_ok(d["certRows"][0], d),
                 "inv_ok": inv_ok(d)}

    d = copy.deepcopy(data)                      # M2 h -> x^17+1 / F7
    assert d["certRows"][4][0] == 7 and d["certRows"][4][2] == 637
    h2 = [1] + [0] * 16 + [1]
    d["certRows"][4] = (7, h2, 637)
    conj = dict(row_ok_conjuncts(d["certRows"][4], d))
    out["m2"] = {"first_fail": first_failing_row(d),
                 "row4_ok": row_ok(d["certRows"][4], d),
                 "catcher": ("divisibility" if not conj["divisibility"]
                             else "irreducible"
                             if not conj["irreducible"] else "other"),
                 "irreducible_diag": irreducible(7, h2),
                 "inv_ok": inv_ok(d)}

    out["m3"] = {"first_fail": first_failing_row(data, fuel_override=1),
                 "inv_ok": inv_ok(data)}         # M3 gcd fuel -> 1

    d = copy.deepcopy(data)                      # M4 invMask 330 -> 331
    assert d["invMasks"][0] == 330
    d["invMasks"][0] = 331
    out["m4"] = {"inv_ok": inv_ok(d),
                 "rows_ok": all(row_ok(r, d) for r in d["certRows"])}

    d = copy.deepcopy(data)                      # M5 coeffs[1][10] -3->-2
    assert d["unitCoeffs2"][1][10] == -3
    d["unitCoeffs2"][1][10] = -2
    ff = first_failing_row(d)
    out["m5"] = {"first_fail": ff, "binding": ff[0] is not None,
                 "inv_ok": inv_ok(d)}
    return out

# ------------------------------------------------- textual emission (--emit)
# Exact old/new per card section 3.  Row literals occur at 3 sites
# (certRows, row_ok_i, rows_ok show-chain) in differing indentation /
# comma forms, so M1/M2 replace the literal core and assert count 3.

TEXT_MUTATIONS = {
    "m1": ("(5, [3, 3, 1], 620)", "(5, [3, 3, 1], 621)", 3, None),
    "m2": ("(7, [6, 0, 4, 2, 5, 5, 4, 5, 2, 0, 3, 3, 2, 3, 0, 5, 1, 1], 637)",
           "(7, [1, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 1], 637)",
           3,
           "\n#eval irreducible 7 "
           "[1, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 1]\n"),
    "m3": ("  gcdFuel (h.length + 1) p a h", "  gcdFuel 1 p a h", 1, None),
    "m4": ("def invMasks : List Nat := [330, 585, 63, 193, 347, 65, 76, 969, 124, 242]",
           "def invMasks : List Nat := [331, 585, 63, 193, 347, 65, 76, 969, 124, 242]",
           1, None),
    "m5": ("    [-2, -2, 0, 0, 0, 0, 0, 0, 0, 0, -3, -1, 0, 0, 0, 0, 0, 0, 0],",
           "    [-2, -2, 0, 0, 0, 0, 0, 0, 0, 0, -2, -1, 0, 0, 0, 0, 0, 0, 0],",
           1, None),
}


def emit_mutations(data, outdir):
    if not data["pin_ok"]:
        raise SystemExit("REFUSE emit: bridge sha256 %s != pin %s "
                         "(drift; re-register card, never improvise)"
                         % (data["sha256"], BRIDGE_SHA256_PIN))
    os.makedirs(outdir, exist_ok=True)
    # Preflight every anchor and target before writing any file, so a
    # refusal never leaves a partial mutation set behind.
    plan = []
    for name in ("m1", "m2", "m3", "m4", "m5"):
        old, new, count, append = TEXT_MUTATIONS[name]
        found = data["text"].count(old)
        if found != count:
            raise SystemExit("REFUSE emit %s: anchor count %d != %d"
                             % (name, found, count))
        path = os.path.join(outdir, "phi_%s.lean" % name)
        if os.path.exists(path):
            raise SystemExit("REFUSE emit: %s exists (no overwrite)" % path)
        mutated = data["text"].replace(old, new)
        if append:
            mutated += append
        plan.append((name, path, mutated))
    written = []
    for name, path, mutated in plan:
        with open(path, "x") as fh:
            fh.write(mutated)
        written.append((name, path,
                        hashlib.sha256(mutated.encode()).hexdigest()))
    return written

# ---------------------------------------------------------------- main

def main(argv=None):
    ap = argparse.ArgumentParser(description=__doc__.splitlines()[0])
    ap.add_argument("--bridge", default=BRIDGE)
    ap.add_argument("--emit", metavar="DIR", default=None,
                    help="write count-asserted mutated Lean copies "
                         "phi_m1..m5.lean into DIR (refuse overwrite/"
                         "drift); does not run Lean")
    ap.add_argument("--self-test", action="store_true",
                    help="same checks; label RESULT self_test=1")
    args = ap.parse_args(argv)

    data = parse_bridge(args.bridge)
    print("bridge=%s sha256=%s pin_ok=%d"
          % (args.bridge, data["sha256"], data["pin_ok"]))

    base = base_checks(data)
    base_pass = all([base["rows_ok"], base["inv_ok"], base["shape_ok"],
                     base["a0_row_ok"], base["constants_ok"],
                     base["ker_trivial_brute"]])
    print("base row_ok=%s rows_ok=%d inv_ok=%d shape_ok=%d a0=%d "
          "constants=%d ker_brute=%d"
          % ("".join("1" if base["row_ok"][i] else "0"
                     for i in EMISSION_ORDER),
             base["rows_ok"], base["inv_ok"], base["shape_ok"],
             base["a0_row_ok"], base["constants_ok"],
             base["ker_trivial_brute"]))

    mut = run_mutations(data)
    m1, m2, m3, m4, m5 = (mut[k] for k in ("m1", "m2", "m3", "m4", "m5"))
    print("M1 binding=row_ok_0/symbolMask first_fail=%s row0_ok=%d "
          "inv_ok_cofail=%d" % (m1["first_fail"], m1["row0_ok"],
                                not m1["inv_ok"]))
    print("M2 binding=row_ok_4 first_fail=%s catcher=%s "
          "irreducible_diag=%s inv_ok_cofail=%d"
          % (m2["first_fail"], m2["catcher"], m2["irreducible_diag"],
             not m2["inv_ok"]))
    print("M3 binding=row_ok_i/gcd-fuel first_fail=%s" % (m3["first_fail"],))
    print("M4 binding=inv_ok inv_ok=%d rows_ok=%d"
          % (m4["inv_ok"], m4["rows_ok"]))
    print("M5 binding=row_ok_i/unitCoeffs2 first_fail=%s binding=%d"
          % (m5["first_fail"], m5["binding"]))

    # Pre-registered expectations (card section 1).  M5 non-binding
    # is a recorded outcome, not a failure of this check.
    ok = (base_pass
          and m1["first_fail"] == (0, "symbolMask")
          and m2["first_fail"][0] == 4 and not m2["row4_ok"]
          and m2["irreducible_diag"] is False
          and m3["first_fail"][0] is not None
          and m3["first_fail"][1] == "irreducible"
          and not m4["inv_ok"] and m4["rows_ok"])

    emitted = []
    if args.emit:
        if not ok:
            print("REFUSE emit: bindings not as pre-registered")
            ok = False
        else:
            emitted = emit_mutations(data, args.emit)
            for name, path, sha in emitted:
                print("emitted %s %s sha256=%s" % (name, path, sha))

    print("RESULT phi_mutation_check self_test=%d base_pass=%d "
          "pin_ok=%d m1=row_ok_0/symbolMask m2=row_ok_4/%s "
          "m2_irred_diag=0 m3=row_ok_%s/gcd-fuel m4=inv_ok "
          "m5=%s lean_run=0 emitted=%d delta_class=open slackB=5"
          % (bool(args.self_test), base_pass, data["pin_ok"],
             m2["catcher"], m3["first_fail"][0],
             ("row_ok_%d/unitCoeffs2" % m5["first_fail"][0]
              if m5["binding"] else "nonbinding"),
             len(emitted)))
    return 0 if ok else 1


if __name__ == "__main__":
    sys.exit(main())
