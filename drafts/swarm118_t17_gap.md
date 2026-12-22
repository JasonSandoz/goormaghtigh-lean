# swarm118 lane1 — t17 gap: brief stale (5/5 computed); distinct |c|=4 hedge family cheap-tested

HEAD `acb792a`, branch R1.H2. Light only, this file only: no
Lean/GHA/git/cap raise/dispatch. Caps frozen.

## 0. Premise correction (load-bearing)

Brief "span 4/5, needs x4=1 generator" is superseded, as
`drafts/swarm117_t17_gap.md` already recorded. crack30 found two
x4=1 hits (deg8 u=[1,-1,-2,1,2,0,-1,0,1], coords [1,1,1,1,0];
deg12 u=[1,1,2,0,0,-2,-1,-2,0,0,2,1,1], coords [1,0,1,1,1]),
audited swarm112 (hits_exact=3/3, span_raise_each=5/5): **span
5/5 in the computed kernel**. Remaining blocker is iso discharge
only: isoUsed=2, kerDim=5, **kerDimUpper=7 (quote upper)**,
Route A genuinely closed (diag run 50900521298,
exactCertAccepted=0/70, control 7/7), Route B m5/m6 needs the
exact-test cap 120→400 Jason/main decision. If true s=7, up to 2
more independent classes are needed post-discharge — that, plus
low-degree Coleman-log redundancy, is the only value any new
producer family has. No hit can raise the current 5/5 span;
GRH=1, delta_paid=0, closes=0 regardless.

Killed/prior t17 territory (swarm116 ledger): ternary deg5..16;
sparse w≤4; deg13..16 w4..6 |c|=2 and |c|=3-present; w7 deg13
|c|=2; deg5..12 w5..8 coeffs −2..2 some |2| (crack30, produced
the closing hits). swarm116 next lanes (not run here): A |3|
deg5..12 w5..6, B |2| w9 deg5..12, C |2| w7 deg14..16.
|c|≥4 was explicitly "not next"/unpriced there.

## 1. Candidate family (distinct from all prior)

**Monic u, deg m=5..8, weight w=5..6 (w nonzero lower coeffs,
c0≠0), lower coeffs in {−4..4}\{0} on support, at least one
|c_i|=4.** Disjoint from every box above by the |4| requirement
(prior coeffs ⊆ −3..3) and from swarm116 A–C. Rationale: crack30's
friction rule — small-degree dense-ish boxes beat deg13..g sparse
per candidate and produced the generator at deg8 — extended one
coefficient step at the cheapest degrees, as a true-s=7 hedge /
low-height log material. Count exact:
sum C(m−1,w−1)·(8^w−6^w) = w5: 1,399,552; w6: 6,033,664;
**total 7,433,216** (≤15s at swarm116's 0.5M/s planning rate).

## 2. Cheap test (this lane, executed)

Method = crack30 pipeline verbatim in structure: simple-bad-root
screen primes 5..101, norm-QR screen, exact Norm square test,
separability, exact v reconstruction + u | v²−f17 assertion for
any hit; calibration: crack30 deg8 hit survives root+norm
screens. Kill criterion pre-registered: no exact hit kills this
box as hedge producer (absence proves nothing beyond the box);
a hit must bank u+v+coords for post-iso re-scoring and is
non-raising in current coords by construction.

Result (EXIT:0, 4.5s screen+exact-norm; calibration
crack30 deg8 hit survives root+norm screens =1):

| cell | tested | root_surv | norm_surv | exact_norm_pass |
|---|---|---|---|---|
| m5 w5 | 24,992 | 3 | 0 | 0 |
| m6 w5 | 124,960 | 27 | 17 | 17 |
| m6 w6 | 215,488 | 24 | 6 | 6 |
| m7 w5 | 374,880 | 28 | 0 | 0 |
| m7 w6 | 1,292,928 | 86 | 0 | 0 |
| m8 w5 | 874,720 | 88 | 18 | 18 |
| m8 w6 | 4,525,248 | 339 | 0 | 0 |
| **total** | **7,433,216** | **595** | **41** | **41** |

All 41 exact-norm passers are **nonseparable** (sympy factor_list,
gcd(u,u') deg 2..4): 38 are perfect squares u=h² (delta a square,
coords 0 — norm-square is automatic, a screen artefact, not a
divisor class), and 3 are (y²+y+1)·h², i.e. odd part Φ₃ = known
orbit D3. Separable hits = **0**; no u+v+coords to bank.

## 3. Verdict

**KILLED as producer** (pre-registered kill met): deg5..8 w5..6
|c|=4-present yields no new rational divisor class, hence no
true-s=7 hedge and no log material. Absence proves nothing about
deg9..12 |4|, w≥7, |c|≥5, or swarm116 lanes A–C (still the
ranked hedge queue if filler is wanted). Critical path unchanged:
iso Route B cap 120→400 decision (Jason/main), then discharge;
span 5/5 computed / kerDimUpper=7, GRH=1, delta_paid=0, closes=0.
Do not re-staff this box; a deg9..12 |4| extension is a fresh
priced ask, not authorised here, and ranks below lanes A–C
(same |4| square-artefact dominance expected: 41/41 passers).

RESULT swarm118_t17_gap brief_span=4/5_stale span_computed=5/5 crack30_x4eq1_hits=2 isoUsed=2 kerDimUpper=7 blocker=iso_routeb_cap120to400_decision family=monic_deg5_8_w5_6_abs4_present tested=7433216 root_surv=595 norm_surv=41 exact_norm_pass=41 separable_hits=0 perfect_square=38 phi3_times_square=3 kill_box_as_producer=1 calib=1 elapsed_s=4.5 caps_frozen=1 dispatched=0 GRH=1 delta_paid=0 closes=0 EXIT:0

## Friction footer

- Slowed by: brief repeated the pre-crack30 4/5 premise already
  corrected in swarm117_t17_gap — re-verifying supersession cost
  more than the 4.5s test. Rule (repeat): briefs cite span as
  "5/5 computed, crack30, isoUsed=2, upper=7".
- Guessed: nothing in counts/results (closed-form asserted per
  cell, factorisation exact); deg9..12 |4| artefact-dominance
  expectation is judgement.
- Rule that would help: producer screens should drop nonseparable
  u (gcd(u,u')≠1, or squarefree-part test) *before* norm-QR —
  at |c|=4, 41/41 norm survivors were square artefacts, so
  norm_surv alone overstates promise in every future RESULT.
