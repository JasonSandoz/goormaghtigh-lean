# lane121-4 delta t11/c13 — dispatching
Date: 2026-12-22 PST. Base head caec247; fetched under git lock, local=remote c23062a (lane121-5 landed meanwhile), lane119 delta files still not on ref (ls-tree empty), untracked.
Files (sha match lane119 gen log / lane120): t11 7140 lines sha256 53063b8e...e4, c13 7390 lines 0fdbc2e7...c3, imports 23/23 each, sorry/admit 0 each, #print axioms x3 each (delta_class_le_of_linkage, linkage_to_bddfHyp, budget_of_linkage).
Dedupe: gh run list heavy-slot recent, no lane119_delta target (titles generic; files were not on ref so no prior valid slot possible).
Action: commit lean+gen.py+gen.log+this md, push (no force), dispatch both kind=lean heavy slots once on R1.H2 ref, harvest slot.log RESULT+EXIT+axioms bounded.
Expected #eval: t11 check true/true W 34626715/32475945 C 31427312 len 5864/3375 mult 9322; c13 true/true W 36761328/29297118 C 28245526 len 6114/1187 mult 9778.
delta_paid=0 unless PASS+Poitou consumption (consumption not in these files: checkBDDFMargin only #eval, subset margin not kernel-asserted).
RESULT lane121_delta status=committing dispatched=0 delta_paid=0 closes=0
