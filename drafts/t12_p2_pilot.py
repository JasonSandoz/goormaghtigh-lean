#!/usr/bin/env python3
"""t12 P2 sparse pilot (swarm122): sparse Mumford u, deg 5..11, excl. P1.

Spec: drafts/swarm116_t12_P2P3_spec.md §2/§4 + swarm121_t12_gap2_next.md.
Slice t=12 Branch A g=11 e=23 kerDim=kerDimUpper=7 isoUsed=0 GRH=1
(certifyResult=0 per spec; no such field in export, GRH label carried).
Export drafts/t12_selmer_fast_v3.json
sha256=b5efe3fdce4bffca7ee11592c438222ec41a0c42123e195261d9915a1c21fb01
(asserted on raw bytes before Slice(12)).
Base span 5/7 basis {D0,D3,D6,D7,D12} coords D0=[0,0,0,1,0,1,0]
D3=[0,1,0,0,0,0,1] D6=[1,0,0,0,0,0,0] D7=[1,0,1,1,0,1,1]
D12=[0,1,0,0,0,0,0]; D21=D0+D3+D7 D23=D0 D24=D0+D3+D6+D7+D12.
Screen e(c)=(c[4],c[3]^c[5]); raising iff e!=(0,0); 7/7 needs two
VERIFIED hits of distinct nonzero e-types; no stop at first hit/type.
Assigned denominator 45,900 (raw 47,320, P1-profile skips 1,420):
trinomial y^m+a y^k+b, m=5..11, 1<=k<m, a,b in [-8,8]\\{0}, skip
m>=6 & a,b in {-1,1}: assigned 12,364 (raw 12,544, skips 180);
then quadrinomial y^m+a y^k+b y^l+d, m>k>l>=1, a,b,d in [-3,3]\\{0},
skip m>=6 & a,b,d in {-1,1}: assigned 33,536 (raw 34,776, skips
1,240). Enumeration m,k(,l),coeffs ascending; global indices are
assigned-candidate indices 0..45,899 (skips consume no index).
m=5 ternary retained (64). In-space orbit calibration divisors: 0;
exact calibration is out-of-lane Phi_7/Phi_24 (e=(0,0), counted
nowhere) + 8 named gens. Phi_24 profile is P1-owned: skipped here.
Machinery reused verbatim from crack19.py: batch_norm_mod_p,
qr_mask, pari_sqrt (120s, via reconstruct_v_exact), CRT; mumford_gap
Slice/f_coeffs/remainder_mod_monic/norm_in_algebra/is_square_int.
Divisors counted per u once (v/-v = one). kernel None =>
outside_ambient, never a hit. Reject counters split:
reject_w_zero/reject_norm_zero/reject_nonsquarefree.
Cap: 300s start-deadline from process start incl. calibration (R9):
no block starts at/after 300s, in-flight block counts iff completes;
block_size=8192 (R8), blocks never mix degrees; PROGRESS per block
(R6); counters_scope=segment (R2, lane-base anchored indices).
Stop only: denominator exhausted, deadline, or two candidate
distinct e-types banked (stop=two_e_types_candidate; span quoted
only after R10 independent verifier, spawned by main, not here).
Null kills only this P2 sparse cell, never absence. Payoff ceiling:
enlarged-Gamma cond2 vacuity / S1b retirement; delta_paid=0,
closes=0, GRH=1 either way. C8 checklist: sha256 assert [x],
basis/screen pinned [x], calib gate [x], indices carried [x],
per-u counting [x], split rejects [x], HIT fields [x], RESULT
fields [x], prefix/resume [x], two-e stop [x],
qr_mask(0,p) screen-zero assert all screen primes [x] (swarm124),
flush-per-record every emitted line [x], PROGRESS block_id +
block interval + raw_next [x], HIT/IN_SPAN/OUTSIDE log-count
asserts before RESULT (log_asserts_ok=1) [x], dedup key exact u
+ candidate_ref=P2:<lane-base-anchored global index> on HIT [x].
C8 applicability marked, not dropped (swarm123 B6 remainder):
side/ramified counters, log_partial_uncounted_*, DIVISOR/
DUPLICATE records are NOT emitted by this pilot; applicability
is owed at fold/waiver, not claimed here. also_refs/reject_reason
are verifier-record fields (R10), not producer fields.
H1: coords/e_type present iff coords stage reached (HIT/IN_SPAN
carry them, OUTSIDE_AMBIENT carries neither, never invented).
H2: verifier computational inputs are u, v, candidate_ref and
pinned export sha256 only; producer coords are comparison target.
Field map (swarm124, B4/B5): RESULT lane_base=0,
segment_start_index=start, segment_end_exclusive=last+1,
tested=segment_end_exclusive-lane_base (R2 prefix count, never
summed), tested_segment=segment count, raw_next=lane-global raw
cursor after last completed candidate (never summed),
log_asserts_ok=1 only after log/accounting asserts pass;
PROGRESS block_id (0-based per run; interval disambiguates on
resume), block_start_index/block_end_exclusive partition the
segment contiguously, raw_next tied to RESULT (R6). Legacy
non-R3 RESULT fields removed swarm126 (R3-exact as folded);
denominator totals remain internal constants/self-test pins.
Ratification: FULL RUN REFUSED without --ratification '<main sign
line>' recording R1-R10 sign-off (swarm117_t12_signoff_package.md);
the sign line is substring-checked (R1-R10, E1, E2, H1/H2, nits-D,
signed:<non-placeholder>) — any other non-empty string is refused.
Default mode is tiny self-test only (no screening denominator run).
"""
import argparse
import hashlib
import math
import os
import sys
import time
from fractions import Fraction

import numpy as np

T_START = time.time()          # R9 epoch: process start incl. calib
REPO = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
os.chdir(REPO)
sys.path.insert(0, os.path.join(REPO, 'drafts'))

import crack19                                  # noqa: E402
import orbit_coords as oc                       # noqa: E402
from mumford_gap import (Slice, remainder_mod_monic,  # noqa: E402
                         norm_in_algebra, is_square_int)

T = 12
CAP_S = 300
BLOCK = 8192
SCREEN_PRIMES = crack19.SCREEN_PRIMES           # 101..149, 10 primes
EXPORT = os.path.join(REPO, 'drafts', 't12_selmer_fast_v3.json')
EXPORT_SHA256 = ('b5efe3fdce4bffca7ee11592c438222ec41a0c42123e195'
                 '261d9915a1c21fb01')
BASE = {'D0': [0, 0, 0, 1, 0, 1, 0], 'D3': [0, 1, 0, 0, 0, 0, 1],
        'D6': [1, 0, 0, 0, 0, 0, 0], 'D7': [1, 0, 1, 1, 0, 1, 1],
        'D12': [0, 1, 0, 0, 0, 0, 0]}
NAMED = dict(BASE, D21=[1, 1, 1, 0, 0, 0, 0], D23=[0, 0, 0, 1, 0, 1, 0],
             D24=[0, 0, 1, 0, 0, 0, 0])
# (profile, m, raw, skips, assigned, first_index)
SEGMENTS = [
    ('tri', 5, 1024, 0, 1024, 0), ('tri', 6, 1280, 20, 1260, 1024),
    ('tri', 7, 1536, 24, 1512, 2284), ('tri', 8, 1792, 28, 1764, 3796),
    ('tri', 9, 2048, 32, 2016, 5560), ('tri', 10, 2304, 36, 2268, 7576),
    ('tri', 11, 2560, 40, 2520, 9844),
    ('quad', 5, 1296, 0, 1296, 12364), ('quad', 6, 2160, 80, 2080, 13660),
    ('quad', 7, 3240, 120, 3120, 15740), ('quad', 8, 4536, 168, 4368, 18860),
    ('quad', 9, 6048, 224, 5824, 23228), ('quad', 10, 7776, 288, 7488, 29052),
    ('quad', 11, 9720, 360, 9360, 36540)]
TOTAL, RAW_TOTAL, SKIP_TOTAL = 45900, 47320, 1420
LANE_BASE = 0
RATIFICATION_REQUIRED = ('R1-R10', 'E1', 'E2', 'H1/H2', 'nits-D',
                         'signed:')


def emit(line):
    """Flush-per-record (C8 fix 2): no record lost on wrapper kill."""
    print(line, flush=True)


def ratification_missing(ratification):
    """Substrings the main sign line must carry (swarm123 B1/B4):
    swarm122 shape 't12 sign-off: R1-R10 as written E1 accepted
    E2 accepted H1/H2 folded nits-D applied signed:<main> <date>'.
    Placeholder signer/date is missing, not a signature."""
    norm = ratification.replace('–', '-').replace('—', '-')
    missing = [s for s in RATIFICATION_REQUIRED if s not in norm]
    if '<main>' in norm or '<date/time>' in norm:
        missing.append('signed:<non-placeholder>')
    elif 'signed:' in norm and not norm.split('signed:', 1)[1].strip():
        missing.append('signed:<non-placeholder>')
    return missing


def assert_qr_mask_zero():
    """C8 gate 0: det=0 passes every screen prime (norm-zero is an
    exact-stage reject, never screened out silently)."""
    for p in SCREEN_PRIMES:
        assert bool(crack19.qr_mask(np.array([0]), p)[0]), p


def e_type(c):
    return (c[4], c[3] ^ c[5])


def segment_rows(profile, m, first_index, raw_offset):
    """(rows (N,m) int64, global indices, raw ordinals, skips)."""
    rows, idx, raw_ord, skips, seen = [], [], [], 0, set()
    raw_pos = 0
    if profile == 'tri':
        tuples = ((k, a, b) for k in range(1, m)
                  for a in range(-8, 9) if a
                  for b in range(-8, 9) if b)
        for k, a, b in tuples:
            if m >= 6 and a in (-1, 1) and b in (-1, 1):
                skips += 1
            else:
                row = [0] * m
                row[0], row[k] = b, a
                rows.append(row)
                idx.append(first_index + len(rows) - 1)
                raw_ord.append(raw_offset + raw_pos)
            raw_pos += 1
    else:
        tuples = ((k, l, a, b, d) for k in range(2, m)
                  for l in range(1, k)
                  for a in range(-3, 4) if a
                  for b in range(-3, 4) if b
                  for d in range(-3, 4) if d)
        for k, l, a, b, d in tuples:
            if m >= 6 and a in (-1, 1) and b in (-1, 1) and d in (-1, 1):
                skips += 1
            else:
                row = [0] * m
                row[0], row[l], row[k] = d, b, a
                rows.append(row)
                idx.append(first_index + len(rows) - 1)
                raw_ord.append(raw_offset + raw_pos)
            raw_pos += 1
    for r in rows:                      # no u generated twice in segment
        assert tuple(r) not in seen
        seen.add(tuple(r))
    return (np.array(rows, dtype=np.int64), idx, raw_ord, skips, raw_pos)


def all_segments():
    out, raw_offset = [], 0
    for profile, m, raw, skips, assigned, first in SEGMENTS:
        rows, idx, raw_ord, got_skips, got_raw = segment_rows(
            profile, m, first, raw_offset)
        assert (got_raw, got_skips, len(rows)) == (raw, skips, assigned), \
            (profile, m, got_raw, got_skips, len(rows))
        assert idx[0] == first and idx[-1] == first + assigned - 1
        out.append(dict(profile=profile, m=m, rows=rows, idx=idx,
                        raw_ord=raw_ord, skips=skips))
        raw_offset += raw
    assert raw_offset == RAW_TOTAL and sum(s['skips'] for s in out) == SKIP_TOTAL
    assert sum(len(s['rows']) for s in out) == TOTAL
    return out


def check_export_and_slice():
    digest = hashlib.sha256(open(EXPORT, 'rb').read()).hexdigest()
    assert digest == EXPORT_SHA256, digest
    sl = Slice(T)
    assert sl.ker_dim == 7 and sl.export.get('kerDimUpper') == 7
    assert sl.export.get('isoUsed') == 0
    assert sl.export.get('omittedModelBadPrimes') == []
    base = [BASE[k] for k in ('D0', 'D3', 'D6', 'D7', 'D12')]
    assert oc.f2_rank(base) == 5
    # 8 named gens reproduce pinned coords, e=0 (D0 via beta [0,-1])
    _, kernel = sl.coords_of_beta([0, -1])
    assert kernel == NAMED['D0'], kernel
    for d in (3, 6, 7, 12, 21, 23, 24):
        u = oc.cyclo(d)
        _, kernel = sl.coords_of_beta(
            sl.beta_of_u([Fraction(c) for c in u]))
        assert kernel == NAMED[f'D{d}'], (d, kernel)
        assert e_type(kernel) == (0, 0)
    return sl, base


def self_test():
    """Tiny only: generator tables, retained/skip pins, batch-det vs
    exact norm (seed 20261221, 25 assigned rows/degree m=5,8,11,
    p=101,103), export sha + named-gen coords. No denominator run,
    no PARI."""
    segs = all_segments()
    by = {(s['profile'], s['m']): s for s in segs}
    assert list(by[('tri', 5)]['rows'][0]) == [-8, -8, 0, 0, 0]
    assert list(by[('tri', 11)]['rows'][-1]) == [8] + [0] * 9 + [8]
    assert list(by[('quad', 5)]['rows'][0]) == [-3, -3, -3, 0, 0]
    assert list(by[('quad', 11)]['rows'][-1]) == \
        [3] + [0] * 8 + [3, 3]
    retained = sum(1 for s in segs if s['m'] == 5
                   for r in s['rows'] if all(abs(int(x)) <= 1 for x in r))
    assert retained == 64, retained          # m=5 ternary retained
    phi24 = [1, 0, 0, 0, -1, 0, 0, 0]        # P1-owned: must be skipped
    assert all(list(r) != phi24 for r in by[('tri', 8)]['rows'])
    rng = np.random.default_rng(20261221)
    for m in (5, 8, 11):
        pool = np.vstack([by[('tri', m)]['rows'], by[('quad', m)]['rows']])
        sample = pool[rng.choice(len(pool), 25, replace=False)]
        for p in (101, 103):
            got = crack19.batch_norm_mod_p(T, sample.copy(), p)
            for row, g in zip(sample, got):
                u = list(map(int, row)) + [1]
                exact = norm_in_algebra(remainder_mod_monic(T, u), u) % p
                assert int(g) == exact, (m, p, u, g, exact)
    check_export_and_slice()
    assert_qr_mask_zero()
    # ratification substring gate: shape accepted, junk/placeholder not
    assert ratification_missing(
        't12 sign-off: R1-R10 as written E1 accepted E2 accepted '
        'H1/H2 folded nits-D applied signed:TEST 2026-01-01') == []
    assert ratification_missing('yes') == list(RATIFICATION_REQUIRED)
    assert 'signed:<non-placeholder>' in ratification_missing(
        'R1-R10 E1 E2 H1/H2 nits-D signed:<main> <date/time>')
    emit(f'SELF_TEST t12_p2_pilot generator_segments=14 assigned={TOTAL} '
          f'raw={RAW_TOTAL} skips={SKIP_TOTAL} retained_m5_ternary=64 '
          f'phi24_skipped=1 batch_det_vs_exact=1 seed=20261221 '
          f'sample=25x_m5_8_11 primes=101,103 sha256={EXPORT_SHA256} '
          f'named_gens_coords_e0=8 base_span=5/7 kerDim=7 GRH=1 '
          f'qr_mask0_assert=1 ratification_substring_check=1 '
          f'flush_all=1 candidate_ref=P2:<index> lane_base={LANE_BASE} '
          f'full_run=0 delta_paid=0 closes=0 EXIT:0')
    return 0


def exact_calibration(sl):
    """Out-of-lane Phi_7/Phi_24 through exact pipeline; counted nowhere."""
    for d in (7, 24):
        u = oc.cyclo(d)
        w = remainder_mod_monic(T, u)
        assert is_square_int(norm_in_algebra(w, u)) is not None, d
        vs = crack19.reconstruct_v_exact(T, u, w)
        assert len(vs) == 1, (d, vs)
        _, kernel = sl.coords_of_beta(
            sl.beta_of_u([Fraction(c) for c in u]))
        assert kernel == NAMED[f'D{d}'] and e_type(kernel) == (0, 0)
    emit('calib out_of_lane_Phi7_Phi24_exact_e0=1 counted_nowhere=1')


def run(start_index, banked_e, ratification):
    emit(f'ratification={ratification!r} lane=P2 lane_base={LANE_BASE} '
         f'segment_start_index={start_index} '
         f'cap_s={CAP_S} block_size={BLOCK} counters_scope=segment')
    assert_qr_mask_zero()
    sl, base = check_export_and_slice()
    exact_calibration(sl)
    segs = all_segments()
    # raw cursor before any block: raw ordinal of first candidate
    raw_next = next(s['raw_ord'][s['idx'].index(start_index)]
                    for s in segs if start_index in s['idx'])
    block_id = 0
    log_counts = dict(HIT=0, IN_SPAN=0, OUTSIDE_AMBIENT=0)
    c = dict(tested=0, screen_survivors=0, exact_norm_pass=0,
             exact_divisors=0, in_span=0, outside_ambient=0,
             reject_w_zero=0, reject_norm_zero=0, reject_nonsquarefree=0)
    raising = {(1, 0): 0, (0, 1): 0, (1, 1): 0}
    banked = {banked_e} if banked_e else set()
    last_index, stop = start_index - 1, 'complete'
    from sympy import Poly, symbols, gcd as poly_gcd
    y = symbols('y')
    for seg in segs:
        rows, idx, raw_ord = seg['rows'], seg['idx'], seg['raw_ord']
        pos = next((i for i, g in enumerate(idx) if g >= start_index), None)
        if pos is None:
            continue
        while pos < len(rows):
            if time.time() - T_START >= CAP_S:   # R9 start-deadline
                stop = 'deadline'
                break
            end = min(pos + BLOCK, len(rows))
            block, bidx = rows[pos:end].copy(), idx[pos:end]
            keep = np.ones(len(block), dtype=bool)
            for p in SCREEN_PRIMES:
                if not keep.any():
                    break
                det = crack19.batch_norm_mod_p(T, block[keep].copy(), p)
                sub = np.zeros(len(block), dtype=bool)
                sub[np.where(keep)[0][crack19.qr_mask(det, p)]] = True
                keep = sub
            survivors = [(bidx[i], list(map(int, block[i])) + [1])
                         for i in np.where(keep)[0]]
            c['screen_survivors'] += len(survivors)
            for gidx, u in survivors:
                assert u[0] != 0 and u[-1] == 1
                w = remainder_mod_monic(T, u)
                if all(x == 0 for x in w):
                    c['reject_w_zero'] += 1
                    continue
                nrm = norm_in_algebra(w, u)
                if nrm == 0:
                    c['reject_norm_zero'] += 1
                    continue
                if is_square_int(nrm) is None:
                    continue
                c['exact_norm_pass'] += 1
                up = Poly(sum(co * y ** i for i, co in enumerate(u)), y)
                if poly_gcd(up, up.diff()).degree() > 0:
                    c['reject_nonsquarefree'] += 1
                    continue
                vs = crack19.reconstruct_v_exact(T, u, w)  # per-u once
                if not vs:
                    continue
                v = vs[0]
                assert len(v) < len(u)
                c['exact_divisors'] += 1
                _, kernel = sl.coords_of_beta(
                    sl.beta_of_u([Fraction(x) for x in u]))
                if kernel is None:
                    c['outside_ambient'] += 1
                    log_counts['OUTSIDE_AMBIENT'] += 1
                    emit(f'OUTSIDE_AMBIENT u={u} v={v} index={gidx} '
                         f'candidate_ref=P2:{gidx}')
                    continue
                e = e_type(kernel)
                assert (e != (0, 0)) == (oc.f2_rank(base + [kernel]) == 6), \
                    (u, kernel)
                if e == (0, 0):
                    c['in_span'] += 1
                    log_counts['IN_SPAN'] += 1
                    emit(f'IN_SPAN u={u} v={v} coords={kernel} e=(0,0) '
                         f'deg={len(u)-1} index={gidx} '
                         f'candidate_ref=P2:{gidx}')
                else:
                    raising[e] += 1
                    banked.add(e)
                    log_counts['HIT'] += 1
                    emit(f'HIT t=12 lane=P2 candidate_ref=P2:{gidx} '
                         f'u={u} v={v} coords={kernel} '
                         f'e_type={e} deg={len(u)-1} index={gidx} '
                         f'reduction_debt={1 if len(u)-1 == 11 else 0} '
                         f'sha256={EXPORT_SHA256} GRH=1 '
                         f'verified=0_spawn_R10_verifier_via_main')
            c['tested'] += end - pos
            last_index = bidx[-1]
            raw_next = raw_ord[end - 1] + 1
            emit(f'PROGRESS lane=P2 block_id={block_id} '
                 f'profile={seg["profile"]} m={seg["m"]} '
                 f'block_start_index={bidx[0]} '
                 f'block_end_exclusive={last_index + 1} '
                 f'tested={last_index + 1 - LANE_BASE} '
                 f'tested_segment={c["tested"]} '
                 f'last_index={last_index} raw_next={raw_next} '
                 f'elapsed_s={math.ceil(time.time()-T_START)}')
            block_id += 1
            pos = end
            if len(banked) >= 2:
                stop = 'two_e_types_candidate'
                break
        if stop != 'complete':
            break
    segment_end_exclusive = last_index + 1
    # log/accounting asserts gate log_asserts_ok=1 (B5/B6): emitted
    # record counts tie to counters, segment interval ties to counts
    assert log_counts['HIT'] == sum(raising.values()), log_counts
    assert log_counts['IN_SPAN'] == c['in_span'], log_counts
    assert log_counts['OUTSIDE_AMBIENT'] == c['outside_ambient']
    assert c['exact_divisors'] == (c['in_span'] + sum(raising.values())
                                   + c['outside_ambient']), c
    assert c['tested'] == segment_end_exclusive - start_index, c
    assert raw_next >= segment_end_exclusive
    complete = 1 if segment_end_exclusive == LANE_BASE + TOTAL else 0
    elapsed = math.ceil(time.time() - T_START)
    emit(f'RESULT t12_p2_pilot lane=P2 lane_base={LANE_BASE} '
         f'counters_scope=segment block_size={BLOCK} '
         f'segment_start_index={start_index} '
         f'segment_end_exclusive={segment_end_exclusive} '
         f'tested={segment_end_exclusive - LANE_BASE} '
         f'tested_segment={c["tested"]} raw_next={raw_next} '
         f'log_asserts_ok=1 '
          f'screen_survivors={c["screen_survivors"]} '
          f'exact_norm_pass={c["exact_norm_pass"]} '
          f'exact_divisors={c["exact_divisors"]} in_span={c["in_span"]} '
          f'raising_by_e=10:{raising[(1,0)]},01:{raising[(0,1)]},'
          f'11:{raising[(1,1)]} reject_w_zero={c["reject_w_zero"]} '
          f'reject_norm_zero={c["reject_norm_zero"]} '
          f'reject_nonsquarefree={c["reject_nonsquarefree"]} '
          f'outside_ambient={c["outside_ambient"]} calib_recovered=1 '
          f'complete={complete} stop={stop} last_index={last_index} '
          f'elapsed_s={elapsed} overrun_s={max(0, elapsed-CAP_S)} '
          f'sha256={EXPORT_SHA256} GRH=1 delta_paid=0 closes=0 EXIT:0')
    return 0


def main():
    ap = argparse.ArgumentParser()
    ap.add_argument('--self-test', action='store_true')
    ap.add_argument('--run', action='store_true')
    ap.add_argument('--start-index', type=int, default=0)
    ap.add_argument('--banked-e-type', choices=['10', '01', '11'])
    ap.add_argument('--ratification', default='')
    a = ap.parse_args()
    if not a.run:
        return self_test()
    missing = ratification_missing(a.ratification)
    if missing:
        emit(f'REFUSED full_run=0 reason=ratification_substrings_missing '
             f'missing={",".join(missing)} '
             f'main_must_sign_R1_R10_first EXIT:2')
        return 2
    assert 0 <= a.start_index < TOTAL
    banked = tuple(int(x) for x in a.banked_e_type) if a.banked_e_type else None
    return run(a.start_index, banked, a.ratification)


if __name__ == '__main__':
    sys.exit(main())
