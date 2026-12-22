# defaults105 — t12 P4 sparse-646 next cell (verified spec + price + exact command)

Date: 2026-12-22. Verification/pricing only: no heavy run, no
git, no Lean/GHA/CAS this lane; this file only. Source:
`drafts/crack104h_t12_gap2_next.md` (cubic 313 killed, sparse
646 = cheapest unsearched) + `drafts/swarm116_t12_P4_spec.md`
§§0–2,4 + probe `drafts/crack104h_t12_p4_probe.py`.
H2 OPEN, t12 span **5/7 gap 2**, GRH=1, `delta_paid=0`,
`closes=0`, caps frozen. Payoff ceiling even on success:
enlarged-Γ cond2 vacuity / S1b retirement only. Two verified
raising hits of **distinct** nonzero `e=(c[4],c[3]^c[5])`
types needed for 7/7; one type ⇒ 6/7.

## Verdict first

**Spec verified; ready as a single-slot diagnostic probe,
~70–110s expected inside the frozen 300s cap, no sharding.**
One blocker to a naive rerun: the probe as banked is
hard-coded to the cubic cell (below), so the exact command
requires the 7-line copy-edit in §3 first — running the
banked file unchanged would re-kill the cubic 313 and prove
nothing new. This remains a **diagnostic factor screen, not
a P4 dispatch**: main's R1–R10 sign-off gate
(`swarm128_t12_signoff_card.md`, signed=0) is intact, a
formal P4 null still needs the swarm116 §4 four-shard
counters/merge + ramified-ruling ratification, and any
candidate is `verified=0` until the R10 verifier confirms.

## 1. Spec verified this lane

Light checks only (set enumeration + sha256; no Slice/CAS):

- Export pin matches on disk:
  `drafts/t12_selmer_fast_v3.json` sha256
  `b5efe3fdce4bffca7ee11592c438222ec41a0c42123e195261d9915a1c21fb01`
  = P4 spec §0 = probe `SHA` constant. Probe file sha256
  `0dccd4129d1fd5a487225e182f8b87383c6bb6203d7b707d1e184e1b8f30c0dc`
  (pin for the §3 copy-edit).
- Enumeration recomputed independently, all exact:
  sparse-extended distinct 1,292, cubic 625, disjoint;
  canonical (`v~−v`) sparse **646**, cubic 313, union 959,
  canonical intersection empty. Sparse histogram sharper
  than crack104h stated: **8 constants `{5,…,12}` + 58 per
  degree 1..11** (182 of deg ≤3, 464 of deg 4..11); union
  histogram 11,68,108,308,58×8 as spec'd.
- Cell definition (P4 §1): canonical
  `{c·y^k+d : c∈{±1,±2,±3,±4}, d∈[−8,8], k=0..11}` minus
  small cell `{c∈{±1,±2}, d∈[−2,2]}` (set difference,
  k=0 collapse), sorted `(deg v, low→high tuple)`. No
  `v=0` in this cell (constants 5..12), so the P4 §2.2
  `v=0`/alpha=0 crash crack104h found cannot fire here;
  ramified-factor bucketing in the probe still applies if
  a factor of `v²−f12` divides `f12`.
- Screen logic re-read in probe: exact `factor_list(v²−f12)`,
  degree-sum 23 asserted, `div(X−v)=0` relation calibration
  per `v` (skipped only for ramified `v`), each distinct
  monic-normalised factor's local coords tested against the
  orbit+D0 local span via F2 annihilator (dim 20). Subset
  coords = XOR of factor coords, so all-factors-in-span ⇒
  every squarefree subset divisor (deg 1..11, `c0≠0`) in
  span; subset enumeration (DP-counted, cap 200,000/`v`,
  kernel coords + `e(c)`) only for a local-raising `v`.
  Runtime asserts (not re-run here): export sha, Slice(12)
  kerDim 7 / span_local = span_kernel = 5, named-gen `e=0`,
  enumeration counts/histogram.
- Caveat carried, not removed: the kill inference uses the
  P4 spec's asserted local/kernel `e` equivalence for
  qualifying divisors; it was never exercised in the cubic
  cell (no local-raising `v` appeared) and is exercised
  here only if one appears.
- Prefix overlap, stated exactly: crack104h's incomplete
  prefix (479/495 deg≤3 union `v`, 55s, `local_raising_v=0`)
  already touched part of the 182 sparse deg≤3 `v`, but it
  is prefix evidence only, not a banked kill. Rerunning all
  646 is the price of one complete, quotable statement;
  do not shrink the cell to deg≥4 and call it the P4
  remainder.

## 2. Price

| basis | rate | ×646 |
|---|---|---|
| cubic cell measured 46.9s/313 `v` (466 factors, 1.49/`v`) | 0.150 s/`v` | 96.8s |
| prefix measured 55s/479 `v` | 0.115 s/`v` | 74.2s |

Sparse `v` factor mostly irreducible deg 23 (1 factor/`v`),
favouring the low end; **quote ~70–110s, point ~85–97s,
single slot, headroom ~2.7–4.3× under the frozen 300s
cap; no sharding, no cap raise, no GHA slot needed.**
Elapsed in both bases includes startup/Slice construction.
Unpriced tail (pre-registered, not hidden): if a
local-raising `v` appears, its subset stage (≤200,000
subsets, exact coords each) can exceed the cap — outcome
is then `incomplete`, never a truncated kill, and the
candidate path (R10 verifier) is main's call. Cheaper than
P2 (45,900 assigned, rate unmeasured, sign-off gated) and
than mumford_gap's unrecorded dense boxes (deg2 box alone
160,801 candidates), per crack104h.

## 3. Exact preparation (copy-edit; banked probe unchanged)

Banked probe hard-codes cubic at: `DEADLINE_S=55.0` (line
36, below the 70–110s estimate — would deadline-stop),
`cell = v_cell.cubic` + `assert len(cell)==313` (124–125),
`complete = tested==313` (213), RESULT label (214), and it
exposes no `v_cell.sparse`, prints no per-`v` PROGRESS
(P4 §4 discipline), and prints candidates only at the end
(lost on a hard kill). Next lane creates the sparse copy
with exactly these replacements, nothing else:

```bash
cd ~/workspace/goormaghtigh-lean && cp drafts/crack104h_t12_p4_probe.py drafts/defaults105_t12_p4_sparse646.py
```

1. `"""crack104h lane H diagnostic probe` →
   `"""defaults105 t12 P4 sparse646 diagnostic probe (copy of crack104h probe`
2. `DEADLINE_S = 55.0` → `DEADLINE_S = 290.0`
   (internal deadline inside external 300s; checked between
   `v`, in-flight `v` atomic)
3. After the `v_cell.cubic = ...` line, add:
   `v_cell.sparse = sorted(cs, key=lambda c: (len(c) - 1 if c != (0,) else 0, c))`
   and `assert not (cs & cc)`
4. `cell = v_cell.cubic  # cubic component: deg<=3, coeffs [-2,2], canonical`
   → `cell = v_cell.sparse  # sparse-extended component, canonical`
   and `assert len(cell) == 313` → `assert len(cell) == 646`
5. After `tested += 1`, add:
   `print(f"PROGRESS idx={idx} coeff={coeff} tested={tested}", flush=True)`
6. After `candidates.append((idx, coeff, tuple(u), tuple(kernel), e))`, add:
   `print("CANDIDATE verified=0", candidates[-1], flush=True)`
   (end-of-run reprint then duplicates; dedup by exact tuple)
7. `complete = tested == 313 and not incomplete` →
   `complete = tested == 646 and not incomplete`, and
   `RESULT crack104h_t12_p4_probe cell=P4_cubic313of959` →
   `RESULT defaults105_t12_p4_sparse646 cell=P4_sparse646of959`

## 4. Exact command (main/next lane runs; not run here)

```bash
cd ~/workspace/goormaghtigh-lean && timeout 300 python3 drafts/defaults105_t12_p4_sparse646.py > drafts/defaults105_t12_p4_sparse646.log 2>&1; echo EXIT:$?; tail -n 5 drafts/defaults105_t12_p4_sparse646.log
```

Log path does not exist yet; never overwrite a prior log
(if present, stop and rename — segments must not mix).
Report RESULT/CANDIDATE lines verbatim with EXIT.

## 5. Acceptance / kill criteria (pre-registered)

- **Kill (quotable):** `EXIT:0`, `complete=1`, `tested=646`,
  `local_raising_v=0`, `incomplete=[]`, `ramified_v=[]` ⇒
  no squarefree subset divisor (deg 1..11, `c0≠0`) of
  `v²−f12` for any of the 646 sparse canonical `v` raises
  the local span; with crack104h's cubic 313, the full P4
  959 cell is dead as a source of raising divisors
  (diagnostic-screen statement, conditional on the
  local/kernel equivalence; **not** a formal swarm116 §4
  P4 null). Span stays 5/7, gap 2. Next priced lane: P2
  pilot (sign-off gated); non-monic a=2 at t12 only if
  P4+P2 null.
- **Ramified nonempty:** kill is conditional on the
  ramified ruling for any ramified `v` with a qualifying
  subset containing the ramified factor (probe excludes
  ramified factors from the subset stage and does not
  compute this) — main adjudicates before quoting; do not
  auto-quote the kill.
- **Local-raising `v` / candidate:** candidate is
  `verified=0`; R10 independent verifier owed before any
  span number; one `e` type ⇒ at most 6/7, second distinct
  type still needed for 7/7. Subset-cap/deadline
  `incomplete` ⇒ tested prefix only (PROGRESS lines give
  the exact prefix), suffix open and resumable by cell
  slice, nothing killed beyond the prefix.
- **Any assert failure / EXIT≠0 without RESULT:** invalid
  run, no kill, report verbatim; no same-shape retry
  without diagnosing (relation-calibration failure aborts
  as pipeline failure per P4 §2.2).

RESULT defaults105_t12_next cell=P4_sparse646of959 spec_verified=1 counts=1292_625_disjoint_canon646_313_959 sparse_hist=8const_58xdeg1_11 sha256_export_match=1 probe_sha256=0dccd4129d1fd5a487225e182f8b87383c6bb6203d7b707d1e184e1b8f30c0dc banked_probe_hardcoded_cubic=1 copy_edit_lines=7 price_est_s=70_110 point_s=85_97 cap_s=300 single_slot=1 sharding=0 signoff_gate=intact diagnostic_not_P4_dispatch=1 span=5/7 gap=2 GRH=1 delta_paid=0 closes=0 run=0 EXIT:0

## Friction footer

- Slowed by: the banked probe is a one-cell script, not a
  parameterised producer — cell, deadline, completeness
  count and RESULT label are four separate hard-codes, and
  its 55s deadline sits below the sparse estimate, so a
  careless "swap cell selection" (crack104h's wording)
  would have deadline-stopped mid-cell with no PROGRESS
  lines to recover an exact prefix from.
- Guessed: runtime is extrapolation from cubic/prefix
  rates (sparse factor profile assumed mostly irreducible,
  unmeasured); subset-stage tail cost if a local-raising
  `v` appears is unpriced by design and handled as
  `incomplete`, not estimated.
- Rule that would help: diagnostic probes that kill one
  cell of a multi-cell space should take the cell as an
  argument with the deadline/completeness/RESULT label
  derived from it, and print flushed per-unit PROGRESS
  from the first version — retrofitting both is the whole
  §3 edit list.
