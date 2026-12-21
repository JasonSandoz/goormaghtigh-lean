#!/usr/bin/env python3
"""t9 enlarged-Gamma box search: stages A-int and B1/B2/B3 only.

Spec: drafts/t9_d1_search_exec.md secs 1-5 (targets, sieve, exact
boxes, acceptance). Labels, quotable only whole: t9 v3
GRH-conditional, kerDim s=4 / threshold 6 / slack 2, cond1=0,
kerSigmaDim=1, isoUsed=0, clgp order 2, verifier PASS, export
sha256 7158fdee...21944. Repair iff coords(D1) in
{T1=(1,0,1,1), T2=(0,0,1,0)}; off-target = finite-index exit,
never cond1 repair. Box exhaustion is evidence, never
NONE-EXIST / r=2 proof. A verified D1 alone closes nothing
(delta_class<=2 + theory fields owed); no LTS upload here.

SIEVE CORRECTION (measured 2026-12-21, calibration gate below):
the skeleton t9_gen_search.aux_conditions/sieve_mask are WRONG
and are NOT used here. They take r a root of f9 mod ell and
require legendre(u(r)) = (-1)^d * legendre(alpha_j); the known
D0 (u=y, alpha_D0 support {2,5,6,8}) passes only 28/64 of those
conditions. The plan sec 4 rule is: r a root of h=4*f9+1 mod ell
(theta = r mod a prime above ell, residue field F_ell), alpha_j
evaluated at z=r^-1, and legendre(u(r),ell) must equal
legendre((-1)^d * alpha_j, ell) for >=1 target j. D0 passes
165/165 such conditions with ell<1000. This file implements the
plan rule and hard-gates every run on D0 (u=y vs alpha_D0) and
u=y^2 (vs alpha=1) passing ALL auxiliary conditions; any
failure refuses before searching. u(r)=0 mod ell is
unknown-pass, never a rejection.

Boxes (exact c0!=0 counts, exec sheet sec 3):
  A-int  y in [-10^6,10^6], 2,000,001 values, 4*f9(y)+1 square.
         Subset of plan stage A (A-rat NOT done here).
  B1 H=1 d=2..8: 6,558   B2 H=2: 390,620   B3 H=3: 5,764,794
  B  = B1+B2+B3 sequential (6,161,972).
Survivors are exact-verified in-slot via t9_exact_verifier
(Mumford identity + delta coords + square certificate) unless
--no-exact (benchmark/smoke only; survivors then UNVERIFIED and
target_hits/offtarget_hits are reported as -1, never 0-claimed).
Outputs must not pre-exist (no overwrite); checkpoint is
rewritten per degree chunk. RESULT line required; missing
RESULT = failure at any EXIT. --max-scan is smoke-only and
reports status=SMOKE, never EXHAUSTED.
"""
import argparse, hashlib, itertools, json, math, sys, time
from pathlib import Path

HERE = Path(__file__).resolve().parent
REPO = HERE.parent
sys.path.insert(0, str(HERE))
import t9_gen_search as gen          # pinned export, alpha_mod, legendre
import t9_exact_verifier as verifier  # exact stage

EXPORT = HERE / "t9_selmer_fast_v3.json"
gen.EXPORT = EXPORT
D0_SUPPORT = (2, 5, 6, 8)
BOX_COUNTS = {"A-int": 2_000_001, "B1": 6_558, "B2": 390_620,
              "B3": 5_764_794, "B": 6_161_972}
B_HEIGHT = {"B1": 1, "B2": 2, "B3": 3}


def refuse(msg):
    print(f"RESULT t9_box_search REFUSE {msg}")
    sys.exit(2)


# ---------- auxiliary conditions (plan sec 4, corrected) ----------

def alpha_support(d, support, r, ell):
    """prod a_i (i in support) at z=r^-1 mod ell; None on denom."""
    z = pow(r, -1, ell)
    coeffs = gen.ambient_coeffs(d)
    val = 1
    for i in support:
        if any(q % ell == 0 for _, q in coeffs[i]):
            return None
        val = val * sum(n * pow(z, k, ell) * pow(q, -1, ell)
                        for k, (n, q) in enumerate(coeffs[i])) % ell
    return val


def aux_conditions(d, need=64):
    """(ell, r, sign1, sign2): ell not in S, odd, h(r)=4*f9(r)+1=0
    mod ell, sign_j = legendre(alpha_j(r^-1), ell), both nonzero.
    Canonical order decreasing ell (hash recorded); evaluation
    order is same-sign-first for speed only."""
    for bound in (1000, 2000, 5000):
        conds = []
        for ell in gen.primes_below(bound):
            if ell in gen.S_FIN or ell == 2:
                continue
            for r in range(ell):
                if (4 * gen.f9(r) + 1) % ell:
                    continue
                a1 = gen.alpha_mod(d, 1, r, ell)
                a2 = gen.alpha_mod(d, 2, r, ell)
                if a1 and a2:
                    conds.append((ell, r, gen.legendre(a1, ell),
                                  gen.legendre(a2, ell)))
        if len(conds) >= need:
            conds.sort(key=lambda c: -c[0])
            return conds[:need]
    refuse(f"aux_conditions_{len(conds)}_lt_{need}")


def req_signs(conds, deg):
    """Per-cond required legendre(u(r)) per target:
    legendre((-1)^deg * alpha_j) = legendre(-1,ell)^deg * sign_j."""
    out = []
    for ell, r, s1, s2 in conds:
        flip = (1 if ell % 4 == 1 else -1) if deg % 2 else 1
        out.append((ell, r, flip * s1, flip * s2))
    # same-sign conditions kill ~1/2 per check; differing-sign
    # only split the mask. Evaluate same-sign first.
    out.sort(key=lambda c: c[2] != c[3])
    return out


def sieve_mask(u_coeffs, conds):
    """2-bit target mask surviving all conditions (u monic,
    coeffs low->high). u(r)=0 mod ell => unknown-pass."""
    deg = len(u_coeffs) - 1
    mask = 0b11
    for ell, r, q1, q2 in req_signs(conds, deg):
        ur = 0
        for c in reversed(u_coeffs):
            ur = (ur * r + c) % ell
        if ur == 0:
            continue
        lu = 1 if pow(ur, (ell - 1) // 2, ell) == 1 else -1
        if lu != q1:
            mask &= ~1
        if lu != q2:
            mask &= ~2
        if not mask:
            break
    return mask


def calibration_gate(d, conds):
    """Hard gate: D0 and the square must pass every condition
    against their known alphas. Failure = sieve convention bug,
    refuse before any box opens."""
    for ell, r, _, _ in conds:
        a_d0 = alpha_support(d, D0_SUPPORT, r, ell)
        if not a_d0:
            refuse(f"calibration_alpha_d0_zero_ell{ell}")
        # u=y, deg 1: legendre(r) =?= legendre(-alpha_D0)
        if gen.legendre(r, ell) != gen.legendre(-a_d0, ell):
            refuse(f"calibration_D0_fail_ell{ell}_r{r}")
        # u=y^2, deg 2, alpha=1: legendre(r^2)=1 = legendre(1)
        if gen.legendre(r * r, ell) != 1:
            refuse(f"calibration_y2_fail_ell{ell}_r{r}")
    chash = hashlib.sha256(repr(conds).encode()).hexdigest()[:16]
    print(f"RESULT t9_box_search CALIBRATE_OK aux={len(conds)} "
          f"cond_hash={chash} D0_pass=all y2_pass=all")
    return chash


# ---------- exact verification of survivors ----------

def exact_record(u, stage, mask):
    r = verifier.verify_candidate(u, export_path=EXPORT)
    rec = {"stage": stage, "u": u, "sieve_mask": mask,
           "status": r["status"], "label": r.get("label"),
           "coords": list(r["coords"]) if r.get("coords") else None,
           "v": [str(c) for c in r["v"]] if r.get("v") else None,
           "ambient": r.get("ambient"),
           "selmer_sha256": gen.EXPORT_SHA256,
           "saturation": "UNKNOWN"}
    return rec


# ---------- stage A-int ----------

def stage_a_int(out_f, checkpoint, max_scan, no_exact, conds_hash):
    # Modular prefilter: y mod p must allow 4*f9(y)+1 to be a
    # square mod p. Exact isqrt on survivors only.
    filters = []
    for p in gen.primes_below(200):
        if p == 2:
            continue
        allowed = frozenset(
            y for y in range(p)
            if gen.legendre(4 * gen.f9(y) + 1, p) != -1)
        if len(allowed) < p:
            filters.append((len(allowed) / p, p, allowed))
    filters.sort()
    filters = [(p, a) for _, p, a in filters[:10]]
    scanned = survivors = target = offtarget = 0
    t0 = time.time()
    for y in range(-1_000_000, 1_000_001):
        if max_scan and scanned >= max_scan:
            break
        scanned += 1
        if any(y % p not in a for p, a in filters):
            continue
        val = 4 * gen.f9(y) + 1
        if val < 0:
            continue
        x = math.isqrt(val)
        if x * x != val:
            continue
        survivors += 1
        if y == 0:
            rec = {"stage": "A-int", "y": 0, "x": x,
                   "label": "KNOWN_D0", "coords": [1, 0, 0, 1]}
        elif no_exact:
            rec = {"stage": "A-int", "y": y, "x": x,
                   "label": "UNVERIFIED"}
        else:
            rec = exact_record([-y, 1], "A-int", 0b11)
            rec.update({"y": y, "x": x})
            if rec["label"] in ("T1", "T2"):
                target += 1
            elif rec["label"] == "OFF-TARGET":
                offtarget += 1
        rec["sieve_hash"] = conds_hash
        out_f.write(json.dumps(rec) + "\n"); print("SURVIVOR",json.dumps(rec),flush=True)
        out_f.flush()
        if scanned % 200_000 == 0:
            write_checkpoint(checkpoint, "A-int", scanned, survivors)
    return scanned, survivors, target, offtarget, time.time() - t0


# ---------- stages B1/B2/B3 ----------

def stage_b(stage, conds, out_f, checkpoint, max_scan, no_exact,
            conds_hash):
    H = B_HEIGHT[stage]
    scanned = survivors = target = offtarget = 0
    t0 = time.time()
    coeffs_range = range(-H, H + 1)
    c0_range = [c for c in coeffs_range if c != 0]
    for deg in range(2, 9):
        reqs = req_signs(conds, deg)
        for rest in itertools.product(coeffs_range, repeat=deg - 1):
            for c0 in c0_range:
                if max_scan and scanned >= max_scan:
                    return (scanned, survivors, target, offtarget,
                            time.time() - t0)
                scanned += 1
                # u(r) by Horner from leading coeff 1
                mask = 0b11
                for ell, r, q1, q2 in reqs:
                    ur = 1
                    for c in reversed(rest):
                        ur = (ur * r + c) % ell
                    ur = (ur * r + c0) % ell
                    if ur == 0:
                        continue
                    lu = 1 if pow(ur, (ell - 1) // 2, ell) == 1 else -1
                    if lu != q1:
                        mask &= ~1
                    if lu != q2:
                        mask &= ~2
                    if not mask:
                        break
                if not mask:
                    continue
                survivors += 1
                u = [c0, *rest, 1]
                if no_exact:
                    rec = {"stage": stage, "u": u, "sieve_mask": mask,
                           "label": "UNVERIFIED"}
                else:
                    rec = exact_record(u, stage, mask)
                    if rec["label"] in ("T1", "T2"):
                        target += 1
                    elif rec["label"] == "OFF-TARGET":
                        offtarget += 1
                rec["sieve_hash"] = conds_hash
                out_f.write(json.dumps(rec) + "\n"); print("SURVIVOR",json.dumps(rec),flush=True)
                out_f.flush()
        write_checkpoint(checkpoint, stage, scanned, survivors,
                         extra={"deg_done": deg})
    return scanned, survivors, target, offtarget, time.time() - t0


def write_checkpoint(path, stage, scanned, survivors, extra=None):
    if path is None:
        return
    data = {"stage": stage, "scanned": scanned,
            "survivors": survivors, "ts": time.time()}
    if extra:
        data.update(extra)
    tmp = Path(str(path) + ".tmp")
    tmp.write_text(json.dumps(data) + "\n")
    tmp.replace(path)


# ---------- self-test (light, default) ----------

def self_test(d, conds):
    chash = calibration_gate(d, conds)
    # exact box counts, c0!=0 formula 2H*(2H+1)^(d-1)
    for stage, H in B_HEIGHT.items():
        n = sum(2 * H * (2 * H + 1) ** (deg - 1) for deg in range(2, 9))
        if n != BOX_COUNTS[stage]:
            refuse(f"box_count_{stage}_{n}_ne_{BOX_COUNTS[stage]}")
    if BOX_COUNTS["B"] != sum(BOX_COUNTS[s] for s in B_HEIGHT):
        refuse("box_count_B_mismatch")
    # sieve sanity: u=y^2+... a square-ish u must not be forced
    # into a target mask claim; just record masks, assert types.
    m_d0 = sieve_mask([0, 1], conds)  # D0: mask vs T1/T2, any value
    # B1 sieve-only scan (no exact): scanned must equal box count
    import io
    buf = io.StringIO()
    scanned, survivors, _, _, elapsed = stage_b(
        "B1", conds, buf, None, None, True, chash)
    if scanned != BOX_COUNTS["B1"]:
        refuse(f"selftest_B1_scanned_{scanned}")
    print(f"RESULT t9_box_search SELFTEST_OK cond_hash={chash} "
          f"B1_scanned={scanned} B1_sieve_survivors={survivors} "
          f"D0_target_mask={m_d0} elapsed={elapsed:.2f}s "
          f"counts=A-int:{BOX_COUNTS['A-int']},B:{BOX_COUNTS['B']}")
    return 0


def main():
    ap = argparse.ArgumentParser()
    ap.add_argument("--stage", choices=["A-int", "B1", "B2", "B3", "B"])
    ap.add_argument("--out")
    ap.add_argument("--checkpoint")
    ap.add_argument("--max-scan", type=int)
    ap.add_argument("--no-exact", action="store_true")
    ap.add_argument("--self-test", action="store_true")
    args = ap.parse_args()

    d = gen.load_pinned()
    verifier.load_pinned(EXPORT)
    conds = aux_conditions(d)
    if args.self_test or not args.stage:
        return self_test(d, conds)

    chash = calibration_gate(d, conds)
    out = Path(args.out) if args.out else Path(
        f"drafts/t9_box_{args.stage}_survivors.jsonl")
    checkpoint = Path(args.checkpoint) if args.checkpoint else Path(
        f"drafts/t9_box_{args.stage}_checkpoint.json")
    for p in (out, checkpoint):
        if p.exists():
            refuse(f"output_exists_{p}")
    stages = ["B1", "B2", "B3"] if args.stage == "B" else [args.stage]
    tot = [0, 0, 0, 0]
    elapsed = 0.0
    remaining = args.max_scan
    with open(out, "x") as out_f:
        for stage in stages:
            if stage == "A-int":
                res = stage_a_int(out_f, checkpoint, remaining,
                                  args.no_exact, chash)
            else:
                res = stage_b(stage, conds, out_f, checkpoint,
                              remaining, args.no_exact, chash)
            for i in range(4):
                tot[i] += res[i]
            elapsed += res[4]
            if remaining:
                remaining -= res[0]
                if remaining <= 0:
                    break
    scanned, survivors, target, offtarget = tot
    expected = BOX_COUNTS[args.stage]
    if args.max_scan:
        status = "SMOKE"
    elif scanned != expected:
        print(f"RESULT t9_d1 stage={args.stage} scanned={scanned} "
              f"survivors={survivors} target_hits={target} "
              f"offtarget_hits={offtarget} s=4 cond1=0 GRH=1 "
              f"status=FAILED-SHORT-SCAN expected={expected}")
        return 1
    else:
        status = "EXHAUSTED"
    if args.no_exact:
        target = offtarget = -1
    rate = scanned / elapsed if elapsed else 0
    print(f"RESULT t9_d1 stage={args.stage} scanned={scanned} "
          f"survivors={survivors} target_hits={target} "
          f"offtarget_hits={offtarget} s=4 cond1=0 GRH=1 "
          f"status={status} cond_hash={chash} "
          f"elapsed={elapsed:.1f}s rate={rate:.0f}/s "
          f"exact={0 if args.no_exact else 1}")
    return 0


if __name__ == "__main__":
    sys.exit(main())

# Friction footer:
# - Trouble: skeleton sieve was silently wrong twice (f9 roots
#   instead of h=4*f9+1 roots; (-1)^d sign instead of
#   legendre(-1,ell)^d) and its planted-u0 test could not catch
#   either, since planted signs are derived from u0 itself.
#   Measured: D0 passes 28/64 skeleton conditions, 165/165 plan
#   conditions. Rule: every sieve ships a known-class gate
#   (D0 vs alpha_D0, all conditions) before any box opens;
#   planted-self tests check plumbing only, never conventions.
#   t9_gen_search.py itself is out of this scope and still
#   carries the wrong aux_conditions/sieve_mask -- main should
#   patch or retire it before anything imports its sieve.
# - Trouble: differing-sign conditions never kill a candidate
#   (mask 2->1 only), so ~half the 64 conditions are near-useless
#   as filters; same-sign-first evaluation order is the fix
#   applied here, canonical list/hash unchanged.
# - Measure: next artefact is a dispatched A-int+B slot RESULT
#   with scanned == box counts and exact-verified survivors;
#   exhaustion never NONE-EXIST.
