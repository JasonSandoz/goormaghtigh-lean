# H2 finish — pronic (7/10)

Target: `pronic_large_t : ∀ s : RawSol, s.y ∈ pronic19 → 2521 ≤ s.t → False`
(t already halved; even-t routing check owed at wiring).

State: sequence kill unconditional (non-Wieferich, `h2_pronic_universal.lean:391/:474`);
BHV false as quantified (Q=0, (-1,0,15)), never citable / never "modulo BHV";
134 patterns = 38 k-split + 88 u-order + 8 collapse-survivor patterns (4 splits).

Finish order (serialized Lean, main only; no slot here):
1. hensel_split rename + extension check.
2. General-k bridge check (553-line draft).
3. BHV Q≠0 repair — claim discipline only, route does not consume BHV.
4. U-order abstract group lemma (ClassEq, no Cl(O_y) formalisation).
5. One-split ClassEq format gate end-to-end before bulk.
6. Bulk 44 split certs + per-base (k,p) table, generator-asserted.
7. 4 collapse survivors → ruleB.
8. Assembly wiring: discharge pronic_large_t, orientation dispatch all 134,
   even-t routing, canonical pronic19 owner, drop BHV-conditional label.

Acceptance: each step EXIT:0 + axioms scratch (standard only), no sorryAx;
tables generator-asserted, never hand-copied; false-quantification check
at every new hypothesis.

Friction: scattered pronic state + stale BHV label caused re-staffing;
rule — one live finish sheet superseded in place, labels name owed lemma,
generator output authoritative over prose.
