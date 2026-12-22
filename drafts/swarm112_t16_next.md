# t16 next cheapest step (swarm112, EXECUTE light)

Date: 2026-12-21. Scope: this file only. No git/Lean/GHA/CAS
run by author. H2 OPEN; nothing solved/uploadable from t16
alone. One reduction at a time: R1.H2.R1.H1 (Branch A) first.

## State, quotable whole (labels ride every number)

t16 Branch A (y≡0 mod 12, genus 15, deg-31 field
g=x^31+4·Σ_{i<31}x^i): GRH-conditional
(certifyMode=0/certifyResult=0), v3 rank53, kerDim=3,
threshold13, kerDimUpper=5, honest slack B=8 vs kerDimUpper,
cond1=1, sigma_rank=33/33, isoUsed=2 ALGEBRAIC-B2a,
clgp trivial computed. Bare kerDim=3 is NOT exact s while
isoUsed>0; quote kerDimUpper=5. cond2: none, iso-gated
(no halving before discharge). δ_unit^hi=0; δ_class
unbounded (σ needs δ_class=0, rank needs ≤8).
Sources: `drafts/t16_v4_dispatch.py` header,
`drafts/next_t16_t18_cond2.md`, `drafts/impl_iso_t16_v4.md`.

v4 artefact ready, not yet accepted: exact-component
ideallog cert (factorpadic prec40, per-component even
valuation + ideallog even mod pr^(2e+1)), p=2 only on
Hensel failure, exactTests budget ≤120; toy PASS +
verifier exact-branch self-test PASS (STATUS fold).
getwalltime timing fix applied in
`drafts/t16_selmer_fast_v4.gp` (gettime resets per call;
swarm111 t17 diag §3), exporter pin updated in dispatcher
to sha256 12b96c51…7979. Exactness stays
exporter-asserted; verifier recomputes shape +
norm-square necessary condition only. Bare kind=gp run
50854548692 could yield RESULT+JSON but NOT the verifier
half: score partial, never full acceptance. No v4
RESULT+JSON+verifier bundle has landed; that is the gap.

## Next cheapest step: one bundle slot (main dispatches)

Dispatch the pre-built dispatcher as a single kind=python
heavy slot (installs apt pari-gp, so gp exporter + python3
verifier + mutation run same-slot; workflow artefacts
drafts/*.json):

    python3 drafts/t16_v4_dispatch.py --print   # pin check first
    gh workflow run heavy-slot.yml \
      --ref Goormaghtigh.goormaghtigh_conjecture.R1.H2 \
      -f kind=python -f target=drafts/t16_v4_dispatch.py \
      -f args="--run-slot" \
      -f inner_timeout_seconds=1200 -f timeout_minutes=60

Prerequisite (main-held): exporter/verifier/v3-JSON pins in
dispatcher match committed bytes on the ref; pin drift =
STOP and reprice, do not dispatch. Parallel per-target OK;
same-target slots serialize.

Why cheapest: zero new code, one slot buys the whole
acceptance bundle (toy RESULT + exporter RESULT + export
JSON sha256 + verifier PASS on new JSON + mutation
rejected). Alternatives priced and rejected:
- Bare gp exporter rerun: cheaper wall-clock, buys only a
  partial (no verifier half) — already the 50854548692
  lesson; repeat spend, no acceptance.
- cond2 halving now: gated. isoUsed=2 means kerDim not
  exact s; halving tree priced off a non-exact s is
  unsound spend. Discharge first, always.
- Route C (accept ALGEBRAIC-B2a in writing): zero compute
  but an explicit Jason/main decision, and
  isoUsed=2/kerDimUpper=5 then ride every claim forever.
  Not authorisable here; only if Jason prices label-cost
  below one slot.
- New exporter/cert design: v4 already built + toy-passed;
  redesign before its first bundle RESULT is waste.

## Ceilings (frozen; expiry is a finding, never raised in-slot)

- toy cap120 s; exporter cap900 s; verifier+mutation
  allowance 300 s; inner_timeout_seconds=1200;
  timeout_minutes=60 (install headroom only).
- exactTests ≤120; factorpadic prec40 fixed; p=2 only.
- Runner apt GP version ≠ Sage-env 2.17.4; version printed
  in-slot, recorded with RESULT.
- No cap/N/prec extension, no widened tolerance, fresh
  dated log artefact, never overwrite v3 baseline/JSON.
- Missing RESULT anywhere = failure even if EXIT:0
  (GP exits 0 on syntax error/missing file).

## Kill / reject criteria (pre-registered, impl §7)

Reject the run (no claim, stop-and-report) if any of:
toy fails; RESULT missing at any stage; cond1/sigma_rank/
clgp drift vs v3 (cond1=1, sigma 33/33, clgp=[1,[],[]]);
kerDim>5; exactTests>120; verifier FAIL; mutation
accepted; any pin drift vs dispatcher.

Outcome tiers if bundle valid:
- full: exactCertAccepted≥2, isoUsed=0, kerDim≤5 exact,
  verifier PASS, no ALGEBRAIC-B2a warning → bare kerDim
  quotable as exact s (GRH label still applies); cond2
  halving unlocks as a separate slot (below).
- partial: isoUsed=1, kerDimUpper=kerDim+1 → stop, quote
  upper bound, gate stays closed, no halving; reprice
  before any second slot (no auto-rerun).
- none: exactCertAccepted=0, isoUsed=2 → candidates
  genuinely non-squares; keep kerDimUpper quoting. A
  result, not a failure; next move is Route C decision or
  new cert design, priced fresh — not a cap raise.

## What full PASS unlocks (not bought by this slot)

cond2 halving, own-Lmax pricing only (stale N=7670 banned;
t15 falsified cross-curve anchoring): toy/calib cap600 →
subset diag (export DISCARD, claims nothing) →
prod Np=ceil10(72+Lmax_own+15), cap decision Jason's with
Lmax in hand. Acceptance: `RESULT cond2=1
tag=q_computed stable=1 calib=1` + EXIT:0 + Q-verifier
ok=1 same slot; Lmax_prod≤Lmax_diag+15; N→N+10 stability.
EXIT:4 = precision exhaustion, never cond2 failure;
diag EXIT:4/124 = censored bound, stop-and-report.
Even then owed: δ_class≤8/=0 for σ, Coleman true-Ann
(α₀-unit/c_e Newton gate, never j0; promotions=0), Lean
bridge wiring, LTS B1/B2/C1/C2. cond2 PASS closes no
curve/leaf/revision; nothing uploads until a leaf is
proved EXIT:0, standard axioms, LTS lint clean.

## RESULT

RESULT swarm112_t16_next cheapest=one_kind_python_bundle_slot
target=drafts/t16_v4_dispatch.py caps=toy120+exporter900+verifier300
inner=1200 timeout_min=60 exactTests<=120 state=kerDim3_upper5_isoUsed2_GRH
cond2=iso_gated kill=preregistered_above run_by_author=0

## Friction footer

- Slowed by: STATUS fold (~09:xx) is the newest t16 v4
  state in-tree and already stale vs dispatcher header;
  had to reconcile three sheets to confirm no bundle
  RESULT landed. Rule: one live queue line per lane with
  last RESULT id; fold artefact EXIT+RESULT same turn.
- Guessed: nothing; caps/formulas/pins inherited verbatim
  from dispatcher + next_t16_t18_cond2, no new pricing.
- Rule: next t16 artefact is the bundle slot log, not
  another sheet; venue+gate+cap named in dispatch brief.
