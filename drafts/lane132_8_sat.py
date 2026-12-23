#!/usr/bin/env python3
"""Lane132-8: saturation244 + fake-Selmer combined rank bound, all slices.

Question: does combining (i) moonshot244 ell-saturation of the known
basis Gamma and (ii) Bruin-Stoll fake-Selmer auxiliary-prime sieve
(moonshot265 / lane131_9) shrink the rank interval at any slice?

Answer computed here: NO interval shrinks.  The honest combined bound is

    a <= r <= kerDimUpper        (modulo GRH/certify + delta_class ID)

where a = dim of known divisor span in the computed 2-Selmer kernel
(lower bound: delta-image independence, J(Q)[2]=0 odd-degree model)
and kerDimUpper = kerDim + isoUsed (upper bound: dim Sel^(2) via
0 -> J(Q)/2J(Q) -> Sel^(2) -> Sha[2] -> 0, fake=true/kerPsiDim=0
in the exports, GRH-conditional where certifyResult=0).

Saturation244 contributes: Z-independence of the basis (so a is a true
rank lower bound, unconditional) and, ONLY when a = kerDimUpper
(rank exact, finite index), index prime to the Coleman ell (and to 2,
from full span).  When a < kerDimUpper it is primitivity of the known
sublattice only; it says nothing about a missing direction or Sha[2].

Fake-Selmer sieve contributes: restriction of POINT coordinates
(C19 survivors {0,d0} of 64, t12 survivors 14 of 128, p<=200,
lane131_9), never a rank bound.  Control below: log2(#survivors)
< a at both sieved slices, so any "r <= log2 survivors" reading is
refuted by the known independent divisors themselves (divisor coords
are sieve-killed 30/32 at C19 -- points != divisors, lane131_9 D).

Inputs: Selmer exports read directly (C7 export has a literal 'json'
prefix, stripped; t17 superseded by lane115 v4 isoUsed=0; C19 by
solve121 isoUsed=0; t9 certify upgraded post-export, delta_paid
STRONG, STATUS lane123/lane131 folds).  Span/saturation/sieve ledger
hardcoded with provenance strings; orbit-span floor from
drafts/orbit_coords.py RESULT (rerun 2026-12-22, EXIT:0, 14s):
t3..t19 spans 1,1,2,3,1,3,4,1,3,5,2,4,5,1,3,9,3 over kerDims
1,1,2,3,1,3,4,2,4,7,2,6,5,3,5,11,6; enlarged spans t12 7/7
(moonshot239, supersedes crack104h 5/7 orbit-only), t17 5/5,
t18 11/11, C19 5/6.  No commit, no Lean, caps frozen.
"""
import json, math, sys

EXPORTS = {  # t -> (file, name)
    3: ('drafts/t3_selmer_fast_v3.json', 't3'),
    4: ('drafts/t4_selmer_fast_v3.json', 't4'),
    5: ('drafts/t5_selmer_fast_v3.json', 't5'),
    6: ('drafts/t6_selmer_fast_v3.json', 't6'),
    7: ('drafts/c7_selmer_export.json', 'C7'),
    8: ('drafts/t8_selmer_fast_v3.json', 't8'),
    9: ('drafts/t9_selmer_fast_v3.json', 't9'),
    10: ('drafts/t10_selmer_fast_v3.json', 't10'),
    11: ('drafts/t11_selmer_fast_v3.json', 't11'),
    12: ('drafts/t12_selmer_fast_v3.json', 't12'),
    13: ('drafts/c13_selmer_export.json', 'C13'),
    14: ('drafts/t14_selmer_fast_v3.json', 't14'),
    15: ('drafts/t15_selmer_fast_v3.json', 't15'),
    16: ('drafts/t16_selmer_fast_v3.json', 't16'),
    17: ('drafts/lane115_t17_selmer_v4.json', 't17'),   # iso discharged
    18: ('drafts/t18_selmer_fast_v3.json', 't18'),
    19: ('drafts/solve121_c19iso_export.json', 'C19'),  # iso discharged
}

# a = known span dim (banked), sat = (coleman_ell, sat_at_ell or None,
# basis_rank_tested), sieve = (survivors, total) or None, provenance
LEDGER = {
    3:  dict(a=1, ell=5, sat=None, sieve=None, src='orbit span 1/1'),
    4:  dict(a=1, ell=3, sat=None, sieve=None, src='orbit span 1/1'),
    5:  dict(a=2, ell=3, sat=1, sieve=None,
             src='orbit 2/2; sat3=sat5=1 lane127_6, Lean cert EXIT:0 lane128_6'),
    6:  dict(a=3, ell=5, sat=None, sieve=None, src='orbit span 3/3'),
    7:  dict(a=1, ell=3, sat=None, sieve=None, src='orbit span 1/1, certify-uncond'),
    8:  dict(a=3, ell=3, sat=1, sieve=None,
             src='orbit 3/3; sat3=1 lane126_6, cert EXIT:0 STATUS lane129'),
    9:  dict(a=4, ell=5, sat=None, sieve=None,
             src='orbit local span 4/4 (kernel coords defective, enlarged '
                 'Gamma=<D0,D1>); certify=1 delta STRONG paid'),
    10: dict(a=1, ell=3, sat=None, sieve=None, src='orbit span 1/2, no enlarged record'),
    11: dict(a=3, ell=3, sat=None, sieve=None, src='orbit span 3/4, no enlarged record'),
    12: dict(a=7, ell=5, sat=1, sieve=(14, 128),
             src='orbit 5/7 + Phi14/mumford_deg4 = 7/7 moonshot239; '
                 'sat5+sat3 moonshot244; sieve lane131_9 (its "missing '
                 '10/96" uses pre-239 orbit-only span, label stale)'),
    13: dict(a=2, ell=3, sat=1, sieve=None,
             src='orbit 2/2; sat3+sat5 moonshot244, 2nd method lane126_6'),
    14: dict(a=4, ell=3, sat=None, sieve=None, src='orbit span 4/6, no enlarged record'),
    15: dict(a=5, ell=5, sat=1, sieve=None,
             src='orbit 5/5; sat5+sat3 moonshot244; Lean shard exit143 x2 UNCHECKED lane131_6'),
    16: dict(a=1, ell=3, sat=None, sieve=None,
             src='orbit/enlarged span 1/3, isoUsed=2 upper=5 swarm108'),
    17: dict(a=5, ell=3, sat=1, sieve=None,
             src='orbit 3/5 enlarged 5/5; sat3 (+sat5 suppl.) moonshot244; iso discharged'),
    18: dict(a=11, ell=5, sat=1, sieve=None,
             src='orbit 9/11 enlarged 11/11; sat5 11/11 solve121_sat +sat3'),
    19: dict(a=5, ell=3, sat=1, sieve=(2, 64),
             src='orbit 3/6 enlarged 5/6 gap c5+c6=1; known-5 sat3=1 '
                 '(full-Gamma NA), sat5 rank3/5 no; sieve {0,d0} lane131_9'),
}
CERTIFY_UNCOND = {3, 4, 5, 6, 7, 8, 9}  # STATUS: t4,t5,C7,t6,t8,t9 (+t3 export cert2/1)

def load(f):
    txt = open(f).read()
    return json.loads(txt[txt.index('{'):])

rows = []
for t in sorted(EXPORTS):
    f, name = EXPORTS[t]
    e, L = load(f), LEDGER[t]
    if 'kerDim' in e:
        s, upper = e['kerDim'], e['kerDimUpper']
        assert upper == s + e['isoUsed'], (name, upper, s, e['isoUsed'])
        assert e['genus'] == t - 1 and e['fakeDim'] == s, name
    else:  # C7 older schema: fakeDim=selmerDim=1, CERTIFIED, no iso rows
        s = upper = e['fakeDim']
        assert e['selmerDim'] == s and e['kerPsiDim'] == 0, name
    a, g = L['a'], t - 1
    assert 1 <= a <= s <= upper, (name, a, s, upper)
    exact = (a == upper)
    # index prime factors excluded: only under exactness (finite index)
    idx_primes = sorted({2, L['ell']}) if (exact and L['sat']) else \
        ([2] if exact else [])
    rows.append(dict(t=t, name=name, g=g, s=s, upper=upper, a=a,
                     gap=upper - a, exact=exact, ell=L['ell'], sat=L['sat'],
                     sieve=L['sieve'], idx=idx_primes,
                     grh=0 if t in CERTIFY_UNCOND else 1,
                     margin=g - upper, src=L['src']))
    r = rows[-1]
    print(f"{name:4s} g={g:2d} a={a:2d} s={s:2d} upper={upper:2d} "
          f"r_in_[{a},{upper}] gap={r['gap']} exact={int(exact)} "
          f"ell={L['ell']} sat={L['sat']} sieve={L['sieve']} "
          f"idx_prime_to={idx_primes} grh={r['grh']} g-upper={r['margin']}")

exact = [r['name'] for r in rows if r['exact']]
nonexact = [(r['name'], r['a'], r['upper']) for r in rows if not r['exact']]
assert all(r['margin'] > 0 for r in rows)          # r < g everywhere (Chabauty range)
assert len(rows) == 17 and len(exact) == 12, (len(rows), exact)
assert nonexact == [('t10',1,2),('t11',3,4),('t14',4,6),('t16',1,5),('C19',5,6)], nonexact

# --- controls / mutations -------------------------------------------------
# C1 sieve-as-rank-bound fallacy refuted at both sieved slices:
for r in rows:
    if r['sieve']:
        surv, tot = r['sieve']
        assert math.ceil(math.log2(surv)) < r['a'] <= r['upper'], r
        print(f"control {r['name']}: ceil(log2 survivors={surv})="
              f"{math.ceil(math.log2(surv))} < a={r['a']} => sieve bounds "
              f"point coords, NOT rank")
# C2 saturation without exactness gives no index conclusion (C19):
c19 = [r for r in rows if r['name'] == 'C19'][0]
assert c19['sat'] == 1 and not c19['exact'] and c19['idx'] == []
# dichotomy: r=5 (known Gamma full-rank, sat3 => index prime to 3,
# Sha[2] dim 1) or r=6 (missing generator, Sha[2]=0); sieve {0,d0}
# is consistent with both, distinguishes neither.
print("control C19: r in {5,6}; sat3+sieve consistent with both "
      "(r=5: Sha[2]=1; r=6: Sha[2]=0); interval not shrunk")
# C3 mutation: pretend C19 span 6/6 -> exact flips (logic is load-bearing)
assert not (5 == c19['upper']) and (6 == c19['upper'])
# C4 mutation: using kerDim not kerDimUpper at t16 would fake gap 2 not 4
t16 = [r for r in rows if r['name'] == 't16'][0]
assert t16['s'] == 3 and t16['upper'] == 5 and t16['gap'] == 4
# C5 t12 label correction: a=7=s (moonshot239) so lane131_9 e-screen
# "missing" cosets are not missing-generator cosets; survivors 14/128
# remain a valid point-coord restriction only.
t12 = [r for r in rows if r['name'] == 't12'][0]
assert t12['a'] == t12['s'] == 7 and t12['exact'] and t12['idx'] == [2, 5]

sat_exact = [r['name'] for r in rows if r['exact'] and r['sat']]
sat_untested_exact = [r['name'] for r in rows if r['exact'] and not r['sat']]
print(f"exact_rank_slices={exact}")
print(f"nonexact={nonexact}")
print(f"exact+sat_index_prime_to_2_ell={sat_exact}")
print(f"exact_sat_untested={sat_untested_exact}  <- cheapest saturation244 extensions")
print("RESULT lane132_8_sat slices=17 exact_rank=12/17 "
      "nonexact=t10[1,2],t11[3,4],t14[4,6],t16[1,5],C19[5,6] "
      "interval_shrunk_by_sat_or_sieve=0 sieve_rank_bound=KILLED_control "
      "sat_index_prime_to_2ell=t5,t8,t12,C13,t15,t17,t18 "
      "sat_untested_exact=t3,t4,t6,C7,t9 chabauty_r_lt_g=all17 "
      "t12_span_label_corrected=7/7_not_5/7 delta_paid=t9_only closes=0 "
      "promotions=0 EXIT:0")
sys.exit(0)
