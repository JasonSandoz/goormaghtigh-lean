#!/usr/bin/env python3
"""delta <= slack accounting calculator for H2 GRH removal (accounting only).

Sources (read 2026-12-19): drafts/grh_removal_plan.md,
drafts/grh_slack_next.md, drafts/status_2150.md, and for the
t4/t5 rows drafts/grh_delta_rest.md section 1 checked against
drafts/pari_20261219_t4_certify2.log,
drafts/pari_20261219_t5_certify.log and the t4/t5 Selmer logs
(kerDim/threshold/disc).  Slack table and certify status below
are transcribed from those sheets/logs; re-check the logs
before quoting any row -- status moves, and this file does not
read logs.

WHAT THIS FILE IS
  Pure-Python bookkeeping for the ambient-defect accounting of
  grh_removal_plan.md section 2:

      delta = delta_class + delta_unit
      delta_class = dim Cl_S(K)[2]_true - dim Cl_S(K)[2]_computed
      delta_unit  = 2-part defect of computed S-units in true
                    S-units mod squares
      rank-bound route closes (per field) iff delta <= slack,
      slack = (t - 3) - kerDim.

  Each half is an interval [lo, hi] (hi=None means UNBOUNDED) with
  provenance and explicit conditions.  The calculator combines
  intervals, reports the remaining budget for the other half, and
  distinguishes three very different "open" states: bound too weak,
  no bound at all, and slack absorption proved impossible for the
  current ambient (lo > slack).

WHAT THIS FILE IS NOT
  * No certify claims.  Nothing here runs PARI/Sage/Lean, and no
    output of this file upgrades any field's GRH label.  Encoded
    certify outcomes are transcriptions of the status sheets.
  * A certify timeout (EXIT:124) is NO bound, in either direction.
    It is encoded as unbounded, never as evidence delta is large.
  * Quotient certify bnfcertify(bnf,1)=1 would pay the class half
    only (delta_class = 0); it is never "field certified".  As of
    the sheets read, no quotient=1 is on record: C13 quotient
    EXIT:124 @3600s, t9 quotient had START + clgp 2 and no RESULT
    at last read.  Both are encoded unbounded; update the row only
    from a log with a RESULT line.
  * Slack alone does not close the Stoll sigma route: that needs
    delta = 0 or a per-field proof that missing ambient directions
    cannot break cond1 (grh_removal_plan.md section 2).  The sigma
    verdict below enforces this; a delta<=slack "close" is always
    labelled rank-bound route.
  * The Golod-Shafarevich numbers are a conditional scenario
    (2-tower finiteness unproved), never a default bound.  See
    gs_class_bound(); its output carries its conditions and the
    verdict machinery refuses to call it unconditional.
  * Accounting assumes the computed ambient injects into the true
    ambient (bridge B1/B2a debt).  Rows not settled by full certify
    are marked provisional until injection_proved=True is passed.
    A negative delta interval is treated as an injection alarm,
    not clamped to zero.
  * Iso-completion rows (C19 1, t16 2, t17 2) are a separate debt.
    ker_dim_upper (iso rows deleted) is carried alongside ker_dim;
    neither debt pays the other.  HONEST SLACK is the default
    everywhere (table, budgets, --what-if, GS scenario): slack on
    ker_dim_upper, i.e. t16 8 (not nominal 10), t17 7 (not 9),
    C19 9 (not 10).  Nominal slack is shown only parenthetically
    / under --nominal-slack, and becomes quotable only when the
    iso rows land.  A bound that closes only on nominal slack
    (e.g. GS d<=10 at t16/C19) closes nothing yet.
  * t4/t5 delta = 0 is certify-closed (full cert=1 RESULT lines,
    clgp 1, fu 3/4, slack 0 both), but that is the class/unit
    side only: their v1 Selmer exports failed the schema-v2
    generic verifier gate (drafts/t45_verify_report.md) and the
    certify result is not merged in-export, so "t4/t5
    unconditional" is not yet verifier-backed wording.  The
    first t4 certify log (stack warning + EXIT:0, no RESULT) is
    discarded evidence; t4_certify2.log is the sole t4 record.

TOY-CALIBRATION SPEC (C7 / t6 / t8) -- for any proposed delta test
  Applies to a 2-saturation check, an index prime-divisor bound, or
  any other primitive claiming to bound delta_unit (or delta_class)
  at t9 and above.  No large-field claim without this calibration
  (grh_slack_next.md section 2).  This file specifies the protocol
  and simulates its lattice arithmetic in pure Python
  (toy_delta_unit / calibration_cases); running it against real
  bnfs is main-agent serialised CAS work, not done here.

  Calibration fields: C7, t6, t8 -- the three fields with full
  bnfcertify=1 on record, hence known delta = 0 (both halves).
  t6 is the sharp case: slack 0, so exactness was required.

  Protocol per field, before any test is trusted:
    1. Provenance assert: bnf = bnfinit(g, 1); printed clgp and #fu
       match the Selmer log values for that field (t6 clgp 1 fu 5;
       t8 clgp 1 fu 7; C7 clgp 1, fu from its Selmer log -- not in
       the sheets read, read it, do not guess).  Mismatch = stop;
       do not calibrate on a different bnf than the exporter used.
    2. Log self-describes: tool + version that actually ran, exact
       command/flags, cap, START/stage/RESULT, EXIT.  Missing
       RESULT = failure even on EXIT:0.
    3. Positive control: unmodified computed units must return
       delta_unit hi = 0.  (A class-half test must likewise return
       delta_class hi = 0; all three fields have trivial clgp.)
    4. Negative controls (perturb the computed unit group, rerun):
         a. drop one fundamental unit        -> must detect lo >= 1
         b. replace a generator u by u^2     -> must detect lo >= 1
         c. drop / square two independent    -> must detect lo >= 1
            generators                          (lo = 2 ideal)
       A test that still reports hi = 0 on any of these is broken
       or is measuring something other than the 2-part defect.
    5. Odd-index control: replace a generator u by u^3 (index
       gains a factor 3, 2-part unchanged) -> must still return
       hi = 0.  This separates "index > 1" from "delta_unit > 0";
       a test that flags it is an index test, not a delta test,
       and its large-field failures would prove nothing.
    6. Torsion: state explicitly whether the -1 coordinate is in
       the mod-squares space being tested; the toy model here is
       free-part only.  Mixing conventions between calibration and
       production invalidates the calibration.
    7. Acceptance: all positive + odd controls pass and all
       negative controls are detected, on all three fields, before
       the test is run at t9+.  Any failure = stop and diagnose;
       do not average over fields or proceed on the passing subset.
    8. Production claim shape: report [lo, hi] for the half tested,
       combine here against slack, name the route.  E.g. t9 (if
       quotient=1 ever lands) needs delta_unit hi <= 2; t10 needs
       delta_class hi + delta_unit hi <= 5.  "Test passed" without
       the interval and slack is not a claim.

Usage:
  python3 drafts/grh_delta_unit.py              # table + budgets (honest slack)
  python3 drafts/grh_delta_unit.py --nominal-slack  # nominal, iso rows assumed
  python3 drafts/grh_delta_unit.py --what-if t10 --dclass 2 --dunit 3
  python3 drafts/grh_delta_unit.py --gs         # conditional GS scenario
  python3 drafts/grh_delta_unit.py --calibration
  python3 drafts/grh_delta_unit.py --self-test  # light tests, no CAS
"""

from __future__ import annotations

import argparse
import sys
from dataclasses import dataclass, field as dc_field

# ---------------------------------------------------------------- intervals


@dataclass(frozen=True)
class HalfBound:
    """Interval bound [lo, hi] on one half of delta.

    hi=None means unbounded (no bound known).  `conditions` lists
    hypotheses the bound depends on (e.g. tower finiteness); a bound
    with conditions can never yield an unconditional verdict.
    """

    lo: int = 0
    hi: int | None = None
    provenance: str = "unbounded: no bound on record"
    conditions: tuple[str, ...] = ()

    def __post_init__(self) -> None:
        if self.lo < 0:
            raise ValueError(
                "negative delta lo: computed ambient has directions the "
                "true ambient lacks -- injection alarm, do not clamp"
            )
        if self.hi is not None and self.hi < self.lo:
            raise ValueError(f"empty interval [{self.lo}, {self.hi}]")

    @property
    def exact_zero(self) -> bool:
        return self.hi == 0

    def describe(self) -> str:
        hi = "inf" if self.hi is None else str(self.hi)
        s = f"[{self.lo},{hi}]"
        if self.conditions:
            s += " cond(" + "; ".join(self.conditions) + ")"
        return s


UNBOUNDED = HalfBound()


def exact_zero(provenance: str) -> HalfBound:
    return HalfBound(0, 0, provenance)


def at_most(hi: int, provenance: str, conditions: tuple[str, ...] = ()) -> HalfBound:
    return HalfBound(0, hi, provenance, conditions)


def at_least(lo: int, provenance: str) -> HalfBound:
    """Detected defect with no upper bound (e.g. failed saturation)."""
    return HalfBound(lo, None, provenance)


# ---------------------------------------------------------------- field table
# Transcribed from grh_removal_plan.md section 1 (inventory),
# grh_slack_next.md section 0 and status_2150.md (certify outcomes).
# fu is recorded only where a sheet states it; None = not in sheets.


@dataclass(frozen=True)
class FieldRow:
    name: str
    eff_t: int  # threshold = eff_t - 3; C7/C13/C19 act as t=7/13/19
    deg: int
    log10_disc: float
    ker_dim: int
    ker_dim_upper: int  # iso rows deleted; = ker_dim if none owed
    clgp_order_computed: int
    fu: int | None
    certify_status: str
    delta_class: HalfBound = UNBOUNDED
    delta_unit: HalfBound = UNBOUNDED
    full_certify: bool = False  # full bnfcertify=1 on record => delta=0

    @property
    def threshold(self) -> int:
        return self.eff_t - 3

    @property
    def slack(self) -> int:
        """Nominal slack (ker_dim as exported, iso rows assumed)."""
        return self.threshold - self.ker_dim

    @property
    def slack_upper_ker(self) -> int:
        """Slack quoted on ker_dim_upper (honest until iso rows land)."""
        return self.threshold - self.ker_dim_upper

    @property
    def honest_slack(self) -> int:
        """Default quotable slack: ker_dim_upper basis.

        Equals nominal slack except at iso-debt fields, where it
        is strictly smaller: t16 8<10, t17 7<9, C19 9<10.
        """
        return self.slack_upper_ker

    @property
    def nominal_slack(self) -> int:
        return self.slack


_FULL = "full bnfcertify=1 on record (status_2150/grh_slack_next): delta=0"

FIELDS: tuple[FieldRow, ...] = (
    # t4/t5: certify-closed delta=0 at slack 0 (grh_delta_rest.md
    # section 1; RESULT lines in the certify logs named below).
    # Verifier/schema-v2 merge still owed -- see module docstring;
    # delta closure does not by itself make the exports
    # verifier-backed.
    FieldRow("t4", 4, 7, 8.6, 1, 1, 1, 3,
             "full cert=1, pari_20261219_t4_certify2.log RESULT "
             "clgp=1 fu=3 total_ms=41; delta=0; schema-v2 verifier "
             "merge owed (v1 export FAIL, t45_verify_report.md); "
             "first t4_certify.log no-RESULT, discarded",
             exact_zero("full cert=1 t4_certify2.log RESULT: delta=0"),
             exact_zero("full cert=1 t4_certify2.log RESULT: delta=0"),
             full_certify=True),
    FieldRow("t5", 5, 9, 12.6, 2, 2, 1, 4,
             "full cert=1, pari_20261219_t5_certify.log RESULT "
             "clgp=1 fu=4 total_ms=151; delta=0; schema-v2 verifier "
             "merge owed (v1 export FAIL, t45_verify_report.md)",
             exact_zero("full cert=1 t5_certify.log RESULT: delta=0"),
             exact_zero("full cert=1 t5_certify.log RESULT: delta=0"),
             full_certify=True),
    FieldRow("t6", 6, 11, 15.9, 3, 3, 1, 5,
             "full certify=1, EXIT:0 <1s; unconditional",
             exact_zero(_FULL), exact_zero(_FULL), full_certify=True),
    FieldRow("C7", 7, 13, 21.3, 1, 1, 1, None,
             "full certify=1 in 3.8s; unconditional",
             exact_zero(_FULL), exact_zero(_FULL), full_certify=True),
    FieldRow("t8", 8, 15, 25.9, 3, 3, 1, 7,
             "full certify=1, EXIT:0; unconditional",
             exact_zero(_FULL), exact_zero(_FULL), full_certify=True),
    FieldRow("t9", 9, 17, 30.7, 4, 4, 2, 8,
             "full EXIT:124 @900s; quotient no RESULT at last read "
             "(START + clgp 2 only) -- both halves unbounded"),
    FieldRow("t10", 10, 19, 35.5, 2, 2, 1, 9,
             "full EXIT:124 @900s -- unbounded"),
    FieldRow("t11", 11, 21, 40.4, 4, 4, 1, 10,
             "full EXIT:124 @900s -- unbounded"),
    FieldRow("t12", 12, 23, 45.5, 7, 7, 1, 11,
             "full EXIT:124 @900s -- unbounded"),
    FieldRow("C13", 13, 25, 45.7, 2, 2, 1, None,
             "full + quotient EXIT:124 @3600s, no-rerun -- unbounded"),
    FieldRow("t14", 14, 27, 55.8, 6, 6, 1, None, "unattempted -- unbounded"),
    FieldRow("t15", 15, 29, 60.1, 5, 5, 1, None, "unattempted -- unbounded"),
    FieldRow("t16", 16, 31, 66.3, 3, 5, 1, None,
             "unattempted -- unbounded; 2 iso rows separate debt"),
    FieldRow("t17", 17, 33, 71.7, 5, 7, 1, None,
             "unattempted -- unbounded; 2 iso rows separate debt"),
    FieldRow("t18", 18, 35, 77.2, 11, 11, 1, None, "unattempted -- unbounded"),
    FieldRow("C19", 19, 37, 82.6, 6, 7, 1, None,
             "unattempted -- unbounded; 1 iso row separate debt; t19 reuses"),
)

BY_NAME = {r.name: r for r in FIELDS}
# Sheet slacks (NOMINAL, ker_dim basis), asserted against
# recomputation in the self-test so a transcription slip in
# ker_dim/threshold cannot pass silently.  t4/t5 from
# grh_delta_rest.md section 1 / Selmer logs (slack 0 both).
SHEET_SLACK = {"t4": 0, "t5": 0, "t6": 0, "C7": 3, "t8": 2, "t9": 2,
               "t10": 5, "t11": 4, "t12": 2, "C13": 8, "t14": 5,
               "t15": 7, "t16": 10, "t17": 9, "t18": 4, "C19": 10}
# Honest slacks (ker_dim_upper basis): the default quotable
# budget.  Differ from nominal only at iso-debt fields.
HONEST_SLACK = {"t4": 0, "t5": 0, "t6": 0, "C7": 3, "t8": 2, "t9": 2,
                "t10": 5, "t11": 4, "t12": 2, "C13": 8, "t14": 5,
                "t15": 7, "t16": 8, "t17": 7, "t18": 4, "C19": 9}
# Full-certify delta=0 on record.  t4/t5 carry the verifier-merge
# caveat above; C7/t6/t8 are the original calibration trio.
CERTIFIED_FIELDS = ("t4", "t5", "t6", "C7", "t8")


# ---------------------------------------------------------------- verdicts


@dataclass(frozen=True)
class Verdict:
    field: str
    slack: int
    delta_lo: int
    delta_hi: int | None  # None = unbounded
    conditions: tuple[str, ...]
    rank_bound: str
    sigma: str
    budget_for_unit: int | None  # max delta_unit hi that still closes
    budget_for_class: int | None  # max delta_class hi that still closes
    notes: tuple[str, ...] = dc_field(default_factory=tuple)


def assess(row: FieldRow,
           delta_class: HalfBound | None = None,
           delta_unit: HalfBound | None = None,
           *,
           injection_proved: bool = False,
           sigma_immunity_proved: bool = False,
           use_ker_upper: bool = True) -> Verdict:
    """Combine half-bounds (default: the row's on-record bounds).

    use_ker_upper defaults True = HONEST slack (ker_dim_upper);
    pass False only to quote nominal slack, which at t16/t17/C19
    assumes iso rows that have not landed.
    injection_proved: computed ambient injects into true ambient
    (bridge B1/B2a).  Full-certify rows do not need it (computed =
    true); every other closing verdict is PROVISIONAL without it.
    sigma_immunity_proved: per-field proof that missing ambient
    directions cannot break cond1; the only alternative to delta=0
    for the sigma route.
    """
    dc = row.delta_class if delta_class is None else delta_class
    du = row.delta_unit if delta_unit is None else delta_unit
    slack = row.slack_upper_ker if use_ker_upper else row.slack
    lo = dc.lo + du.lo
    hi = None if (dc.hi is None or du.hi is None) else dc.hi + du.hi
    conditions = dc.conditions + du.conditions
    notes: list[str] = []

    budget_unit = None if dc.hi is None else slack - dc.hi
    budget_class = None if du.hi is None else slack - du.hi
    if budget_unit is not None and budget_unit < 0:
        notes.append("class bound alone already exceeds slack")
    if budget_class is not None and budget_class < 0:
        notes.append("unit bound alone already exceeds slack")

    provisional = not (injection_proved or row.full_certify)
    suffix = " (PROVISIONAL: ambient injection unproved)" if provisional else ""

    if lo > slack:
        rank = (f"SLACK ABSORPTION IMPOSSIBLE for current ambient: "
                f"delta >= {lo} > slack {slack}; enlarge ambient / "
                f"recompute, do not seek a better bound")
    elif hi is None:
        rank = (f"OPEN-UNBOUNDED: delta in [{lo},inf], slack {slack} "
                f"is headroom, not progress")
    elif hi <= slack:
        if conditions:
            rank = (f"CLOSED-CONDITIONAL (rank-bound) on "
                    f"{'; '.join(conditions)}: delta <= {hi} <= slack {slack}")
        else:
            rank = (f"CLOSED (rank-bound): delta <= {hi} <= slack {slack}"
                    + suffix)
    else:
        rank = (f"OPEN: bound delta <= {hi} exceeds slack {slack} "
                f"by {hi - slack}; bound too weak, not a disproof")

    if hi == 0 and not conditions:
        sigma = "CLOSED (sigma): delta = 0" + suffix
    elif sigma_immunity_proved and hi is not None and not conditions:
        sigma = (f"CLOSED (sigma): delta <= {hi} with cond1-immunity "
                 f"proof on record" + suffix)
    elif hi is not None and hi <= slack and not conditions:
        sigma = (f"OPEN (sigma): delta <= {hi} <= slack closes "
                 f"rank-bound only; sigma needs delta=0 or "
                 f"cond1-immunity")
    else:
        sigma = "OPEN (sigma): no delta=0 / cond1-immunity evidence"

    return Verdict(row.name, slack, lo, hi, conditions, rank, sigma,
                   budget_unit, budget_class, tuple(notes))


# ------------------------------------------------- bound constructors (helpers)
# Each returns an UPPER bound on a half of delta under stated
# hypotheses.  None of these run CAS; the caller supplies numbers
# from a log/citation and owns their provenance.


def v2(n: int) -> int:
    if n <= 0:
        raise ValueError("v2 needs a positive integer")
    return (n & -n).bit_length() - 1


def delta_unit_from_index(index: int, provenance: str) -> HalfBound:
    """Bound delta_unit from the unit index [U : U_computed] = index.

    delta_unit <= v2(index): the extra mod-squares directions live
    in the 2-part of U/U_computed.  This is an upper bound, not an
    equality (index 4 from squaring twice along one generator gives
    delta_unit 1 < v2 = 2).  Odd index => delta_unit = 0 exactly.
    Caller must have proved the index (or an upper bound for its
    2-part -- pass 2**k for a proved v2 <= k); a GRH-computed index
    proves nothing here.
    """
    return at_most(v2(index), provenance)


def delta_class_from_dim_bound(dim_cl2_true_hi: int, dim_cl2_computed: int,
                               provenance: str,
                               conditions: tuple[str, ...] = ()) -> HalfBound:
    """delta_class <= dim Cl_S[2]_true_hi - dim Cl_S[2]_computed.

    dim_cl2_computed is 0 for every field here except t9 (=1, clgp
    order 2 already inside the computed ambient).  A negative result
    means the claimed true-dim bound contradicts the computed group:
    injection alarm, raised rather than clamped.
    """
    hi = dim_cl2_true_hi - dim_cl2_computed
    if hi < 0:
        raise ValueError(
            f"true dim bound {dim_cl2_true_hi} < computed dim "
            f"{dim_cl2_computed}: inconsistent inputs / injection alarm")
    return at_most(hi, provenance, conditions)


def dim_cl2_from_invariants(invariants: tuple[int, ...]) -> int:
    """dim Cl[2] from invariant factors: count of even factors."""
    if any(d <= 1 for d in invariants):
        raise ValueError("invariant factors must exceed 1")
    return sum(1 for d in invariants if d % 2 == 0)


def quotient_certify_bound(result: int | None, provenance: str) -> HalfBound:
    """Class half from bnfcertify(bnf,1).

    result=1 => true Cl is a quotient of computed => delta_class=0
    (t9: dim Cl[2] <= 1 as computed).  Timeout / no RESULT (None) or
    any other value => unbounded.  Never pays the unit half.
    """
    if result == 1:
        return exact_zero(provenance + " [quotient=1: class half only]")
    return HalfBound(0, None, provenance + " [no quotient=1: no bound]")


def saturation_bound(passed: bool | None, provenance: str,
                     detected_lo: int = 1) -> HalfBound:
    """Unit half from a 2-saturation check of computed S-units.

    passed=True => delta_unit=0.  passed=False => a missing
    direction exists: lo >= detected_lo, hi still unbounded (iterate
    saturation to count).  None (not run / timed out) => unbounded.
    Only meaningful after C7/t6/t8 toy calibration (see docstring).
    """
    if passed is True:
        return exact_zero(provenance + " [2-saturated]")
    if passed is False:
        return at_least(detected_lo,
                        provenance + " [not 2-saturated: defect detected]")
    return HalfBound(0, None, provenance + " [not run: no bound]")


def gs_class_bound(row: FieldRow) -> HalfBound:
    """Golod-Shafarevich scenario bound -- CONDITIONAL, not a bound
    on record.  Signature (1, t-1): finite 2-tower => d^2 < 4(d+t)
    for d = dim Cl_K[2].  Using d as a delta_class bound additionally
    assumes delta_class <= d (computed dim >= 0, S-class shaving
    unquantified) and says nothing about delta_unit.  Tower
    finiteness is unproved at these root discriminants; never quote
    the number without that hypothesis in the same sentence.
    """
    t = row.eff_t
    d = 0
    while (d + 1) * (d + 1) < 4 * (d + 1 + t):
        d += 1
    return at_most(d, f"GS d<={d} at t={t} (scenario only)",
                   conditions=("2-tower finiteness (unproved)",
                               "delta_class <= dim Cl_K[2] identification"))


# ------------------------------------------------------- toy lattice calibration
# Free-part model: U = Z^r, U/U^2 = F2^r.  Computed subgroup given by
# generator exponent vectors; its mod-squares image is their F2-span,
# so delta_unit(toy) = r - rank_F2(generators mod 2), exactly.
# Torsion (-1) coordinate excluded -- see spec item 6.


def rank_f2(vectors: list[tuple[int, ...]]) -> int:
    rows = []
    for v in vectors:
        mask = 0
        for i, x in enumerate(v):
            if x % 2:
                mask |= 1 << i
        rows.append(mask)
    rank = 0
    while rows:
        pivot = max(rows, key=lambda m: m.bit_length())
        if pivot == 0:
            break
        rows = [m ^ pivot if (m >> (pivot.bit_length() - 1)) & 1 else m
                for m in rows if m != pivot]
        rank += 1
    return rank


def toy_delta_unit(generators: list[tuple[int, ...]], rank: int) -> int:
    if any(len(g) != rank for g in generators):
        raise ValueError("generator length must equal unit rank")
    return rank - rank_f2(generators)


@dataclass(frozen=True)
class CalibrationCase:
    name: str
    generators: list[tuple[int, ...]]
    rank: int
    expected_delta: int
    kind: str  # positive / negative / odd-index


def calibration_cases(rank: int) -> list[CalibrationCase]:
    """Toy versions of spec items 3-5 at a given unit rank r >= 2.

    Real calibration replaces the identity generators by each field's
    computed fundamental units (C7/t6/t8, known delta=0) and applies
    the same perturbations in the bnf; expected deltas are identical.
    """
    if rank < 2:
        raise ValueError("need rank >= 2 for two-generator controls")
    e = [tuple(1 if i == j else 0 for i in range(rank)) for j in range(rank)]
    scaled = lambda g, k: tuple(k * x for x in g)  # noqa: E731
    return [
        CalibrationCase("positive: unmodified", e, rank, 0, "positive"),
        CalibrationCase("negative: drop one unit", e[1:], rank, 1, "negative"),
        CalibrationCase("negative: square one generator",
                        [scaled(e[0], 2)] + e[1:], rank, 1, "negative"),
        CalibrationCase("negative: drop two units", e[2:], rank, 2, "negative"),
        CalibrationCase("negative: square two generators",
                        [scaled(e[0], 2), scaled(e[1], 2)] + e[2:],
                        rank, 2, "negative"),
        CalibrationCase("odd-index: cube one generator (index x3)",
                        [scaled(e[0], 3)] + e[1:], rank, 0, "odd-index"),
        CalibrationCase("odd-index: cube all generators",
                        [scaled(g, 3) for g in e], rank, 0, "odd-index"),
        CalibrationCase("mixed: square one, cube another",
                        [scaled(e[0], 2), scaled(e[1], 3)] + e[2:],
                        rank, 1, "negative"),
    ]


CALIBRATION_FIELDS = ("C7", "t6", "t8")  # full certify=1, delta known 0


# ------------------------------------------------------------------- reporting


def format_table(use_ker_upper: bool = True) -> str:
    basis = ("HONEST slack (kerDimUpper; nominal in iso-debt lines)"
             if use_ker_upper else
             "NOMINAL slack (kerDim; iso rows assumed -- NOT quotable "
             "at t16/t17/C19 until they land)")
    lines = [
        "delta <= slack accounting (sheets/logs read 2026-12-19;",
        "accounting only -- no certify claim is made or upgraded here)",
        f"slack basis: {basis}",
        f"{'field':<5} {'deg':>3} {'log10|dK|':>9} {'ker':>4} {'thr':>3} "
        f"{'slack':>5}  {'d_class':<9} {'d_unit':<9} verdict (rank-bound / sigma)",
    ]
    for row in FIELDS:
        v = assess(row, use_ker_upper=use_ker_upper)
        ker = row.ker_dim_upper if use_ker_upper else row.ker_dim
        lines.append(
            f"{row.name:<5} {row.deg:>3} {row.log10_disc:>9.1f} {ker:>4} "
            f"{row.threshold:>3} {v.slack:>5}  "
            f"{row.delta_class.describe():<9} {row.delta_unit.describe():<9} "
            f"{v.rank_bound} | {v.sigma}")
        lines.append(f"      certify: {row.certify_status}")
        if row.ker_dim_upper != row.ker_dim:
            lines.append(
                f"      iso debt: kerDim {row.ker_dim} / kerDimUpper "
                f"{row.ker_dim_upper}; honest slack "
                f"{row.honest_slack}, nominal slack "
                f"{row.nominal_slack} (nominal quotable only once "
                f"iso rows land); separate from GRH debt")
        if v.budget_for_unit is not None and not row.full_certify:
            lines.append(
                f"      budget: delta_unit hi <= {v.budget_for_unit} "
                f"closes rank-bound given current class bound")
    return "\n".join(lines)


def format_gs_scenario() -> str:
    lines = ["GS scenario (CONDITIONAL on unproved 2-tower finiteness;",
             "bounds dim Cl_K[2], not delta; delta_unit untouched;",
             "headroom vs HONEST slack, nominal in parentheses):"]
    for row in FIELDS:
        if row.full_certify:
            continue
        b = gs_class_bound(row)
        v = assess(row, delta_class=b)  # honest slack; unit unbounded
        nom = (f" (nominal {row.nominal_slack}, headroom "
               f"{row.nominal_slack - (b.hi or 0):+d})"
               if row.nominal_slack != row.honest_slack else "")
        lines.append(
            f"  {row.name:<4} honest slack {row.honest_slack:>2}{nom}  "
            f"GS d <= {b.hi}  "
            f"class-half headroom {row.honest_slack - (b.hi or 0):+d}  "
            f"-> {v.rank_bound}")
    lines.append("Even where headroom >= 0 this closes nothing: "
                 "conditions unproved and delta_unit unbounded.")
    return "\n".join(lines)


def format_calibration() -> str:
    lines = ["Toy-calibration spec summary (full spec in module docstring):",
             f"  fields: {', '.join(CALIBRATION_FIELDS)} "
             f"(full bnfcertify=1, known delta=0; t6 slack 0 = sharp case)",
             "  provenance assert clgp/#fu vs Selmer log; bnfinit(g,1);",
             "  log tool/version/command/cap/START/stage/RESULT/EXIT.",
             "  Toy lattice cases (free part, delta = r - rank_F2):"]
    for rank in (5, 7):  # t6 fu=5, t8 fu=7 on record
        for c in calibration_cases(rank):
            got = toy_delta_unit(c.generators, c.rank)
            lines.append(f"    r={rank} {c.name:<45} expected "
                         f"{c.expected_delta} toy {got} "
                         f"{'ok' if got == c.expected_delta else 'MISMATCH'}")
    lines.append("  Acceptance: positive + odd-index controls hi=0 and "
                 "all negative controls detected, on all three fields, "
                 "before any t9+ claim.")
    return "\n".join(lines)


# ------------------------------------------------------------------- self-test


def run_self_tests() -> int:
    n = 0

    def check(cond: bool, msg: str) -> None:
        nonlocal n
        n += 1
        if not cond:
            raise AssertionError(f"self-test failed: {msg}")

    # Table integrity vs sheets.
    check(set(BY_NAME) == set(SHEET_SLACK), "field set matches slack sheet")
    check(set(BY_NAME) == set(HONEST_SLACK), "field set matches honest sheet")
    for row in FIELDS:
        check(row.nominal_slack == SHEET_SLACK[row.name],
              f"{row.name} nominal slack")
        check(row.honest_slack == HONEST_SLACK[row.name],
              f"{row.name} honest slack")
        check(row.honest_slack <= row.nominal_slack,
              f"{row.name} honest <= nominal")
        check(row.deg == 2 * row.eff_t - 1, f"{row.name} degree")
        check(row.threshold == row.eff_t - 3, f"{row.name} threshold")
        check(row.ker_dim_upper >= row.ker_dim, f"{row.name} ker upper")
    # Honest slack is strictly below nominal exactly at iso debt.
    for name, honest, nominal in (("t16", 8, 10), ("t17", 7, 9),
                                  ("C19", 9, 10)):
        row = BY_NAME[name]
        check((row.honest_slack, row.nominal_slack) == (honest, nominal),
              f"{name} honest {honest} < nominal {nominal}")
        check(assess(row).slack == honest,
              f"{name} assess defaults to honest slack")
        check(assess(row, use_ker_upper=False).slack == nominal,
              f"{name} nominal only on explicit request")
    check(all(r.honest_slack == r.nominal_slack for r in FIELDS
              if r.name not in ("t16", "t17", "C19")),
          "honest == nominal outside iso-debt fields")
    # t4/t5 certify-closed rows (grh_delta_rest.md section 1).
    for name, deg, ker, fu, log in (
            ("t4", 7, 1, 3, "t4_certify2.log"),
            ("t5", 9, 2, 4, "t5_certify.log")):
        row = BY_NAME[name]
        check((row.deg, row.ker_dim, row.ker_dim_upper, row.fu)
              == (deg, ker, ker, fu), f"{name} deg/ker/fu")
        check(row.honest_slack == 0 and row.full_certify,
              f"{name} slack 0, full certify")
        check(row.delta_class.exact_zero and row.delta_unit.exact_zero,
              f"{name} delta_class = delta_unit = 0")
        check(log in row.certify_status
              and "verifier" in row.certify_status,
              f"{name} certify log + verifier caveat recorded")
    check("discarded" in BY_NAME["t4"].certify_status,
          "t4 no-RESULT first log flagged discarded")
    check(BY_NAME["t9"].clgp_order_computed == 2, "t9 clgp order 2")
    check(all(r.clgp_order_computed == 1 for r in FIELDS if r.name != "t9"),
          "all other computed clgp trivial")

    # On-record verdicts: exactly the certified five closed.
    check(tuple(r.name for r in FIELDS if r.full_certify)
          == CERTIFIED_FIELDS, "certified set t4/t5/t6/C7/t8")
    for name in CERTIFIED_FIELDS:
        v = assess(BY_NAME[name])
        check(v.delta_hi == 0 and v.rank_bound.startswith("CLOSED (rank"),
              f"{name} rank closed")
        check(v.sigma.startswith("CLOSED (sigma)"), f"{name} sigma closed")
        check("PROVISIONAL" not in v.rank_bound,
              f"{name} delta=0 needs no injection flag")
    for row in FIELDS:
        if row.name in CERTIFIED_FIELDS:
            continue
        v = assess(row)
        check(v.delta_hi is None and "OPEN-UNBOUNDED" in v.rank_bound,
              f"{row.name} open-unbounded on record")
        check(v.sigma.startswith("OPEN"), f"{row.name} sigma open")

    # Slack absorption arithmetic + budgets (what-if, not on record).
    t10 = BY_NAME["t10"]  # slack 5
    v = assess(t10, at_most(2, "hyp"), at_most(3, "hyp"))
    check(v.delta_hi == 5 and "CLOSED (rank" in v.rank_bound, "t10 2+3<=5")
    check("PROVISIONAL" in v.rank_bound, "injection provisional flagged")
    check(v.sigma.startswith("OPEN (sigma)"), "slack does not close sigma")
    v = assess(t10, at_most(2, "hyp"), at_most(3, "hyp"),
               injection_proved=True)
    check("PROVISIONAL" not in v.rank_bound, "injection proved clears flag")
    v = assess(t10, at_most(2, "hyp"), at_most(4, "hyp"))
    check(v.rank_bound.startswith("OPEN:") and "by 1" in v.rank_bound,
          "t10 2+4>5 bound too weak")
    check(v.budget_for_unit == 3 and v.budget_for_class == 1, "budgets")
    v = assess(t10, at_most(0, "hyp"), at_most(0, "hyp"))
    check(v.sigma.startswith("CLOSED (sigma)"), "delta=0 closes sigma")
    v = assess(t10, at_most(1, "hyp"), at_most(1, "hyp"),
               sigma_immunity_proved=True)
    check(v.sigma.startswith("CLOSED (sigma)"), "immunity closes sigma")

    # Honest-slack budgets at iso-debt fields: a bound closing
    # only on nominal slack must NOT close by default.
    for name, honest, nominal in (("t16", 8, 10), ("t17", 7, 9),
                                  ("C19", 9, 10)):
        row = BY_NAME[name]
        v = assess(row, exact_zero("hyp"), at_most(honest, "hyp"))
        check("CLOSED (rank" in v.rank_bound,
              f"{name} delta<={honest} closes on honest slack")
        check(v.budget_for_unit == honest,
              f"{name} unit budget is honest {honest}")
        v = assess(row, exact_zero("hyp"), at_most(honest + 1, "hyp"))
        check(v.rank_bound.startswith("OPEN:"),
              f"{name} delta<={honest + 1} open on honest slack")
        v = assess(row, exact_zero("hyp"), at_most(nominal, "hyp"),
                   use_ker_upper=False)
        check("CLOSED (rank" in v.rank_bound,
              f"{name} delta<={nominal} closes only nominally")

    # Detected defect exceeding slack: impossible, distinct from open.
    v = assess(BY_NAME["t9"], exact_zero("hyp quotient"),
               saturation_bound(False, "hyp", detected_lo=3))
    check("IMPOSSIBLE" in v.rank_bound, "lo>slack impossible (t9 slack 2)")

    # Constructors.
    check(v2(1) == 0 and v2(12) == 2 and v2(8) == 3, "v2 values")
    check(delta_unit_from_index(9, "hyp").exact_zero, "odd index => 0")
    check(delta_unit_from_index(12, "hyp").hi == 2, "index 12 => hi 2")
    check(quotient_certify_bound(1, "hyp").exact_zero, "quotient=1 class 0")
    check(quotient_certify_bound(None, "timeout").hi is None,
          "quotient timeout unbounded")
    check(saturation_bound(True, "hyp").exact_zero, "saturated => 0")
    check(saturation_bound(None, "not run").hi is None, "not run unbounded")
    check(dim_cl2_from_invariants((2, 6, 3)) == 2, "dim Cl[2] invariants")
    check(delta_class_from_dim_bound(1, 1, "t9 hyp").exact_zero,
          "t9 dim bound 1 vs computed 1 => 0")
    try:
        delta_class_from_dim_bound(0, 1, "bad")
        check(False, "negative delta_class must raise")
    except ValueError:
        check(True, "negative delta_class raises")
    try:
        HalfBound(lo=-1)
        check(False, "negative lo must raise")
    except ValueError:
        check(True, "negative lo raises")

    # GS scenario: values from grh_removal_plan.md section 5, and it
    # must never produce an unconditional close.
    for name, d in (("C13", 9), ("C19", 10), ("t15", 9), ("t16", 10),
                    ("t17", 10), ("t18", 10)):
        check(gs_class_bound(BY_NAME[name]).hi == d, f"GS d {name}")
    # GS d<=10 at C19/t16 is nominal-exact only: on honest slack
    # (9 / 8) it does not close even conditionally.
    for name in ("C19", "t16"):
        v = assess(BY_NAME[name],
                   delta_class=gs_class_bound(BY_NAME[name]),
                   delta_unit=exact_zero("hyp"))
        check(v.rank_bound.startswith("OPEN:"),
              f"GS {name} open on honest slack")
        v = assess(BY_NAME[name],
                   delta_class=gs_class_bound(BY_NAME[name]),
                   delta_unit=exact_zero("hyp"), use_ker_upper=False)
        check("CLOSED-CONDITIONAL" in v.rank_bound,
              f"GS {name} nominal close stays conditional")
        check(v.sigma.startswith("OPEN"), f"GS {name} does not close sigma")

    # Toy calibration lattice.
    for rank in (2, 5, 7, 12):
        for c in calibration_cases(rank):
            check(toy_delta_unit(c.generators, c.rank) == c.expected_delta,
                  f"toy r={rank} {c.name}")
    # Index bound vs toy truth: squaring one generator twice (x4)
    # has v2(index)=2 but toy delta=1 -- hi bound, not equality.
    e = [(1, 0), (0, 1)]
    check(toy_delta_unit([(4, 0), (0, 1)], 2) == 1, "x4 toy delta 1")
    check(delta_unit_from_index(4, "hyp").hi == 2, "x4 index hi 2 >= 1")
    check(rank_f2(e) == 2 and rank_f2([(2, 0), (0, 2)]) == 0, "rank_f2")

    # Budget sanity on record: no field past the cliff has a budget
    # until at least one half is bounded.
    for row in FIELDS:
        if not row.full_certify:
            check(assess(row).budget_for_unit is None,
                  f"{row.name} no budget while class unbounded")

    print(f"RESULT grh_delta_unit self-test PASS checks={n}")
    return n


def main(argv: list[str] | None = None) -> int:
    ap = argparse.ArgumentParser(description=__doc__.splitlines()[0])
    ap.add_argument("--self-test", action="store_true")
    ap.add_argument("--gs", action="store_true", help="conditional GS scenario")
    ap.add_argument("--calibration", action="store_true")
    ap.add_argument("--ker-upper", action="store_true",
                    help="quote HONEST slack on kerDimUpper "
                         "(iso rows deleted; this is the default)")
    ap.add_argument("--nominal-slack", action="store_true",
                    help="quote nominal slack on kerDim instead; "
                         "at t16/t17/C19 assumes unlanded iso rows")
    ap.add_argument("--what-if", metavar="FIELD",
                    help="hypothetical bounds for FIELD (not on record)")
    ap.add_argument("--dclass", type=int, default=None,
                    help="hypothetical delta_class hi")
    ap.add_argument("--dunit", type=int, default=None,
                    help="hypothetical delta_unit hi")
    args = ap.parse_args(argv)
    if args.ker_upper and args.nominal_slack:
        print("--ker-upper (honest, default) and --nominal-slack "
              "are mutually exclusive", file=sys.stderr)
        return 2
    use_ker_upper = not args.nominal_slack  # honest by default

    if args.self_test:
        run_self_tests()
        return 0
    if args.what_if:
        row = BY_NAME.get(args.what_if)
        if row is None:
            print(f"unknown field {args.what_if!r}; known: "
                  f"{', '.join(BY_NAME)}", file=sys.stderr)
            return 2
        dc = (row.delta_class if args.dclass is None
              else at_most(args.dclass, "HYPOTHETICAL --what-if"))
        du = (row.delta_unit if args.dunit is None
              else at_most(args.dunit, "HYPOTHETICAL --what-if"))
        v = assess(row, dc, du, use_ker_upper=use_ker_upper)
        basis = "honest" if use_ker_upper else "NOMINAL"
        print(f"HYPOTHETICAL (not on record) {row.name}: "
              f"{basis} slack {v.slack} "
              f"(honest {row.honest_slack}, nominal "
              f"{row.nominal_slack}), "
              f"delta_class {dc.describe()}, delta_unit {du.describe()}")
        print(f"  rank-bound: {v.rank_bound}")
        print(f"  sigma:      {v.sigma}")
        print(f"  budget delta_unit hi <= {v.budget_for_unit}, "
              f"delta_class hi <= {v.budget_for_class}")
        return 0
    print(format_table(use_ker_upper=use_ker_upper))
    if args.gs:
        print()
        print(format_gs_scenario())
    if args.calibration:
        print()
        print(format_calibration())
    return 0


if __name__ == "__main__":
    raise SystemExit(main())

# Friction footer
# - Trouble: slack tables invite reading headroom (t16/C19 slack 10)
#   as progress although delta is unbounded there; quotient=1, GS
#   numbers, and delta<=slack each get misquoted as "certified" /
#   unconditional / sigma-route closure; a proposed unit test can
#   measure index instead of its 2-part and nobody notices until a
#   large-field failure is over-interpreted.
# - Rule: every delta claim goes through assess() with interval
#   bounds, provenance, conditions, route, and injection status;
#   timeouts and unrun tests are unbounded, GS stays conditional,
#   sigma needs delta=0 or cond1-immunity; any new delta primitive
#   passes the C7/t6/t8 positive/negative/odd-index calibration
#   before a t9+ run is staffed.
# - Expected effect: GRH labels shrink only on delta-vs-slack
#   evidence, budgets for the unpaid half are explicit per field,
#   and calibration failures surface on certified fields where the
#   answer is known instead of past the certify cliff.
# - Trouble (swarm5): table transcribed before t4/t5 ran, so the
#   newest certify closures were invisible (--what-if t4 EXIT:2)
#   while nominal t16/t17/C19 slack was the default quote.
# - Rule: certified rows land with certify-log RESULT provenance
#   plus any verifier-merge caveat in the same row; honest
#   (kerDimUpper) slack is the default in assess/table/what-if/
#   GS, nominal only parenthetical or --nominal-slack, and the
#   self-test asserts nominal-only bounds stay OPEN honestly.
# - Expected effect: t4/t5 delta=0 is quotable without overstating
#   verifier status, and no budget is inflated by iso debt.
