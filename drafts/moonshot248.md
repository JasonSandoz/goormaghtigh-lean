# Moonshot248 — integration audit of lane120 claims vs logs: AUDIT_PASS (with post-base supersessions)

No new math/moonshot route; exact audit only (`drafts/moonshot248.py`,
log `drafts/moonshot248.log`, 42 checks, fails=0, EXIT:0). H2 OPEN,
closes=0, delta_paid t9 only, 86/60 unchanged.

Verified at base caec247: C19 cells 0+30 4/4 halves EXIT:0 hits=0,
batch tested 124,540,416, total 2,048,254,208/2,110,524,416,
70/72, remaining cell 35 only (62,270,208); t17 cond2 LANDED
vacuous enlarged-route GRH=1 (51154123260/51154130775, dispatch_new=0);
t18 fixed pilot+c0-c7 gen/verify EXIT:0, undispatched; Coleman
mutations 14/14 (2 nonbinding), promotions=0, true_ann=0; Poitou
margin +1.000858, 790 entries, Lean-unchecked; delta t11/C13
imports 23/23 x2 unique, sorry=0, sha256 match lane120 sheet;
moonshot245/246 KILLED; every lane120 sheet closes=0.

Superseded during this lane (head caec247 -> 972a2b3, other lane121
lanes committing): assembly venue LANDED on ref (step4 bridge still
WT-uncommitted), delta t11/C13, Coleman axioms scratch, t18 files,
C19 logs and Poitou r4 all now on ref. Lane120 "not on ref /
uncommitted" wording was true at caec247 and must NOT be folded
as current; lane121 patch folds on-ref state. Dispatch verdicts
for t18/Poitou/delta/Coleman-axioms/smoke still owed (not in logs
audited). Canonical 5 files clean at audit; patch generator
fails closed if they move.

RESULT moonshot248 audit=lane120_claims_vs_logs checks=42 fails=0 c19=70/72_cell35_left t17_cond2=LANDED_GRH t18_nodup=on_ref_undispatched_pilot_gated coleman_mut=14/14_nonbinding2_prom0 poitou_margin=+1.000858_lean_unchecked_on_ref delta_imports=23/23x2_on_ref assembly=venue_landed_post_caec247_step4_uncommitted delta_coleman_axioms_now_on_ref moon245_246=KILLED delta_paid=t9_only closes=0 verdict=AUDIT_PASS
EXIT:0

Friction: head moved 9 commits mid-lane and three brief facts
(assembly uncommitted, delta/t18 not-on-ref) went stale within
minutes; first audit run correctly FAILed on them. Rule (folded
into agents.md by lane121 patch): combined anchor-checked patch,
audit vs logs, fold current on-ref state, re-run generator at apply.
