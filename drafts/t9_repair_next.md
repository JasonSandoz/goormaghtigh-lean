# t9 repair next — cond1=0 routes priced, launch order (H2 swarm69 2/10)

Date: 2026-12-20. Scope: this file only. No Lean, no git, no CAS
run by author; nothing committed/pushed/submitted. This sheet
**prices and orders** the already-designed repair routes; it adds
no new mathematics, boxes, or queue layers (`t9_gamma_v2.md` §7
anti-churn rule). Governing sheets: `t9_cond1_adjudication.md`
(defect genuine), `t9_enlarged_gamma_plan.md` (targets/ceilings),
`t9_d1_search_exec.md` (stages A–E, first slot),
`t9_gamma_v2.md` (queue contract/claim ceilings),
`t9_paircheck_queue.md` + `t9_paircheck_sheet.md` (Gate 1),
`t9_cond1_repair_design.md` (swarm56 consolidation).

## 0. Gate state, checked on disk 2026-12-20 ~08:58 PST

- `drafts/make_t9_paircheck.py`, `drafts/t9_paircheck.gp`,
  `drafts/pari_20261220_t9_paircheck.log`,
  `drafts/pari_t9_paircheck.log`, `drafts/t9_gen_search.py`:
  **all still absent.** No gate artefact has landed since
  swarm56; "priced/spec'd" ≠ "ready".
- `MemAvailable` at writing: **262,012 kB (~0.25 GiB)** — the
  paircheck launch gate (≥2 GiB, parisize 1GB, logged in START
  header) is **not met**; recheck at launch minute, never shrink
  parisize silently. Memory, not design, is the current blocker.
- Defect, quotable only whole: **t9 v3 cond1=0 at s=4=kerDim,
  kerDim 4 / threshold 6 / slack 2, kerDimUpper=4,
  kerSigmaDim=1, isoUsed=0, GRH-conditional (certifyMode=0,
  certify EXIT:124 on record, clgp order 2), verifier PASS
  (0 errors / 2 warnings)** (`t9_selmer_fast_v3.json` sha256
  `7158fdee…21944`). ker σ = ⟨v⟩, v=(1,0,1,1),
  d0Coords=(1,0,0,1), σ(d0)≠0 (weight 4, 1s at j=12,13,17,19).
  The 2026-12-19 cond1=1 was void (σ on ⟨d0⟩ only, s=1).
  Halving/cond2 and Γ=⟨D0⟩ Stoll stay blocked off this export.
- Repair targets, exact, do not travel across exports: D1
  repairs cond1 under Γ=⟨D0,D1⟩ **iff** coords(D1) ∈
  {T1=v=(1,0,1,1) (α1=a0·a2·a4·a5·a6·a8),
   T2=v+d0=(0,0,1,0) (α2=−a4)} — pure units, no S-prime
  generator. The other 12 Selmer classes outside span{d0} do
  not repair cond1.

## 1. Routes priced

Prices are caps/ceilings from the governing sheets, not rate
claims; throughput is unmeasured until the benchmark gate runs.
One heavy CAS at a time machine-wide; Lean serialized main-only;
no cap extension without a new priced sheet / Jason decision.

| # | Route | Price (cap) | Entry gate | Buys / ceiling |
|---|---|---|---|---|
| 0 | **Paircheck** (raw `nfhilbert`, 38 calls, α_v + α_d0 vs γ₁..γ₁₉) | **300s** light GP, MemAvailable ≥2 GiB, held-to-EXIT + verifier same run | none — this is Gate 1, cheapest blocking slot | PASS ⇒ pairing values raw-Hilbert-certified, cond1=0 genuine modulo GRH + B2a; licenses Gate 2 only. Any sign failure ⇒ v3 Σ withdrawn, route 6. Never upgrades GRH, never unblocks halving |
| 1a | **Driver build + pin** (`t9_gen_search.py`, Python prep + generated C; calibration u=y⇒(1,0,0,1), u=y²⇒0, planted-u0 self-test; ≥64 aux conditions) | light prep, main foreground; sha256 pinned before any stage | route 0 PASS on disk | Queueable search; shape-drift refusal is correct behaviour |
| 1b | **First search slot** A-int+B1–B3+E1 | **8,175,095 tests** (2,000,001 + 6,161,972 + 13,122), wall cap **3600s**, benchmark gate: B3 only if measured rate ≥4804/s predicts B3 ≤1200s | 1a pinned | T1/T2 hit ⇒ cond1 repairs under enlarged Γ (GRH-conditional; downstream §2 owed). Exhaustion = evidence only, never `NONE-EXIST`/r=2 |
| 1c | **Later stages** C1a → C1b → C2 → D → E2, each own slot, measured-rate pricing | C1a 19,487,160; C1b 194,871,710; C2 chunks ≤85,766,100; D rows pre-gcd ≤3×10⁸ per (m,H); E2 768,128; **C/D combined ≤2h then escalation review** | 1b exhausted, nothing found | Same hit/exhaustion semantics. A-rat (~10¹² pairs naive) is **not designed** — own sieve+benchmark sheet before queueing; "stage A done" after A-int is a false claim |
| 2 | **Off-target class → finite-index Coleman** (fallback exit) | search spend shared with route 1 (same sieve, wider accept set — record decision at queue time); Coleman annihilator dim 6 | any independent D′≠D0 hit, labelled OFF-TARGET | If r=2 certified (parity + s=4, labels travelling): Γ′=⟨D0,D′⟩ finite index, classical Chabauty closes t9, no Stoll. If r=4 the rows are false data. Two independent off-target ⇒ r=4 territory, T1/T2 existence guaranteed (height unknown), widen to full-generator Coleman |
| 3 | **CT / image determination** (Fisher formula; im(δ) or s−r ∈ {2,0}) | timeboxed research task, unpriced in CAS seconds; no PARI implementation in repo; Magma = Jason licence decision (no licence on record) | none, but competes for agent slots | Only route converting exhaustion into a decision: r=4 ⇒ D1 exists at unknown height; r=2 missing v ⇒ no D1 at any height, route 1 dead. Price before staffing; do not let it silently displace route 0 |
| 4 | **Coleman true-Ann without Stoll repair** | unpriced; needs same finite-index/rank input as route 2 in practice | rank/finite-index certificate | Not a shortcut around the missing generator; standing alternative only |
| 5 | **Park t9 / GRH removal first** (δ≤slack=2; δ_unit^hi=0 landed, δ_class≤2 open, GS shave 6 GS-dead, certify/immunity only) | certify caps already on record (EXIT:124); longer runs are a Jason decision | none | Independent of cond1; may change s, voiding §0 targets (re-derive first). Parking blocks no other Branch A curve. 4-descent/Sha[2] parked (no Magma) |
| 6 | **σ rerun via legacy `sigStage`** (only if route 0 fails) | one exporter-scale GP slot, reprice at trigger | paircheck sign failure | v3 Σ withdrawn; all search sheets void until rerun lands; no t9 σ claim either way meanwhile |

Existence ceiling over routes 1–2: parity gives r∈{2,4} under
standing labels (GRH + Cl_S[2]=0 + B2b). r=4 ⇒ D1 exists,
height unknown; r=2 may miss v ⇒ no D1 at any height. No
success probability is asserted for any route; t9 being the
sole cond1=0 / sole nontrivial-clgp curve is one positive and
must not be used to predict search success.

## 2. Downstream price if D1 lands (not built before a hit)

Even a T1/T2 exact-verified hit owes, in order
(`t9_gamma_v2.md` §2.4, plan §7): (i) halving driver/verifier
generalisation to Γ=⟨D0,D1⟩ (pinned D1 record, path+sha echoed,
no hand-edited cond1; 4-coset recursion {0,D0,D1,D0+D1};
toy/calib re-run — ⟨D0⟩ toy PASS does not transfer);
(ii) cond2 diag+prod at repriced N (⟨D0⟩ price N=1800/T=44 is a
starting point, 4 cosets roughly double tree work; prod formula
ceil10(44+Lmax+15) stands; π₂(Γ)={0,sigmaD0} unchanged since
σ(v)=0); (iii) Coleman p=5 rows annihilating log D0 **and**
log D1 (annihilator dim g−2=6, six disks, Sage genus-8 cost
measured not promised); (iv) Lean instantiation naming
Γ=⟨D0,D1⟩ in the cond1 field; (v) GRH/theory labels as for
every curve. Hit interface pinned in `t9_gamma_v2.md` §5.

## 3. Launch order (exact next step)

1. **Route 0 paircheck** the first minute MemAvailable ≥2 GiB
   and no heavy CAS/Lean is live: preflight pins
   (`7158fdee…21944`, exporter `791a3df1…9f6df`), outputs
   absent, exact-path gp wrapper, generation in-slot
   (`make_t9_paircheck.py` F2 gate asserted in-generator),
   cap 300s, stdin closed, log
   `drafts/pari_20261220_t9_paircheck.log` (re-date if later),
   verifier held in same run. Acceptance conjunctive: EXIT:0
   **and** `RESULT t9_cond1_paircheck v_all_plus=1
   d0_pattern_ok=1 calls=38` with vsigns all +1, dsigns −1
   exactly at 12,13,17,19. EXIT:124 ⇒ record + diagnose +
   reprice, never silently extend.
2. Only with that RESULT on disk: route 1a driver build+pin,
   then 1b first slot verbatim (`t9_gamma_v2.md` §3.3; scanned
   counts exact or slot failed).
3. Routes 3/5 may run as agent research in parallel slots but
   never displace route 0's CAS minute; route 2 accept-set
   decision recorded before 1b launch.

Do-not list: no search/driver spend before paircheck PASS; no
halving/cond2/Coleman queueing off the current export; no
off-target quoted as cond1 repair; no exhaustion quoted as
nonexistence/r=2; no target vectors across a re-export;
nothing committed/pushed/submitted without Jason approval.

## Friction footer

- Trouble: sixth t9 sheet over zero gate artefacts; the
  critical path is a 300s light GP job blocked at writing only
  by memory (0.25 GiB available vs 2 GiB gate) while priced
  design depth keeps reading as readiness. This sheet exists
  because swarm69 briefed it; its honest content is "run the
  paircheck when memory allows, then the already-written
  queue". Measure unchanged from `t9_gamma_v2.md` §7: next t9
  artefact must be the paircheck log with its RESULT line (or
  a withdrawal record) or a driver sha — a seventh design
  sheet before either is the process defect, and this file
  should be pruned into the exec sheet when Gate 1 lands.
- Guessed: nothing numeric new — targets, boxes, caps, sign
  positions, ceilings carried from adjudication/plan/exec/
  gamma_v2/paircheck/repair-design sheets; artefact absence
  and MemAvailable checked on disk at writing. Routes 3/4
  remain unpriced in CAS seconds (research/finite-index
  inputs), labelled as such rather than given invented caps.
- Rule that would help: t9 briefs should name the gate
  artefact they produce (log RESULT / driver sha) or be
  refused in favour of checking the memory gate; repair
  sheets must open with dated gate-artefact existence, as
  this one does.
