-- Kernel `decide` benchmark (Lean 4.33.1, core only, no native_decide).
-- N=1000: 4.8s wall / 0.9s user; N=10000: 22.5s / 6.5s; N=50000: 100.7s / 35.3s
-- (wall inflated by concurrent Python search on shared 1.5 CPU).
-- This only SUMS length-4 repunits; collision detection costs strictly more.
set_option maxRecDepth 1000000 in
example : ((List.range 50000).map (fun x => (x+2)^3+(x+2)^2+(x+2)+1)).foldl (·+·) 0 > 0 := by decide
