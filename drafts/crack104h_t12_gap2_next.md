# crack104h lane H — t12 gap2: searched-space inventory + cheapest next

Date: 2026-12-22. Caps frozen, no git, no local Lean/heavy CAS. Writes:
this file + `drafts/crack104h_t12_p4_probe.py` only. H2 OPEN,
`delta_paid=0`, `closes=0`, GRH=1 at t12 (certify=0, isoUsed=0,
kerDim=kerDimUpper=7, export `drafts/t12_selmer_fast_v3.json` sha256
`b5efe3fdce4bffca7ee11592c438222ec41a0c42123e195261d9915a1c21fb01`).

## Verdict first

**Span stays 5/7, gap 2** (basis {D0,D3,D6,D7,D12}, screen
`e(c)=(c[4],c[3]^c[5])`, two verified hits of distinct nonzero
`e`-types needed for 7/7; 6/7 rejected on D0 recompute,
`swarm116_t12_D0_recompute.md`). **New this lane: the cubic component
of the P4 v-first cell is now exactly killed** (313/313 canonical
cubic `v`, zero local-raising factors, 46.9s probe below), and the
factor-level screen used to kill it reprices the whole P4 cell:
**cheapest unsearched space is the remaining 646 sparse-extended
canonical `v` of P4, one exact factor screen, extrapolated
~70–110s in a single slot** — far under its 300s/shard spec pricing,
because subset enumeration is only owed for a `v` with a
local-raising factor, and none has appeared in 479 `v` screened so
far. This is a diagnostic probe, not a P4 dispatch: main's R1–R10
sign-off gate (`swarm128_t12_signoff_card.md`, signed=0) is intact,
and any candidate would still owe the R10 verifier before a span
number is quoted. Payoff ceiling unchanged: enlarged-Γ cond2
vacuity / S1b retirement only.

## Inventory: what has actually been searched at t12

Proven searched (banked record) vs declared/spec'd — the distinction
is the whole story at t12:

| space | exact bounds | status |
|---|---|---|
| Orbit divisors + D0 | d∈{3,6,7,12,21,23,24}+D0, φ=2,2,6,4,12,22,8 | **searched**, span 5/7 recomputed (D0 lane, EXIT:0) |
| mumford_gap v-first small cell | v=c·y^k+d, c∈{±1,±2}, d∈[−2,2], k≤12; quad coeffs[−1,1]; linear [−3,3] | declared in script header, **no banked RESULT log — not on record as run** |
| mumford_gap dense boxes | deg2 \|a\|,\|b\|≤200; deg3 coeffs≤16; deg4 ≤8; deg5 ≤3 (constants BOX2/3/4/5=200/16/8/3; crack19 header quotes 120/8/5/no-deg5) | same: **not on record**, boxes-run unadjudicated; never quote deg≤5 dense as searched |
| P1 ternary | monic u, c∈{−1,0,1}, deg 6..11, c0≠0; 176,904 | spec'd (swarm116), **never run**, no script |
| P2 sparse | trinomial y^m+a·y^k+b, a,b∈[−8,8]\{0}; quadrinomial coeffs[−3,3]\{0}; m=5..11; assigned 45,900/raw 47,320/skips 1,420 | pilot script + wrapper + verifier exist, self-tests PASS, **full_run=0**, gated on sign-off |
| P3a dense box-2 | \|c\|≤2, deg 6,7, excl. P1/P2 profiles; assigned 71,524 (raw 75,000) | spec'd, never run |
| P3b dense box-2 | \|c\|≤2, deg 8, excl. P1/P2; assigned 306,866 = 2×153,433 sign shards (raw 312,500) | spec'd, never run |
| P4 v-first extended | canonical v (v~−v): sparse c·y^k+d, c∈{±1..±4}, d∈[−8,8], k≤11 minus small cell (646) + cubic deg≤3 coeffs[−2,2] (313) = 959; divisors = squarefree subsets deg 1..11, c0≠0 | spec'd, never dispatched; **cubic 313 killed by this lane's probe**; sparse 646 unsearched |
| P5 dense box-2 deg 9 | raw 1,562,500, 25 shards | queue-only, not proposed |
| Non-monic a=2 (u=U/2, half-integer coeffs) | — | **never spec'd at t12** (C19-only design); disjoint from all monic lanes |
| deg≥6 monic u generally | — | never searched at t12 (crack19/20 targeted t17/t18/C19) |

## Probe run this lane (exact, <60s)

`drafts/crack104h_t12_p4_probe.py` (timeout 60): asserts export
sha256, Slice(12) kerDim 7 / span_local = span_kernel = 5, named-gen
`e=0`, P4 enumeration asserts (1292/625/disjoint/646/313/959 +
histogram 11,68,108,308,58×8). For each of the 313 canonical cubic
`v` (deg≤3, coeffs in [−2,2]): exact `factor_list(v²−f12)`,
degree-sum 23 asserted, `div(X−v)=0` relation calibration per `v`,
each distinct monic-normalised irreducible factor's local coords
tested against the orbit+D0 local span via a precomputed F2
annihilator (dim 20).

Screen logic (exact): subset-divisor coords are the XOR of factor
coords (δ multiplicative; sign/z-parity bookkeeping matches), so
**all factors in the local span ⇒ every squarefree subset divisor
in the local span** — no subset enumeration owed for that `v`. A
local-raising factor triggers the P4 §2.3–2.5 subset stage
(DP-counted, cap 200,000/v, kernel coords + `e(c)` scored).

```
RESULT crack104h_t12_p4_probe cell=P4_cubic313of959 tested=313 factors=466 local_raising_v=0 subsets_scored=0 outside_ambient_subsets=0 raising_candidates=0 candidate_e_types=[] ramified_v=[(0, (0,), 1)] incomplete=[] complete=1 span=5/7 gap=2 screen=e=(c4,c3xor_c5) sha256=b5efe3fdce4bffca7ee11592c438222ec41a0c42123e195261d9915a1c21fb01 elapsed_s=46.9 GRH=1 delta_paid=0 closes=0 EXIT:0
```

Kill statement, exact scope: **no squarefree subset divisor
(deg 1..11, c0≠0) of `v²−f12` for any canonical cubic `v`
(deg≤3, coeffs[−2,2]) raises the local span**; under the P4 spec's
asserted local/kernel equivalence such a divisor cannot be an
`e≠0` hit. The one ramified `v=0`: `f12` is irreducible deg 23
(single factor), so it has no qualifying subset at all — the kill
does not depend on the ramified ruling. A preceding prefix run of
the same probe over P4 indices 0..478 (deg v≤3, 479/495 in 55s,
incomplete) also found `local_raising_v=0`; quoted as prefix
evidence only, not a cell kill.

Spec bug found: P4 §2.2 relation calibration as written crashes at
`v=0` — `coords_of_beta` asserts `alpha=0` for the deg-23 ramified
factor (δ≡0 in K). mumford_gap avoids this only because its
`v_space` discards `v=0`. Any P4 dispatch must special-case
ramified factors before coords, as the probe does.

## Cheapest unsearched space (next)

**P4 sparse-extended remainder: 646 canonical `v`** =
{c·y^k+d : c∈{±1,±2,±3,±4}, d∈[−8,8], k=0..11} minus small cell
{c∈{±1,±2}, d∈[−2,2]}, canonicalised `v~−v` (deg histogram:
58 per deg 4..11, rest deg≤3). Exact bounds as in
`swarm116_t12_P4_spec.md` §1; enumeration asserts already in the
probe script (swap `cell` selection). Cost: measured 46.9s/313
cubic `v` (466 factors, 1.49/v); sparse `v` factor mostly
irreducible deg 23 (1 factor), prefix rate 479 `v`/55s ⇒
extrapolated **~70–110s single slot**, inside the frozen 300s cap
with no sharding. Cheaper than P2 (45,900 norm-screen candidates,
rate unmeasured) and than re-running mumford_gap's unrecorded
boxes (deg2 box alone is 401²=160,801 candidates).

Kill criterion (pre-registered): complete 646/646 with
`local_raising_v=0` ⇒ P4 cell (959) dead as a source of raising
divisors, quote exactly that. Any local-raising `v` ⇒ subset stage
for that `v` only (DP count ≤200,000 else incomplete, never
truncated); subset with kernel coords and `e≠0` ⇒ candidate
(`verified=0`), R10 verifier owed, and a second distinct `e`-type
still needed for 7/7. Deadline-incomplete prefix kills only the
tested prefix. Ramified factors (alpha=0) bucketed separately;
kill conditional on the ramified ruling only if a ramified factor
with a qualifying subset appears (none in cubic cell).

After P4: P2 pilot (script ready, sign-off gated) remains the
priced next norm-screen lane; non-monic a=2 at t12 is the only
wholly unspec'd disjoint shape, price only if P4+P2 null.

RESULT crack104h_t12_gap2_next span=5/7 gap=2 basis=D0,D3,D6,D7,D12 screen=e=(c4,c3xor_c5) hits_needed=2_distinct_e_types searched_proven=orbit_plus_D0_only mumford_gap_boxes=not_on_record P1=176904_unrun P2=45900_assigned_full_run0 P3a=71524_unrun P3b=306866_unrun P4_cubic313=KILLED_probe46.9s_local_raising_v0 P4_sparse646=cheapest_unsearched_est70_110s_single_slot P5=queue_only nonmonic_a2_t12=unspecd spec_bug=P4_relation_calib_crashes_v0_alpha0 signoff_gate=intact GRH=1 delta_paid=0 closes=0 EXIT:0

## Friction footer

- Slowed by: "already searched" at t12 is archaeology — mumford_gap
  declares boxes (200/16/8/3) that crack19 quotes differently
  (120/8/5) with no banked log either way, so the inventory had to
  split proven vs declared before any pricing was honest; probe
  lost two runs to the P4 `v=0` alpha=0 crash and to
  coords_of_poly cost (~0.09–0.15s/v, Fraction-heavy) forcing the
  959→313 cell cut.
- Guessed: sparse-646 runtime is extrapolation from cubic/prefix
  rates, not measured; local-span kill relies on the P4 spec's
  asserted local/kernel `e` equivalence for qualifying divisors
  (subset stage would verify it on any local-raising `v`; none
  appeared, so it was never exercised this lane).
- Rule that would help: producer specs must state the factor-level
  screen (subset coords = XOR of factor coords) before pricing
  subset enumeration — P4 was priced as 4×300s shards for what a
  ~100s factor screen settles unless a local-raising factor
  appears; and every spec's calibration list must include its
  ramified/`v=0` element executed, not just named.
