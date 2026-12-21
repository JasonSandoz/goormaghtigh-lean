# Batch P rerank — 2026-12-21 11:11 PST

Light/paper only. No git/Lean/heavy/GHA/download run. `delta_paid=0`,
closes=0, GRH/certify labels unchanged. Folded from `RESULT` lines in
`drafts/batchP_P*.md` present at rerank time: **20/21 landed**
(P00–P16, P18–P20); **P17 (cyclotomic factorwise lock) not landed** —
no file, no RESULT; treated as pending, not as PASS/KILL.
Note: the `=1/=0` field is not the verdict (P02 `=1` BLOCKED,
P18 `=1` KILL); verdict column below governs.

## Verdict table

| Row | Topic | Verdict | Consequence |
|---|---|---|---|
| P00 | Comparator statement-audit template | **PASS** | Gate for every import row; fetch slot must run it per artefact |
| P01 | Import ERH (t17/t18/t25/t01-B) | **BLOCKED fetch-needed** | Highest ceiling (pays t17/t18/C19, R6 evaporates if in-repo); no kill clause triggered |
| P02 | Odlyzko explicit formula (t01-A/F) | **BLOCKED fetch-needed** | Neither PASS nor KILL; lean-pool statement files owed |
| P03 | Pham degree-12 genus-0 cover R | **KILL** | H1 kills regardless of companion-repo fetch; do not staff |
| P04 | Vendor CFT Axiom vs NYLL | **BLOCKED fetch-needed** | Both statement sheets stop at fetch gate |
| P05 | Mine ERH closure M2–M4 | **BLOCKED fetch-needed** | Same closure family as P01/P04 — dedup fetch |
| P06 | Prove2Me completed-zeta | **BLOCKED fetch-needed** | No kill clause triggered; bespoke M2 stays killed while alive |
| P07 | TauCeti dual (analytic + Selmer) | **BLOCKED fetch-needed** (both halves) | Blocks P14 M14.1 external half |
| P08 | Explicit abc/Vojta/Bombieri–Lang | **KILL** | Do not staff; fetch only to revive |
| P09 | t02 Hilbert reciprocity descent | **KILL** | Descent-locality route dead; Q T1/T2 deprioritised with it |
| P10 | Quasi-RH θ=31/32 | **BLOCKED fetch-needed** | Q pricing gated on statement PASS — do not price yet |
| P11 | Cassels–Tate / Morgan–Smith | **KILL** | Classical CT for t17–19 stays unstaffed |
| P12 | Bilu–Hanrot/Tzanakis + Eisenstein Baker | **BLOCKED** (direct=KILL, import=BLOCKED fetch, variant=Q-spec) | Only Eisenstein two-log variant survives, to Q |
| P13 | Unit saturation / residue interval | **PASS** (A=PASS_to_R, B=KILL_proof+BLOCKED_fetch, D=PASS_paper, C=not_staffed) | A cheap insurance to R; saturation-as-delta permanently dead |
| P14 | Stoll generalisation (in-repo) | **PASS** (inrepo=PASS, M14.2 not paper-killed, M14.1_external=BLOCKED_P07) | Q genus-2 toy + R M14.4 unblocked; M14.1 waits on P07 |
| P15 | Analytic class number t24 | **PASS** | Q numeric κ kill + R statement gate (E) unblocked |
| P16 | Genus/Rédei inversion | **KILL** | Q disc-ECM/Rédei matrix dropped; ceiling was weaker R6 anyway |
| P17 | Cyclotomic factorwise lock | **PENDING — not landed** | Q M16.1 product-class gated on it; chase/re-staff |
| P18 | Wild cards t25 M7/M9, t17 M17.7 | **KILL** | Do not staff beyond grep (already done) |
| P19 | Threshold freeze t05/t06/t11/t19/t20 | **PASS** | Q/R executable without re-derivation; middle bands = report-and-re-rank |
| P20 | Coleman/Strassmann gates | **KILL t21-A + PASS corrected spec** | t21 "order exactly e" unsound (j0/e conflation); corrected Strassmann spec to R |

Counts: PASS 5 (P00,P13,P14,P15,P19) + 1 partial (P20 corrected spec);
KILL 6 full (P03,P08,P09,P11,P16,P18) + 3 sub-kills (P12-direct,
P13-B-proof, P20-t21A); BLOCKED fetch-needed 8 (P01,P02,P04,P05,P06,
P07,P10,P12-import); pending 1 (P17). **No delta paid, no leaf closed:**
every ceiling that could move t17/t18/C19 (P01/P10, P03 now dead) is
either killed or behind the fetch gate.

## Re-ranked next queue

### 1. Fetch slot (parent-authorised, single deduped batch — top priority)
All 8 BLOCKED rows are one gate, not eight: no artefact was fetched
in Batch P by design. One authorised fetch + P00 sheet per artefact,
in leverage order:
1. **P01+P05+P04 ERH/CFT closure family** (one fetch, three sheets) —
   only route that pays t17/t18/C19 in-repo and evaporates R6.
2. **P07 TauCeti** — unblocks P14 M14.1 (Selmer bridge B1/B2/B3) and
   t01 analytic transplant.
3. **P02 Odlyzko** — pays t10–t16 unconditional if analytic Prop discharges.
4. **P06 Prove2Me**, **P10 quasi-RH statement**, **P12 Baker import** —
   statement/licence/pin only; Q pricing (P10) and any build wait for PASS.
Kill clauses are pre-registered in each P file; a fetch PASS promotes
to Q/R per that file, a kill is final without re-litigation.

### 2. Batch Q (light scripts, fetch-independent survivors only)
1. **P15 t24 numeric κ kill** (A/B/C thresholds pre-registered; first
   print must re-derive h_computed/κ inputs from logs, per P15 friction).
2. **P19-frozen probes**: t05 M5.4 ceiling → M5.1/M5.5/M5.3; t06 surv(p)
   p≤10^5; t20 H20.3 ledger + H20.1; t19 kernel SDP; t11 T1/T3 —
   frozen thresholds, middle band = report-and-re-rank, caps frozen.
3. **P14 genus-2 Mumford toy** (M14.2 kill test Audit 3).
4. **P12 Eisenstein variant**: subfield-structure + degree-growth
   execution (pre-registered Q kills).
5. **P13 ladder ell≤101** — falsification only, lowest Q priority
   (B-as-proof already killed; detector value only).
Dropped from Q by P verdicts: t13 Rédei/ECM (P16 KILL), t02 T1/T2
(P09 KILL, revive only on new descent idea), quasi-RH pricing
(P10 not PASS), t16 M16.1 (gated on pending P17).

### 3. Batch R (Lean serialized / per-target GHA, survivors only)
1. **P20 corrected StrassmannZp spec** (150–300 LOC, EXIT:0 + std
   axioms; t21-A form must not be built) + t04 T2/T3/T4 gates.
2. **P14 M14.4 reflection prototype** (ambientDim=47, kerDim=6, slack
   B=5 at t14) — M14.1 itself waits on P07 fetch.
3. **P13 A certificate shapes** (cheap insurance, degree-23 checker spec).
4. **P15 E statement-only gate** (minimal imports, serialized; LTS
   verdict only from counted closure LOC).
5. P19-derived benches (t06 C19QRSieveBench, t20 H20.7) after Q probes.
Explicitly not R until fetch PASS: ERH closure build (P01), TauCeti
transplant (P07), Odlyzko discharge (P02).

### 4. Loose end
**P17 re-staff/chase** (one light agent, expected-dead Kummer test +
M16.1 statement freeze) so Batch P closes 21/21 and Q M16.1 unblocks
or dies on record.

## Jason decisions owed
1. **Authorise the fetch slot** (downloads of named external artefacts
   + licence/pin/axioms audit per P00) — without it, 8 rows including
   the only t17/t18/C19-paying route (P01) stay BLOCKED indefinitely.
   Scope/order above is the proposal; vendor choice (P04 Axiom vs
   NYLL) is decided by the sheets, not pre-picked.
2. **R6 targeted GRH(zeta_L)** — unchanged; evaporates only if P01
   lands in-repo, LTS form still his call.
3. **R4 / cap raises** — untouched by Batch P; Q/R above run at frozen caps.
4. **LTS two-tier negotiation (t25 M10)** — untouched; P01/P10 imports
   are LTS-0-direct even if they pay in-repo, so this decision prices
   whether fetch PASSes are worth building on.

RESULT batchP_rerank_1111=1 landed=20/21 PASS=5+1partial KILL=6+3sub BLOCKED_fetch=8 pending=P17 delta_paid=0

Friction footer: rerank had to reconstruct verdicts from RESULT lines
plus heads/tails because no single Batch P index exists — rule: each
batch queue file gets a RESULT ledger appended by the rerank agent so
the next rerank greps one file. The `=1/=0` field does not encode
verdict (P02=1 BLOCKED, P18=1 KILL, P20=1 mixed) — rule: RESULT lines
carry `verdict=` as the only machine-read field and `=N` means only
"file landed". P17 absence was discoverable only by ls diff against
P00–P20 — rule: rerank briefs name the expected row range so missing
rows are checked, not assumed. Memory-tight respected: ls-verify,
bounded greps/seds, one write; no git/Lean/heavy/GHA/download.
