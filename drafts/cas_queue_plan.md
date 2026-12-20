# H2 serial CAS queue plan (2026-12-19)

Scope: one heavy CAS job at a time on this machine (~7.8 GiB RAM;
exporters set `parisize` 4 GB), no Lean check in parallel with a
heavy CAS job, H2 critical path only. Nothing here is a result:
every time below is either measured (cited log) or a pre-registered
timebox/expectation. A timebox expiry is data, not a failure to
hide: log it, update STATUS.md the same turn, move to the named
fallback — never silently extend, restart, or upgrade a flag
(GRH-CONDITIONAL stays GRH-CONDITIONAL until a certify returns 1).

## 0. Rules for every slot

1. Pre-flight, recorded in the log: `free -h`, no other `gp`/Sage/
   Lean heavy process, script path + sha256, exact env vars.
2. Every run: `timeout <hard> gp -q <script> > <log> 2>&1; echo
   EXIT:$?`, stage timings inside the script, terminal
   `RESULT ...` line, `quit;` in GP scripts.
3. Two clocks per slot: **review point** (main agent reads the log,
   checks stage progress/RSS; a job making stage progress may
   continue to its hard timeout) and **hard timeout** (the
   `timeout` value; on expiry the slot ends and the fallback in
   the table applies — relaunching needs a new stated reason).
4. Verifiers (Python, light) run immediately after their export,
   inside the same slot, before the next CAS job starts.
5. Certify slots are separable from Selmer slots: a Selmer export
   must not block on certify, and certify must not be rerun inside
   an exporter when an external result can be passed by env
   (`C13_CERTIFY_RESULT=1`, `SELMER_CERTIFY_RESULT`).
6. Do not swap in unaudited code mid-queue. In particular the
   user-supplied Stoll sigma snippet (2026-12-19 11:19 PST) is
   **not** the exporter sigma stage: the exporters already carry
   the `nfhilbert` pairing stage from `drafts/sigma_export_patch.md`
   (augmented-column rank gate 2t+1, G0 pairvecs, cond1). The
   snippet's valuation-only rows (no unit characters), sign row,
   and `factorpadic` precision need audit before any use; its
   `idealstar(K, p^(2e+1), 2)` suggestion is a candidate
   cross-check only, queued as slot Q2b below, never a silent
   replacement.

## 1. Measured anchors (do not extrapolate silently)

| Job | Measured | Source |
|---|---|---|
| C7 bnfinit | 66 ms | `drafts/pari_20261219_c7_bnfinit.log` |
| C7 bnfcertify (full) | 3.8 s, =1 | `drafts/pari_20261219_c7_bnfcertify.log` |
| C13 nfinit / bnfinit | 69 ms / 1.1 s, clgp trivial, GRH-cond. | `drafts/pari_20261219_c13_bnfinit.log` |
| C19 nfinit / bnfinit | 292 ms / 112.9 s, clgp trivial, GRH-cond. | `drafts/pari_20261219_c19_bnfinit.log` |
| C13 bnfcertify (full) | running since 2026-12-19 10:52 PST under `timeout 3600`; log has only `clgp=[1, [], []]` | `drafts/pari_20261219_c13_bnfcertify.log` |

Discrepancy flagged: earlier planning spoke of a 24 h gate before
falling back to quotient certify for C13, but the job actually
running has a **1 h hard timeout** (expires ~11:52 PST). The queue
below is written against the real timeout. If it expires, that is
"full certify > 1 h at deg 25", not "> 24 h", and the fallback
decision (quotient certify vs longer full run vs proceed
GRH-labelled + Stoll) must be made explicitly, with Jason if it
commits the machine for many hours.

## 2. The queue

Order rationale: finish the running certify; calibrate the whole
export+verify+sigma path on the cheapest certified case (C7) and
the cheapest general-script cases (t4/t5) before spending on
C13/C19 matrices; Branch B before Branch A; Branch A easiest
first, Selmer-gated before Coleman spend; certify attempts for
large t are background-class slots that must not starve matrix
work — they go after the matrix they would certify, unless a
quotient certify is expected cheap.

### Phase A — Branch B calibration and matrices

| # | Slot | Hard timeout | Review point | Expected | Gate / fallback on expiry or failure |
|---|---|---|---|---|---|
| Q0 | **Running:** C13 full `bnfcertify` | 3600 s (already set; ends ~11:52 PST) | at exit | unknown; >25 min so far | =1: C13 CERTIFIED, pass `C13_CERTIFY_RESULT=1` to Q4. Expiry/≠1: C13 stays GRH-CONDITIONAL; decide quotient certify (Q4b) vs longer rerun vs proceed labelled. Do not rerun full certify inside Q4. |
| Q1 | C7 Selmer export `drafts/c7_selmer_export.gp` (18×18, ker 1 target, sigma rank 15) + `c7_selmer_export_verifier.py` | 1800 s (in script header) | 15 min | bnfinit+certify rerun ~4 s measured; beta/`nfhilbert` at P=30337082355658157 unmeasured — minutes hoped | This is the pipeline calibration: any assertion failure stops the queue for diagnosis (beta span at v=2, pairing convention, sigma G0) before C13/C19 spend. Verifier must PASS. |
| Q2 | t4 then t5 exploratory exports (general script, `SELMER_THRESHOLD=99`, `SELMER_CERTIFY_MODE=2`), then canonical reruns only on ker at threshold (1 / 2) + generic verifier | 1800 s each run (per `drafts/zone3_t4_t5_export_design.md` §3) | 10 min each | seconds–minutes (deg 7/9 vs C7 deg 13 certify 3.8 s; expectation, not bound) | ker over threshold: p=2 Exact-3 dead at that t, export stands as rank bound, no canonical rerun. t5 ker=1: stop, contradicts D3 claim. Mode-2 certify stall: fall back mode 1, units uncertified, flag not hand-upgraded. |
| Q2b | (Optional, only if sigma audit asks) `idealstar` cross-check of local square-class basis at 2 on t3 or C7, vs exporter sigma pairing | 600 s | — | seconds–minutes hoped | Disagreement = stop and reconcile normalisations before trusting cond1 anywhere. Agreement is a cross-check, not a replacement export. |
| Q3 | Sage probe sequence, once install lands: `--probe`, then `--probe-coleman` at t=7 tiny precision, then C7 p=3 lead-gate run (`drafts/sage_coleman_general_script.py`) | 900 s probe; 1800 s lead gate | 10 min | unknown; API unverified | Lead gate v3(c0)=0 fail: subdisk refinement design, not silent prime switch. Sage missing/API break: record, Coleman slots park, Selmer queue continues. (Install itself is not a CAS slot but competes for RAM: do not run Q3 concurrently with a GP slot.) |
| Q4 | C13 Selmer export `drafts/c13_selmer_export.gp` (45×45, ker 3 expected, threshold ≤10, sigma rank 27, 269 audit in-script) + verifier | 3600 s (script header) | 20 min, then hourly stage check | bnfinit 1.1 s measured; `bnfisprincipal`/`nfhilbert` at 140841385373621 and sigma candidate pairings unmeasured | d0∉ker = bug, stop. ker>10 after 269 enlarged-S audit = Exact-3 dead at C13 as posed, park and diagnose. cond1 false/null does not abort export; it routes to generator search (Phase C). |
| Q4b | C13 quotient certify `bnfcertify(bnf,1)` — only if Q0 did not return 1 | 3600 s first attempt | 20 min | unknown; quotient direction verified (trivial computed + quotient-certify ⇒ h_K=1, units uncertified) | Expiry: C13 remains GRH-CONDITIONAL; longer certify is a Jason-level machine commitment, not a default. Matrix work proceeds labelled; Stoll route is fake-Selmer robust. |
| Q5 | C19 Selmer export `drafts/c19_selmer_export.gp` (52×52, ker 6 expected, threshold ≤16, sigma rank 39) + verifier | 3600 s (script header) | 20 min | bnfinit alone 112.9 s measured, paid again in-script; beta span 18 at v=2 and `bnfisprincipal` at P51 unmeasured | Same stop rules as Q4. GRH-CONDITIONAL throughout; no certify assumed. |
| Q5b | C19 certify attempt: quotient first, full only on quotient success + explicit decision | 3600 s quotient first attempt | 20 min | unknown, deg 37; full certify plausibly far beyond C13's | Expiry: stays GRH-CONDITIONAL, no silent extension. Do not let Q5b precede Q5/Q6 matrix work. |

### Phase B — small-t and Branch A matrices (easiest first)

Per-t protocol (from the per-t pipeline drafts): exploratory
export with `SELMER_THRESHOLD=99` first so a zero-slack failure
still exports the matrix; canonical strict rerun only on pass;
quotient certify before full; sigma stage must be in the exporter
before it runs (it now is, general script included); ker > t−3
after S audit ⇒ park t, record obstruction, move on.

| # | Slot | Hard timeout | Review point | Notes / gate |
|---|---|---|---|---|
| Q6 | t3 field cert + Selmer matrix (genus 2, expected dim 1) | 1800 s | 10 min | Seconds expected. Also the Coleman p=13 calibration case; sieve/Coleman seal is a separate Sage slot after Q3 scaling is known. |
| Q7 | t8 pilot export (28×28, threshold ker ≤5) + verifier | 3600 s | 20 min | Branch A pilot: ker outcome shifts priors for all Branch A. ker=6 marginal (unit bound sharp) ⇒ Stoll/4-descent discussion, not rerun. |
| Q8 | t10 (39×39, thr 7), then t11 (26×26, thr 8), then t14 (47×47, thr 11; gate-0 subfield check first) | 3600 s each | 20 min each | t14: `nfsubfields`/`polgalois` quotient check before deg-27 spend. Certify per t: quotient attempt 3600 s max, after its matrix, only if clgp trivial. |
| Q9 | t17 cofactor primality, then t16, t20 (C70 factorisation gate) | 1800 s primality/factor attempts; 3600 s exports | 20 min | t17 jumps queue only if cofactor prime (smallest S). t20 export blocked until C70 split or S redesigned. bnfinit at these degrees may itself eat the slot: checkpoint bnf to file where the pipeline draft specifies; expiry ⇒ GRH-labelled fake-dim export + Stoll, no silent upgrade. |
| Q10 | 3∣t by size: t6 (thr 3, zero slack), t9, t12, t15, t18, t21 | 3600 s each export; quotient certify 3600 s max each, after matrix | 20 min each | Selmer-gated before any Coleman p=5 spend. t18/t21: certify is not a plan at deg 35/41 — do not queue full certify; quotient attempt only with explicit timebox, else labelled + Stoll. |

### Phase C — generator search / Coleman production (gated, not default)

These slots exist only if earlier gates demand them; each needs
its own pre-registered budget before it starts.

| # | Slot | Timebox | Gate |
|---|---|---|---|
| Q11 | C13 Mumford generator search (compiled sieve stages per `drafts/c13_generator_search_design.md`) | Per-stage caps as designed (each ≤ ~3e8-candidate box); benchmark gate first; 1 thread/nice if anything else owns the machine — otherwise it is the CAS slot | Only if Stoll cond1/cond2 fails or Coleman needs finite-index H. Parity: 1 extra class forces rank 3 (labelled), 2nd still needed for finite index. Exhaustion = evidence only, escalate CT/Magma/Stoll. |
| Q12 | C19 generator search | As Q11, ~3× per-candidate cost; do not start until C13 cost/height measured | 4 extra classes force rank 6 by parity but 5th still required. GRH-conditional throughout until Q5b lands. |
| Q13 | Coleman production runs per curve (Sage BBK): Branch B p=3 (t13, t19 after C7), Branch A p=3 (3∤t) / p=5 (3∣t), t3 p=13 | 3600 s per curve first attempt, genus-scaling review after t8 | Only for curves whose Selmer ker ≤ t−3 (or Stoll saturation conclusion in hand) and with annihilator rows legitimately obtained (finite-index H, or D0-only under Stoll). Lead-gate failure ⇒ subdisk refinement queue, capped, before any prime switch. |

## 3. What is deliberately not queued

- Full `bnfcertify` for t ≥ 16 / C19 as a default: no measured
  basis, plausibly machine-days. Quotient attempts are capped
  above; anything longer is a Jason decision with the measured
  expiry data in hand.
- Cassels–Tate pairing computation: naive form is identically
  zero by reciprocity; real form needs covering data not in the
  exports. Parity + search + Stoll first (see
  `drafts/cassels_tate_target.md`).
- Any rerun of a slot that expired, without a changed parameter
  (timeout, S set, candidate range, certify mode) stated in the
  log header.

## 4. Slot bookkeeping

After each slot, same turn: append result + elapsed + EXIT to
STATUS.md, update the relevant OBLIGATIONS rows, record friction
in agents.md if the slot hit a new trap. A slot is done only when
its log ends with `RESULT`/`EXIT` and its verifier (where one
exists) has run. Queue order changes need a stated gate reason,
not convenience.

## Friction footer

- Slowed by: timebox information scattered across script headers,
  pipeline drafts, and STATUS, with one live discrepancy (C13
  certify 24 h planning gate vs the actual `timeout 3600` on the
  running job) that only surfaced by inspecting the process.
  Several per-t drafts say "timeout, tee log, RESULT line" without
  a number, so hard timeouts for Q6–Q10 had to be assigned here
  rather than read off.
- Guessed: review points and the 600–3600 s caps for unmeasured
  stages (beta spans, `nfhilbert` at large primes, sigma candidate
  pairings, Sage Coleman scaling); expected durations beyond the
  measured anchors in §1 are hopes, labelled as such.
- Rule that would help: every CAS script header states hard
  timeout + review point + fallback on expiry in its first lines
  (the C7/C13/C19 exporters already state the timeout; add the
  other two), and any long certify launch records its timeout and
  expiry clock-time in STATUS at launch, so planning gates and
  the actual `timeout` cannot drift apart unnoticed.
