# Swarm89 9/10 — pronic topo path: ok 0→4/9, remaining fails, next gate

FOLD: pronic topo is a genuine non-vacuous progression
0/9 → 2/9 → 3/9 → 4/9 (dispatch still `ok=0 fail=topo`, EXIT:1
each time); no pronic/general-k/`pronic_large_t` claim yet.
Next gate is the first failing module only (`h2_free_kills`),
then re-run the same one-job topo harness — do not dispatch
downstream modules in parallel (fresh runners share no oleans).

(Write-early stub; details filled below from swarm85–88 sheets
+ banked logs + `impl_pronic_topo.py` topo list. No Lean/git/
heavy/dispatch in this slot.)
