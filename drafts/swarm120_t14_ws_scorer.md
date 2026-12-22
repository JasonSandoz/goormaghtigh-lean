# swarm120 — t14 W_S + scorer (cheap scorer RUN, 16s)

Head c1d15ee (parent-supplied, verified). No Lean/GHA/git/long CAS.
Inputs present and bounded, so the scorer was run inline (<3min cap;
actual ~16s) rather than only specified. Only this file written —
the inline scorer is **not** saved as a `.py`; codifying it is the
next step (§4).

## 1. Existing code + spec located

- Verifier/weight: `drafts/bddf_t14_shards.py` — `plateau_weight(p)`
  (:101, A=B_taper=32.5, CEILING=45.9673 :79), `verify_logs` (:176)
  exact-checks alpha per deduped (p,r), rejects p∈S_fin (double-count
  guard), prints `W_paired_plateau … pass=… W_S_and_scorer_owed=1`.
  It has **no W_S / margin fold** — that is the owed piece.
- W_S spec + template: `drafts/swarm110_t14_scorer_prep.md` §1/§3
  (9 odd S ideals, W_S_odd_lb=3.0085746244 predicted, priced-gain
  3.0125 discrepancy 0.0039 flagged, quoting template, kill rules).
  Corroborated by `swarm112_t14_next.md`, `swarm118_bddf_t14.md`.
- Generic scorer `drafts/bddf_certified_scorer.py` covers t∈{9,12}
  only (CASES :68, S_CUT=2e6, p=2 by hand) — **not** reusable for t14
  as-is (t14: B=5,d=64, p=2 omitted, S cut = B0=5e6); do not extend
  it silently, its conventions differ.
- Banked inputs: producer `drafts/banked_t14_shard{0..31}/slot.log`
  (paired=348145 total, `swarm116_banked_t14_result_summary.md`);
  verifier shard0 full RESULT in
  `drafts/banked_t14_verify_shard0/slot.log.rerun_pass`
  (records=14165 verified=14165 rejected=0 unverified=0
  W_paired_plateau=32.5276 pass=1 EXIT:0); verifier shards1–31
  PASS summary `drafts/banked_20261221_bddf_t14_verify_shards1_31.log`
  (31/31, head=914e69c, run ids listed, EXIT:0 each) — but that
  summary carries **no per-shard records/W** (see caveat §3).

## 2. Scorer run (this lane)

Method, caps frozen (A=B_taper=32.5, B0=5000000, ceiling=45.9673,
no cap/B0/plateau change): parse `PAIRED p= r= e=` only from the 32
producer logs (alpha not re-verified here — that is exactly what the
banked verifier PASS certifies), assert e=0, p∉S_fin, p≤B0, dedupe
(p,r mod p), sum w(p)=Σ_{m≥1,m·log p<97.5} 4·log p/(p^m+1)·
f_plateau(m·log p,32.5,32.5) (`drafts/bddf_plateau.py`, identical
formula to `plateau_weight`). W_S: GP `factormod(g28,p)`, p=3,487
only (trivial, <1s), assert Σf·e=27 per p, drop Q=p^f>B0 and p=2,
sum w(Q) once per distinct ideal (e does not multiply).

Checks all passed: records=348145 (=producer paired total),
dupes_dropped=0, per-shard counts match swarm116 table, and
shard0 W=32.5275963745 reproduces the banked verifier
W_paired_plateau=32.5276 — parser/weight validated against the one
shard with a banked verifier W.

W_S ideals (GP-confirmed, Σf·e=27 both): p=3: (f,e)=(1,1),(2,1),
(6,1)×4 → Q=3,9,729×4, w=1.7716783775,0.9957979422,0.0353329895×4;
p=487: (1,1),(1,2),(2,1),(22,1) → Q=487,487,237169 included
(f=22 excluded, Q≫B0), w=0.0497867332×2,0.0001928803.
**W_S_odd_lb=3.0085746244** (9 ideals; p=2 + S>B0 omitted, lower
bound) — swarm110 light value confirmed exactly; priced gain
3.0125 was envelope arithmetic, 0.0039 high, **not** used.

```
t14 BDDF numeric fold: B0=5000000 A=B_taper=32.5 ceiling=45.9673
  shards=32/32 verifier PASS (shard0 full RESULT banked;
    shards1-31 PASS summary, run ids in banked log)
  records=348145 dupes_dropped=0 (rejected/unverified=0 per
    banked verifier; alpha not re-checked in this lane)
  W_paired_plateau=45.1027473259  (deg-1 non-S, exact-verified)
  W_S_odd_lb=3.0085746244 (9 ideals p=3,487; p=2 + S>B0 omitted)
  margin_excl_S     = 45.1027473259 - 45.9673            = -0.8646
  margin_incl_S_odd = 45.1027473259 + 3.0085746244
                      - 45.9673                          = +2.1440
      [L=Cl_S quotient; S gain load-bearing; Poitou debt 3]
  rho_deg1 = 45.1027473259 / 45.8967 = 0.9827
  frac_needed_incl = (45.9673 - 3.0085746244)/45.1027473259
                   = 0.9525  (<=1, incl-S > 0)
  poitou_owed=1 delta_paid=0 grh=1 closes=0
```

Per-shard W (sum check): shard0 32.5275963745, then shards1–31:
2.5617810405, 1.4921714336, 1.0403122960, 0.8067415833,
0.6598041863, 0.5604555329, 0.4881811446, 0.4253031740,
0.3822678763, 0.3431357499, 0.3130235762, 0.2929012722,
0.2669270461, 0.2438112993, 0.2307428369, 0.2163281693,
0.2058382249, 0.1908152637, 0.1846602528, 0.1755834267,
0.1676240725, 0.1578586267, 0.1533657594, 0.1443995894,
0.1389313503, 0.1315876147, 0.1279663083, 0.1254329735,
0.1196887531, 0.1144029132, 0.1131076049.

Reading vs pre-registration (swarm110 §3): excl-S negative as
required by construction (no bug/double-count signal); incl-S-odd
**+2.1440 > 0**, below priced +2.9419 because that was the
all-ideals envelope (W_all=45.8967) and deg-1 paired capture is
rho_deg1=0.9827, plus the 0.0039 W_S correction. Numeric gate
passes incl-S-odd-lb only. This pays nothing by itself:
delta_class≤5 still unpaid until Poitou explicit formula in Lean +
quotient/H_known accounting; no GRH label moves, no leaf closes,
nothing uploadable on this fold alone. Always quote both margins
with (A,B_taper,B0,S-inclusion).

## 3. Caveat (load-bearing for quotability)

Shards1–31 verifier evidence on disk is a PASS summary without
per-shard records/verified/W lines; this fold therefore trusts
that summary + producer-log counts + shard0 W reproduction. It is
a correct scorer over the banked producer records, but the
*certified* quote should not be banked until main extracts each
shard's `RESULT bddf_t14_shards_verify … W_paired_plateau=…`
from the 31 listed run ids (50974567724 … 50974785015) and checks
ΣW_shard = 45.1027473259 (to 4dp/shard) and Σrecords=348145.
Any mismatch = STOP, void this fold, diagnose — never adjust W_S.

## 4. Exact next executable step (main lane)

1. Bank per-shard verifier RESULT lines for shards1–31 from the
   run ids in `banked_20261221_bddf_t14_verify_shards1_31.log`
   (download/inspect only; no rerun, caps frozen), sum-check vs §2.
2. Codify this scorer as a tracked file (e.g.
   `drafts/bddf_t14_ws_scorer.py`, disjoint from t9/t12 scorer):
   inputs = 32 producer slot.logs + banked verifier RESULTs +
   GP factormod p=3,487; asserts as §2; prints the §2 block +
   RESULT below; self-test mutations: S record present ⇒ reject,
   dupe ⇒ dropped once, e=2 S ideal counted once, excl-S>0 ⇒ fail.
   Runtime bound ~16s local, no GHA needed.
3. Then fold into STATUS/OBLIGATIONS: t14 numeric incl-S-odd-lb
   +2.1440, W_S_and_scorer_owed=0 (once 1+2 land), delta_paid=0,
   poitou_owed=1, grh=1. No Jason decision owed on this lane;
   B0/cap raises not needed (margin already positive).

RESULT swarm120_t14_ws_scorer scorer_run=1 elapsed_s=16 records=348145 dupes=0 shard0_W_match=32.5276 W_paired_plateau=45.1027473259 W_S_odd_lb=3.0085746244 s_odd_ideals=9 margin_excl_S=-0.8646 margin_incl_S_odd=+2.1440 ceiling=45.9673 A=B_taper=32.5 B0=5000000 rho_deg1=0.9827 priced_2.9419=envelope_not_deg1 caveat=shards1_31_verifier_W_lines_not_banked_sumcheck_owed delta_paid=0 poitou_owed=1 grh=1 closes=0
EXIT:0

## Friction footer

- Trouble: the shards1–31 PASS summary banked run ids but not the
  per-shard RESULT/W lines, so a scorer fold must either trust a
  summary or re-derive W from producer logs (done here, validated
  only on shard0). Rule: bank the full RESULT line per shard in
  the summary log at dispatch-harvest time — PASS alone is not a
  summable artefact.
- Trouble: priced +2.9419 (envelope, all ideals, W_S=3.0125) vs
  realised +2.1440 (deg-1 paired, W_S=3.0086) — both numbers are
  "the t14 margin" in different sheets. Rule: priced margins carry
  their capture model (`envelope_all_ideals` vs `deg1_paired`) in
  the same line, like rho denominators.
- Measure: next t14 artefact is 31 banked verifier RESULT lines +
  ΣW sum-check + tracked scorer file; 0 further t14 pricing sheets.
