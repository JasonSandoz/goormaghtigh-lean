# swarm108 — STATUS.md headline fold DRAFT (swarm103–107 + crack17–21)

Date: 2026-12-21. Light only: no git/Lean/heavy/GHA/CAS run by author;
head `928d8a6` ("B26-B50 tested orbit") per brief/log. **DRAFT ONLY —
STATUS.md NOT edited; main promotes.** Supersedes STATUS 09:11 headline
(head `78f404a`, ~81%/~55%) where it conflicts; all labels/ceilings
otherwise stand. H2 OPEN. Nothing solved, nothing uploadable.

## Proposed headline (paste-ready)

**As of 2026-12-21 (swarm108 fold draft; head `928d8a6`).
H2 OPEN ~83% unconditional / ~57% LTS-submittable (judgement,
rejudged §3; STATUS 09:11 ~81%/~55% is stale). Nothing
solved/uploadable. Landed since 09:11, ceilings whole:
(1) t9 delta PAID STRONG: bnfcertify cert=1, run 50854840015,
EXIT:0, `RESULT t9_certify mode=diag cert=1 clgp=2 fu=8`,
delta_class(t9)=0<=B=2, grh=0 (correction §1 — swarm103's
delta_paid=0/D1-owed for t9 is superseded, never quote it).
(2) BDDF numeric closes (delta_paid=0, grh=1, Poitou gate owed):
t10 W=32.860>ceil 23.315 (run 50874508993 EXIT:0), t11
33.708>29.931 (50862580735 EXIT:0), t12 W_cert_lb=44.605>
42.422 (148992 records bad=0; bnfcertify infeasible, diag cap600
EXIT:124), C13 35.558>26.910 (50863239138 EXIT:0). Paired scorer
extension reproduced 3/3 (t10/t11/C13, swarm106). Open delta:
t14,t15,t16,t17,t18,C19 (6 fields, grh=1). Paper routes killed:
Louboutin/Odlyzko analytic-index (swarm104, cited_kill, excess
>=71 bits at t9), Shafarevich C13 (verdict=kill, shortfall=1).
Poitou c0/pole normalisation pinned as transcribed (swarm106
RESULT, EXIT:0) — primary-source fetch still owed, poitou_owed=1.
(3) Enlarged-Gamma cond2 vacuous at C13+t15 (orbit_cond2 EXIT:0,
cond1_enlarged=1,1 cond2_vacuous=1,1, mutations_rejected=14,
q_computed=0, GRH=1,1; C13 [269] debt stands): t15 cond2 halving
fork retired for cond2, C13 q-row stays primary. Independent
verifier EXIT:0, mutations 46/46 (swarm105); generator extension
+ staging bridge emitted (swarm107, 1748 lines, sha256 de60d0e1…,
existing rows byte-unchanged), Lean-UNCHECKED, main promotes.
Quotable only as tag=im_eq_pi2Gamma_enlarged, GRH=1, Stage-1.
(4) crack17–21 span hunt at t17/t18/C19 (gap was 2/2/2): crack20
sparse-u hit u=y^7-y^6-1 raises C19 span to 5/6 (gap 1); t17 3/5,
t18 9/11 unchanged on record; crack21 dense-ternary deg13–16 is
the next slice. No RESULT logs for crack17–19/21 in drafts/ —
scripts only, outcomes unbanked until RESULT+EXIT artefacts land.
Coleman true-Ann promotions still 0 (Stage-1 only); assembly,
pronic, LTS B1/B2/C1/C2, R3-held-last all stand. Next §4;
Jason decisions §5. No cap/N silently extended.**

## 1. t9 cert correction (the one that bites)

STATUS 09:11 and swarm103 both carry t9 as unpaid ("Route 1 priced,
wrapper pending authorisation" / `delta_paid=0`, D1 owed). That is
stale: the diag cap1800 run already landed — 50854840015, EXIT:0,
cert=1, clgp=2, fu=8, monitor delta_paid=1 grh=0
(`drafts/delta_certify_verdict.md`, folded swarm105 §1). t9 joins
t4/t5/C7/t6/t8 as unconditional; STRONG delta=0 also de-conditions
its cond2 row (WEAK delta<=B never does). Scorer/Poitou headers
saying "delta_class<=2 OPEN for both t9/t12" are stale re t9 only.
swarm104's Louboutin/Odlyzko kills at t9 are therefore moot as live
work — file as cited kills, do not staff.

## 2. Landed ledger (RESULT/EXIT or it didn't happen)

| item | RESULT / EXIT | ceiling |
|---|---|---|
| t9 certify | cert=1 clgp=2 fu=8, 50854840015 EXIT:0 | STRONG paid, grh=0 |
| BDDF t10/t11/C13 | margins +9.545/+3.777/+8.647, EXIT:0 each | numeric only, delta_paid=0, Poitou owed |
| BDDF t12 | W_cert_lb 44.605>42.422, 148992 bad=0 | numeric only; certify infeasible EXIT:124 |
| scorer paired | reproduced 3/3 (t10/t11/C13) | scorer debt from swarm105 discharged |
| paper3b/3c, paper5 | verdict=cited_kill / kill, EXIT:0 | dead routes, delta_paid=0 |
| Poitou c0/pole | swarm106 RESULT, EXIT:0, poitou_owed=1 | transcription pin; fetch owed |
| orbit cond2 C13/t15 | EXIT:0, vacuous=1,1, mut=14 | GRH=1, Stage-1, [269] at C13, q=0 |
| orbit verifier | EXIT:0, mutations 46/46 | independent check discharged |
| enlarged bridge | staging emit, sha de60d0e1…, gates EXIT:0 | Lean-unchecked; promote via main |
| crack20 | C19 span 4/6→5/6 (u=y^7-y^6-1) | GRH-ambient kernel; gap 1 remains |
| crack17–19,21 | scripts in drafts/, no RESULT log | UNBANKED — do not quote outcomes |
| t12 chunkgen | swarm103 plan only, kron gate EXIT:0 prior | generation still owed |

Delta totals (swarm105, still current): paid STRONG 1 field (t9);
numeric-only 4 (t10,t11,t12,C13); open 6 (t14–t18,C19);
delta_unit=0/Slot V pay nothing toward delta_class.

## 3. % rejudge: 83/57 endorsed, 81/55 stale

Chat figure 83/57 is right; STATUS 09:11 81/55 undercounts because
it predates the t9 correction being folded. Up-drivers (+2/+2):
t9 STRONG payment removes GRH from a whole field and its cond2 row
(not a WEAK bound); enlarged-Gamma vacuity retires the t15 cond2
halving fork (a Jason-decision blocker) and gives C13 a second
route, with verifier+generator already landed; four BDDF numeric
closes with margins +2.18..+9.55 turn delta at t10–t13/C13 into a
single shared Poitou-formula gate instead of four field problems;
scorer 3/3 removes the paired-scoring doubt; C19 span 5/6.
Why not higher: Poitou gate blocks all four numeric closes at once
(single point of failure, primary fetch + formalisation owed);
6 delta fields fully open incl. largest C19 (rd=171.3); Coleman
true-Ann promotions still 0; enlarged bridge Lean-unchecked;
t17/t18 span gap 2/2 with crack outcomes unbanked; LTS theory
fields B1/B2/C1/C2 + assembly wiring untouched by this fold —
hence LTS moves only with unconditional, +2, keeping the ~26-point
gap. A Poitou discharge would justify rejudging up sharply;
a Poitou normalisation surprise would claw back the BDDF part.

## 4. Next (critical path order)

1. Main: promote enlarged bridge staging → Lean check (serialized)
   + axioms gate on the four new theorems; fold RESULT/EXIT.
2. Poitou: primary-source fetch (BDDF eqs.3,18–20; Miller 164
   §§4–5; Hughes 2612.01388 lemma) then discharge/formalise the
   one named lemma — unlocks t10/t11/t12/C13 together.
3. Bank crack17–21 RESULT+EXIT artefacts (or rerun light slices);
   crack21 dense-ternary deg13–16 for C19's last gap / t17/t18.
4. BDDF numeric for t14–t18/C19 (same scorer, paired mode).
5. Coleman true-Ann promotions; assembly 6→7→4; LTS B1/B2/C1/C2;
   R3 held last. Status every 5 min per Jason 09:01.

## 5. Jason decisions owed

- R6 deferred fallback: still deferred? (t12 now has BDDF path;
  R6 only if Poitou dies.)
- t10 quotient cap900 (D2): low value now t10 numeric-closes —
  recommend drop, needs his word.
- Any cap raise for crack21/C19 or BDDF t14–t18 slots: caps frozen
  until he raises them; nothing extended by this draft.
- R3: held last, unchanged.

## Friction footer

- Stale-headline risk was real: STATUS 09:11 + swarm103 both said
  t9 unpaid after cert=1 had landed; fold sheets must grep
  verdict files before quoting delta_paid. Rule candidate: any
  delta claim cites run id + EXIT or is labelled stale-check owed.
- crack17–21 landed as scripts without RESULT logs in drafts/ —
  outcomes (except crack20's hit, via crack21's header) are
  unquotable. Rule candidate: crack scripts write RESULT to a
  same-name .log on exit, banked with the script.
- Memory tight: this fold read headers/RESULT lines only, no
  reruns; scorer 3/3 taken from brief, not re-derived.
