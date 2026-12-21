#!/usr/bin/env python3
"""Independent verifier for Stoll cond2 halving exports (stoll_q_*_export.json).

Spec: drafts/cond2_halving_code_plan.md sections 5-6, plus the export
discipline in drafts/branchB_finish.md.  This file shares no code with the
halving driver and MUST NOT import stoll_halving (independence is the point:
a bug shared between driver and verifier would certify itself).

What this verifier checks, recomputing everything from the exported data
(never trusting driver booleans):

  * Shape: header/sigma/newtonCert/calibration/tree/Y/cond2/provenanceFlags
    present; every bitvector has length 2t+1 with entries in {0,1};
    Y sorted and deduped; Y_per_representative unions to Y; node rows
    well-formed (unique indices, valid parents, depth = parent depth + 1,
    Mumford coefficient strings parse as integers mod 2^N with lengths
    <= g+1 where g = t-1, pairing vector length 2t+1, divisible flag
    agrees with vector == 0, non-root nodes half-verified (legacy
    doubling_verified=true with no cert fields, or v7 HalfCert:
    doubling_verified=false, half_verified/halfVerified=true,
    half_verification in HALF_CERT_METHODS, integer
    cert_residual_min_abs_prec >= T = 2e+10 recomputed from t, node
    trust_floor and header trust_floor_T present and equal to T;
    doubling+cert together and cert claims on roots are contradictory
    provenance and fail), leaves non-divisible, node/terminal vectors
    contained in Y, depth <= cap).
  * Provenance/coordinate integrity: header sha256 equals the sha256 of
    the Selmer JSON file bytes exactly as on disk; header Selmer filename
    matches; testLabels AND testCoeffs echoes equal the Selmer values
    verbatim (coordinate drift here is the easiest silent cond2 break);
    exported sigmaMatrix/sigmaD0 equal the Selmer values exactly;
    Selmer block itself satisfies localDim == rankAug == 2t+1,
    complete, cond1; header carries t/branch/model pin/disk congruence/
    representatives/N pair (N >= 2e+10 with e = 2t-1, second = N+10)/
    depth cap/tool versions/code version/runtime/Hilbert choice;
    provenanceFlags carry HALVING-PRECISION-N, J_Q2_2TORSION-ZERO, and
    Q-CONSTANCY-COR3.2 or an exported finite partition, plus inherited
    GRH/iso labels when the Selmer provenance mentions them (provenance
    is copied, never upgraded); newtonCert has e = 2t-1, f = 1, one prime.
  * Mathematics (own F2 code): colspace(sigmaMatrix) recomputed from
    scratch; s/kerSigmaDim/rankSigma agree with it; imSigmaBasis is an
    independent spanning set of the colspace; pi2Gamma == {0, sigmaD0};
    sigmaD0 nonzero and in the colspace (cond1 content); and cond2:
        Y intersect colspace(sigma)  subseteq  {0, sigmaD0},
    with the exported cond2 bool, justification tag, and excluded-element
    list all agreeing with the recomputation.

What this verifier CANNOT check (labelled S1b regardless of PASS):
halving arithmetic mod 2^N beyond the exported doubling flags / the
HalfCert claim shape and residual-precision floor (full cert witnesses
are not exported, so residuals are not recomputed here), tree
completeness (that every divisible coset was actually descended and no
branch was pruned), disk constancy of Y (Cor 3.2 / partition claim),
correctness of the Selmer sigmaMatrix itself (GRH/iso/B2a provenance),
and the Newton-polygon certificate behind J(Q2)[2] = 0.  Verifier PASS
+ calibration green + N -> N+10 stability is the acceptance bundle;
no single leg suffices.

Exit status: 0 iff the export is internally consistent AND cond2 holds.
A consistent export honestly reporting cond2 = false (a genuine
inclusion failure, to be routed per plan section 7) exits nonzero but
is reported as consistent=1, cond2=0, distinct from a malformed or
self-contradictory export (consistent=0).

Usage:
    stoll_q_verifier.py EXPORT.json SELMER.json
    stoll_q_verifier.py --self-test
"""

import copy
import hashlib
import json
import os
import re
import sys
import tempfile

ALLOWED_TAGS = ("q_computed", "q_computed_validation")

# v7 HalfCert methods (stoll_halving_v7.py): a non-root node is accepted
# either by legacy doubling_verified=true (v6, no cert fields) or by a
# HalfCert claim -- doubling_verified=false, half_verified/halfVerified
# true, half_verification one of these methods, and
# cert_residual_min_abs_prec >= T.  T = 2e+10 with e = 2t-1 is always
# recomputed from t here; header/node trust-floor echoes must match it
# exactly, so a lowered exported T can never lower the bar.
HALF_CERT_METHODS = ("stoll51-cert-v1", "squarefree-only", "identity")


# --------------------------------------------------------------------------
# Small helpers (own code; nothing imported from the driver)
# --------------------------------------------------------------------------

def _is_int(x):
    return isinstance(x, int) and not isinstance(x, bool)


def _is_bitvec(v, length=None):
    return (isinstance(v, list)
            and (length is None or len(v) == length)
            and all(_is_int(x) and x in (0, 1) for x in v))


def _mask(v):
    """Bitvector -> int mask, bit j = entry j."""
    m = 0
    for j, x in enumerate(v):
        if x:
            m |= 1 << j
    return m


def _vec(m, length):
    return [(m >> j) & 1 for j in range(length)]


def _get(d, names, default=None):
    """First present key among aliases in dict d."""
    if not isinstance(d, dict):
        return default
    for n in names:
        if n in d:
            return d[n]
    return default


def _has(d, names):
    return isinstance(d, dict) and any(n in d for n in names)


def _find_key(d, predicate):
    """Recursively find (key, value) in nested dicts whose key matches."""
    if isinstance(d, dict):
        for k, v in d.items():
            if isinstance(k, str) and predicate(k):
                return k, v
        for v in d.values():
            hit = _find_key(v, predicate)
            if hit is not None:
                return hit
    elif isinstance(d, list):
        for v in d:
            hit = _find_key(v, predicate)
            if hit is not None:
                return hit
    return None


def _norm_key(k):
    return re.sub(r"[^a-z0-9]", "", str(k).lower())


# --------------------------------------------------------------------------
# F2 linear algebra (independent implementation)
# --------------------------------------------------------------------------

def f2_basis(masks):
    """Row-reduced basis (dict pivot -> mask) of the span of masks."""
    basis = {}
    for m in masks:
        x = m
        while x:
            p = x.bit_length() - 1
            if p in basis:
                x ^= basis[p]
            else:
                basis[p] = x
                break
    return basis


def f2_rank(masks):
    return len(f2_basis(masks))


def f2_in_span(basis, m):
    x = m
    while x:
        p = x.bit_length() - 1
        if p not in basis:
            return False
        x ^= basis[p]
    return True


def f2_colspace_masks(sigma_matrix, length):
    """All elements of colspace(sigma) as masks (rank is small: s <= 11
    in the queue).  Falls back to basis-only if rank is unexpectedly
    large; callers then use f2_in_span for membership."""
    cols = []
    if sigma_matrix and sigma_matrix[0]:
        for c in range(len(sigma_matrix[0])):
            cols.append(_mask([row[c] for row in sigma_matrix]))
    basis = f2_basis(cols)
    if len(basis) > 24:
        return None, basis, cols
    elems = {0}
    for b in basis.values():
        elems |= {e ^ b for e in list(elems)}
    return elems, basis, cols


# --------------------------------------------------------------------------
# Loading
# --------------------------------------------------------------------------

def load_json_bytes(raw):
    """Parse JSON, stripping the legacy leading 'json\\n' header line that
    the C7 Selmer exporter emits (plan section 0).  Halving exports must
    be plain JSON; the strip is harmless there."""
    text = raw.decode("utf-8")
    if text.startswith("json\n"):
        text = text[5:]
    return json.loads(text)


def load_json_file(path):
    with open(path, "rb") as fh:
        raw = fh.read()
    return load_json_bytes(raw), raw


def selmer_sigma_block(selmer):
    """The stollSigma block, or fallbacks for schema variants."""
    if not isinstance(selmer, dict):
        return None
    for key in ("stollSigma", "sigma", "stoll_sigma"):
        if isinstance(selmer.get(key), dict) and "sigmaMatrix" in selmer[key]:
            return selmer[key]
    if "sigmaMatrix" in selmer:
        return selmer
    return None


# --------------------------------------------------------------------------
# Core verification.  Collects all errors; never raises on malformed input.
# --------------------------------------------------------------------------

class Report:
    def __init__(self):
        self.errors = []
        self.t = None
        self.s = None
        self.rank = None
        self.cond2 = None        # recomputed
        self.excluded = []       # recomputed excluded elements (bitvecs)
        self.claimed_cond2 = None

    def err(self, msg):
        self.errors.append(msg)

    @property
    def consistent(self):
        return not self.errors

    @property
    def ok(self):
        return self.consistent and self.cond2 is True

    def result_line(self):
        def b(x):
            return "?" if x is None else ("1" if x else "0")
        return ("RESULT stoll_q_verifier t=%s s=%s rankSigma=%s cond2=%s "
                "claimed=%s excluded=%d consistent=%s ok=%s"
                % (self.t, self.s, self.rank, b(self.cond2),
                   b(self.claimed_cond2), len(self.excluded),
                   b(self.consistent), b(self.ok)))


def _check_bitvec_list(rep, value, length, what, sorted_deduped=True):
    """Validate a list of bitvectors; return list of masks or None."""
    if not isinstance(value, list):
        rep.err("%s: not a list" % what)
        return None
    masks = []
    for i, v in enumerate(value):
        if not _is_bitvec(v, length):
            rep.err("%s[%d]: not a 0/1 vector of length %d" % (what, i, length))
            return None
        masks.append(_mask(v))
    if sorted_deduped:
        if value != sorted(value):
            rep.err("%s: not sorted" % what)
        if len(set(masks)) != len(masks):
            rep.err("%s: duplicates present" % what)
    return masks


def verify_export(export, selmer, selmer_bytes=None, selmer_name=None):
    rep = Report()
    if not isinstance(export, dict):
        rep.err("export: top level is not a JSON object")
        return rep
    if not isinstance(selmer, dict):
        rep.err("selmer: top level is not a JSON object")
        return rep

    header = export.get("header")
    sigma = export.get("sigma")
    if not isinstance(header, dict):
        rep.err("header: missing or not an object")
        header = {}
    if not isinstance(sigma, dict):
        rep.err("sigma: missing or not an object")
        sigma = {}

    # ---- t and derived dimensions -------------------------------------
    t = _get(header, ("t",))
    if not _is_int(t) or t < 2:
        rep.err("header.t: missing or not an integer >= 2")
        return rep
    rep.t = t
    length = 2 * t + 1          # pairing-coordinate length
    genus = t - 1
    e_ram = 2 * t - 1           # ramification index at 2

    selmer_t = selmer.get("t")
    block = selmer_sigma_block(selmer)
    if block is None:
        rep.err("selmer: no stollSigma block with sigmaMatrix found")
        block = {}
    if selmer_t is None:
        selmer_t = block.get("t")
    if selmer_t != t:
        rep.err("t mismatch: header t=%r, selmer t=%r" % (t, selmer_t))

    # ---- Selmer block sanity (plan section 4.1 gates) ------------------
    for field, want in (("localDim", length), ("rankAug", length)):
        if block.get(field) != want:
            rep.err("selmer.%s: %r != 2t+1=%d" % (field, block.get(field), want))
    if block.get("complete") is not True:
        rep.err("selmer.complete: not true")
    if block.get("cond1") is not True:
        rep.err("selmer.cond1: not true")
    selmer_labels = block.get("testLabels")
    selmer_coeffs = block.get("testCoeffs")
    if not (isinstance(selmer_labels, list) and len(selmer_labels) == length):
        rep.err("selmer.testLabels: not a list of length %d" % length)
    if not (isinstance(selmer_coeffs, list) and len(selmer_coeffs) == length):
        rep.err("selmer.testCoeffs: not a list of length %d" % length)

    # ---- Header provenance ---------------------------------------------
    if not _has(header, ("branch",)):
        rep.err("header.branch: missing")
    if not _has(header, ("model", "modelPin", "model_pin")):
        rep.err("header model pin: missing (model/modelPin)")
    if not _has(header, ("disk", "diskCongruence", "disk_congruence",
                         "congruence")):
        rep.err("header disk congruence: missing")
    reps = _get(header, ("representatives", "reps", "diskRepresentatives"))
    if not (isinstance(reps, list) and reps):
        rep.err("header.representatives: missing or empty")
    if _find_key(header, lambda k: "version" in _norm_key(k)) is None:
        rep.err("header tool versions: missing")
    if _find_key(header, lambda k: _norm_key(k) in
                 ("codeversion", "codehash", "codeversionhash")) is None:
        rep.err("header code version/hash: missing")
    if _find_key(header, lambda k: "runtime" in _norm_key(k)
                 or "elapsed" in _norm_key(k)) is None:
        rep.err("header runtime: missing")
    if _find_key(header, lambda k: "hilbert" in _norm_key(k)) is None:
        rep.err("header Hilbert implementation choice: missing")

    # Selmer filename + sha256 of the file bytes exactly as on disk.
    hit = _find_key(header, lambda k: "selmer" in _norm_key(k) and
                    any(w in _norm_key(k) for w in ("file", "name", "path", "json"))
                    and "sha" not in _norm_key(k))
    if hit is None:
        rep.err("header Selmer filename: missing")
    elif selmer_name is not None:
        if os.path.basename(str(hit[1])) != os.path.basename(selmer_name):
            rep.err("header Selmer filename %r != actual %r"
                    % (hit[1], selmer_name))
    hit = _find_key(header, lambda k: "sha256" in _norm_key(k))
    if hit is None:
        rep.err("header Selmer sha256: missing")
    elif selmer_bytes is not None:
        m = re.search(r"[0-9a-fA-F]{64}", str(hit[1]))
        actual = hashlib.sha256(selmer_bytes).hexdigest()
        if m is None or m.group(0).lower() != actual:
            rep.err("header Selmer sha256 %r != sha256(file)=%s"
                    % (hit[1], actual))

    # testLabels / testCoeffs echoes, verbatim (branchB export discipline).
    for field, want in (("testLabels", selmer_labels),
                        ("testCoeffs", selmer_coeffs)):
        echo = _get(header, (field,))
        if echo is None:
            echo = _get(export, (field,))
        if echo is None:
            echo = _get(sigma, (field,))
        if echo is None:
            rep.err("%s echo: missing from export" % field)
        elif want is not None and echo != want:
            rep.err("%s echo != Selmer value (coordinate drift)" % field)

    # N pair: floor N >= 2e + guard, guard >= 10; second run N+10.
    n_pair = _parse_n_pair(header, export)
    n_val = None
    if n_pair is None:
        rep.err("header N pair: missing or unparseable")
    else:
        n_val, n2 = n_pair
        if n_val < 2 * e_ram + 10:
            rep.err("N=%d below floor 2e+10=%d (e=%d)"
                    % (n_val, 2 * e_ram + 10, e_ram))
        if n2 is not None and n2 != n_val + 10:
            rep.err("N pair %r: second value is not N+10" % (n_pair,))

    # Trust floor T = 2e+10, recomputed from t (never taken from the
    # export).  A present header echo must match exactly; presence is
    # required only on the v7 HalfCert route (checked in _check_tree),
    # so legacy doubling exports without the echo still verify.
    trust_floor = 2 * e_ram + 10
    header_t_present = _has(header, ("trust_floor_T", "trustFloorT",
                                     "trust_floor", "trustFloor"))
    if header_t_present:
        header_t = _get(header, ("trust_floor_T", "trustFloorT",
                                 "trust_floor", "trustFloor"))
        if not _is_int(header_t) or header_t != trust_floor:
            rep.err("header trust_floor_T: %r != recomputed T=2e+10=%d "
                    "(exported T never lowers the HalfCert residual bar)"
                    % (header_t, trust_floor))

    depth_cap = _get(header, ("depthCap", "depth_cap", "maxDepth"))
    if depth_cap is None:
        depth_cap = _get(export, ("depthCap", "depth_cap", "maxDepth"))
    if not _is_int(depth_cap) or depth_cap <= 0:
        rep.err("depth cap: missing or not a positive integer")
        depth_cap = None

    # ---- sigma block vs Selmer, shape ----------------------------------
    sigma_matrix = sigma.get("sigmaMatrix")
    sigma_d0 = sigma.get("sigmaD0")
    if sigma_matrix != block.get("sigmaMatrix"):
        rep.err("sigma.sigmaMatrix != Selmer sigmaMatrix")
    if sigma_d0 != block.get("sigmaD0"):
        rep.err("sigma.sigmaD0 != Selmer sigmaD0")

    s = None
    matrix_ok = (isinstance(sigma_matrix, list)
                 and len(sigma_matrix) == length
                 and all(_is_bitvec(row) for row in sigma_matrix)
                 and len({len(row) for row in sigma_matrix}) == 1)
    if not matrix_ok:
        rep.err("sigmaMatrix: not a %d x s 0/1 matrix" % length)
        sigma_matrix = None
    else:
        s = len(sigma_matrix[0])
        if s == 0:
            rep.err("sigmaMatrix: s = 0 columns")
    rep.s = s
    if s is not None:
        claimed_s = _get(sigma, ("s", "dim", "columns", "selmerDim"))
        if claimed_s != s:
            rep.err("sigma.s: %r != sigmaMatrix column count %d"
                    % (claimed_s, s))

    d0_mask = None
    if not _is_bitvec(sigma_d0, length):
        rep.err("sigmaD0: not a 0/1 vector of length %d" % length)
        sigma_d0 = None
    else:
        d0_mask = _mask(sigma_d0)
        if d0_mask == 0:
            rep.err("sigmaD0: zero vector")

    # ---- F2 colspace, rank, ker, basis, pi2Gamma ------------------------
    colspace = basis = None
    if sigma_matrix is not None and s:
        colspace, basis, _cols = f2_colspace_masks(sigma_matrix, length)
        rank = len(basis)
        rep.rank = rank
        claimed_rank = _get(sigma, ("rankSigma", "rank_sigma", "rank"))
        if claimed_rank != rank:
            rep.err("sigma.rankSigma: %r != recomputed rank %d"
                    % (claimed_rank, rank))
        claimed_ker = _get(sigma, ("kerSigmaDim", "ker_sigma_dim", "kerDim"))
        if claimed_ker != s - rank:
            rep.err("sigma.kerSigmaDim: %r != s-rank=%d"
                    % (claimed_ker, s - rank))
        if "kerSigmaDim" in block and block["kerSigmaDim"] != s - rank:
            rep.err("selmer.kerSigmaDim: %r != s-rank=%d"
                    % (block["kerSigmaDim"], s - rank))
        if d0_mask is not None and not f2_in_span(basis, d0_mask):
            rep.err("sigmaD0 not in colspace(sigma) (cond1 content fails)")

        im_basis = _get(sigma, ("imSigmaBasis", "im_sigma_basis",
                                "colspaceBasis"))
        if im_basis is None:
            rep.err("sigma.imSigmaBasis: missing")
        else:
            masks = _check_bitvec_list(rep, im_basis, length,
                                       "sigma.imSigmaBasis",
                                       sorted_deduped=False)
            if masks is not None:
                if any(not f2_in_span(basis, m) for m in masks):
                    rep.err("imSigmaBasis: element outside colspace(sigma)")
                if f2_rank(masks) != rank:
                    rep.err("imSigmaBasis: rank %d != colspace rank %d "
                            "(does not span)" % (f2_rank(masks), rank))
                if len(masks) != rank:
                    rep.err("imSigmaBasis: %d vectors for rank %d "
                            "(not a basis)" % (len(masks), rank))

        pi2 = _get(sigma, ("pi2Gamma", "pi2_gamma", "gammaImage"))
        if pi2 is None:
            rep.err("sigma.pi2Gamma: missing")
        else:
            masks = _check_bitvec_list(rep, pi2, length, "sigma.pi2Gamma",
                                       sorted_deduped=False)
            if masks is not None and d0_mask is not None:
                if set(masks) != {0, d0_mask}:
                    rep.err("pi2Gamma != {0, sigmaD0}")

    # ---- Newton certificate ---------------------------------------------
    newton = _get(export, ("newtonCert", "newton_cert", "newtonCertificate"))
    if not isinstance(newton, dict):
        rep.err("newtonCert: missing or not an object")
    else:
        e_val = _get(newton, ("e", "ramificationIndex", "ramification"))
        f_val = _get(newton, ("f", "residueDegree", "residue_degree"))
        count = _get(newton, ("count", "primeCount", "numPrimes",
                              "primesAbove2", "nPrimes"))
        if e_val != e_ram:
            rep.err("newtonCert.e: %r != 2t-1=%d" % (e_val, e_ram))
        if f_val != 1:
            rep.err("newtonCert.f: %r != 1" % (f_val,))
        if count != 1:
            rep.err("newtonCert prime count: %r != 1" % (count,))

    # ---- Calibration ------------------------------------------------------
    calib = export.get("calibration")
    if not isinstance(calib, (dict, list)) or not calib:
        rep.err("calibration: missing or empty")
    else:
        _check_calibration(rep, calib, sigma_d0, length)

    # ---- Y and Y_per_representative ---------------------------------------
    y_masks = None
    if "Y" not in export:
        rep.err("Y: missing")
    else:
        if isinstance(export["Y"], list) and not export["Y"]:
            rep.err("Y: empty (start nodes always contribute)")
        y_masks = _check_bitvec_list(rep, export["Y"], length, "Y")

    y_per = _get(export, ("Y_per_representative", "YPerRepresentative",
                          "Y_by_representative", "YPerRep"))
    if y_per is None:
        rep.err("Y_per_representative: missing")
    else:
        groups = list(y_per.values()) if isinstance(y_per, dict) else y_per
        if not isinstance(groups, list) or not groups:
            rep.err("Y_per_representative: not a non-empty list/dict")
        else:
            union = set()
            for i, g in enumerate(groups):
                gm = _check_bitvec_list(rep, g, length,
                                        "Y_per_representative[%d]" % i)
                if gm is not None:
                    union |= set(gm)
            if y_masks is not None and union != set(y_masks):
                rep.err("Y != union of Y_per_representative")

    # ---- Tree nodes ---------------------------------------------------------
    terminal_indices = _check_tree(rep, export, length, genus, n_val,
                                   depth_cap, y_masks, trust_floor,
                                   header_t_present)

    depth = _get(export, ("depth",))
    if depth is None:
        depth = _get(header, ("depth",))
    if not _is_int(depth) or depth < 0:
        rep.err("depth: missing or not a non-negative integer")
    elif depth_cap is not None and depth > depth_cap:
        rep.err("depth %d exceeds depth cap %d (cap hit = FAIL, "
                "never truncated Y)" % (depth, depth_cap))

    nu = _get(export, ("nu", "nuEvidence", "terminalNodeIndices",
                       "terminalNodes", "terminal_node_indices"))
    if nu is None:
        rep.err("nu/terminal-node evidence: missing")
    elif isinstance(nu, list):
        if not nu:
            rep.err("terminal-node evidence: empty list")
        if terminal_indices is not None:
            extra = [i for i in nu if i not in terminal_indices]
            if extra:
                rep.err("terminal-node evidence %r not among tree leaves %r"
                        % (extra, sorted(terminal_indices)))

    # ---- Provenance flags ---------------------------------------------------
    flags = _get(export, ("provenanceFlags", "provenance_flags",
                          "provenance"))
    flag_text = ""
    if isinstance(flags, list):
        flag_text = " ".join(str(f) for f in flags)
    elif isinstance(flags, dict):
        flag_text = " ".join("%s %s" % kv for kv in flags.items())
    elif isinstance(flags, str):
        flag_text = flags
    if not flag_text:
        rep.err("provenanceFlags: missing or empty")
    else:
        for need in ("HALVING-PRECISION-N", "J_Q2_2TORSION-ZERO"):
            if need not in flag_text:
                rep.err("provenanceFlags: %s missing" % need)
        has_partition = _has(header, ("partition", "partitionUsed")) or \
            _has(export, ("partition", "partitionUsed"))
        if "Q-CONSTANCY-COR3.2" not in flag_text and not has_partition:
            rep.err("provenanceFlags: neither Q-CONSTANCY-COR3.2 nor an "
                    "exported finite partition")
        # Inherited labels are copied, never upgraded/dropped.
        selmer_flags = ""
        if isinstance(selmer.get("provenance"), dict):
            selmer_flags = str(selmer["provenance"].get("flags", ""))
        selmer_flags += " " + str(block.get("flags", ""))
        if "GRH" in selmer_flags and "GRH" not in flag_text:
            rep.err("provenanceFlags: Selmer GRH label not carried over")
        if re.search(r"\biso\b", selmer_flags, re.I) and \
                not re.search(r"iso", flag_text, re.I):
            rep.err("provenanceFlags: Selmer iso-row label not carried over")

    # ---- cond2 recomputation --------------------------------------------------
    claimed, tag, claimed_excluded = _parse_cond2(export)
    rep.claimed_cond2 = claimed
    if claimed is None:
        rep.err("cond2: claimed bool missing")
    if tag is None:
        rep.err("cond2 justification tag: missing")
    elif tag not in ALLOWED_TAGS:
        rep.err("cond2 tag %r not in %r" % (tag, ALLOWED_TAGS))
    if tag == "q_computed_validation" and \
            "VALIDATION-ONLY" not in flag_text:
        rep.err("cond2 tag q_computed_validation without "
                "VALIDATION-ONLY flag in provenanceFlags")
    if claimed_excluded is None:
        rep.err("cond2 excluded-element list: missing")

    if y_masks is not None and basis is not None and d0_mask is not None:
        allowed = {0, d0_mask}
        excluded_masks = sorted(
            m for m in set(y_masks)
            if m not in allowed and f2_in_span(basis, m))
        rep.excluded = [_vec(m, length) for m in excluded_masks]
        rep.cond2 = not excluded_masks
        if claimed is not None and claimed != rep.cond2:
            rep.err("cond2 claimed %r != recomputed %r "
                    "(excluded elements in Y: %r)"
                    % (claimed, rep.cond2, rep.excluded))
        if claimed_excluded is not None:
            cm = _check_bitvec_list(rep, claimed_excluded, length,
                                    "cond2 excluded list")
            if cm is not None and sorted(cm) != excluded_masks:
                rep.err("cond2 excluded list != recomputed excluded set %r"
                        % (rep.excluded,))

    return rep


def _parse_n_pair(header, export):
    for src in (header, export):
        val = _get(src, ("N", "Ns", "N_pair", "Npair", "precisionN",
                         "halvingN", "N_values", "nPair"))
        if val is None:
            continue
        if _is_int(val):
            n2 = _get(src, ("N2", "Nplus10", "N_plus_10", "secondN"))
            return val, n2 if _is_int(n2) else None
        if isinstance(val, list) and val and all(_is_int(x) for x in val):
            return val[0], val[1] if len(val) > 1 else None
        if isinstance(val, str):
            nums = [int(x) for x in re.findall(r"\d+", val)]
            if nums:
                return nums[0], nums[1] if len(nums) > 1 else None
        if isinstance(val, dict):
            nums = [v for v in val.values() if _is_int(v)]
            if nums:
                return min(nums), max(nums) if len(nums) > 1 else None
    return None


def _parse_cond2(export):
    """cond2 may be a bool (with tag/excluded alongside) or an object."""
    raw = export.get("cond2")
    claimed = tag = excluded = None
    if isinstance(raw, bool):
        claimed = raw
    elif isinstance(raw, dict):
        for k in ("value", "bool", "pass", "holds", "cond2", "result"):
            if isinstance(raw.get(k), bool):
                claimed = raw[k]
                break
        tag = _get(raw, ("tag", "justification", "justificationTag"))
        excluded = _get(raw, ("excluded", "excludedElements",
                              "excluded_elements", "excludedInY"))
    if tag is None:
        tag = _get(export, ("cond2Tag", "cond2_tag", "tag"))
    if excluded is None:
        excluded = _get(export, ("excluded", "excludedElements",
                                 "excluded_elements"))
    return claimed, tag, excluded


def _check_calibration(rep, calib, sigma_d0, length):
    """Pass flags must be true; known vectors must match expectations;
    any expected/actual pair must agree.  (Calibration arithmetic itself
    is driver-side; this checks the exported evidence is self-consistent
    and green, per plan section 4.4.)"""
    def walk(node, path):
        if isinstance(node, dict):
            keys = {_norm_key(k): k for k in node}
            if "expected" in keys and "actual" in keys:
                if node[keys["expected"]] != node[keys["actual"]]:
                    rep.err("calibration %s: expected != actual" % path)
            for k, v in node.items():
                nk = _norm_key(k)
                if isinstance(v, bool) and any(
                        w in nk for w in ("pass", "ok", "equal", "green")):
                    if v is not True:
                        rep.err("calibration %s.%s: not true" % (path, k))
                if _is_bitvec(v, length) and sigma_d0 is not None:
                    if "plusd0" in nk:
                        if any(v):
                            rep.err("calibration %s.%s: vec(i(P)+D0) != 0"
                                    % (path, k))
                    elif nk.startswith("vec") and ("d0" in nk or "ip" in nk
                                                   or "4minustheta" in nk):
                        if v != sigma_d0:
                            rep.err("calibration %s.%s: vector != sigmaD0"
                                    % (path, k))
                walk(v, "%s.%s" % (path, k))
        elif isinstance(node, list):
            for i, v in enumerate(node):
                walk(v, "%s[%d]" % (path, i))
    walk(calib, "calibration")


def _node_field(node, names):
    return _get(node, names)


def _check_tree(rep, export, length, genus, n_val, depth_cap, y_masks,
                trust_floor, header_t_present):
    """Validate tree node rows; return set of leaf indices or None."""
    tree = export.get("tree")
    nodes = None
    if isinstance(tree, list):
        nodes = tree
    elif isinstance(tree, dict):
        nodes = _get(tree, ("nodes", "nodeRecords", "records"))
    if not isinstance(nodes, list) or not nodes:
        rep.err("tree: missing, empty, or not a list of node records")
        return None

    by_index = {}
    for pos, node in enumerate(nodes):
        if not isinstance(node, dict):
            rep.err("tree node at position %d: not an object (truncated?)"
                    % pos)
            continue
        idx = _node_field(node, ("index", "id", "idx"))
        if not _is_int(idx):
            rep.err("tree node at position %d: index missing/not int" % pos)
            continue
        if idx in by_index:
            rep.err("tree node index %d: duplicated" % idx)
        by_index[idx] = node

    children = {idx: [] for idx in by_index}
    node_masks = {}
    header_t_reported = [False]  # report missing header T once, not per node
    for idx, node in by_index.items():
        # Parent / coset / depth / guard: presence is required (a
        # truncated node row must fail, not default).
        if not _has(node, ("parent", "parentIndex", "parent_index")):
            rep.err("node %d: parent field missing (truncated row?)" % idx)
            parent = None
        else:
            parent = _node_field(node, ("parent", "parentIndex",
                                        "parent_index"))
        if parent is not None and parent != -1:
            if not _is_int(parent) or parent not in by_index:
                rep.err("node %d: parent %r is not a valid node index"
                        % (idx, parent))
            elif parent == idx:
                rep.err("node %d: is its own parent" % idx)
            else:
                children[parent].append(idx)

        coset = _node_field(node, ("coset",))
        if coset not in (0, 1, "0", "1", "D0", "d0"):
            rep.err("node %d: coset %r not in {0, D0}" % (idx, coset))

        depth = _node_field(node, ("depth",))
        if not _is_int(depth) or depth < 0:
            rep.err("node %d: depth missing/not a non-negative int" % idx)
        elif depth_cap is not None and depth > depth_cap:
            rep.err("node %d: depth %d exceeds cap %d"
                    % (idx, depth, depth_cap))

        guard = _node_field(node, ("guardBitsConsumed",
                                   "guard_bits_consumed",
                                   "guardConsumed", "guard"))
        if not _is_int(guard) or guard < 0:
            rep.err("node %d: guard bits consumed missing/not >= 0" % idx)

        # Mumford coefficient rows: strings, parse, length <= g+1,
        # residues mod 2^N.
        mumford = node.get("mumford") if isinstance(node.get("mumford"),
                                                   dict) else {}
        for label, names, allow_empty in (
                ("a", ("mumfordA", "a", "A", "coeffsA"), False),
                ("b", ("mumfordB", "b", "B", "coeffsB"), True)):
            row = _node_field(node, names)
            if row is None:
                row = mumford.get(label)
            if not isinstance(row, list) or (not row and not allow_empty):
                rep.err("node %d: Mumford %s row missing/empty "
                        "(truncated row?)" % (idx, label))
                continue
            if len(row) > genus + 1:
                rep.err("node %d: Mumford %s row length %d > g+1=%d"
                        % (idx, label, len(row), genus + 1))
            for j, c in enumerate(row):
                if not isinstance(c, str):
                    rep.err("node %d: Mumford %s[%d] is not a string "
                            "(JSON numbers lose precision above 2^53)"
                            % (idx, label, j))
                    break
                try:
                    val = int(c, 10)
                except ValueError:
                    rep.err("node %d: Mumford %s[%d]=%r does not parse "
                            "as an integer" % (idx, label, j, c))
                    break
                if n_val is not None and not (0 <= val < (1 << n_val)):
                    rep.err("node %d: Mumford %s[%d] outside [0, 2^N)"
                            % (idx, label, j))
                    break

        vec = _node_field(node, ("pairingVector", "pairing_vector",
                                 "pairing", "vector", "pairVec"))
        if not _is_bitvec(vec, length):
            rep.err("node %d: pairing vector missing or not length %d "
                    "(truncated row?)" % (idx, length))
        else:
            node_masks[idx] = _mask(vec)
            divisible = _node_field(node, ("divisible", "isDivisible"))
            if not isinstance(divisible, bool):
                rep.err("node %d: divisible flag missing/not bool" % idx)
            elif divisible != (not any(vec)):
                rep.err("node %d: divisible=%r but pairing vector %s zero"
                        % (idx, divisible, "is" if not any(vec) else "is not"))

        # Half verification, two mutually exclusive routes, fail-closed:
        # legacy doubling_verified=true (v6, no cert fields at all), or
        # v7 HalfCert (doubling_verified=false + half flags true +
        # cert method + integer residual abs_prec >= T + trust floors).
        # Anything partial, mistyped, disagreeing, or contradictory
        # (doubling and cert together; cert claim on a root) fails: a
        # half with neither a double-back nor a full cert is never data.
        def _flag_values(names):
            return [node[k] for k in names if k in node]

        doubling_vals = _flag_values(("doublingVerified",
                                      "doubling_verified",
                                      "doubleVerified", "verifiedDoubling"))
        doubling = None
        if (not doubling_vals
                or any(not isinstance(v, bool) for v in doubling_vals)
                or len(set(doubling_vals)) != 1):
            rep.err("node %d: doubling-verified flag missing/not bool/"
                    "disagreeing aliases %r" % (idx, doubling_vals))
        else:
            doubling = doubling_vals[0]

        half_vals = _flag_values(("half_verified", "halfVerified"))
        method_vals = _flag_values(("half_verification",
                                    "halfVerification"))
        method = method_vals[0] if method_vals else None
        resid_vals = _flag_values(("cert_residual_min_abs_prec",
                                   "certResidualMinAbsPrec"))
        resid = resid_vals[0] if resid_vals else None
        node_t_vals = _flag_values(("trust_floor", "trustFloor"))
        if len(set(map(repr, method_vals))) > 1:
            rep.err("node %d: half_verification aliases disagree %r"
                    % (idx, method_vals))
        if len(set(map(repr, resid_vals))) > 1:
            rep.err("node %d: cert_residual_min_abs_prec aliases "
                    "disagree %r" % (idx, resid_vals))
        if node_t_vals and (len(set(map(repr, node_t_vals))) > 1
                            or not _is_int(node_t_vals[0])
                            or node_t_vals[0] != trust_floor):
            rep.err("node %d: trust_floor %r != recomputed T=%d"
                    % (idx, node_t_vals, trust_floor))
        cert_claim = (any(v is True for v in half_vals)
                      or method in HALF_CERT_METHODS
                      or resid is not None)
        is_root = parent is None or parent == -1
        if is_root:
            if doubling is True:
                rep.err("node %d: root claims doubling-verified "
                        "(roots are not halves)" % idx)
            if cert_claim or method not in (None, "root"):
                rep.err("node %d: root claims HalfCert verification "
                        "(half=%r method=%r residual=%r); roots carry "
                        "half_verification=root and no residual"
                        % (idx, half_vals, method, resid))
            if any(not isinstance(v, bool) or v for v in half_vals):
                rep.err("node %d: root half-verified flag not false %r"
                        % (idx, half_vals))
        elif doubling is True:
            if cert_claim or method is not None or half_vals:
                rep.err("node %d: doubling-verified=true together with "
                        "HalfCert fields (half=%r method=%r residual=%r) "
                        "is contradictory provenance: v7 computes no "
                        "double, legacy v6 exports no cert"
                        % (idx, half_vals, method, resid))
        elif doubling is False:
            # v7 HalfCert route: every cert field required, exact types.
            if not half_vals or any(v is not True for v in half_vals):
                rep.err("node %d: HalfCert half_verified/halfVerified "
                        "not present-and-true %r" % (idx, half_vals))
            if method not in HALF_CERT_METHODS:
                rep.err("node %d: HalfCert half_verification %r not in "
                        "%r" % (idx, method, HALF_CERT_METHODS))
            if not _is_int(resid) or resid < trust_floor:
                rep.err("node %d: HalfCert cert_residual_min_abs_prec "
                        "%r is not an integer >= T=%d (residual "
                        "abs_prec>=T is the cert acceptance floor; "
                        "missing/None/bool/string fails closed)"
                        % (idx, resid, trust_floor))
            if not node_t_vals:
                rep.err("node %d: HalfCert trust_floor field missing "
                        "(must echo recomputed T=%d)" % (idx, trust_floor))
            if not header_t_present and not header_t_reported[0]:
                header_t_reported[0] = True
                rep.err("header trust_floor_T: missing (required on "
                        "the v7 HalfCert route; T=%d recomputed from t)"
                        % trust_floor)

    # Depth consistency along parent chains (also catches cycles).
    for idx, node in by_index.items():
        depth = _node_field(node, ("depth",))
        parent = _node_field(node, ("parent", "parentIndex", "parent_index"))
        if parent is None or parent == -1:
            if _is_int(depth) and depth != 0:
                rep.err("node %d: root with depth %d != 0" % (idx, depth))
        elif parent in by_index:
            pdepth = _node_field(by_index[parent], ("depth",))
            if _is_int(depth) and _is_int(pdepth) and depth != pdepth + 1:
                rep.err("node %d: depth %d != parent depth %d + 1"
                        % (idx, depth, pdepth))

    leaves = {idx for idx in by_index if not children[idx]}
    for idx in leaves:
        if node_masks.get(idx) == 0:
            rep.err("node %d: terminal (leaf) node is divisible; tree "
                    "is incomplete or depth-capped, Y cannot be trusted"
                    % idx)
    if y_masks is not None:
        y_set = set(y_masks)
        for idx, m in node_masks.items():
            if m not in y_set:
                rep.err("node %d: pairing vector not in Y" % idx)
    return leaves


# --------------------------------------------------------------------------
# Synthetic fixtures + mutation self-tests
# --------------------------------------------------------------------------

def _synthetic(t=3, s=3):
    """Clean synthetic (export, selmer, selmer_bytes).  Default: t=3
    (length 7), s=3, colspace = span{e0,e1,e2}, sigmaD0 = e0, so e1/e2
    are excluded im-sigma elements available for the flip mutation.
    s=1 gives the C7-shaped vacuous case (colspace = {0, sigmaD0})."""
    length = 2 * t + 1
    e = lambda j: [1 if i == j else 0 for i in range(length)]  # noqa: E731
    sigma_d0 = e(0)
    sigma_matrix = [[1 if (i == c) else 0 for c in range(s)]
                    for i in range(length)]
    labels = ["gamma_%d" % j for j in range(length)]
    coeffs = [[["%d" % (j + 1), "1"]] for j in range(length)]
    selmer = {
        "t": t,
        "provenance": {"tool": "synthetic", "flags": "synthetic fixture"},
        "stollSigma": {
            "localDim": length, "rankAug": length, "complete": True,
            "cond1": True, "testLabels": labels, "testCoeffs": coeffs,
            "sigmaMatrix": sigma_matrix, "sigmaD0": sigma_d0,
            "kerSigmaDim": 0, "flags": "synthetic",
        },
    }
    selmer_bytes = ("json\n" + json.dumps(selmer)).encode("utf-8")

    # Y: 0, sigmaD0, and two vectors outside the colspace (e_{s}, e0+e_s).
    outside = e(s) if s < length else e(length - 1)
    outside2 = [a ^ b for a, b in zip(sigma_d0, outside)]
    y = sorted([[0] * length, sigma_d0, outside, outside2])
    # Tree: roots vec=sigmaD0 and vec=0 (divisible); the divisible root
    # is halved, giving children with the two outside vectors (leaves).
    def node(idx, parent, coset, vec, depth, doubling):
        return {"index": idx, "parent": parent, "coset": coset,
                "mumfordA": ["1", "0"], "mumfordB": ["0"],
                "pairingVector": vec, "divisible": not any(vec),
                "doublingVerified": doubling, "depth": depth,
                "guardBitsConsumed": 0}
    tree = [node(0, None, "D0", sigma_d0, 0, False),
            node(1, None, 0, [0] * length, 0, False),
            node(2, 1, 0, outside, 1, True),
            node(3, 1, "D0", outside2, 1, True)]
    n_val = 2 * (2 * t - 1) + 10
    export = {
        "header": {
            "t": t, "branch": "synthetic",
            "model": "W^2 = g_t(y), g_t = 4R_{2t}(y)-3, W = 2x+1",
            "diskCongruence": "y = 4 (mod 8)",
            "representatives": [4, 12, 20, 28],
            "selmerJson": "synthetic_selmer.json",
            "selmerSha256": hashlib.sha256(selmer_bytes).hexdigest(),
            "testLabels": labels, "testCoeffs": coeffs,
            "hilbertImplementation": "(a) global-lift nfhilbert",
            "toolVersions": {"python": "synthetic", "pari": "synthetic"},
            "N": [n_val, n_val + 10], "depthCap": 40,
            "codeVersion": "synthetic", "runtimeSeconds": 0,
            "constancy_at_mod": 8,
        },
        "sigma": {
            "s": s, "kerSigmaDim": 0, "rankSigma": s,
            "sigmaMatrix": copy.deepcopy(sigma_matrix),
            "sigmaD0": sigma_d0,
            "imSigmaBasis": [e(c) for c in range(s)],
            "pi2Gamma": [[0] * length, sigma_d0],
        },
        "newtonCert": {"e": 2 * t - 1, "f": 1, "count": 1},
        "calibration": {"vecIP": sigma_d0, "vecD0": sigma_d0,
                        "vecIPplusD0": [0] * length, "pass": True},
        "tree": tree,
        "Y": y,
        "Y_per_representative": [y],
        "depth": 1,
        "nu": [0, 2, 3],
        "cond2": {"value": True, "tag": "q_computed", "excluded": []},
        "provenanceFlags": ["HALVING-PRECISION-N", "Q-CONSTANCY-COR3.2",
                            "J_Q2_2TORSION-ZERO"],
    }
    return export, selmer, selmer_bytes


def _v7_variant(export, t):
    """Rewrite a synthetic legacy export into v7 HalfCert shape:
    header trust_floor_T = T = 2(2t-1)+10; roots half=false/method=root/
    residual None; non-roots doubling_verified=false, half flags true,
    method stoll51-cert-v1, residual exactly T (the >= boundary)."""
    trust_floor = 2 * (2 * t - 1) + 10
    out = copy.deepcopy(export)
    out["header"]["trust_floor_T"] = trust_floor
    for node in out["tree"]:
        node.pop("doublingVerified", None)
        node["doubling_verified"] = False
        node["trust_floor"] = trust_floor
        if node["parent"] is None:
            node["half_verified"] = False
            node["halfVerified"] = False
            node["half_verification"] = "root"
            node["cert_residual_min_abs_prec"] = None
        else:
            node["half_verified"] = True
            node["halfVerified"] = True
            node["half_verification"] = "stoll51-cert-v1"
            node["cert_residual_min_abs_prec"] = trust_floor
    return out, trust_floor


def self_test():
    failures = []

    def check(name, export, selmer, raw, want_ok, want_substr=None):
        rep = verify_export(export, selmer, selmer_bytes=raw,
                            selmer_name="synthetic_selmer.json")
        ok = rep.ok
        good = (ok == want_ok)
        if want_substr is not None:
            good = good and any(want_substr in e for e in rep.errors)
        print("SELF-TEST %-34s ok=%s expected_ok=%s %s"
              % (name, ok, want_ok, "PASS" if good else "FAIL"))
        if not good:
            failures.append(name)
            for e in rep.errors:
                print("    error: %s" % e)
        return rep

    export, selmer, raw = _synthetic()
    check("clean synthetic", export, selmer, raw, True)

    # Mutation 1 (required): flip a Y entry to an extra im-sigma element.
    # e1 is in colspace(sigma) but not in {0, sigmaD0}; keep Y sorted and
    # deduped so only the cond2 inclusion can catch it.  The tree/Y_per_rep
    # are updated to match, isolating cond2 from shape consistency.
    mut = copy.deepcopy(export)
    extra = [0, 1, 0, 0, 0, 0, 0]
    mut["Y"] = sorted([v if v != [0, 0, 0, 1, 0, 0, 0] else extra
                       for v in mut["Y"]])
    mut["Y_per_representative"] = [mut["Y"]]
    mut["tree"][2]["pairingVector"] = extra
    rep = check("flip Y to extra im-sigma element", mut, selmer, raw,
                False, "cond2")
    if rep.cond2 is not False or extra not in rep.excluded:
        failures.append("flip Y: excluded element not identified")
        print("SELF-TEST flip Y excluded identification FAIL: %r"
              % (rep.excluded,))

    # Same flip, but honestly reported: consistent export, cond2 false.
    mut2 = copy.deepcopy(mut)
    mut2["cond2"] = {"value": False, "tag": "q_computed",
                     "excluded": [extra]}
    rep = verify_export(mut2, selmer, selmer_bytes=raw,
                        selmer_name="synthetic_selmer.json")
    good = rep.consistent and rep.cond2 is False and not rep.ok
    print("SELF-TEST %-34s consistent=%s cond2=%s %s"
          % ("honest cond2=false export", rep.consistent, rep.cond2,
             "PASS" if good else "FAIL"))
    if not good:
        failures.append("honest cond2=false")
        for e in rep.errors:
            print("    error: %s" % e)

    # Mutation 2 (required): truncate a node row.
    mut = copy.deepcopy(export)
    mut["tree"][2]["pairingVector"] = mut["tree"][2]["pairingVector"][:-1]
    check("truncate node pairing vector", mut, selmer, raw, False, "node 2")
    mut = copy.deepcopy(export)
    del mut["tree"][3]["doublingVerified"]
    check("truncate node (drop flag)", mut, selmer, raw, False, "node 3")
    mut = copy.deepcopy(export)
    mut["tree"][2]["mumfordA"] = []
    check("truncate node Mumford row", mut, selmer, raw, False, "node 2")

    # Mutation 3: alter testLabels echo.
    mut = copy.deepcopy(export)
    mut["header"]["testLabels"] = list(reversed(mut["header"]["testLabels"]))
    check("alter testLabels echo", mut, selmer, raw, False, "testLabels")

    # Mutation 4: flip a sigmaMatrix entry (the C7 vacuous-case mutation).
    mut = copy.deepcopy(export)
    mut["sigma"]["sigmaMatrix"][5][0] ^= 1
    check("flip sigmaMatrix entry", mut, selmer, raw, False, "sigmaMatrix")

    # Mutation 5: wrong Selmer sha256 in header.
    mut = copy.deepcopy(export)
    mut["header"]["selmerSha256"] = "0" * 64
    check("wrong selmer sha256", mut, selmer, raw, False, "sha256")

    # Mutation 6: unsorted Y / wrong imSigmaBasis span / flipped claim.
    mut = copy.deepcopy(export)
    mut["Y"] = list(reversed(mut["Y"]))
    mut["Y_per_representative"] = [mut["Y"]]
    check("unsorted Y", mut, selmer, raw, False, "sorted")
    mut = copy.deepcopy(export)
    mut["sigma"]["imSigmaBasis"] = mut["sigma"]["imSigmaBasis"][:-1]
    check("imSigmaBasis does not span", mut, selmer, raw, False,
          "imSigmaBasis")
    mut = copy.deepcopy(export)
    mut["cond2"]["value"] = False
    check("cond2 claim flipped", mut, selmer, raw, False, "cond2 claimed")

    # C7-shaped s=1 vacuous case: clean passes, sigma flip fails.
    export1, selmer1, raw1 = _synthetic(t=7, s=1)
    check("clean s=1 (C7-shaped)", export1, selmer1, raw1, True)
    mut = copy.deepcopy(export1)
    mut["sigma"]["sigmaMatrix"][3][0] ^= 1
    check("s=1 flip sigmaMatrix entry", mut, selmer1, raw1, False,
          "sigmaMatrix")

    # v7 HalfCert route: clean at the residual == T boundary passes;
    # the other two cert methods pass; every partial/contradictory/
    # lowered-floor mutation fails closed.
    v7, trust_floor = _v7_variant(export, 3)
    check("clean v7 HalfCert (residual == T)", v7, selmer, raw, True)
    for method in ("squarefree-only", "identity"):
        mut = copy.deepcopy(v7)
        for node in mut["tree"]:
            if node["parent"] is not None:
                node["half_verification"] = method
        check("clean v7 method %s" % method, mut, selmer, raw, True)

    def v7_mut(name, fn, substr="node 2"):
        mut = copy.deepcopy(v7)
        fn(mut)
        check(name, mut, selmer, raw, False, substr)

    v7_mut("v7 residual T-1",
           lambda m: m["tree"][2].update(
               cert_residual_min_abs_prec=trust_floor - 1),
           "cert_residual_min_abs_prec")
    v7_mut("v7 residual None",
           lambda m: m["tree"][2].update(cert_residual_min_abs_prec=None),
           "cert_residual_min_abs_prec")
    v7_mut("v7 residual deleted",
           lambda m: m["tree"][2].pop("cert_residual_min_abs_prec"),
           "cert_residual_min_abs_prec")
    v7_mut("v7 residual bool",
           lambda m: m["tree"][2].update(cert_residual_min_abs_prec=True),
           "cert_residual_min_abs_prec")
    v7_mut("v7 residual string",
           lambda m: m["tree"][2].update(
               cert_residual_min_abs_prec=str(trust_floor)),
           "cert_residual_min_abs_prec")
    v7_mut("v7 half flags false",
           lambda m: m["tree"][2].update(half_verified=False,
                                         halfVerified=False),
           "half_verified")
    v7_mut("v7 half aliases disagree",
           lambda m: m["tree"][2].update(halfVerified=False),
           "half_verified")
    v7_mut("v7 half flags deleted",
           lambda m: (m["tree"][2].pop("half_verified"),
                      m["tree"][2].pop("halfVerified")),
           "half_verified")
    v7_mut("v7 method root on non-root",
           lambda m: m["tree"][2].update(half_verification="root"),
           "half_verification")
    v7_mut("v7 method unknown",
           lambda m: m["tree"][2].update(half_verification="cantor-double"),
           "half_verification")
    v7_mut("v7 method deleted",
           lambda m: m["tree"][2].pop("half_verification"),
           "half_verification")
    v7_mut("v7 doubling=true plus cert",
           lambda m: m["tree"][2].update(doubling_verified=True),
           "contradictory")
    v7_mut("v7 doubling flag deleted",
           lambda m: m["tree"][2].pop("doubling_verified"),
           "doubling-verified")
    v7_mut("v7 node trust_floor lowered",
           lambda m: m["tree"][2].update(trust_floor=trust_floor - 1),
           "trust_floor")
    v7_mut("v7 node trust_floor deleted",
           lambda m: m["tree"][2].pop("trust_floor"),
           "trust_floor")
    v7_mut("v7 header trust_floor_T lowered",
           lambda m: m["header"].update(trust_floor_T=0),
           "trust_floor_T")
    v7_mut("v7 header trust_floor_T deleted",
           lambda m: m["header"].pop("trust_floor_T"),
           "trust_floor_T")
    # Lowered header T must not rescue a below-T residual either.
    def _lower_both(m):
        m["header"]["trust_floor_T"] = 0
        m["tree"][2]["trust_floor"] = 0
        m["tree"][2]["cert_residual_min_abs_prec"] = trust_floor - 1
    v7_mut("v7 lowered T + residual T-1", _lower_both, "trust_floor")
    v7_mut("v7 root claims cert",
           lambda m: m["tree"][0].update(
               half_verified=True, halfVerified=True,
               half_verification="stoll51-cert-v1",
               cert_residual_min_abs_prec=trust_floor),
           "node 0")
    # Legacy route unchanged, but doubling=false with no cert is data-free.
    mut = copy.deepcopy(export)
    mut["tree"][2]["doublingVerified"] = False
    check("legacy doubling=false, no cert", mut, selmer, raw, False,
          "node 2")

    # File round-trip through the loaders (incl. legacy json\\n header).
    with tempfile.TemporaryDirectory() as td:
        epath = os.path.join(td, "stoll_q_synthetic_export.json")
        spath = os.path.join(td, "synthetic_selmer.json")
        with open(epath, "w") as fh:
            json.dump(export, fh)
        with open(spath, "wb") as fh:
            fh.write(raw)
        rep = verify_files(epath, spath)
        good = rep.ok
        print("SELF-TEST %-34s ok=%s %s"
              % ("file round-trip", rep.ok, "PASS" if good else "FAIL"))
        if not good:
            failures.append("file round-trip")
            for e in rep.errors:
                print("    error: %s" % e)

    print("RESULT stoll_q_verifier self_test=%s failures=%d"
          % ("PASS" if not failures else "FAIL", len(failures)))
    return 0 if not failures else 1


def verify_files(export_path, selmer_path):
    export, _ = load_json_file(export_path)
    selmer, selmer_bytes = load_json_file(selmer_path)
    return verify_export(export, selmer, selmer_bytes=selmer_bytes,
                         selmer_name=selmer_path)


def main(argv):
    args = [a for a in argv[1:] if not a.startswith("--")]
    if "--self-test" in argv[1:]:
        return self_test()
    if len(args) != 2:
        print(__doc__.split("Usage:")[1].strip(), file=sys.stderr)
        return 2
    try:
        rep = verify_files(args[0], args[1])
    except (OSError, ValueError) as exc:
        print("FAIL load: %s" % exc)
        print("RESULT stoll_q_verifier ok=0 consistent=0 load_error=1")
        return 1
    for e in rep.errors:
        print("FAIL %s" % e)
    if rep.consistent and rep.cond2 is False:
        print("NOTE export is consistent but cond2 is FALSE; excluded "
              "im-sigma elements in Y: %r (genuine inclusion failure, "
              "route per plan section 7)" % (rep.excluded,))
    print(rep.result_line())
    return 0 if rep.ok else 1


if __name__ == "__main__":
    sys.exit(main(sys.argv))

# Friction footer
# - Slowed by: the export schema (plan section 5) names fields but not
#   every exact key spelling (cond2 bool-vs-object, nu evidence shape,
#   N-pair encoding, node field names), and no driver export exists yet
#   to pin them against; the verifier therefore accepts documented
#   aliases for container shapes while staying strict on values, and
#   requires presence of every section-5 field under some alias so a
#   truncated export still fails.
# - Guessed: node semantics that non-root nodes are the halves and must
#   be doubling-verified, leaves are non-divisible, node vectors are
#   contained in Y, and Y equals the union of Y_per_representative;
#   testCoeffs echo is required in the export (branchB discipline),
#   although plan section 5 lists only the testLabels echo in the header.
#   If the driver's first C7 validation export disagrees on any of
#   these, fix the alias/semantics here in the same slot and rerun the
#   mutation self-tests -- do not weaken the cond2/colspace checks.
# - v7 HalfCert (swarm35): the driver helper half_verification_accepted
#   allowed cert_residual_min_abs_prec=None; this verifier is stricter
#   (integer residual >= T required, T recomputed from t, header/node
#   trust-floor echoes required and exact, doubling+cert and root cert
#   claims rejected).  Full cert witnesses are not exported, so PASS
#   still does not recompute residuals -- do not over-claim it.
# - Rule that would help: driver and verifier briefs ship the exact
#   export key spellings (or one synthetic export fixture) with the
#   schema, so independent implementations do not each invent aliases;
#   the mutation tests (flip Y to an extra im-sigma element, truncate a
#   node) are part of acceptance for every verifier change.
