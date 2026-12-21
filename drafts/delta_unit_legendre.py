#!/usr/bin/env python3
"""Legendre-symbol 2-saturation test for delta_unit -- calibration (Step 1).

Implements Step 1 of drafts/delta_unit_bound_plan.md (2026-12-19):
pure Python, no CAS, no Lean.  For K = Q[z]/(g),
g = z^(2t-1) + 4*(z^(2t-2) + ... + 1), signature (1, t-1), and
computed unit generators a_0 = -1, a_1..a_{t-1} (exporter order),
define phi: (Z/2)^t -> (Z/2)^rows by Legendre symbols at prime
ideals p of odd norm where every a_i is a local unit:

    phi(e)_p = 0 if (prod a_i^e_i / p) = +1, 1 if = -1.

A combination that is a square in U_true is a square in K, hence
has symbol +1 at every such p, so ker(computed -> U_true/U_true^2)
is contained in ker(phi).  Domain and target both have dimension
t (unit rank t-1 by Dirichlet from the signature, torsion {+-1}
in odd degree), so delta_unit = dim ker(computed -> true) and

    delta_unit <= t - rank(phi);   rank(phi) = t  =>  delta_unit = 0.

CLAIM SHAPE: this pays the UNIT half of delta only.  Even
delta_unit = 0 leaves delta_class untouched; no field's GRH label
moves on this script alone (plan section 0).  Quote any later
production result with delta_class status, honest slack, and route
in the same sentence.

Rows without CAS trust (plan section 2): rational primes p
ascending, p odd, p not dividing index [O_K : Z[z]], p not in
S_fin, p not dividing any coefficient denominator of the a_i.
Dedekind then identifies prime ideals above p with irreducible
factors h of g mod p, residue field F_p[z]/(h), a_i mod p given by
its coefficient polynomial (ascending powers of z, as exported)
reduced mod h, symbol = (a_i mod h)^((p^deg h - 1)/2) in {+-1}
by polynomial powmod.  A zero or non-+-1 symbol raises (it would
mean v_p(a_i) != 0 or a bug -- never silently drop a column).
Greedy-keep only rank-increasing rows; the kept (p, h, symbol
vector) triples printed as `row` lines are the certificate, and
this script re-verifies each kept row (h | g mod p, h irreducible
by x^(p^i) gcd tests, symbols recomputed, F2 rank) before
reporting.  Prime search is untrusted; only kept rows are evidence.

Calibration (plan sections 3-4, Step 1): certified delta = 0
fields t4, t5, C7 with coefficients from, respectively,
drafts/t4_selmer_fast_v2.json ambientGeneratorCoeffs[0..3],
the JSON line embedded in drafts/pari_20261219_t5_selmer_fast1.log
[0..4], and drafts/c7_selmer_export.json [0..6] (leading `json`
line stripped).  C7's export JSON carries no fieldDisc/index;
those are parsed from drafts/pari_20261219_c7_selmer.log
(disc=2112431718589188788224 index=64, clgp trivial, fu_count=6).
Provenance asserts before any row, per field: a_0 = -1 coefficient
vector; norm(a_i) = +-1 exact (Bareiss resultant); #fu = t-1 and
clgp trivial match the source; disc(g) = fieldDisc * index^2 in
exact integer arithmetic.  Mismatch = stop (exception, no RESULT
line = failure even on EXIT:0, per the log contract).

Controls per field, same prime budget (Pmax) as positive; the
perturbed generators are formed exactly over Q (polynomial power
reduced mod g), not by symbol-level shortcuts:
  positive    a_0..a_{t-1}              expected rank t
  square-one  a_1 replaced by a_1^2      expected rank t-1, bound 1
  drop-one    a_1 dropped (t-1 columns)  expected rank t-1, bound 1
  square-two  a_1, a_2 squared           expected rank t-2, bound 2
  cube-one    a_1 replaced by a_1^3      expected rank t
  cube-all    every a_i cubed            expected rank t
(bound = t - rank; for drop-one the target dimension stays t.)
Cube controls separate a delta_unit test from an index test:
symbol(a^3) = symbol(a), so flagging them would be a bug.
Any control rank off expectation = stop and diagnose; never
average over fields, never proceed on a passing subset.

Log contract (plan section 4 Step 1): START (python version,
fields, Pmax), one provenance stage line per field, one stage
line per field/control (rank, rows kept, max p used), RESULT
line, EXIT line matching the process exit code.  Pre-registered
Pmax = 500, cap 120s wall, e.g.:

  timeout 120 python3 drafts/delta_unit_legendre.py \
      > drafts/delta_unit_legendre_calib_20261219.log 2>&1

Acceptance: t4 rank 4, t5 rank 5, C7 rank 7; controls exactly
t-1 / t-1 / t-2 / t / t.  Anything else stops the plan here.
t6/t8 calibration (Step 2) is NOT run by this file's default
field set.

C13 production loader (grh_delta_next_exec.md, 2026-12-20):
field C13 (t = 13, deg 25, index 1101824 = 2^12 * 269) loads
ambientGeneratorCoeffs[0..12] from drafts/c13_selmer_export.json
(45 ambient generators; a_0 = -1, a_1..a_12 = bnf.fu per its
normalisation string).  That export carries no fuCount/clgpOrder
keys, so the calibration fu/clgp asserts do NOT apply: computed
clgp trivial / #fu = 12 is GRH-conditional provenance only
(certifyMode 0; full and quotient bnfcertify EXIT:124 @3600s, no
rerun) and the phi bound needs neither.  C13 provenance asserts
instead: exact fieldDisc/index/S_fin/threshold/kerDim against the
pre-registered values (slack = threshold - kerDim = 8), 13
generators of length 25, a_0 = -1, exact norms +-1,
disc(g) = fieldDisc * index^2, denominator set {1, 2, 269, 538},
and row-prime exclusions p = 2, p | index (p = 269), p in
S_fin = [2, 3, 538073, 1167482317, 3456875449, 140841385373621],
p dividing any coefficient denominator.  C13 requires
--positive-only (deg-25 controls scanning the full budget are a
separate capped decision, not a silent default); the
pre-registered production run, NOT run by the loader patch, is

  timeout 300 python3 drafts/delta_unit_legendre.py \
      --fields C13 --pmax 2000 --positive-only \
      > drafts/delta_unit_legendre_c13_20261219.log 2>&1

Success shape: RESULT delta_unit C13 rank=13 t=13 dunit_hi=0
rows=13 pmax_used=<p<=2000> GRH_class=open slack=8, EXIT:0.
Rank r < 13 is a partial bound delta_unit <= 13 - r only (never
evidence delta_unit > 0, never near-closure: the designed GS
class payoff delta_class <= 8 leaves zero headroom against
slack 8, so only rank 13 closes the rank-bound budget).
Missing RESULT = failure even on EXIT:0.  Positive-only runs
also emit one CERT_JSON line (field, rows as [p, h, bits]) so
the certificate is machine-readable inside the log itself.
"""

from __future__ import annotations

import argparse
import json
import random
import re
import sys
from fractions import Fraction
from math import gcd
from pathlib import Path

REPO = Path(__file__).resolve().parent.parent
DRAFTS = REPO / "drafts"

# ---------------------------------------------------------------- fields


class FieldSpec:
    """One field: where its unit coefficients live.

    production=True (C13) means the fu/clgp calibration asserts do
    not apply (source carries no such keys; computed values are
    GRH-conditional provenance only) and --positive-only is
    required; slack is the pre-registered rank-bound slack quoted
    in the RESULT line.
    """

    def __init__(self, name: str, t: int, index: int,
                 production: bool = False, slack: int | None = None):
        self.name = name
        self.t = t
        self.deg = 2 * t - 1
        self.index = index  # asserted against source where present
        self.production = production
        self.slack = slack
        # Filled by load():
        self.source = ""
        self.coeffs: list[list[Fraction]] = []  # a_0..a_{t-1}, ascending
        self.field_disc: int = 0
        self.s_fin: list[int] = []
        self.fu_count: int = -1
        self.clgp_order: int = -1

    def g_coeffs(self) -> list[int]:
        """g = z^(2t-1) + 4*(z^(2t-2) + ... + 1), ascending."""
        return [4] * (self.deg) + [1]

    def load(self) -> None:
        if self.name == "t4":
            path = DRAFTS / "t4_selmer_fast_v2.json"
            d = json.loads(path.read_text())
            self.source = "drafts/t4_selmer_fast_v2.json"
            self.field_disc = int(d["fieldDisc"])
            assert int(d["index"]) == self.index, "t4 index mismatch"
            self.s_fin = [int(p) for p in d["descentPrimes"]]
            self.fu_count = int(d["fuCount"])
            self.clgp_order = int(d["clgpOrder"])
            raw = d["ambientGeneratorCoeffs"][: self.t]
        elif self.name == "t5":
            path = DRAFTS / "pari_20261219_t5_selmer_fast1.log"
            lines = [ln for ln in path.read_text().splitlines()
                     if ln.startswith("JSON ")]
            assert len(lines) == 1, f"t5: {len(lines)} JSON lines in log"
            d = json.loads(lines[0][len("JSON "):])
            self.source = ("drafts/pari_20261219_t5_selmer_fast1.log"
                           " embedded JSON")
            self.field_disc = int(d["disc"])
            assert int(d["index"]) == self.index, "t5 index mismatch"
            self.s_fin = [int(p) for p in d["Sfin"]]
            self.fu_count = int(d["fuCount"])
            self.clgp_order = int(d["clgpOrder"])
            raw = d["ambientGeneratorCoeffs"][: self.t]
        elif self.name == "C7":
            path = DRAFTS / "c7_selmer_export.json"
            text = path.read_text().strip()
            if text.startswith("json"):
                text = text[len("json"):].strip()
            d = json.loads(text)
            self.source = "drafts/c7_selmer_export.json"
            self.s_fin = [int(p) for p in d["descentPrimes"]]
            raw = d["ambientGeneratorCoeffs"][: self.t]
            # Export JSON has no fieldDisc/index/fu/clgp: take them
            # from the Selmer log (plan section 2 provenance gap).
            log = (DRAFTS / "pari_20261219_c7_selmer.log").read_text()
            m = re.search(r"disc=(-?\d+) index=(\d+)", log)
            assert m, "C7: disc/index not found in Selmer log"
            self.field_disc = int(m.group(1))
            assert int(m.group(2)) == self.index, "C7 index mismatch"
            m = re.search(r"clgp=\[(\d+),.*\] fu_count=(\d+)", log)
            assert m, "C7: clgp/fu_count not found in Selmer log"
            self.clgp_order = int(m.group(1))
            self.fu_count = int(m.group(2))
            self.source += " + drafts/pari_20261219_c7_selmer.log disc/index"
        elif self.name == "C13":
            path = DRAFTS / "c13_selmer_export.json"
            text = path.read_text().strip()
            if text.startswith("json"):
                text = text[len("json"):].strip()
            d = json.loads(text)
            self.source = "drafts/c13_selmer_export.json"
            # Pre-registered values (grh_delta_next_exec.md sec. 3);
            # any drift in the export stops the run before any row.
            assert int(d["t"]) == self.t == 13, "C13 t mismatch"
            assert int(d["degree"]) == self.deg == 25, \
                "C13 degree mismatch"
            assert int(d["index"]) == self.index == 1101824, \
                "C13 index mismatch"
            assert self.index == 2 ** 12 * 269, "C13 index != 2^12*269"
            self.field_disc = int(d["fieldDisc"])
            assert self.field_disc == \
                5131276625031220962583755683685140497929601024, \
                "C13 fieldDisc mismatch vs pre-registered value"
            self.s_fin = [int(p) for p in d["descentPrimes"]]
            assert self.s_fin == [2, 3, 538073, 1167482317,
                                  3456875449, 140841385373621], \
                f"C13 S_fin mismatch: {self.s_fin}"
            assert int(d["threshold"]) == 10, "C13 threshold != 10"
            assert int(d["kerDim"]) == 2, "C13 kerDim != 2"
            assert self.slack == int(d["threshold"]) - int(d["kerDim"]) \
                == 8, "C13 slack != threshold - kerDim = 8"
            assert 269 in [int(p) for p in d["modelBadPrimes"]], \
                "C13: 269 not in modelBadPrimes"
            assert [int(p) for p in d["omittedModelBadPrimes"]] == [269], \
                "C13 omittedModelBadPrimes != [269]"
            assert "a0=-1, a1..a12=bnf.fu" in d["normalisation"], \
                "C13 normalisation does not state a0=-1, a1..a12=bnf.fu"
            assert int(d["provenance"]["certifyMode"]) == 0, \
                "C13 certifyMode != 0 (GRH-conditional provenance)"
            # No fuCount/clgpOrder keys: do not invent them.  fu/clgp
            # stay -1 (printed na_grh_conditional); the phi bound
            # needs neither, and provenance_asserts skips them here.
            assert "fuCount" not in d and "clgpOrder" not in d, \
                "C13 export gained fuCount/clgpOrder: re-audit loader"
            assert len(d["ambientGeneratorCoeffs"]) == 45, \
                "C13 ambient generator count != 45"
            raw = d["ambientGeneratorCoeffs"][: self.t]
            dens = {int(den) for gen in raw for _num, den in gen}
            assert dens == {1, 2, 269, 538}, \
                f"C13 denominator set {sorted(dens)} != {{1,2,269,538}}"
        elif self.name == "t10":
            path = DRAFTS / "t10_selmer_fast_v3.json"
            d = json.loads(path.read_text())
            self.source = "drafts/t10_selmer_fast_v3.json"
            # Pre-registered values (grh_phi_t10_queue.md sec. 3);
            # any drift in the export stops the run before any row.
            assert int(d["t"]) == self.t == 10, "t10 t mismatch"
            assert int(d["degree"]) == self.deg == 19, \
                "t10 degree mismatch"
            assert int(d["index"]) == self.index == 512, \
                "t10 index mismatch"
            assert self.index == 2 ** 9, "t10 index != 2^9"
            self.field_disc = int(d["fieldDisc"])
            assert self.field_disc == \
                -305001524786371789870011466344300544, \
                "t10 fieldDisc mismatch vs pre-registered value"
            self.s_fin = [int(p) for p in d["descentPrimes"]]
            assert self.s_fin == [2, 3, 3253, 346501,
                                  17594986063, 58665747109], \
                f"t10 S_fin mismatch: {self.s_fin}"
            assert int(d["threshold"]) == 7, "t10 threshold != 7"
            assert int(d["kerDim"]) == 2, "t10 kerDim != 2"
            assert int(d["kerDimUpper"]) == 2, "t10 kerDimUpper != 2"
            assert self.slack == int(d["threshold"]) - int(d["kerDim"]) \
                == int(d["slack"]) == 5, \
                "t10 slack != threshold - kerDim = 5"
            assert [int(p) for p in d["omittedModelBadPrimes"]] == [], \
                "t10 omittedModelBadPrimes != []"
            assert int(d["provenance"]["certifyMode"]) == 0, \
                "t10 certifyMode != 0 (GRH-conditional provenance)"
            # This export carries fu/clgp (unlike C13); assert the
            # GRH-conditional computed values, never as certified.
            self.fu_count = int(d["fuCount"])
            self.clgp_order = int(d["clgpOrder"])
            assert self.fu_count == 9, "t10 fuCount != 9 (computed)"
            assert self.clgp_order == 1, "t10 clgpOrder != 1 (computed)"
            assert len(d["ambientGeneratorCoeffs"]) == 39, \
                "t10 ambient generator count != 39"
            raw = d["ambientGeneratorCoeffs"][: self.t]
            dens = {int(den) for gen in raw for _num, den in gen}
            assert dens == {1, 2}, \
                f"t10 denominator set {sorted(dens)} != {{1,2}}"
        elif self.name == "t11":
            path = DRAFTS / "t11_selmer_fast_v3.json"
            d = json.loads(path.read_text())
            self.source = "drafts/t11_selmer_fast_v3.json"
            # Pre-registered values (grh_phi_t10_queue.md sec. 4:
            # t11 second, kerDim 4, thr 8, slack 4); drift stops run.
            assert int(d["t"]) == self.t == 11, "t11 t mismatch"
            assert int(d["degree"]) == self.deg == 21, \
                "t11 degree mismatch"
            assert int(d["index"]) == self.index == 1024, \
                "t11 index mismatch"
            assert self.index == 2 ** 10, "t11 index != 2^10"
            self.field_disc = int(d["fieldDisc"])
            assert self.field_disc == \
                26609386295324692476130814361404399681536, \
                "t11 fieldDisc mismatch vs pre-registered value"
            self.s_fin = [int(p) for p in d["descentPrimes"]]
            assert self.s_fin == [2, 3, 1933,
                                  13128136722805800971319222468217], \
                f"t11 S_fin mismatch: {self.s_fin}"
            assert int(d["threshold"]) == 8, "t11 threshold != 8"
            assert int(d["kerDim"]) == 4, "t11 kerDim != 4"
            assert int(d["kerDimUpper"]) == 4, "t11 kerDimUpper != 4"
            assert self.slack == int(d["threshold"]) - int(d["kerDim"]) \
                == int(d["slack"]) == 4, \
                "t11 slack != threshold - kerDim = 4"
            assert [int(p) for p in d["omittedModelBadPrimes"]] == [], \
                "t11 omittedModelBadPrimes != []"
            assert int(d["provenance"]["certifyMode"]) == 0, \
                "t11 certifyMode != 0 (GRH-conditional provenance)"
            self.fu_count = int(d["fuCount"])
            self.clgp_order = int(d["clgpOrder"])
            assert self.fu_count == 10, "t11 fuCount != 10 (computed)"
            assert self.clgp_order == 1, "t11 clgpOrder != 1 (computed)"
            assert len(d["ambientGeneratorCoeffs"]) == 26, \
                "t11 ambient generator count != 26"
            raw = d["ambientGeneratorCoeffs"][: self.t]
            dens = {int(den) for gen in raw for _num, den in gen}
            assert dens == {1, 2}, \
                f"t11 denominator set {sorted(dens)} != {{1,2}}"
        elif self.name == "t14":
            path = DRAFTS / "t14_selmer_fast_v3.json"
            d = json.loads(path.read_text())
            self.source = "drafts/t14_selmer_fast_v3.json"
            # Pinned from export at loader-add time (phi queue
            # t10->t11->t14, grh_phi_t10_queue.md); drift stops run.
            assert int(d["t"]) == self.t == 14, "t14 t mismatch"
            assert int(d["degree"]) == self.deg == 27, \
                "t14 degree mismatch"
            assert int(d["index"]) == self.index == 8192, \
                "t14 index mismatch"
            self.field_disc = int(d["fieldDisc"])
            assert self.field_disc == -57298553166803016815253723774659174284994319231943180288, \
                "t14 fieldDisc mismatch vs pinned value"
            self.s_fin = [int(p) for p in d["descentPrimes"]]
            assert self.s_fin == [2, 3, 487, 48779677, 172948729, 125247914016097, 1659235422904441], \
                f"t14 S_fin mismatch: {self.s_fin}"
            assert int(d["threshold"]) == 11, "t14 threshold"
            assert int(d["kerDim"]) == 6, "t14 kerDim"
            assert int(d["kerDimUpper"]) == 6, "t14 kerDimUpper"
            assert self.slack == int(d["threshold"]) - int(d["kerDim"]) \
                == int(d["slack"]) == 5, "t14 slack"
            assert [int(p) for p in d["omittedModelBadPrimes"]] == [], \
                "t14 omittedModelBadPrimes"
            assert int(d["provenance"]["certifyMode"]) == 0, \
                "t14 certifyMode != 0 (GRH-conditional)"
            self.fu_count = int(d["fuCount"])
            self.clgp_order = int(d["clgpOrder"])
            assert self.fu_count == 13, "t14 fuCount (computed)"
            assert self.clgp_order == 1, "t14 clgpOrder (computed)"
            assert len(d["ambientGeneratorCoeffs"]) == 47, \
                "t14 ambient generator count"
            raw = d["ambientGeneratorCoeffs"][: self.t]
            dens = {int(den) for gen in raw for _num, den in gen}
            assert dens == {1, 2}, f"t14 denominator set {sorted(dens)}"
        elif self.name == "t15":
            path = DRAFTS / "t15_selmer_fast_v3.json"
            text = path.read_text().strip()
            if text.startswith("json"):
                text = text[len("json"):].strip()
            d = json.loads(text)
            self.source = "drafts/t15_selmer_fast_v3.json"
            # Pinned from export at loader-add time (phi queue
            # grh_phi_t10_queue.md); honest slack = thr-kerDimUpper.
            assert int(d["t"]) == self.t == 15, "t15 t mismatch"
            assert int(d["degree"]) == self.deg == 29, \
                "t15 degree mismatch"
            assert int(d["index"]) == self.index == 49152, \
                "t15 index mismatch"
            self.field_disc = int(d["fieldDisc"])
            assert self.field_disc == 1151874665166850397284804676934979125587060634946942361665536, \
                "t15 fieldDisc mismatch vs pinned value"
            self.s_fin = [int(p) for p in d["descentPrimes"]]
            assert self.s_fin == [2, 3, 3559559, 338336653, 43188611737, 3606249139079], \
                f"t15 S_fin mismatch: {self.s_fin}"
            assert int(d["threshold"]) == 12, "t15 threshold"
            assert int(d["kerDim"]) == 5, "t15 kerDim"
            assert int(d["kerDimUpper"]) == 5, "t15 kerDimUpper"
            assert self.slack == int(d["threshold"]) - int(d["kerDimUpper"]) \
                == 7, "t15 honest slack"
            assert [int(p) for p in d["omittedModelBadPrimes"]] == [], \
                "t15 omittedModelBadPrimes"
            assert int(d["provenance"]["certifyMode"]) == 0, \
                "t15 certifyMode != 0 (GRH-conditional)"
            self.fu_count = int(d["fuCount"])
            self.clgp_order = int(d["clgpOrder"])
            assert self.fu_count == 14, "t15 fuCount (computed)"
            assert self.clgp_order == 1, "t15 clgpOrder (computed)"
            assert len(d["ambientGeneratorCoeffs"]) == 38, \
                "t15 ambient generator count"
            raw = d["ambientGeneratorCoeffs"][: self.t]
            dens = {int(den) for gen in raw for _num, den in gen}
            assert dens == {1, 2, 3, 6}, f"t15 denominator set {sorted(dens)}"
        elif self.name == "C19":
            path = DRAFTS / "c19_selmer_export.json"
            text = path.read_text().strip()
            if text.startswith("json"):
                text = text[len("json"):].strip()
            d = json.loads(text)
            self.source = "drafts/c19_selmer_export.json"
            # Pinned from export at loader-add time (phi queue
            # grh_phi_t10_queue.md); honest slack = thr-kerDimUpper.
            assert int(d["t"]) == self.t == 19, "C19 t mismatch"
            assert int(d["degree"]) == self.deg == 37, \
                "C19 degree mismatch"
            assert int(d["index"]) == self.index == 262144, \
                "C19 index mismatch"
            self.field_disc = int(d["fieldDisc"])
            assert self.field_disc == 44134557526850067085772155893365344863673826893970734616210386191930332078348959744, \
                "C19 fieldDisc mismatch vs pinned value"
            self.s_fin = [int(p) for p in d["descentPrimes"]]
            assert self.s_fin == [2, 3, 433, 467, 22259, 393611657377, 362510470041896853815854444840444253302767198698173], \
                f"C19 S_fin mismatch: {self.s_fin}"
            assert int(d["threshold"]) == 16, "C19 threshold"
            assert int(d["kerDim"]) == 6, "C19 kerDim"
            assert int(d["kerDimUpper"]) == 7, "C19 kerDimUpper"
            assert self.slack == int(d["threshold"]) - int(d["kerDimUpper"]) \
                == 9, "C19 honest slack"
            assert [int(p) for p in d["omittedModelBadPrimes"]] == [], \
                "C19 omittedModelBadPrimes"
            assert int(d["provenance"]["certifyMode"]) == 0, \
                "C19 certifyMode != 0 (GRH-conditional)"
            assert "fuCount" not in d and "clgpOrder" not in d, \
                "C19 export gained fuCount/clgpOrder: re-audit loader"
            assert len(d["ambientGeneratorCoeffs"]) == 52, \
                "C19 ambient generator count"
            raw = d["ambientGeneratorCoeffs"][: self.t]
            dens = {int(den) for gen in raw for _num, den in gen}
            assert dens == {1, 2}, f"C19 denominator set {sorted(dens)}"
        elif self.name == "t16":
            path = DRAFTS / "t16_selmer_fast_v3.json"
            text = path.read_text().strip()
            if text.startswith("json"):
                text = text[len("json"):].strip()
            d = json.loads(text)
            self.source = "drafts/t16_selmer_fast_v3.json"
            # Pinned from export at loader-add time (phi queue
            # grh_phi_t10_queue.md); honest slack = thr-kerDimUpper.
            assert int(d["t"]) == self.t == 16, "t16 t mismatch"
            assert int(d["degree"]) == self.deg == 31, \
                "t16 degree mismatch"
            assert int(d["index"]) == self.index == 32768, \
                "t16 index mismatch"
            self.field_disc = int(d["fieldDisc"])
            assert self.field_disc == -2173564357329844639464365295593288168704001206491035615968746274816, \
                "t16 fieldDisc mismatch vs pinned value"
            self.s_fin = [int(p) for p in d["descentPrimes"]]
            assert self.s_fin == [2, 3, 7, 101, 107, 8651143, 3093114177462977494686107993820441047204845537], \
                f"t16 S_fin mismatch: {self.s_fin}"
            assert int(d["threshold"]) == 13, "t16 threshold"
            assert int(d["kerDim"]) == 3, "t16 kerDim"
            assert int(d["kerDimUpper"]) == 5, "t16 kerDimUpper"
            assert self.slack == int(d["threshold"]) - int(d["kerDimUpper"]) \
                == 8, "t16 honest slack"
            assert [int(p) for p in d["omittedModelBadPrimes"]] == [], \
                "t16 omittedModelBadPrimes"
            assert int(d["provenance"]["certifyMode"]) == 0, \
                "t16 certifyMode != 0 (GRH-conditional)"
            self.fu_count = int(d["fuCount"])
            self.clgp_order = int(d["clgpOrder"])
            assert self.fu_count == 15, "t16 fuCount (computed)"
            assert self.clgp_order == 1, "t16 clgpOrder (computed)"
            assert len(d["ambientGeneratorCoeffs"]) == 56, \
                "t16 ambient generator count"
            raw = d["ambientGeneratorCoeffs"][: self.t]
            dens = {int(den) for gen in raw for _num, den in gen}
            assert dens == {1, 2}, f"t16 denominator set {sorted(dens)}"
        elif self.name == "t17":
            path = DRAFTS / "t17_selmer_fast_v3.json"
            text = path.read_text().strip()
            if text.startswith("json"):
                text = text[len("json"):].strip()
            d = json.loads(text)
            self.source = "drafts/t17_selmer_fast_v3.json"
            # Pinned from export at loader-add time (phi queue
            # grh_phi_t10_queue.md); honest slack = thr-kerDimUpper.
            assert int(d["t"]) == self.t == 17, "t17 t mismatch"
            assert int(d["degree"]) == self.deg == 33, \
                "t17 degree mismatch"
            assert int(d["index"]) == self.index == 65536, \
                "t17 index mismatch"
            self.field_disc = int(d["fieldDisc"])
            assert self.field_disc == 522804426171686496410312700728379592700970956723329740339655048035303424, \
                "t17 fieldDisc mismatch vs pinned value"
            self.s_fin = [int(p) for p in d["descentPrimes"]]
            assert self.s_fin == [2, 3, 3405562174779838581949267, 35742965420537345919218091786679028107], \
                f"t17 S_fin mismatch: {self.s_fin}"
            assert int(d["threshold"]) == 14, "t17 threshold"
            assert int(d["kerDim"]) == 5, "t17 kerDim"
            assert int(d["kerDimUpper"]) == 7, "t17 kerDimUpper"
            assert self.slack == int(d["threshold"]) - int(d["kerDimUpper"]) \
                == 7, "t17 honest slack"
            assert [int(p) for p in d["omittedModelBadPrimes"]] == [], \
                "t17 omittedModelBadPrimes"
            assert int(d["provenance"]["certifyMode"]) == 0, \
                "t17 certifyMode != 0 (GRH-conditional)"
            self.fu_count = int(d["fuCount"])
            self.clgp_order = int(d["clgpOrder"])
            assert self.fu_count == 16, "t17 fuCount (computed)"
            assert self.clgp_order == 1, "t17 clgpOrder (computed)"
            assert len(d["ambientGeneratorCoeffs"]) == 31, \
                "t17 ambient generator count"
            raw = d["ambientGeneratorCoeffs"][: self.t]
            dens = {int(den) for gen in raw for _num, den in gen}
            assert dens == {1, 2}, f"t17 denominator set {sorted(dens)}"
        elif self.name == "t12":
            path = DRAFTS / "t12_selmer_fast_v3.json"
            text = path.read_text().strip()
            if text.startswith("json"):
                text = text[len("json"):].strip()
            d = json.loads(text)
            self.source = "drafts/t12_selmer_fast_v3.json"
            # Pinned from export at loader-add time (phi queue
            # grh_phi_t10_queue.md); honest slack = thr-kerDimUpper.
            assert int(d["t"]) == self.t == 12, "t12 t mismatch"
            assert int(d["degree"]) == self.deg == 23, \
                "t12 degree mismatch"
            assert int(d["index"]) == self.index == 2048, \
                "t12 index mismatch"
            self.field_disc = int(d["fieldDisc"])
            assert self.field_disc == -2859857208793113001143831148670056952575819776, \
                "t12 fieldDisc mismatch vs pinned value"
            self.s_fin = [int(p) for p in d["descentPrimes"]]
            assert self.s_fin == [2, 3, 131, 1093, 1677323, 30156950740058633], \
                f"t12 S_fin mismatch: {self.s_fin}"
            assert int(d["threshold"]) == 9, "t12 threshold"
            assert int(d["kerDim"]) == 7, "t12 kerDim"
            assert int(d["kerDimUpper"]) == 7, "t12 kerDimUpper"
            assert self.slack == int(d["threshold"]) - int(d["kerDimUpper"]) \
                == 2, "t12 honest slack"
            assert [int(p) for p in d["omittedModelBadPrimes"]] == [], \
                "t12 omittedModelBadPrimes"
            assert int(d["provenance"]["certifyMode"]) == 0, \
                "t12 certifyMode != 0 (GRH-conditional)"
            self.fu_count = int(d["fuCount"])
            self.clgp_order = int(d["clgpOrder"])
            assert self.fu_count == 11, "t12 fuCount (computed)"
            assert self.clgp_order == 1, "t12 clgpOrder (computed)"
            assert len(d["ambientGeneratorCoeffs"]) == 39, \
                "t12 ambient generator count"
            raw = d["ambientGeneratorCoeffs"][: self.t]
            dens = {int(den) for gen in raw for _num, den in gen}
            assert dens == {1, 2}, f"t12 denominator set {sorted(dens)}"
        elif self.name == "t18":
            path = DRAFTS / "t18_selmer_fast_v3.json"
            text = path.read_text().strip()
            if text.startswith("json"):
                text = text[len("json"):].strip()
            d = json.loads(text)
            self.source = "drafts/t18_selmer_fast_v3.json"
            # Pinned from export at loader-add time (phi queue
            # grh_phi_t10_queue.md); honest slack = thr-kerDimUpper.
            assert int(d["t"]) == self.t == 18, "t18 t mismatch"
            assert int(d["degree"]) == self.deg == 35, \
                "t18 degree mismatch"
            assert int(d["index"]) == self.index == 131072, \
                "t18 index mismatch"
            self.field_disc = int(d["fieldDisc"])
            assert self.field_disc == -142997468586341842155743820156932888813287064522772721790703872598067711574016, \
                "t18 fieldDisc mismatch vs pinned value"
            self.s_fin = [int(p) for p in d["descentPrimes"]]
            assert self.s_fin == [2, 3, 179, 891571, 246392311046971547, 12692574480911494768673177], \
                f"t18 S_fin mismatch: {self.s_fin}"
            assert int(d["threshold"]) == 15, "t18 threshold"
            assert int(d["kerDim"]) == 11, "t18 kerDim"
            assert int(d["kerDimUpper"]) == 11, "t18 kerDimUpper"
            assert self.slack == int(d["threshold"]) - int(d["kerDimUpper"]) \
                == 4, "t18 honest slack"
            assert [int(p) for p in d["omittedModelBadPrimes"]] == [], \
                "t18 omittedModelBadPrimes"
            assert int(d["provenance"]["certifyMode"]) == 0, \
                "t18 certifyMode != 0 (GRH-conditional)"
            self.fu_count = int(d["fuCount"])
            self.clgp_order = int(d["clgpOrder"])
            assert self.fu_count == 17, "t18 fuCount (computed)"
            assert self.clgp_order == 1, "t18 clgpOrder (computed)"
            assert len(d["ambientGeneratorCoeffs"]) == 48, \
                "t18 ambient generator count"
            raw = d["ambientGeneratorCoeffs"][: self.t]
            dens = {int(den) for gen in raw for _num, den in gen}
            assert dens == {1, 2}, f"t18 denominator set {sorted(dens)}"
        elif self.name == "t9":
            path = DRAFTS / "t9_selmer_fast_v3.json"
            text = path.read_text().strip()
            if text.startswith("json"):
                text = text[len("json"):].strip()
            d = json.loads(text)
            self.source = "drafts/t9_selmer_fast_v3.json"
            # Pinned from export at loader-add time (phi queue
            # grh_phi_t10_queue.md); honest slack = thr-kerDimUpper.
            assert int(d["t"]) == self.t == 9, "t9 t mismatch"
            assert int(d["degree"]) == self.deg == 17, \
                "t9 degree mismatch"
            assert int(d["index"]) == self.index == 256, \
                "t9 index mismatch"
            self.field_disc = int(d["fieldDisc"])
            assert self.field_disc == 4411600840645067192929970356224, \
                "t9 fieldDisc mismatch vs pinned value"
            self.s_fin = [int(p) for p in d["descentPrimes"]]
            assert self.s_fin == [2, 3, 71, 131, 9311, 32939, 548201], \
                f"t9 S_fin mismatch: {self.s_fin}"
            assert int(d["threshold"]) == 6, "t9 threshold"
            assert int(d["kerDim"]) == 4, "t9 kerDim"
            assert int(d["kerDimUpper"]) == 4, "t9 kerDimUpper"
            assert self.slack == int(d["threshold"]) - int(d["kerDimUpper"]) \
                == 2, "t9 honest slack"
            assert [int(p) for p in d["omittedModelBadPrimes"]] == [], \
                "t9 omittedModelBadPrimes"
            assert int(d["provenance"]["certifyMode"]) == 0, \
                "t9 certifyMode != 0 (GRH-conditional)"
            self.fu_count = int(d["fuCount"])
            self.clgp_order = int(d["clgpOrder"])
            assert self.fu_count == 8, "t9 fuCount (computed)"
            assert self.clgp_order == 2, "t9 clgpOrder (computed)"
            assert len(d["ambientGeneratorCoeffs"]) == 32, \
                "t9 ambient generator count"
            raw = d["ambientGeneratorCoeffs"][: self.t]
            dens = {int(den) for gen in raw for _num, den in gen}
            assert dens == {1, 2}, f"t9 denominator set {sorted(dens)}"
        else:  # pragma: no cover - guarded by CLI choices
            raise ValueError(f"unknown field {self.name!r}")
        assert len(raw) == self.t, f"{self.name}: expected {self.t} generators"
        self.coeffs = []
        for gen in raw:
            assert len(gen) == self.deg, (
                f"{self.name}: coefficient vector length {len(gen)}"
                f" != degree {self.deg}")
            self.coeffs.append([Fraction(int(num), int(den))
                                for num, den in gen])


FIELDS = {
    "t4": FieldSpec("t4", t=4, index=8),
    "t5": FieldSpec("t5", t=5, index=16),
    "C7": FieldSpec("C7", t=7, index=64),
    "C13": FieldSpec("C13", t=13, index=1101824,
                     production=True, slack=8),
    "t10": FieldSpec("t10", t=10, index=512,
                     production=True, slack=5),
    "t11": FieldSpec("t11", t=11, index=1024,
                     production=True, slack=4),
    "t14": FieldSpec("t14", t=14, index=8192,
                     production=True, slack=5),    "t15": FieldSpec("t15", t=15, index=49152,
                     production=True, slack=7),
    "C19": FieldSpec("C19", t=19, index=262144,
                     production=True, slack=9),
    "t16": FieldSpec("t16", t=16, index=32768,
                     production=True, slack=8),
    "t17": FieldSpec("t17", t=17, index=65536,
                     production=True, slack=7),
    "t12": FieldSpec("t12", t=12, index=2048,
                     production=True, slack=2),
    "t18": FieldSpec("t18", t=18, index=131072,
                     production=True, slack=4),
    "t9": FieldSpec("t9", t=9, index=256,
                     production=True, slack=2),
}

# ------------------------------------------------- exact integer arithmetic


def bareiss_det(matrix: list[list[int]]) -> int:
    """Exact determinant by fraction-free Bareiss elimination."""
    n = len(matrix)
    a = [row[:] for row in matrix]
    sign = 1
    prev = 1
    for k in range(n - 1):
        if a[k][k] == 0:
            swap = next((i for i in range(k + 1, n) if a[i][k] != 0), None)
            if swap is None:
                return 0
            a[k], a[swap] = a[swap], a[k]
            sign = -sign
        for i in range(k + 1, n):
            for j in range(k + 1, n):
                a[i][j] = (a[i][j] * a[k][k] - a[i][k] * a[k][j]) // prev
            a[i][k] = 0
        prev = a[k][k]
    return sign * a[n - 1][n - 1]


def resultant_int(f: list[int], g: list[int]) -> int:
    """Res(f, g) for integer polys, ascending coeffs, via Sylvester.

    Matrix: deg(g) rows of f's descending coefficients shifted,
    then deg(f) rows of g's descending coefficients shifted.
    """
    def trim(p: list[int]) -> list[int]:
        p = list(p)
        while p and p[-1] == 0:
            p.pop()
        return p

    f, g = trim(f), trim(g)
    assert f and g, "resultant of zero polynomial"
    n, m = len(f) - 1, len(g) - 1
    size = n + m
    if size == 0:
        return 1
    fd, gd = f[::-1], g[::-1]
    rows: list[list[int]] = []
    for shift in range(m):
        row = [0] * size
        row[shift:shift + n + 1] = fd
        rows.append(row)
    for shift in range(n):
        row = [0] * size
        row[shift:shift + m + 1] = gd
        rows.append(row)
    return bareiss_det(rows)


def poly_disc_int(f: list[int]) -> int:
    """Discriminant of a monic integer polynomial, ascending coeffs."""
    n = len(f) - 1
    deriv = [i * f[i] for i in range(1, n + 1)]
    sign = -1 if (n * (n - 1) // 2) % 2 else 1
    return sign * resultant_int(f, deriv)


def norm_of(spec: FieldSpec, coeffs: list[Fraction]) -> Fraction:
    """Norm from K of the element with ascending rational coeffs.

    g is monic, so Norm(a) = Res(g, A) / L^deg with a = A/L,
    A integral, L = lcm of coefficient denominators.
    """
    lcm = 1
    for c in coeffs:
        lcm = lcm * c.denominator // gcd(lcm, c.denominator)
    big_a = [int(c * lcm) for c in coeffs]
    return Fraction(resultant_int(spec.g_coeffs(), big_a),
                    lcm ** spec.deg)


def prime_divisors(n: int) -> set[int]:
    n = abs(n)
    out: set[int] = set()
    d = 2
    while d * d <= n:
        if n % d == 0:
            out.add(d)
            while n % d == 0:
                n //= d
        d += 1 if d == 2 else 2
    if n > 1:
        out.add(n)
    return out


def primes_upto(pmax: int) -> list[int]:
    sieve = [True] * (pmax + 1)
    sieve[0:2] = [False, False]
    for i in range(2, int(pmax ** 0.5) + 1):
        if sieve[i]:
            sieve[i * i::i] = [False] * len(sieve[i * i::i])
    return [i for i, ok in enumerate(sieve) if ok]

# ------------------------------------------- rational polys mod g (controls)


def rat_mul_mod_g(spec: FieldSpec, a: list[Fraction],
                  b: list[Fraction]) -> list[Fraction]:
    """Product in K, returned as ascending coeffs of degree < deg g.

    Reduction uses z^n = -4*(z^(n-1) + ... + 1) for n = deg g.
    """
    n = spec.deg
    prod = [Fraction(0)] * (2 * n - 1)
    for i, ca in enumerate(a):
        if ca:
            for j, cb in enumerate(b):
                if cb:
                    prod[i + j] += ca * cb
    for k in range(2 * n - 2, n - 1, -1):
        c = prod[k]
        if c:
            for i in range(n):
                prod[k - n + i] -= 4 * c
    return prod[:n]


def rat_pow_mod_g(spec: FieldSpec, a: list[Fraction],
                  e: int) -> list[Fraction]:
    out = [Fraction(1)] + [Fraction(0)] * (spec.deg - 1)
    for _ in range(e):
        out = rat_mul_mod_g(spec, out, a)
    return out

# ------------------------------------------------- polynomials over F_p
# Ascending coefficient lists, trimmed; zero polynomial is [].


def fp_trim(a: list[int], p: int) -> list[int]:
    a = [c % p for c in a]
    while a and a[-1] == 0:
        a.pop()
    return a


def fp_add(a: list[int], b: list[int], p: int) -> list[int]:
    n = max(len(a), len(b))
    return fp_trim([(a[i] if i < len(a) else 0)
                    + (b[i] if i < len(b) else 0) for i in range(n)], p)


def fp_sub(a: list[int], b: list[int], p: int) -> list[int]:
    n = max(len(a), len(b))
    return fp_trim([(a[i] if i < len(a) else 0)
                    - (b[i] if i < len(b) else 0) for i in range(n)], p)


def fp_mul(a: list[int], b: list[int], p: int) -> list[int]:
    if not a or not b:
        return []
    out = [0] * (len(a) + len(b) - 1)
    for i, ca in enumerate(a):
        if ca:
            for j, cb in enumerate(b):
                out[i + j] = (out[i + j] + ca * cb) % p
    return fp_trim(out, p)


def fp_divmod(a: list[int], b: list[int], p: int) -> tuple[list[int], list[int]]:
    assert b, "polynomial division by zero"
    r = fp_trim(a, p)
    if len(r) < len(b):
        return [], r
    q = [0] * (len(r) - len(b) + 1)
    inv_lc = pow(b[-1], -1, p)
    while r and len(r) >= len(b):
        k = len(r) - len(b)
        c = r[-1] * inv_lc % p
        q[k] = c
        for j in range(len(b)):
            r[k + j] = (r[k + j] - c * b[j]) % p
        r = fp_trim(r, p)
    return fp_trim(q, p), r


def fp_mod(a: list[int], b: list[int], p: int) -> list[int]:
    return fp_divmod(a, b, p)[1]


def fp_monic(a: list[int], p: int) -> list[int]:
    if not a:
        return []
    inv = pow(a[-1], -1, p)
    return fp_trim([c * inv % p for c in a], p)


def fp_gcd(a: list[int], b: list[int], p: int) -> list[int]:
    a, b = fp_trim(a, p), fp_trim(b, p)
    while b:
        a, b = b, fp_mod(a, b, p)
    return fp_monic(a, p)


def fp_powmod(a: list[int], e: int, mod: list[int], p: int) -> list[int]:
    result = [1]
    base = fp_mod(a, mod, p)
    while e:
        if e & 1:
            result = fp_mod(fp_mul(result, base, p), mod, p)
        base = fp_mod(fp_mul(base, base, p), mod, p)
        e >>= 1
    return result


def fp_deriv(a: list[int], p: int) -> list[int]:
    return fp_trim([i * a[i] for i in range(1, len(a))], p)


def fp_pth_root(a: list[int], p: int) -> list[int]:
    """p-th root of a p-th power over F_p (Frobenius is identity)."""
    assert all(a[i] % p == 0 for i in range(len(a)) if i % p), \
        "not a p-th power"
    return fp_trim([a[i] for i in range(0, len(a), p)], p)


def fp_squarefree_parts(f: list[int], p: int) -> list[tuple[list[int], int]]:
    """[(squarefree part, multiplicity)] for monic f over F_p."""
    out: list[tuple[list[int], int]] = []
    deriv = fp_deriv(f, p)
    c = fp_gcd(f, deriv, p) if deriv else f
    w = fp_divmod(f, c, p)[0]
    mult = 1
    while w != [1]:
        y = fp_gcd(w, c, p)
        fac = fp_divmod(w, y, p)[0]
        if fac != [1]:
            out.append((fac, mult))
        mult += 1
        w = y
        c = fp_divmod(c, y, p)[0]
    if c != [1]:
        for fac, m in fp_squarefree_parts(fp_pth_root(c, p), p):
            out.append((fac, m * p))
    return out


def fp_equal_degree_split(f: list[int], d: int, p: int,
                          rng: random.Random) -> list[list[int]]:
    """Irreducible factors of squarefree f, all of degree d (odd p)."""
    if len(f) - 1 == d:
        return [f]
    while True:
        a = fp_trim([rng.randrange(p) for _ in range(len(f) - 1)], p)
        if not a:
            continue
        g = fp_gcd(a, f, p)
        if g == [1]:
            b = fp_powmod(a, (p ** d - 1) // 2, f, p)
            g = fp_gcd(fp_sub(b, [1], p), f, p)
        if 1 < len(g) < len(f):
            other = fp_divmod(f, g, p)[0]
            return (fp_equal_degree_split(g, d, p, rng)
                    + fp_equal_degree_split(other, d, p, rng))


def fp_factor_distinct(f: list[int], p: int) -> list[list[int]]:
    """Distinct monic irreducible factors of monic f over F_p.

    Deterministic: equal-degree splitting uses a fixed seed derived
    from p and f.  Sorted by (degree, coefficients).
    """
    f = fp_monic(f, p)
    rng = random.Random(20261219 * 1000003 + p * 9176 + len(f))
    factors: list[list[int]] = []
    for part, _mult in fp_squarefree_parts(f, p):
        remaining = part
        h = fp_mod([0, 1], part, p)  # x
        d = 1
        while remaining != [1] and len(remaining) - 1 >= 2 * d:
            h = fp_powmod(h, p, part, p)  # x^(p^d) mod part
            g = fp_gcd(fp_sub(h, [0, 1], p), remaining, p)
            if g != [1]:
                factors.extend(fp_equal_degree_split(g, d, p, rng))
                remaining = fp_divmod(remaining, g, p)[0]
            d += 1
        if remaining != [1]:
            factors.append(remaining)
    # Sanity: distinct, and each divides f.
    assert len({tuple(h) for h in factors}) == len(factors), \
        "duplicate irreducible factor"
    for h in factors:
        assert fp_mod(f, h, p) == [], "factor does not divide f"
    return sorted(factors, key=lambda h: (len(h), h))


def fp_is_irreducible(h: list[int], p: int) -> bool:
    """x^(p^i) gcd test for i = 1..deg(h)/2."""
    d = len(h) - 1
    if d < 1:
        return False
    cur = fp_mod([0, 1], h, p)
    for _ in range(d // 2):
        cur = fp_powmod(cur, p, h, p)
        if fp_gcd(fp_sub(cur, [0, 1], p), h, p) != [1]:
            return False
    return True

# ------------------------------------------------------------- symbol rows


def symbol_bit(coeffs: list[Fraction], h: list[int], p: int) -> int:
    """0 if (a / p_h) = +1, 1 if -1; raise on zero / non-+-1."""
    a_mod = fp_trim([c.numerator % p * pow(c.denominator, -1, p) % p
                     for c in coeffs], p)
    r = fp_mod(a_mod, h, p)
    if not r:
        raise ArithmeticError(
            f"a = 0 mod prime ideal above p={p}, h={h}: "
            "v_p(a) != 0 or bug -- aborting, column not dropped")
    s = fp_powmod(r, (p ** (len(h) - 1) - 1) // 2, h, p)
    if s == [1]:
        return 0
    if s == [p - 1]:
        return 1
    raise ArithmeticError(
        f"symbol at p={p}, h={h} is {s}, not +-1 -- aborting")


def f2_rank(masks: list[int]) -> int:
    basis: dict[int, int] = {}
    rank = 0
    for mask in masks:
        m = mask
        while m:
            pivot = m.bit_length() - 1
            if pivot in basis:
                m ^= basis[pivot]
            else:
                basis[pivot] = m
                rank += 1
                break
    return rank


class Row:
    def __init__(self, p: int, h: list[int], bits: tuple[int, ...]):
        self.p = p
        self.h = h
        self.bits = bits

    @property
    def mask(self) -> int:
        return sum(bit << i for i, bit in enumerate(self.bits))


def denom_prime_divisors(gens: list[list[Fraction]]) -> set[int]:
    out: set[int] = set()
    for gen in gens:
        for c in gen:
            out |= prime_divisors(c.denominator)
    return out


def prime_excluded(spec: FieldSpec, p: int,
                   denom_primes: set[int]) -> bool:
    """Row-prime exclusion: p = 2, p | index, p in S_fin, or p
    dividing a coefficient denominator.  For C13 this excludes
    p = 2, p = 269 (index and denominators), and all of S_fin
    (within Pmax = 2000: p = 3; the rest exceed the budget)."""
    return (p == 2 or spec.index % p == 0 or p in spec.s_fin
            or p in denom_primes)


def compute_rows(spec: FieldSpec, gens: list[list[Fraction]],
                 pmax: int) -> tuple[list[Row], int]:
    """Greedy rank-increasing symbol rows; returns (rows, last p scanned).

    Stops early once rank = number of columns (full rank); controls
    with a forced kernel direction scan the whole budget.
    """
    denom_primes = denom_prime_divisors(gens)
    g = spec.g_coeffs()
    rows: list[Row] = []
    basis: dict[int, int] = {}
    rank = 0
    last_scanned = 0
    for p in primes_upto(pmax):
        if prime_excluded(spec, p, denom_primes):
            continue
        last_scanned = p
        g_mod = fp_trim([c % p for c in g], p)
        for h in fp_factor_distinct(g_mod, p):
            bits = tuple(symbol_bit(gen, h, p) for gen in gens)
            row = Row(p, h, bits)
            m = row.mask
            while m:
                pivot = m.bit_length() - 1
                if pivot in basis:
                    m ^= basis[pivot]
                else:
                    basis[pivot] = m
                    rank += 1
                    rows.append(row)
                    break
            if rank == len(gens):
                return rows, last_scanned
    return rows, last_scanned


def verify_rows(spec: FieldSpec, gens: list[list[Fraction]],
                rows: list[Row]) -> int:
    """Recompute the certificate from g and the coefficients alone.

    Each kept row: h | g mod p, h irreducible, symbols recomputed;
    returns the F2 rank of the symbol vectors.
    """
    g = spec.g_coeffs()
    denom_primes = denom_prime_divisors(gens)
    for row in rows:
        assert not prime_excluded(spec, row.p, denom_primes), \
            f"kept row p={row.p} is excluded (2/index/S_fin/denominator)"
        g_mod = fp_trim([c % row.p for c in g], row.p)
        assert fp_mod(g_mod, row.h, row.p) == [], \
            f"kept h={row.h} does not divide g mod {row.p}"
        assert fp_is_irreducible(row.h, row.p), \
            f"kept h={row.h} mod {row.p} not irreducible"
        bits = tuple(symbol_bit(gen, row.h, row.p) for gen in gens)
        assert bits == row.bits, f"symbol mismatch at p={row.p} h={row.h}"
    return f2_rank([row.mask for row in rows])

# ---------------------------------------------------------------- controls


def control_generators(spec: FieldSpec,
                       control: str) -> list[list[Fraction]]:
    a = spec.coeffs
    if control == "positive":
        return a
    if control == "square-one":
        return [a[0], rat_pow_mod_g(spec, a[1], 2)] + a[2:]
    if control == "drop-one":
        return [a[0]] + a[2:]
    if control == "square-two":
        return [a[0], rat_pow_mod_g(spec, a[1], 2),
                rat_pow_mod_g(spec, a[2], 2)] + a[3:]
    if control == "cube-one":
        return [a[0], rat_pow_mod_g(spec, a[1], 3)] + a[2:]
    if control == "cube-all":
        return [rat_pow_mod_g(spec, gen, 3) for gen in a]
    raise ValueError(f"unknown control {control!r}")


CONTROLS = ("positive", "square-one", "drop-one", "square-two",
            "cube-one", "cube-all")


def expected_rank(t: int, control: str) -> int:
    return {"positive": t, "square-one": t - 1, "drop-one": t - 1,
            "square-two": t - 2, "cube-one": t, "cube-all": t}[control]

# -------------------------------------------------------------------- main


def provenance_asserts(spec: FieldSpec) -> list[Fraction]:
    """Plan section 3 asserts; returns the exact norms.  Stop on mismatch.

    Calibration fields also assert fu = t-1 and clgp trivial from
    their sources.  Production fields (C13) skip those two: the
    export carries no fuCount/clgpOrder and the computed values are
    GRH-conditional provenance only, which the phi bound does not
    need.  Row-prime exclusions are asserted for every field.
    """
    a = spec.coeffs
    assert len(a) == spec.t, \
        f"{spec.name}: {len(a)} generators != t = {spec.t}"
    assert all(len(gen) == spec.deg for gen in a), \
        f"{spec.name}: generator length != degree {spec.deg}"
    assert a[0] == [Fraction(-1)] + [Fraction(0)] * (spec.deg - 1), \
        f"{spec.name}: a_0 is not -1"
    if not spec.production:
        assert spec.fu_count == spec.t - 1, \
            f"{spec.name}: fu_count {spec.fu_count} != t-1 = {spec.t - 1}"
        assert spec.clgp_order == 1, \
            f"{spec.name}: clgp order {spec.clgp_order} != 1 (trivial)"
    norms = [norm_of(spec, gen) for gen in a]
    for i, nrm in enumerate(norms):
        assert nrm in (Fraction(1), Fraction(-1)), \
            f"{spec.name}: norm(a_{i}) = {nrm} != +-1"
    disc_g = poly_disc_int(spec.g_coeffs())
    assert disc_g == spec.field_disc * spec.index ** 2, (
        f"{spec.name}: disc(g) = {disc_g} != fieldDisc * index^2 = "
        f"{spec.field_disc} * {spec.index}^2")
    denom_primes = denom_prime_divisors(a)
    assert prime_excluded(spec, 2, denom_primes), \
        f"{spec.name}: p=2 not excluded"
    for p in prime_divisors(spec.index):
        assert prime_excluded(spec, p, denom_primes), \
            f"{spec.name}: p={p} dividing index not excluded"
    for p in spec.s_fin:
        assert prime_excluded(spec, p, denom_primes), \
            f"{spec.name}: p={p} in S_fin not excluded"
    for p in denom_primes:
        assert prime_excluded(spec, p, denom_primes), \
            f"{spec.name}: denominator prime p={p} not excluded"
    if spec.name == "C13":
        assert prime_excluded(spec, 269, denom_primes), \
            "C13: p=269 not excluded"
        assert denom_primes == {2, 269}, \
            f"C13 denominator primes {sorted(denom_primes)} != [2, 269]"
    return norms


def main(argv: list[str] | None = None) -> int:
    ap = argparse.ArgumentParser(description=__doc__.splitlines()[0])
    ap.add_argument("--pmax", type=int, default=500,
                    help="prime budget (pre-registered 500 calibration, "
                         "2000 for C13 production)")
    ap.add_argument("--fields", nargs="+", default=["t4", "t5", "C7"],
                    choices=sorted(FIELDS),
                    help="fields (default calibration t4 t5 C7; "
                         "C13 is production, requires --positive-only)")
    ap.add_argument("--positive-only", action="store_true",
                    help="run only the positive control (required for "
                         "C13; controls are a separate capped decision)")
    args = ap.parse_args(argv)
    production = [n for n in args.fields if FIELDS[n].production]
    if production and not args.positive_only:
        ap.error(f"production field(s) {','.join(production)} require "
                 "--positive-only (pre-registered run: --fields C13 "
                 "--pmax 2000 --positive-only, cap 300s)")
    if len(set(args.fields)) != len(args.fields):
        ap.error("--fields must not repeat a field")
    cap_s = 300 if production else 120
    controls = ("positive",) if args.positive_only else CONTROLS

    print(f"START delta_unit_legendre python={sys.version.split()[0]} "
          f"fields={','.join(args.fields)} Pmax={args.pmax} cap_s={cap_s} "
          f"positive_only={int(args.positive_only)}",
          flush=True)
    failures: list[str] = []
    positive_ranks: list[str] = []
    # (field, rank, rows_kept, pmax_used) for positive-only RESULTs.
    positive_results: list[tuple[str, int, int, int]] = []
    for name in args.fields:
        spec = FIELDS[name]
        spec.load()
        norms = provenance_asserts(spec)
        denom_primes = denom_prime_divisors(spec.coeffs)
        excluded_le = sorted(
            p for p in ({2} | prime_divisors(spec.index)
                        | set(spec.s_fin) | denom_primes)
            if p <= args.pmax)
        excluded_odd = [p for p in excluded_le if p != 2]
        fu = spec.fu_count if spec.fu_count >= 0 else "na_grh_conditional"
        clgp = (spec.clgp_order if spec.clgp_order >= 0
                else "na_grh_conditional")
        print(f"stage field={name} provenance source=\"{spec.source}\" "
              f"t={spec.t} deg={spec.deg} index={spec.index} "
              f"fieldDisc={spec.field_disc} disc_g_ok=1 "
              f"fu={fu} clgpOrder={clgp} "
              f"norms={[int(n) for n in norms]} "
              f"S_fin={spec.s_fin} denom_primes={sorted(denom_primes)} "
              f"excluded_le_Pmax={excluded_le} "
              f"excluded_odd_le_Pmax={excluded_odd}",
              flush=True)
        for control in controls:
            gens = control_generators(spec, control)
            rows, last_scanned = compute_rows(spec, gens, args.pmax)
            rank = verify_rows(spec, gens, rows)
            assert rank == len(rows), "greedy rows not independent"
            exp = expected_rank(spec.t, control)
            pmax_used = max((r.p for r in rows), default=0)
            if spec.production:
                # Partial rank is a bound, not a failure: only
                # provenance/symbol/re-verification misses fail (by
                # exception, before any RESULT).  Rank < t must
                # never be read as delta_unit > 0 or near-closure.
                ok = True
                status = "ok" if rank == exp else "partial_bound"
            else:
                ok = rank == exp
                status = "ok" if ok else "FAIL"
                if not ok:
                    failures.append(f"{name}/{control} rank {rank} != {exp}")
            if control == "positive":
                positive_ranks.append(f"{name}:{rank}/{spec.t}")
                positive_results.append((name, rank, len(rows), pmax_used))
            for row in rows:
                print(f"row field={name} control={control} p={row.p} "
                      f"h={row.h} bits={''.join(map(str, row.bits))}",
                      flush=True)
            if args.positive_only:
                cert = {"field": name, "t": spec.t, "rank": rank,
                        "dunit_hi": spec.t - rank, "Pmax": args.pmax,
                        "rows": [[r.p, r.h, list(r.bits)] for r in rows]}
                print(f"CERT_JSON {json.dumps(cert, separators=(',', ':'))}",
                      flush=True)
            print(f"stage field={name} control={control} rank={rank} "
                  f"expected={exp} cols={len(gens)} rows_kept={len(rows)} "
                  f"pmax_used={pmax_used} "
                  f"scanned_to={last_scanned} "
                  f"dunit_hi={spec.t - rank} "
                  f"status={status}", flush=True)
    if failures:
        print(f"RESULT delta_unit_legendre calibration FAIL "
              f"positive={','.join(positive_ranks)} "
              f"failures=\"{'; '.join(failures)}\" Pmax={args.pmax} "
              f"-- stop and diagnose, do not proceed past Step 1")
        print("EXIT:1")
        return 1
    if args.positive_only:
        for name, rank, nrows, pmax_used in positive_results:
            spec = FIELDS[name]
            slack = spec.slack if spec.slack is not None else "na"
            grh_class = "open" if spec.production else "certified"
            print(f"RESULT delta_unit {name} rank={rank} t={spec.t} "
                  f"dunit_hi={spec.t - rank} rows={nrows} "
                  f"pmax_used={pmax_used} GRH_class={grh_class} "
                  f"slack={slack}")
        print("EXIT:0")
        return 0
    print(f"RESULT delta_unit_legendre calibration PASS "
          f"positive={','.join(positive_ranks)} controls=exact "
          f"Pmax={args.pmax} delta_unit=0 on certified fields "
          f"(unit half only; delta_class untouched)")
    print("EXIT:0")
    return 0


if __name__ == "__main__":
    raise SystemExit(main())

# Friction footer
# - Trouble: calibration coefficients exist in three shapes (clean
#   JSON t4, log-embedded JSON t5, `json`-prefixed JSON C7) and C7's
#   export lacks fieldDisc/index, so a loader that assumes one shape
#   either crashes or, worse, calibrates on different generators
#   than the exporter used; a bare rank number is not evidence, and
#   delta_unit = 0 is quotable-sounding while delta_class remains
#   unbounded at the production fields.
# - Rule: per-field loader named with its source, provenance asserts
#   (a_0 = -1, norms +-1, fu/clgp, disc(g) = fieldDisc*index^2)
#   before any row; evidence is the printed (p, h, bits) certificate
#   rows, re-verified in-script (h | g, irreducible, symbols, rank);
#   controls formed exactly over Q with the same Pmax, expected
#   ranks t / t-1 / t-1 / t-2 / t / t, any miss = FAIL + stop;
#   every delta_unit claim travels with delta_class status.
# - Expected effect: phi is validated on certified delta = 0 fields
#   (or killed cheaply in pure Python) before any C13/t9+ production
#   run, and the certificate rows let a verifier recompute the bound
#   from g and the coefficients alone.
#
# Swarm11 loader patch (2026-12-20, grh_delta_next_exec.md):
# - Trouble: C13's export drops fuCount/clgpOrder, so reusing the
#   calibration provenance_asserts unchanged either crashes the
#   production run or tempts inventing fu=12/clgp=1 as if certified
#   (they are GRH-conditional; certify EXIT:124 @3600s, no rerun);
#   without a positive-only flag the default invocation would also
#   run deg-25 controls scanning the full Pmax, an unregistered
#   expensive run, and a rank-12 partial bound looks like progress
#   while closing nothing (GS payoff delta_class <= 8 = slack 8).
# - Rule: production fields are flagged in FieldSpec; C13 loader
#   asserts every pre-registered value (t/deg/index=2^12*269/
#   fieldDisc/S_fin/threshold/kerDim/slack=8/denominators
#   {1,2,269,538}/45 ambient/certifyMode=0/no fu-clgp keys) and
#   provenance_asserts skips fu/clgp only there, printing
#   na_grh_conditional; exclusions p=2, p|index (269), p in S_fin,
#   denominator primes are asserted in provenance, applied in
#   compute_rows, and re-asserted on kept rows in verify_rows;
#   C13 without --positive-only is a CLI error before any load;
#   positive-only RESULT is the pre-registered shape with
#   GRH_class=open slack=8 plus a CERT_JSON line, and rank < t is
#   status=partial_bound, never FAIL and never near-closure.
# - Expected effect: the one pre-registered 300s C13 run either
#   lands rank 13 / delta_unit = 0 (unit half only) making the GS
#   slot decisive, or reads an honest partial bound; no accidental
#   controls run, no invented certification, no label moves on a
#   half-result.  Loader patch itself runs no C13 production.
