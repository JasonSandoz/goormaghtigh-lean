# crack106 — t12 P4 sparse-646 executed: KILLED (diagnostic screen)

Date: 2026-12-22. No git, no Lean/GHA. Executed the
defaults105 §3 copy-edit of `drafts/crack104h_t12_p4_probe.py`
(probe sha256 `0dccd4129d1fd5a487225e182f8b87383c6bb6203d7b707d1e184e1b8f30c0dc`)
as `drafts/crack106.py` (sha256
`920b56922a738bfaa7353e2c03d8152a4233c9caad8404eac0e2ef143435db69`;
diff = exactly the 7 pre-registered edits, RESULT label
renamed to crack106), log `drafts/crack106.log` (sha256
`7f218af807662a349d08f72089415b400c784866d2ee152b016fe7dda5e3cbef`,
646 PROGRESS lines + RESULT). Command:
`timeout 300 python3 drafts/crack106.py > drafts/crack106.log 2>&1`.

## Verdict first

**Sparse-646 cell exactly killed; with crack104h's cubic 313,
the full P4 959 canonical-`v` cell is dead as a source of
raising divisors** (diagnostic factor-screen statement,
conditional on the P4 spec's asserted local/kernel `e`
equivalence for qualifying divisors, which was again not
exercised — no local-raising `v` appeared; **not** a formal
swarm116 §4 P4 null, R1–R10 sign-off gate intact).
Span stays **5/7, gap 2**; no candidate, `verified` n/a.
H2 OPEN, GRH=1, `delta_paid=0`, `closes=0`, caps frozen.

```
RESULT crack106 cell=P4_sparse646of959 tested=646 factors=690 local_raising_v=0 subsets_scored=0 outside_ambient_subsets=0 raising_candidates=0 candidate_e_types=[] ramified_v=[] incomplete=[] complete=1 span=5/7 gap=2 screen=e=(c4,c3xor_c5) sha256=b5efe3fdce4bffca7ee11592c438222ec41a0c42123e195261d9915a1c21fb01 elapsed_s=26.1 GRH=1 delta_paid=0 closes=0 EXIT:0
```

Kill statement, exact scope (pre-registered defaults105 §5,
all conditions met: EXIT:0, complete=1, tested=646,
local_raising_v=0, incomplete=[], ramified_v=[] — so no
ramified-ruling conditionality): no squarefree subset
divisor (deg 1..11, `c0≠0`) of `v²−f12` for any of the 646
sparse canonical `v` (`{c·y^k+d : c∈{±1,±2,±3,±4},
d∈[−8,8], k=0..11}` minus small cell, canonicalised
`v~−v`) raises the orbit+D0 local span; every distinct
monic-normalised irreducible factor of every `v²−f12`
(690 factors, 1.07/`v`) lies in the local span, relation
calibration `div(X−v)=0` asserted per `v`, export sha256
and Slice(12) kerDim 7 / span_local = span_kernel = 5 /
named-gen `e=0` asserts all passed in-run.

Runtime 26.1s vs priced 70–110s (point 85–97s): sparse `v`
factor even more irreducible than assumed (690/646 =
1.07 factors/`v` vs cubic 1.49/`v`); well inside frozen
300s cap, no sharding/cap raise used.

Next priced lane per defaults105 §5: P2 pilot (45,900
assigned, sign-off gated); non-monic a=2 at t12 only if
P4+P2 null. Two verified hits of distinct nonzero
`e=(c[4],c[3]^c[5])` types still needed for 7/7.

RESULT crack106_t12_sparse646 cell=P4_sparse646of959 KILLED tested=646 factors=690 local_raising_v=0 ramified_v=[] incomplete=[] complete=1 elapsed_s=26.1 P4_959=dead_diagnostic_screen conditional=local_kernel_e_equivalence formal_P4_null=0 signoff_gate=intact span=5/7 gap=2 next=P2_pilot_signoff_gated GRH=1 delta_paid=0 closes=0 EXIT:0

## Friction footer

- Slowed by: nothing material — defaults105's pre-registered
  7-line copy-edit + acceptance criteria made this a pure
  execute lane; only friction was the terse brief naming
  `crack106.py` while the spec named
  `defaults105_t12_p4_sparse646.py`, resolved by renaming
  file+RESULT label to crack106 and recording provenance
  here (dedup key: cell+tested+factors, not filename).
- Guessed: nothing in the kill; runtime estimate from
  defaults105 was 2.7–4× high because sparse factor profile
  (1.07/`v`) beat the cubic-rate extrapolation — pricing
  future v-first cells by factors/`v` of the actual shape,
  not a sibling cell's s/`v`, would tighten estimates.
- Rule that would help: when a spec lane pre-registers an
  exact command for the next lane, the dispatch brief should
  reuse the spec's filename/RESULT label verbatim (or state
  the rename), so banked logs dedup by name without a
  provenance note.
