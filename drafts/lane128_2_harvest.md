# lane128_2 HARVEST assembly closed_small dep18+target (2026-12-22)

Verdict: **H2 OPEN, closes=0, BridgeInputs fields=6 (never 5 until
integrator applies assembly patch after a target EXIT:0),
delta_paid=t9 only, promotions=0 — none moves yet.** Real progress:
assembly dep chain is now fully green. Slot 51194413174 @1f052bc:
OAI 7/7 EXIT:0, repo_deps 17/18 EXIT:0 (incl. dep9 frontier after
NormNum.Prime fix, dep10 `h2_closed_small_52` EXIT:0 0:37.43),
dep18 `h2_trackB_closed.lean` EXIT:1 sole failing dep, target
`drafts/lane123_7_assembly.lean` never ran (no slot.log). Fix
412cff3 (`import Mathlib.Tactic.NormNum.Parity` in
h2_trackB_closed.lean, already in tree, not by this harvest lane)
verified by slot 51195960781 @412cff3: **deps 18/18 EXIT:0**
(dep18 0:25.43, maxRSS 2368964kB, errors 0, axiom line
`GoormaghtighH2TrackBClosed.h2_trackB_closed`
[propext, Classical.choice, Quot.sound]); target ran and failed
sole-error (below). Fix b456dad (`set_option maxRecDepth 10000 in`
on `closed_small_assembly_of_rawSol`) slot 51197619657 @b456dad:
deps 18/18 EXIT:0 again, target EXIT:1 (567s) with **sole parse
error** :81:55 (set_option after doc-comment) but all 3 printed
theorems std-axiom clean, sorryAx=0 — proof term complete,
maxRecDepth fix works; only placement fix + redispatch owed
(move `set_option ... in` above the `/-- -/` doc comment, or
demote doc comment to `/- -/`). Do NOT quote EXIT:0 / discharged
until that redispatch returns EXIT:0.
No RESULT line in any artifact log (kind=lean; acceptance =
EXIT+target/head+axioms+sorryAx). No commit/push/redispatch/local
Lean by this harvest lane; only `drafts/lane128_2*` written.

## Per-run table (recomputed by drafts/lane128_2_harvest.py)

| run | head | stage | EXIT | errors | sorryAx | axioms |
|---|---|---|---|---|---|---|
| 51194413174 | 1f052bc | deps 17/18, dep18 fail, target never ran | dep18 1 (0:15.71) | 101 = 100 unsolved + maxErrors censor, all h2_trackB_closed | 0 | deps 101 lines std (100x [propext,Classical.choice,Quot.sound], 1x [propext,Quot.sound]) |
| 51195960781 | 412cff3 | deps 18/18, target lane123_7_assembly ran | target 1 (6s, maxRSS 4315584kB) | 1 sole | 2/3 thms | smallBases_cover std; closed_small_assembly_of_rawSol + no_rawSol5 sorryAx-tainted (error recovery) |
| 51197619657 | b456dad | deps 18/18, target ran 567s | target 1 | 1 sole parse :81:55 | 0 | all 3 std [propext,Classical.choice,Quot.sound] |

Extracts: `drafts/lane128_2_slot/run<id>/{oai,repo-deps,slot}.log`
(slot.log only 51195960781+; bulk artifact 761 files left in zip,
only the 3 logs extracted). sha8: 51194413174 repo-deps fc01d7f6
oai 526c51ca; 51195960781 repo-deps e88e150a oai 526c51ca
slot 7f96bed6; 51197619657 repo-deps 31a4c75d oai 526c51ca slot c2fc8d62.

## Diagnoses

1. **51194413174 dep18 (censored count, honest ceiling)**: 100
   `unsolved goals` at h2_trackB_closed.lean:36..479 + maxErrors
   cap at :480 — true count unknown >100, do not quote 100 as
   total. All 100 printed goals contain `if Even <y>` (y=18,24,...,
   60; e.g. `5422 - (if Even 18 then {x:=10,y:=-1} else
   {x:=9,y:=-1}).x = 5412`): `by norm_num [QuadElt.norm, rOf, sOf]`
   etc. cannot reduce `Even <numeral>` without the NormNum parity
   extension — same shape as dep9 Nat.Prime/NormNum.Prime.
   Warnings 3120 (pre-existing linters, not errors).
2. **51195960781 dep18 fix verified + target sole error**:
   deps errors 0, warnings still 3120, dep axiom lines 102 std
   (101+1 as above; +h2_trackB_closed vs previous run).
   Target error verbatim: `lane123_7_assembly.lean:100:2 Tactic
   simp failed with a nested error: maximum recursion depth has
   been reached`, warning :100:13 `Possibly looping simp theorem:
   smallBases.eq_1`. Line 100 is
   `simp only [smallBases, List.mem_cons, List.not_mem_nil,
   or_false] at hmem` over the 323-entry smallBases list.
   Everything else in target elaborated (only other diagnostic:
   :764 defProp linter warning). smallBases_cover itself is
   std-axiom clean. Next fix in tree: b456dad maxRecDepth 10000
   on the theorem; if that slot still fails at :100, fallback is
   avoid simp-unfolding the 323-list (e.g. `unfold smallBases at
   hmem` + `repeat rw [List.mem_cons] at hmem`, or split hmem
   disjunction generation into a decide-checked helper) — do not
   quote closed_small_assembly as discharged until target EXIT:0
   with sorryAx=0 on all 3 printed theorems.
3. **51197619657 sole parse error, proof clean**: verbatim
   `lane123_7_assembly.lean:81:55 unexpected token 'set_option';
   expected 'lemma'` — b456dad inserted `set_option maxRecDepth
   10000 in` between the `/-- ... -/` doc comment (:80-81) and
   `theorem` (:83); doc comment must attach directly to a
   declaration. Despite EXIT:1, elaboration completed in 567s
   (vs 6s simp failure): smallBases_cover,
   closed_small_assembly_of_rawSol, no_rawSol5 all
   [propext, Classical.choice, Quot.sound], sorryAx=0, no other
   error (only :765 defProp warning). Exact next fix (1-line
   move, integrator/assembly lane — outside this lane's
   drafts/lane128_2* scope): put `set_option maxRecDepth 10000 in`
   BEFORE the doc comment (or change `/--` to `/-`), redispatch
   same oai+18 deps; expect target ~567s, budget timeout
   accordingly (deps ~5.5min + target ~9.5min).
4. **fields=6**: even a target EXIT:0 only makes the discharge
   ready; BridgeInputs stays 6 in tree until integrator applies
   the lane123_7 patch (6->5). closes=0 regardless (5 fields
   remain after that).

RESULT lane128_2_harvest slot51194413174_deps17of18_dep18_EXIT1_ifEven100_censored slot51195960781_deps18of18_EXIT0_Parity_verified_target_simp_maxRecDepth_sole slot51197619657_deps18of18_target_EXIT1_parse81_sole_proof_clean_sorryAx0_567s next_move_set_option_above_doccomment_redispatch fields=6 closes=0
EXIT:0

## Friction footer
- Trouble: censored error counts again (maxErrors 100) at dep18 —
  quote as >=100/censored, never exact; all-printed-goals-share-
  `if Even` was the diagnostic that named the missing extension.
- Trouble: shared tree advanced 1f052bc -> 412cff3 -> b456dad
  during harvest (assembly lane committing fixes + redispatching);
  harvest must pin every verdict to run headSha, not current HEAD,
  and re-check `gh run list` before writing "next: redispatch" —
  both redispatched runs already existed.
- Trouble: `set_option ... in` inserted after a doc comment is a
  parse error that still elaborates the proof clean — EXIT:1 with
  sorryAx=0/axioms-clean is NOT a pass; acceptance needs EXIT:0.
  Rule: set_option-in goes before any `/-- -/` doc comment.
- What worked: extracting only oai/repo-deps/slot.log from the
  761-file artifact zip; recomputing counts with
  lane128_2_harvest.py instead of eyeballing 12.7k-line logs.
