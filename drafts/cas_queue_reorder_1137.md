# CAS queue reorder — t=20/21 sweep bypass + certify expiry (2026-12-19 ~11:37 PST)

Supersedes the *ordering* in `drafts/cas_queue_plan.md` Q9/Q10/Q13
where they conflict; slot rules, timeouts, and gates there and the
11:52 decision in `drafts/cas_queue_next.md` are unchanged. This is
a plan, not a result. H2 remains OPEN; nothing committed; no Magma.

## 1. What changed

Branch A spectral audit (`drafts/spectral_branchA_p3_audit.md` §5,7):
landing the cheap Branch A constant `202/100` gives height bounds
`t=20: y ≤ 1.8×10⁶`, `t=21: y ≤ 1.3×10⁴` (audit's rounded safe
forms; `L ≤ 14.37 / 9.42`). At those heights a direct sweep over
`y ≡ 0 (mod 12)` replaces Selmer/Coleman for both curves:

- **t=20:** ≤150,000 candidates at the safe bound. Residue sieve
  (verified by enumeration): `(2x+1)² = 4R₄₀(y)−3` mod 5 survives
  only `y≡0`, mod 11 only `y≡0,1`, so with `y≡0 (mod 12)` just
  2 classes mod 660, ~5,151 values at `y≤1.7×10⁶` (~5,455 at
  1.8×10⁶). No C70 factorisation, no deg-39 field, no bnfinit.
- **t=21:** 1,083 candidates at `y≤13,000`, `y≡0 (mod 12)`. No
  deg-41 bnfinit/Selmer, no genus-20 Coleman.

A first exact sweep already exists (`drafts/t20_t21_sweep.py`,
`drafts/sweep_20261219_t20_t21.log`): `isqrt` check, no hits,
t=20 to 1,700,000 (141,666 candidates, unsieved), t=21 to 13,000.
**Caveat:** 1,700,000 is *below* the audit-derived bound
(`exp(2.02/F(20)) ≈ 1.712×10⁶` from the audit's rounded `F`), so
that log does not yet cover the full range. Rerun to the safe
1,800,000 (or to whatever exact integer bound the checked Lean
corollary states, if larger) before citing it. t=21's 13,000 has
margin over `exp(9.42) ≈ 12,300` and is fine as logged.

## 2. Bypass gates — ECM is parked, not deleted

The sweep bypasses CAS only when all three land; until then the
old t=20/t=21 slots are **parked** (not run, not deleted):

- **G1 (Lean, main agent, serialized):** Branch A constant
  `202/100` + corollaries checked EXIT:0, stating exact integer
  bounds for t=20/21 on the slice (`y>2000`, `y%12=0`). The
  `y≤2000` range stays with the assembly/`closed_small` track —
  the sweep including small y is harmless overlap, not coverage
  of that obligation.
- **G2 (light, not a CAS slot):** sweep rerun to the G1 bound
  (safe: 1,800,000 / 13,000), script sha256 + RESULT/EXIT in log,
  independent second implementation or residue-sieve cross-check
  (mod 5/11 classes above) agreeing on zero hits.
- **G3 (Lean certificate design):** a finite-check certificate
  Lean can actually verify within budget — naive `decide` over
  ~10⁵ values of `y⁴⁰`-scale integers is not it. Expected shape:
  modular covering (residue classes mod 660 and further small
  moduli killing all but finitely many explicit y, each killed
  mod some prime), decide-cost measured before committing.
  **If G3 proves infeasible, the parked ECM/Selmer slots revive**
  and this reorder's t=20/21 savings are void — that decision is
  recorded, not assumed away.

Only after G1–G3: delete t=20 ECM (`drafts/t20_ecm_script.py`),
t=20/t=21 Selmer exports, t=21 quotient-certify attempt, and
t=20/t=21 Coleman production from the queue permanently.

## 3. Reordered queue

Certify expiry first, unchanged from `cas_queue_next.md`: Q0 ends
~11:52 PST; on expiry record ">1h at deg 25, GRH-CONDITIONAL",
**next slot Q1 C7 export**, quotient Q4b after Q4, no extension,
no full-certify rerun. The sweep work (G2) is light Python and
must not run concurrently with a heavy GP/Sage/Lean job (RAM rule
unchanged); G1 joins the serialized Lean queue, ahead of
lower-leverage checks, since it now gates two curve closures.

| Order | Slot | Change vs plan |
|---|---|---|
| 1 | Q0 outcome recording (11:52) | unchanged |
| 2 | Q1 C7 Selmer export + verifier (1800 s) | unchanged; calibration still gates everything |
| 3 | Q2 t4/t5 exploratory→canonical; Q2b idealstar if asked | unchanged |
| 4 | Q4 C13 export (GRH-labelled if Q0 expired), Q4b quotient certify | unchanged |
| 5 | Q5 C19 export, Q5b quotient | unchanged |
| 6 | Q6 t3, Q7 t8 pilot | unchanged |
| 7 | Q8 t10 → t11 → t14 | unchanged |
| 8 | **t18 promoted** (was in Q10 3∣t tail): exploratory export first among 3∣t | t=18 is now the worst Branch A curve (F(18)<0, no height bound, deg 35, wild-3); its ker outcome is the Branch A prior-setter t=20/21 no longer provide. Certify still not a plan; labelled + Stoll. |
| 9 | t17 (cofactor primality gate), t16 | unchanged order, **t20 removed from Q9** (parked per §2) |
| 10 | 3∣t remainder: t6, t9, t12, t15 | **t21 removed from Q10** (parked per §2) |
| 11 | Q11/Q12 generator search, Q13 Coleman production | unchanged gates; t=20/t=21 Coleman rows parked with the rest |

Freed capacity (t=20 ECM 1800 s + export 3600 s, t=21 export +
quotient attempts, genus-19/20 Coleman) is **not** pre-spent: it
absorbs Q4b/Q5b expiries and the t18 slot first. Do not backfill
with full certify attempts at deg ≥35 — C13 expiry is evidence
against, per `cas_queue_next.md` §2b.5.

## 4. What does not change

- One heavy CAS job at a time; pre-flight, sha256, timeout +
  RESULT/EXIT, verifier in-slot (`cas_queue_plan.md` §0).
- GRH labels never hand-upgraded; Stoll route remains the
  certify-independent path for C13/C19 and marginal Branch A.
- Exact-constants spectral work (`C≈1.79`) stays unqueued: the
  sweep makes t=20 `y≤3.3×10⁵`/t=21 `y≤4.2×10³` unnecessary
  unless G3 decide-cost turns out to scale badly enough that a
  ~5× smaller candidate set is worth the adapter surgery — revisit
  only with G3 cost measured.
- STATUS/OBLIGATIONS updated same turn as each gate/slot outcome;
  until G1 checks, write "height-bound sweep route", never
  "t=20/21 closed".

## Friction footer

- Slowed by: three different t=20 bounds in circulation (user
  1.7×10⁶, audit safe 1.8×10⁶, derived ≈1.712×10⁶) and a sweep log
  already run to the smallest of them — coverage had to be
  re-derived before the bypass could be queued honestly.
- Guessed: G3 modular-covering certificate cost (unmeasured;
  decide budget is the real risk to the bypass, not the sweep),
  and that G1's exact integer bound will land ≤1.8×10⁶.
- Rule that would help: height-bound corollaries state the exact
  integer bound in the audit/STATUS line itself, and any sweep
  brief quotes that bound verbatim as its range — a sweep to a
  rounded-down bound is a silent coverage hole.
