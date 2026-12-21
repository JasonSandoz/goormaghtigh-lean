#!/usr/bin/env python3
"""t9 cond2 4-coset halving driver, Gamma=<D0,D1>, H2 Branch A.

Standing state (quote whole): t9 GRH-conditional (certifyMode=0,
clgp order 2), s=kerDim=4, threshold 6, slack B=2, kerSigmaDim=1,
ker sigma=<v>, v=T1=(1,0,1,1), d0Coords=(1,0,0,1), sigmaD0!=0,
cond1=0 under <D0>, isoUsed=0. Selmer export pinned by sha256 in
t9_enlarged_cond2.py. Distinct D1 candidate from box-B rerun
50855564578 (2 records, 1 distinct divisor; dedupe on
(u,v,coords,label)): u=[1,-1,-1,1,0,1,-1,-2,1] deg 8,
v=[-7,2,8,-2,-2,-10,-2,12], label T1, coords (1,0,1,1),
saturation UNKNOWN. Candidate != accepted D1: production here
refuses without a D1 record accepted conjunctively by
t9_enlarged_cond2.accept_d1 (exact Mumford identity over Q +
exact-verifier RESULT bound to a landed artefact file+sha).
This driver claims no cond1 repair, no cond2, no rank/saturation
until a production slot returns RESULT+export+verifier same slot.

What is generalised vs stoll_halving_v7.run_tree (<D0>, 2 cosets):
  * coset reps R={0,D0,D1,D0+D1}; D1 from exact record coeffs at
    2-adic precision N, D0+D1 by Cantor mumford_add (composition
    owed in the gate config is discharged here at construction,
    trust-floor checked before any pairing consumption);
  * every level contributes vec(Q+T), T in R, to Y;
  * homomorphism checks vec(Q+T)=vec(Q)+sigma(T) for all T, with
    sigma(D1) in {0,sigmaD0} recomputed from the pinned sigma
    matrix (T1: 0; T2: sigmaD0), so pi2(Gamma)={0,sigmaD0} and
    the cond2 RHS Y cap im(sigma) subset {0,sigmaD0} is unchanged;
  * BRANCHING: because sigma(D1) in {0,sigmaD0}, divisible cosets
    come in pairs ({0,D1} if vec(Q)=0, {D0,D0+D1} if
    vec(Q)=sigmaD0). Lemma 2.4 generates q(i(X)+Gamma) from halves
    of i(P)+T over ALL T modulo Gamma-equivalence, and
    half(Q+D1)-half(Q)=half(D1) is not in Gamma in general, so
    both divisible cosets are descended as separate branches.
    Picking one would silently truncate Y. State cap is explicit;
    cap/depth hit = FAIL with partial Y, never truncated PASS;
  * calibration over 7 classes {P,D0,D1,D0+D1,P+D0,P+D1,P+D0+D1}
    through the production pairing path (<D0> toy/calib PASS does
    not transfer);
  * Selmer validation: v7 validate_selmer hard-fails cond1=false;
    here cond1_original=0 is asserted from the pinned export,
    enlarged cond1 kerSigma subset span{d0Coords,d1Coords} is
    recomputed, and only then is a copy with cond1=True passed to
    v7 validation for every other gate. The copy is never exported
    as the Selmer export; both cond1 values travel in the export.

Production wiring (not run in the authoring slot; no heavy CAS):
toy batch (mu=1/-z) -> calibrate4 -> tree4 at N -> tree4 at N+10
stability (Y/depth/node vecs identical) -> cond2_evaluate ->
export refuse-overwrite. Pricing: diag N start 1800 is a price,
not an inheritance; prod N=ceil10(44+Lmax+15) gated on landed
diag Lmax (T=2e+10=44, e=17). Disk reps explicit config
(Branch A y=0 mod 4), never a Branch-B default.

Usage:
  python3 drafts/t9_cond2_4coset_driver.py --self-test
  python3 drafts/t9_cond2_4coset_driver.py --check
  python3 drafts/t9_cond2_4coset_driver.py --d1-record rec.json \
      --N 1800 --disk-reps 4,8,12,16,20,24,28,32 \
      --out drafts/stoll_q_t9_enlarged_export.json
Every path prints RESULT last; missing RESULT = failure.
Exit: 0 self-test/check/prod cond2 pass; 2 refusal; 1 failure;
4 cond2 inclusion fail (export written, cond2=false).

Friction footer:
- Trouble: sigma(D1) in {0,sigmaD0} makes divisible cosets pair
  up; a 2-coset tree ported by relabelling would descend one half
  and truncate Y without any error. Rule: enlarged-Gamma tree
  branches over every divisible coset, state cap explicit,
  synthetic self-test must exhibit a 2-branch level.
- Trouble: v7 validate_selmer cond1 gate is correct for <D0> and
  would refuse t9 forever; bypassing it by editing the export
  would falsify provenance. Rule: assert cond1_original=0 from
  pinned bytes, recompute enlarged cond1, validate a labelled
  copy, export both values.
- Measure: next t9 artefact = accepted D1 record + this driver
  toy/calib/diag RESULTs under enlarged Gamma, 0 new sheets.
"""

import argparse
import copy
import hashlib
import importlib.util
import json
import sys
import time
from fractions import Fraction
from pathlib import Path

HERE = Path(__file__).resolve().parent


def _load(name, filename):
    spec = importlib.util.spec_from_file_location(name, HERE / filename)
    mod = importlib.util.module_from_spec(spec)
    sys.modules[name] = mod
    spec.loader.exec_module(mod)
    return mod


v7 = _load("stoll_halving_v7", "stoll_halving_v7.py")
gate = _load("t9_enlarged_cond2", "t9_enlarged_cond2.py")

T = 9
COSET_NAMES = ("0", "D0", "D1", "D0+D1")
# Distinct box-B candidate (50855564578), low-to-high. Candidate
# only; acceptance is gate.accept_d1 on a bound record.
CAND_U = ["1", "-1", "-1", "1", "0", "1", "-1", "-2", "1"]
CAND_V = ["-7", "2", "8", "-2", "-2", "-10", "-2", "12"]
CAND_COORDS = (1, 0, 1, 1)
DIAG_N_START = 1800
DEFAULT_DEPTH_CAP = 40
DEFAULT_STATE_CAP = 4096


class Refuse(Exception):
    pass


def xor(a, b):
    return tuple(x ^ y for x, y in zip(a, b))


# ---------- enlarged Selmer validation ----------

def load_selmer_enlarged(d1_coords):
    """Pinned export -> (SelmerData, sigma_d1). Asserts
    cond1_original=0, recomputes enlarged cond1, then v7-validates
    a labelled copy (cond1=True) for all remaining gates."""
    d, sigma, ker = gate.load_pinned()  # sha + shape + ker recompute
    if d["stollSigma"].get("cond1") is not False:
        raise Refuse("cond1_original_not_false")
    if not gate.cond1_enlarged(ker, gate.D0_COORDS, tuple(d1_coords)):
        raise Refuse("cond1_enlarged_not_repaired")
    sigma_d1 = gate.f2_matvec(sigma, tuple(d1_coords))
    sigma_d0 = gate.f2_matvec(sigma, gate.D0_COORDS)
    if sigma_d1 not in ((0,) * len(sigma), sigma_d0):
        raise Refuse("sigma_d1_outside_pi2_rhs_would_change")
    data, sha = v7.load_selmer_json(str(gate.SELMER))
    if sha != gate.SELMER_SHA256:
        raise Refuse("selmer_sha_drift")
    labelled = copy.deepcopy(data)
    labelled["stollSigma"]["cond1"] = True  # enlarged-Gamma value only
    selmer = v7.validate_selmer(labelled, sha, str(gate.SELMER), T)
    if selmer.s != 4 or selmer.ker_sigma_dim != 1:
        raise Refuse("selmer_s_or_ker_sigma_drift")
    return selmer, sigma_d1


# ---------- coset reps at 2-adic precision ----------

def _padic_fraction(ctx, s):
    f = Fraction(s)
    return ctx.padic_int(f.numerator) / ctx.padic_int(f.denominator)


def mumford_exact(ctx, mum):
    return v7.Mumford.create(
        ctx,
        [_padic_fraction(ctx, c) for c in mum["u"]],
        [_padic_fraction(ctx, c) for c in mum["v"]])


def coset_reps(ctx, d1_mumford):
    """[(name, Mumford, sigma_offset)] with sigma offsets filled by
    caller; D0+D1 composed by Cantor addition here."""
    d0 = v7.d0_mumford(ctx)
    d1 = mumford_exact(ctx, d1_mumford)
    reps = [("0", v7.Mumford.identity(ctx)), ("D0", d0), ("D1", d1),
            ("D0+D1", v7.mumford_add(d0, d1))]
    for name, rep in reps:
        v7.assert_trustworthy(rep, f"coset rep {name}")
    return reps


def sigma_offsets(selmer, sigma_d1):
    zero = (0,) * len(selmer.sigma_d0)
    return {"0": zero, "D0": selmer.sigma_d0, "D1": sigma_d1,
            "D0+D1": xor(selmer.sigma_d0, sigma_d1)}


# ---------- calibration over enlarged Gamma ----------

def calibrate4(P_y0, y0, reps, selmer, sigma_d1, pairing_fn):
    rep = dict(reps)
    classes = [P_y0, rep["D0"], rep["D1"], rep["D0+D1"],
               v7.mumford_add(P_y0, rep["D0"]),
               v7.mumford_add(P_y0, rep["D1"]),
               v7.mumford_add(P_y0, rep["D0+D1"])]
    labels = ["i(P_y0)", "D0", "D1", "D0+D1",
              "i(P_y0)+D0", "i(P_y0)+D1", "i(P_y0)+D0+D1"]
    for lab, C in zip(labels, classes):
        v7._log_node("pairing", y0, 0, "calibration4", C, f"coset={lab}")
        v7.assert_trustworthy(C, f"calibration4 {lab}")
    vecs = pairing_fn(classes)
    if len(vecs) != len(classes):
        raise v7.CalibrationError(
            f"pairing_fn returned {len(vecs)} vecs, want {len(classes)}")
    dim = 2 * T + 1
    vecs = [v7._check_bitvec(v, dim, "calibration4 vec") for v in vecs]
    expected_p = selmer.sigma_d0
    pair_vec = selmer.sigma.get("pairVec4MinusTheta")
    if y0 == 4 and isinstance(pair_vec, list) and len(pair_vec) == dim:
        expected_p = v7._check_bitvec(pair_vec, dim, "pairVec4MinusTheta")
    off = sigma_offsets(selmer, sigma_d1)
    zero = (0,) * dim
    expected = [expected_p, off["D0"], off["D1"], off["D0+D1"],
                xor(expected_p, off["D0"]), xor(expected_p, off["D1"]),
                xor(expected_p, off["D0+D1"])]
    failures = [f"vec({lab})={list(v)} != expected {list(e)}"
                for lab, v, e in zip(labels, vecs, expected) if v != e]
    result = {"y0": y0, "labels": labels,
              "vecs": [list(v) for v in vecs],
              "expected": [list(e) for e in expected],
              "pass": not failures, "zero_vec": list(zero)}
    if failures:
        raise v7.CalibrationError(
            "calibration4 FAILED (stop; normalisation/sign/model or "
            "D1 coords mismatch, do not run tree): " + "; ".join(failures))
    return result


# ---------- generic branching 4-coset tree core ----------

def run_tree4_core(reps_y, start, cosets, offsets, add_fn, pairing_fn,
                   halve_fn, verify_fn, depth_cap=DEFAULT_DEPTH_CAP,
                   state_cap=DEFAULT_STATE_CAP):
    """Lemma 2.4 recursion over R={0,D0,D1,D0+D1}, branching over
    EVERY divisible coset. Generic over class type so the synthetic
    self-test exercises the same logic as production. halve_fn
    returns (half, cert); verify_fn(half_input, half, cert) must
    raise on an uncertified half. Returns dict with nodes (dicts),
    Y, Y_per_representative, depth, constancy, branch_levels."""
    if not reps_y:
        raise Refuse("no_disk_representatives")
    if [name for name, _ in cosets] != list(COSET_NAMES):
        raise Refuse("coset_names_drift")
    states = [{"y": y, "Q": start(y), "depth": 0, "parent": None,
               "path": "root", "Y": set(), "done": False,
               "rep_index": i}
              for i, y in enumerate(reps_y)]
    nodes, max_depth, branch_levels = [], 0, 0
    while any(not st["done"] for st in states):
        live = [st for st in states if not st["done"]]
        if len(states) > state_cap:
            raise Refuse(f"state_cap_{state_cap}_exceeded_partial_Y_"
                         f"nodes={len(nodes)}")
        classes, owners = [], []
        for st in live:
            for name, rep in cosets:
                C = st["Q"] if name == "0" else add_fn(st["Q"], rep)
                classes.append(C)
                owners.append((st, name, C))
        vecs = pairing_fn(classes)
        if len(vecs) != len(classes):
            raise Refuse(f"pairing_vec_count_{len(vecs)}_ne_{len(classes)}")
        dim = len(vecs[0])
        vecs = [tuple(int(b) for b in v) for v in vecs]
        if any(len(v) != dim or any(b not in (0, 1) for b in v)
               for v in vecs):
            raise Refuse("pairing_vec_shape")
        zero = (0,) * dim
        new_states = []
        for i, st in enumerate(live):
            chunk = vecs[4 * i:4 * i + 4]
            # Homomorphism: vec(Q+T) = vec(Q) + sigma(T) for all T.
            for (name, _), v in zip(cosets, chunk):
                if v != xor(chunk[0], offsets[name]):
                    raise Refuse(
                        f"homomorphism_fail rep={st['y']} depth="
                        f"{st['depth']} path={st['path']} coset={name} "
                        f"vec={list(v)} expected="
                        f"{list(xor(chunk[0], offsets[name]))}")
            max_depth = max(max_depth, st["depth"])
            idx = []
            for (name, _), v in zip(cosets, chunk):
                idx.append(len(nodes))
                nodes.append({
                    "index": len(nodes), "parent": st["parent"],
                    "coset": name, "depth": st["depth"],
                    "rep_y": st["y"], "rep_index": st["rep_index"],
                    "path": st["path"], "vec": list(v),
                    "divisible": v == zero, "terminal": False})
                st["Y"].add(v)
            divisible = [j for j, v in enumerate(chunk) if v == zero]
            if not divisible:
                for j in idx:
                    nodes[j]["terminal"] = True
                st["done"] = True
                continue
            if st["depth"] >= depth_cap:
                raise Refuse(
                    f"depth_cap_{depth_cap}_hit rep={st['y']} "
                    f"path={st['path']} divisible="
                    f"{[COSET_NAMES[j] for j in divisible]} "
                    f"partial_Y_not_truncated nodes={len(nodes)}")
            if len(divisible) > 1:
                branch_levels += 1
            for j in divisible:
                name = COSET_NAMES[j]
                half_input = classes[4 * i + j]
                half, cert = halve_fn(half_input)
                verify_fn(half_input, half, cert)
                new_states.append({
                    "y": st["y"], "Q": half, "depth": st["depth"] + 1,
                    "parent": idx[j], "path": f"{st['path']}/{name}",
                    "Y": st["Y"], "done": False,
                    "rep_index": st["rep_index"]})
            st["done"] = True
        states.extend(new_states)
    # Y per representative: union over all branches of that rep.
    Y_per = []
    for i in range(len(reps_y)):
        acc = set()
        for st in states:
            if st["rep_index"] == i:
                acc |= st["Y"]
        Y_per.append(sorted(acc))
    Y = sorted(set().union(*[set(y) for y in Y_per])) if Y_per else []
    return {"nodes": nodes, "Y": Y, "Y_per_representative": Y_per,
            "depth": max_depth, "branch_levels": branch_levels,
            "constancy": all(y == Y_per[0] for y in Y_per)}


def run_tree4(reps, reps_classes, selmer, sigma_d1, pairing_fn,
              depth_cap=DEFAULT_DEPTH_CAP, state_cap=DEFAULT_STATE_CAP):
    """Production adapter: trust floor before pairing consumption,
    certified halves re-verified by multiplication only."""
    ctx = reps_classes[0][1].ctx
    cosets = reps  # [(name, Mumford)] from coset_reps
    start_map = dict(reps_classes)

    def add_fn(Q, rep):
        v7.assert_trustworthy(Q, "tree4 Q before add")
        C = v7.mumford_add(Q, rep)
        v7.assert_trustworthy(C, "tree4 Q+T")
        return C

    def pairing_checked(classes):
        for C in classes:
            v7.assert_trustworthy(C, "tree4 pairing class")
        return pairing_fn(classes)

    def halve_checked(P):
        v7.assert_trustworthy(P, "tree4 half input")
        half, cert = v7.halve_certified(P)
        if not isinstance(cert, v7.HalfCert):
            raise Refuse("halve_returned_no_HalfCert")
        return half, cert

    def verify_checked(P, half, cert):
        v7.assert_trustworthy(half, "tree4 half")
        v7.verify_half_cert(P, half, cert)

    return run_tree4_core(
        [y for y, _ in reps_classes], lambda y: start_map[y], cosets,
        sigma_offsets(selmer, sigma_d1), add_fn, pairing_checked,
        halve_checked, verify_checked, depth_cap, state_cap)


# ---------- self-test (light; no GP, no tree CAS) ----------

def self_test():
    ok = True

    def check(name, cond):
        nonlocal ok
        print(f"check {name}={'PASS' if cond else 'FAIL'}")
        ok = ok and bool(cond)

    # Pinned gate recomputation + candidate identity (exact, light).
    d, sigma, ker = gate.load_pinned()
    check("pinned_ker_sigma", ker == [gate.V_KERNEL])
    check("candidate_mumford_identity",
          gate.mumford_ok(CAND_U, CAND_V))
    check("candidate_mutation_rejected",
          not gate.mumford_ok(CAND_U, ["0"] + CAND_V[1:]))
    check("candidate_coords_T1", CAND_COORDS == gate.T1)
    selmer, sigma_d1 = load_selmer_enlarged(CAND_COORDS)
    check("selmer_enlarged_s4", selmer.s == 4 and selmer.ker_sigma_dim == 1)
    check("sigma_d1_zero_T1", sigma_d1 == (0,) * 19)
    check("sigma_d0_nonzero", any(selmer.sigma_d0))
    # T2 shape: sigma(D1)=sigmaD0, enlarged cond1 also repairs.
    _, sigma_d1_t2 = load_selmer_enlarged(gate.T2)
    check("sigma_d1_t2_eq_sigma_d0", sigma_d1_t2 == selmer.sigma_d0)
    try:
        load_selmer_enlarged((0, 1, 0, 0))
        check("offtarget_refused", False)
    except Refuse:
        check("offtarget_refused", True)

    # Coset reps + D0+D1 Cantor composition at modest precision.
    ctx = v7.CurveContext(t=T, N=160)
    reps = coset_reps(ctx, {"u": CAND_U, "v": CAND_V})
    check("coset_names", [n for n, _ in reps] == list(COSET_NAMES))
    check("d1_deg8", dict(reps)["D1"].deg_a == 8)
    check("d0_plus_d1_formed_trustworthy",
          dict(reps)["D0+D1"].min_abs_prec() >= ctx.trust_floor)
    # D1 + (-D1) = identity sanity via mumford_neg/add (light).
    d1 = dict(reps)["D1"]
    ident = v7.mumford_add(d1, v7.mumford_neg(d1))
    check("d1_plus_neg_identity", ident.deg_a == 0)

    # Synthetic branching tree: classes are ints, vec(Q) =
    # (Q mod 2, Q//2 mod 2)-style pattern with sigma offsets
    # D0=(1,0), D1=(0,0) (T1 shape). Q=4: vec=(0,0) divisible
    # cosets {0,D1} both branch; halves 2 and (4+8)/2=6.
    off = {"0": (0, 0), "D0": (1, 0), "D1": (0, 0), "D0+D1": (1, 0)}
    rep_vals = [("0", 0), ("D0", 1), ("D1", 8), ("D0+D1", 9)]

    # Classes are (value, level): vec base is (0,0) at level 0
    # (divisible pair {0,D1}) and (0,1) at level>=1 (terminal:
    # neither 0 nor sigmaD0=(1,0)). Coset adds 0/1/8/9 shift vec
    # by offsets (1,0)/(0,0)/(1,0) via value parity.
    def synth_vec(classes):
        return [((c[0] % 2), 1 if c[1] >= 1 else 0) for c in classes]

    def synth_halve(P):
        assert P[0] % 2 == 0
        return (P[0] // 2, P[1] + 1), ("cert", P)

    def synth_verify(P, half, cert):
        if cert != ("cert", P) or 2 * half[0] != P[0]:
            raise Refuse("synth_cert_fail")

    def synth_add(Q, r):
        return (Q[0] + r, Q[1])

    tree = run_tree4_core([4], lambda y: (y, 0), rep_vals, off,
                          synth_add, synth_vec, synth_halve,
                          synth_verify, depth_cap=10)
    check("synth_branch_levels_ge1", tree["branch_levels"] >= 1)
    check("synth_Y", tree["Y"] == [(0, 0), (0, 1), (1, 0), (1, 1)])
    check("synth_nodes_4_per_level",
          len(tree["nodes"]) % 4 == 0 and len(tree["nodes"]) >= 12)
    check("synth_terminal", any(n["terminal"] for n in tree["nodes"]))
    # Homomorphism mutation: D1 offset lied about -> refusal.
    bad_off = dict(off, D1=(0, 1), **{"D0+D1": (1, 1)})
    try:
        run_tree4_core([4], lambda y: (y, 0), rep_vals, bad_off,
                       synth_add, synth_vec, synth_halve,
                       synth_verify, depth_cap=10)
        check("homomorphism_mutation_refused", False)
    except Refuse:
        check("homomorphism_mutation_refused", True)
    # Depth cap: Q=0 always divisible -> cap refusal, no truncation.
    try:
        run_tree4_core([0], lambda y: (y, 0), rep_vals, off,
                       synth_add, synth_vec,
                       lambda P: ((P[0] // 2, 0), ("cert", P)),
                       synth_verify, depth_cap=2)
        check("depth_cap_refused", False)
    except Refuse:
        check("depth_cap_refused", True)
    # Uncertified half refusal.
    try:
        run_tree4_core([4], lambda y: (y, 0), rep_vals, off,
                       synth_add, synth_vec,
                       lambda P: ((P[0] // 2, 1), ("bad", P)),
                       synth_verify,
                       depth_cap=10)
        check("uncertified_half_refused", False)
    except Refuse:
        check("uncertified_half_refused", True)

    print(f"RESULT t9_cond2_4coset_driver self_test={1 if ok else 0} "
          f"cosets=4 branch_levels={tree['branch_levels']} "
          f"candidate_T1_identity=1 d1_accepted=0 cond1_original=0 "
          f"cond1_enlarged_T1T2=1 s=4 GRH=1 cond2_claim=none")
    return 0 if ok else 1


def check_only():
    d, sigma, ker = gate.load_pinned()
    ident = gate.mumford_ok(CAND_U, CAND_V)
    print(f"RESULT t9_cond2_4coset_driver check=1 candidate_T1_"
          f"identity={1 if ident else 0} d1_accepted=0 "
          f"production_refuses_without_bound_record=1 s=4 GRH=1 "
          f"cond2_claim=none diag_N_start={DIAG_N_START} "
          f"prod_N_rule=ceil10(44+Lmax+15)")
    return 0 if ident else 1


# ---------- production (wired, not run in authoring slot) ----------

def production(args):
    if not args.d1_record:
        raise Refuse("no_d1_record_gamma_cannot_enlarge")
    if not args.out or args.N is None or not args.disk_reps:
        raise Refuse("required_--out_--N_--disk-reps")
    out = Path(args.out)
    if out.exists():
        raise Refuse("out_exists_refuse_overwrite")
    rec = json.loads(Path(args.d1_record).read_text())
    d, sigma, ker = gate.load_pinned()
    coords, label = gate.accept_d1(rec, sigma, ker)
    selmer, sigma_d1 = load_selmer_enlarged(coords)
    reps_y = [int(x) for x in args.disk_reps.split(",") if x.strip()]
    if not reps_y or any(y % 4 != 0 for y in reps_y):
        raise Refuse("disk_reps_must_be_y_0_mod_4_branchA")
    helper = HERE / "stoll_halving_hilbert.gp"
    if not helper.is_file():
        raise Refuse("gp_helper_missing")
    started = time.time()
    trees = []
    for N in (args.N, args.N + 10):
        ctx = v7.CurveContext(t=T, N=N, guard=args.guard)
        if N < ctx.precision_floor:
            raise Refuse(f"N_{N}_below_floor_{ctx.precision_floor}")
        reps = coset_reps(ctx, rec["mumford"])
        reps_classes = [(y, v7.representative_point(ctx, y)[0])
                        for y in reps_y]
        oracle = v7.GpPairingOracle(selmer, helper,
                                     timeout=args.gp_timeout)
        if N == args.N:
            v7.check_toy_batch(selmer, ctx, dict(reps)["D0"], oracle)
        calib = calibrate4(reps_classes[0][1], reps_y[0], reps,
                           selmer, sigma_d1, oracle)
        tree = run_tree4(reps, reps_classes, selmer, sigma_d1, oracle,
                         depth_cap=args.depth_cap,
                         state_cap=args.state_cap)
        trees.append((N, calib, tree, oracle.newton_cert))
    (_, calib, tree, newton), (_, _, tree2, _) = trees
    stability = (tree["Y"] == tree2["Y"]
                 and tree["depth"] == tree2["depth"]
                 and [n["vec"] for n in tree["nodes"]]
                 == [n["vec"] for n in tree2["nodes"]])
    if not stability:
        raise Refuse("precision_instability_N_vs_Nplus10")
    if not tree["constancy"] and not args.allow_partition_union:
        raise Refuse("constancy_fail_subdivide_or_allow_partition_union")
    cond2, excluded, _ = v7.cond2_evaluate(
        tree["Y"], selmer.sigma_matrix, selmer.sigma_d0)
    export = {
        "schema": "stoll_q_t9_enlarged/v1", "t": T, "branch": "A",
        "gamma": "<D0,D1>", "d1_label": label,
        "d1_coords": list(coords), "d1_record": args.d1_record,
        "d1_record_sha256": hashlib.sha256(
            Path(args.d1_record).read_bytes()).hexdigest(),
        "selmer_sha256": gate.SELMER_SHA256,
        "labels": ("GRH-conditional s=4=kerDim kerDim=4 threshold=6 "
                   "slack=2 kerSigmaDim=1 isoUsed=0 clgp=2 "
                   "saturation=UNKNOWN Stage-1/halving not true-Ann"),
        "cond1_original": 0, "cond1_enlarged": 1,
        "pi2_gamma": "{0,sigmaD0}", "cosets": list(COSET_NAMES),
        "N": args.N, "stability_Nplus10": stability,
        "disk_reps": reps_y, "calibration4": calib,
        "Y": [list(v) for v in tree["Y"]],
        "Y_per_representative": [[list(v) for v in y]
                                 for y in tree["Y_per_representative"]],
        "constancy": tree["constancy"], "depth": tree["depth"],
        "branch_levels": tree["branch_levels"], "nodes": tree["nodes"],
        "cond2": cond2,
        "cond2_excluded": [list(v) for v in excluded],
        "newton_cert": newton,
        "runtime_seconds": time.time() - started,
    }
    out.write_text(json.dumps(export, indent=1) + "\n")
    print(f"RESULT t9_cond2_4coset_driver t=9 gamma=<D0,D1> "
          f"d1_label={label} cond1_original=0 cond1_enlarged=1 "
          f"cosets=4 calib=1 stable=1 cond2={1 if cond2 else 0} "
          f"Y={len(tree['Y'])} depth={tree['depth']} "
          f"branch_levels={tree['branch_levels']} N={args.N} s=4 "
          f"GRH=1 saturation=UNKNOWN")
    return 0 if cond2 else 4


def main(argv=None):
    ap = argparse.ArgumentParser()
    ap.add_argument("--self-test", action="store_true")
    ap.add_argument("--check", action="store_true")
    ap.add_argument("--d1-record")
    ap.add_argument("--out")
    ap.add_argument("--N", type=int)
    ap.add_argument("--disk-reps")
    ap.add_argument("--guard", type=int, default=v7.DEFAULT_GUARD)
    ap.add_argument("--depth-cap", type=int, default=DEFAULT_DEPTH_CAP)
    ap.add_argument("--state-cap", type=int, default=DEFAULT_STATE_CAP)
    ap.add_argument("--gp-timeout", type=int, default=3600)
    ap.add_argument("--allow-partition-union", action="store_true")
    args = ap.parse_args(argv)
    try:
        if args.self_test:
            return self_test()
        if args.check or not args.d1_record:
            if args.d1_record:
                return production(args)
            return check_only()
        return production(args)
    except (Refuse, gate.Refuse) as exc:
        print(f"RESULT t9_cond2_4coset_driver pass=0 refuse={exc} "
              f"s=4 GRH=1 cond2_claim=none")
        return 2
    except Exception as exc:  # v7 HalvingError etc: named failure
        print(f"RESULT t9_cond2_4coset_driver pass=0 fail="
              f"{type(exc).__name__}:{exc} s=4 GRH=1 cond2_claim=none")
        return 1


if __name__ == "__main__":
    sys.exit(main())
