# swarm93 9/10 — C19 ortho re-export + C13 Slot GS state

Date: 2026-12-21. Scope: this file only. No Lean/git/heavy/
dispatch run by this agent. State sheet; authorises no run.

## 1. C19 `ortho_mod_ok=false` re-export: still owed, 1 failed attempt

Legacy export `drafts/coleman_t19_p3_logD0_export.json` still the
only in-tree C19 Coleman JSON; `drafts/coleman_c19_p3_logD0_export_v2.json`
does **not** exist. Adjudication (`drafts/c19_ortho_adjudication.md`)
stands: false flag = one-digit precision shortfall, kernel row 34
dot `= 3^9` exactly mod `3^10`, 34/35 dots 0 mod `3^10`, all 35
0 mod `3^9`, gate row dot 0 mod `3^10`, A(2) ≡ 1 mod 3 untouched.
Quote only that full form — never bare "`ortho_mod_ok=false`"
(reads as screen failure), never bare "ortho ok" (false at prec 10).
Gate-row-only transcription unblocked; full 35-row basis at prec 10
still forbidden. Ceilings: GRH-conditional, isoUsed=1,
kerDimUpper=7 (never bare kerDim=6), Stage-1 not true-Ann.

Conforming producer exists: `drafts/coleman_c19_reexport.py`
(626 lines; prec12/guard20/internal_guard12 defaults, per-entry
precision refuse-to-emit, ortho asserted pre-write with worst dot
valuation, scaling s=max(0,−mv), A_hol(2)-only selection, refuses
overwrite, RESULT last on every exit).

**Failed attempt banked:** GHA 50855187022 @`10b5dbc`, kind=sage,
target `drafts/coleman_c19_reexport.py`, args empty (defaults),
inner cap 1800, elapsed 344s, `RESULT exit=1 gate=coleman`,
`EXIT:1` (`drafts/banked_20261221_coleman_50855187022.log`):
`entry known only to precision 11 < prec 12; refusing to lift a
garbage top digit (raise internal_guard, do not emit)`.
Honest refusal — no JSON emitted, no garbage digit, count/labels
unchanged. Same top-digit family as legacy defect, caught this
time by the new per-entry guard: the guard works, the sizing
doesn't yet.

### Exact next step (C19)

One retry, **internal_guard knob only** — prec/guard are settled
p3 defaults (t11/t14 prec12 remedy 2-for-2; do not touch prec):

- Edit/dispatch `drafts/coleman_c19_reexport.py` with
  `--prec 12 --guard-prec 20 --internal-guard 16`
  (12→16: measured deficit is exactly 1 digit, 11<12; +4 covers
  deficit + margin for the guard_prec=20 pass, which shares
  `prec_int = prec + internal_guard` sizing). If the dispatch
  route cannot pass args, change the `--internal-guard` default
  12→16 in the script header/default and re-pin — one knob, no
  other bytes.
- kind=sage, inner cap **1800 frozen** (failed attempt used 344s;
  +4 working digits at genus 18 has ample headroom; do not
  extend cap, timeout = recorded failure, no auto-escalation).
- Acceptance, all required: `RESULT exit=0` + landed
  `drafts/coleman_c19_p3_logD0_export_v2.json` with sha256 +
  validator recomputing all dots from bytes (worst dot valuation
  named, expect `ortho_mod_ok=true`) + binding mutation +
  legacy cross-check `c ≡ 28917 (mod 3^5)`, A(2) ≡ 1 mod 3.
  Drift in those = new adjudication, not silent swap.
  Missing RESULT = failure regardless of EXIT.
- If internal_guard=16 still refuses at precision <12: stop,
  record the new deficit number, re-price — do not iterate
  blindly or lower prec to make it pass.

Payoff ceiling even on PASS: conforming Stage-1 export only.
Promotion/true-Ann/theory/Lean still owed; C19 stays
GRH-conditional isoUsed=1; closes no curve, moves no δ label.

## 2. C13 Slot GS: undecided on old bytes, payoff since killed

History, exact: C7 negative control retry3 EXIT:0,
`RESULT c7_gs_shaving_control shave=0 reason=u0-not-in-span`
(`drafts/pari_20261220_c7_gs_control_retry3.log`, old script
bytes sha256 `4fd8181d…`). C13 mode on old bytes never decided:
first run died silent past G0 (no RESULT, no EXIT line,
`drafts/pari_20261220_c13_gs_shaving.log`), retry1
**EXIT:124 at cap600**, last stage `G0_provenance` — first old
G1a Hilbert call at e=25 did not return in ~598s
(`drafts/pari_20261220_c13_gs_shaving_retry1.log`). No shave
value, no δ_class bound from GS, ever. Slot V identification
itself landed (C13 rankV=32/kerVdim=13); that part is not owed.

Redesign landed but **unrun**: `drafts/c13_slot_gs.gp` 872 lines,
zero Hilbert calls (`grep -c nfhilbert` = 0, verified this
sheet), defect asserts added. It refuses C13 mode as-is:
`CONTROL_LOG_SHA = ""` (line 216) pointing at not-yet-existing
`drafts/pari_20261220_c7_gs_control_retry4.log` — control is
re-owed on the redesigned bytes before any C13 run. No retry4 /
retry2 log exists in tree.

Decisive overlay: sign adjudication
(`drafts/gs_sign_adjudication.md`, script header) + Route A death
(`drafts/finish_delta.md` §1): at t odd, conditions (i)+(iii)
inconsistent by reciprocity, shave=0 predetermined, narrow line
vacuous at r1=1. **Slot GS is dead as a δ_class slot at every t.**
Any run now is calibration/defect-audit only; G2 solvable or
sign<0 = defect-stop, never a shave/near-miss. δ_class C13
(B=8) rests on R2 coord-0 contingency / R4 Jason-gated certify /
R6 fallback — not GS.

### Exact next step (C13 GS)

Default: **do not staff.** It buys no δ bound; R2/R4 outrank it.
Only if main explicitly wants the calibration/defect audit
closed out, the frozen sequence in the script header, caps
unchanged, main-held serial:

1. Control retry4: `test ! -e drafts/pari_20261220_c7_gs_control_retry4.log && GS_MODE=control timeout 600 ~/miniforge3/envs/sage/bin/gp -q drafts/c13_slot_gs.gp </dev/null > drafts/pari_20261220_c7_gs_control_retry4.log 2>&1; echo EXIT:$?`
   — accept only `RESULT … shave=0` + EXIT:0 on these bytes.
2. Fill `CONTROL_LOG_SHA` from retry4 log, re-pin script sha.
3. C13 retry2: same shape, `GS_MODE=c13`, cap **600 frozen**,
   log `drafts/pari_20261220_c13_gs_shaving_retry2.log`.
   Expected decided outcome: `RESULT shave=0 reason=u0-not-in-span`
   (theorem-predetermined). EXIT:124 again = recorded undecided,
   **no cap extension** (cap raise = Jason decision, not
   recommended for a calibration run).

Either way GS outcome moves no δ/GRH label and must never be
quoted as δ progress; any GS number anywhere carries the
unproved 2-tower finiteness hypothesis in the same sentence.

## Friction footer

- Trouble: both items read as "one rerun away" in status lines,
  but C19's rerun knob (internal_guard, not prec) and GS's dead
  payoff (predetermined shave=0) live in different sheets; a
  staffer working from headlines could raise prec on C19
  (wrong knob, re-opens top-digit defect) or staff GS as δ
  progress (dead route).
- Rule: re-export/GS status quotes carry the exact knob+cap or
  the dead-payoff tag in the same line: "C19 re-export owed,
  internal_guard 12→16, prec12/guard20/cap1800 frozen" and
  "C13 GS undecided EXIT:124@600, calibration-only, shave=0
  predetermined". FOLD: both states unchanged since swarm92
  (C19 EXIT:1 precision-11<12 stands, no v2 JSON; GS redesigned
  bytes still unrun, CONTROL_LOG_SHA still empty).
- Measure: next dispatch touching either item matches §1/§2
  exact step or logs a rule violation; no prec change on C19,
  no GS run billed as δ.
