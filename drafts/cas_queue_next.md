# CAS queue next — C13 bnfcertify expiry decision (2026-12-19)

Pre-registered at ~11:30 PST, before the running job ends, so the
11:52 decision is execution, not improvisation. This file is a
decision record, not a result. Source queue: `drafts/cas_queue_plan.md`
(Q0–Q13); certify semantics: `drafts/wall1_bnfcertify_semantics.md`.
H2 remains OPEN; nothing committed (Jason, 2026-12-19); no Magma
licence available (Jason, 2026-12-19), so no Magma escalation slot
exists anywhere below.

## 1. The expiring job (Q0)

- C13 full `bnfcertify(bnf)`, deg 25, started ~10:52 PST under
  `timeout 3600`, hard expiry **~11:52 PST**.
- Log `drafts/pari_20261219_c13_bnfcertify.log` so far contains only
  the parisize warning and `clgp=[1, [], []]` (trivial class group,
  GRH-conditional from `bnfinit`). No stage output exists inside
  `bnfcertify`, so there is no progress signal to extrapolate from:
  at expiry we will know only "full certify > 1 h at deg 25".
- The earlier "24 h gate" in planning was never the running job's
  timeout (flagged in `cas_queue_plan.md` §1). Expiry must not be
  reported as ">24 h", and must not trigger a silent extension.

## 2. Decision at 11:52, by outcome

### 2a. Returns `bnfcertify=1` before expiry (EXIT:0)

- C13 class group **and** units unconditional. Record elapsed +
  EXIT in STATUS.md same turn; pass `C13_CERTIFY_RESULT=1` to the
  C13 Selmer export (Q4) so it does not rerun certify in-script.
- Queue proceeds Q1 (C7 export calibration) as planned. No other
  change: C19 stays GRH-conditional, quotient-first (Q5b).

### 2b. Timeout expiry (EXIT:124) — the expected branch to plan for

**Decision: do not extend, do not rerun full certify, do not block
the queue on certification.** Specifically:

1. Log the expiry as data: append EXIT + elapsed to STATUS.md same
   turn, wording exactly "C13 full bnfcertify > 1 h at deg 25
   (timeout 3600, expired ~11:52 PST); C13 remains
   GRH-CONDITIONAL". Never upgrade the flag by hand.
2. **Next CAS slot is Q1, C7 Selmer export + verifier**
   (`drafts/c7_selmer_export.gp`, 1800 s cap, 15 min review), not a
   certify retry. Rationale: certification only removes a GRH label;
   it does not unblock ker, Stoll cond1, or the Coleman lead gate,
   and the export+verify+sigma path is still uncalibrated on a real
   curve. C7 is the cheapest certified case (bnfcertify 3.8 s
   measured) and every later matrix depends on this calibration.
3. Then Q2 (t4/t5 exploratory, then canonical only on threshold),
   Q4 (C13 export, GRH-labelled, 269 audit in-script). Selmer work
   proceeds labelled; the Stoll route consumes fake Selmer and is
   robust to uncertified `h_K`, so expiry costs a label, not a
   route.
4. **Quotient certify Q4b is the only certify retry**, placed after
   Q4 (matrix first), one attempt, hard cap 3600 s, 20 min review:
   `bnfcertify(bnf,1)`. Direction is verified
   (`wall1_bnfcertify_semantics.md` §3): computed group trivial +
   quotient-certify = 1 ⇒ `h_K = 1` unconditional, units
   uncertified (computed units only a subgroup — exporter ambient
   basis assertions, not the certify flag, carry that weight).
   - Q4b = 1: upgrade C13 class-group label only; units stay as
     labelled in the export provenance. Do not retroactively
     relabel an already-written export JSON; record in STATUS and
     in the next export's env (`C13_CERTIFY_RESULT` / mode flag).
   - Q4b expiry/≠1: C13 stays GRH-CONDITIONAL indefinitely on this
     machine budget. Any longer certify (full or quotient) is a
     Jason-level machine commitment (many hours, blocks the serial
     queue), to be asked with the two measured expiries in hand —
     not a default, not launched by swarm momentum.
5. C19 unchanged: export Q5 labelled, quotient-first Q5b capped
   3600 s after its matrix. C13 expiry is evidence *against*
   promising C19 full certify at deg 37; do not queue it.

### 2c. Returns ≠1 / error before expiry

- Treat as information, not as "almost certified": record verbatim
  output + EXIT in STATUS same turn. Per PARI docs, incorrect
  results may error or loop; a ≠1 return does not by itself refute
  `clgp` trivial (which remains GRH-conditional), but it kills any
  CERTIFIED wording and routes exactly as §2b (Q1 next, Q4b later).
  Do not rerun with tweaked precision/parisize without a stated
  hypothesis for what changes.

## 3. What expiry does not change

- Coleman: Sage 10.10 works via base-change to `Qp`
  (`HyperellipticCurve_padic_field`); C7 p=3 lead gate
  `v3(c0)=0` **failed at P\*** and is in subdisk refinement
  (x≡4 mod 9 survives; user note 11:30 PST: only y≡2 mod 81
  survives the next split, jump to mod 81/243). That is a Sage/
  design track, not a CAS-queue slot competing with Q1 — but the
  one-heavy-job rule still applies: no Sage integral run in
  parallel with a GP export (RAM).
- Generator search: parity + Mumford sieve + Stoll only; no Magma
  slot to fall back to, so cond1 from the σ-patched exporters is
  load-bearing. Q1 calibration failure (beta span, pairing
  convention, sigma G0) stops the queue for diagnosis before any
  C13/C19 spend, certify state notwithstanding.
- Claim discipline: GRH-conditional stays labelled in STATUS,
  export provenance, and Lean structures until a certify log
  returns 1. Toy t=3 exporter validation ≠ real-curve run.

## 4. Immediate sequence from 11:52 (expiry branch)

| Order | Slot | Cap | Gate |
|---|---|---|---|
| 1 | Record Q0 expiry in STATUS/OBLIGATIONS | — | same turn, exact wording §2b.1 |
| 2 | Q1 C7 export + verifier | 1800 s | ker 1, sigma rank 15, verifier PASS; failure stops queue |
| 3 | Q2 t4/t5 exploratory (+canonical on pass) | 1800 s each | ker 1/2 thresholds; t5 ker=1 = stop |
| 4 | Q4 C13 export (GRH-labelled) + verifier | 3600 s | ker ≤10 after 269 audit; d0∈ker; cond1 recorded either way |
| 5 | Q4b C13 quotient certify, one attempt | 3600 s | =1 upgrades class-group label only |
| 6 | Q5 C19 export, then Q5b quotient | 3600 s each | as Q4/Q4b; no full certify queued |

Pre-flight per slot unchanged (`cas_queue_plan.md` §0): `free -h`,
no parallel heavy GP/Sage/Lean, script sha256 + env in log,
`timeout` + RESULT/EXIT, verifier inside the slot.

## Friction footer

- Slowed by: the expiring job emits no stage progress, so the
  decision had to be pre-registered blind; the 24 h-vs-3600 s
  timeout drift (planning gate ≠ running `timeout`) is what made
  an explicit expiry decision necessary at all.
- Guessed: quotient certify cost at deg 25 (no measured anchor;
  "much simpler in general" is PARI's wording, not a bound), and
  that Q1 calibration is minutes-scale (beta/`nfhilbert` at
  P=30337082355658157 unmeasured).
- Rule that would help: any certify launch records timeout +
  expiry clock-time + pre-registered expiry branch in STATUS at
  launch (extends the `cas_queue_plan.md` friction rule), so the
  fallback is chosen when the machine is committed, not when it
  frees up.
