import h2_spectral_bridge_full
import h2_frontier_62_to_2000_rq
import h2_closed_small_52
import h2_trackB_closed

/-!
# lane123-7 assembly: discharge `BridgeInputs.closed_small_assembly`

Field (canonical bridge, 6 fields after c95ce64 applied
curve_B_small): `closed_small_assembly : ∀ s : RawSol,
s.y ≤ 2000 → s.t % 2520 = 1 ∧ s.y ∈ pronic19`.

Route (unconditional, assembly of checked pieces; coverage
arithmetic from drafts/closed_small_assembly_audit.md §0.2,
re-verified by script this lane): even y ≤ 60 by
`h2_trackB_closed`; y % 4 = 2 by bridge `closed_mod4_of_rawSol`;
y % 12 = 4 by bridge `not_mod12_four`; remaining 323 bases
62..2000 (y % 12 ∈ {0, 8}) = frontier per-base theorems (269 of
538, False; the other 269 frontier bases are mod-4/mod-12) +
`closed_small_52` bases (52, conclusion verbatim) + prime
powers {128, 512} (`h2_prime_power_impossible` + `h2_quad_eq`).
Coverage of the 323 list is one `decide +kernel` over
`List.range 2001`.  Equation form: bridge
`repunit_sum_eq_of_rawSol`; each piece's local `repunit` unfolds
to the identical Finset sum (defeq at `exact`).

This file does not edit the canonical bridge.  It proves the
field statement verbatim, restates the remaining five fields as
`BridgeInputs5`, and wires them into `no_rawSol`: field count
6 → 5 once the integrator applies the patch in
drafts/lane123_7_assembly.md and the slot checks EXIT:0.
-/

open GoormaghtighH2Spectral OAI.NumberTheory.Beal
  OAI.NumberTheory.Beal.Cyclic

namespace Lane123Assembly

/-- The 323 even bases in [62, 2000] not killed by the mod-4 /
mod-12 filters: 269 frontier + 52 closed52 + {128, 512}. -/
def smallBases : List ℕ :=
  [
    68, 72, 80, 84, 92, 96, 104, 108, 116, 120, 128, 132,
    140, 144, 152, 156, 164, 168, 176, 180, 188, 192, 200, 204,
    212, 216, 224, 228, 236, 240, 248, 252, 260, 264, 272, 276,
    284, 288, 296, 300, 308, 312, 320, 324, 332, 336, 344, 348,
    356, 360, 368, 372, 380, 384, 392, 396, 404, 408, 416, 420,
    428, 432, 440, 444, 452, 456, 464, 468, 476, 480, 488, 492,
    500, 504, 512, 516, 524, 528, 536, 540, 548, 552, 560, 564,
    572, 576, 584, 588, 596, 600, 608, 612, 620, 624, 632, 636,
    644, 648, 656, 660, 668, 672, 680, 684, 692, 696, 704, 708,
    716, 720, 728, 732, 740, 744, 752, 756, 764, 768, 776, 780,
    788, 792, 800, 804, 812, 816, 824, 828, 836, 840, 848, 852,
    860, 864, 872, 876, 884, 888, 896, 900, 908, 912, 920, 924,
    932, 936, 944, 948, 956, 960, 968, 972, 980, 984, 992, 996,
    1004, 1008, 1016, 1020, 1028, 1032, 1040, 1044, 1052, 1056, 1064, 1068,
    1076, 1080, 1088, 1092, 1100, 1104, 1112, 1116, 1124, 1128, 1136, 1140,
    1148, 1152, 1160, 1164, 1172, 1176, 1184, 1188, 1196, 1200, 1208, 1212,
    1220, 1224, 1232, 1236, 1244, 1248, 1256, 1260, 1268, 1272, 1280, 1284,
    1292, 1296, 1304, 1308, 1316, 1320, 1328, 1332, 1340, 1344, 1352, 1356,
    1364, 1368, 1376, 1380, 1388, 1392, 1400, 1404, 1412, 1416, 1424, 1428,
    1436, 1440, 1448, 1452, 1460, 1464, 1472, 1476, 1484, 1488, 1496, 1500,
    1508, 1512, 1520, 1524, 1532, 1536, 1544, 1548, 1556, 1560, 1568, 1572,
    1580, 1584, 1592, 1596, 1604, 1608, 1616, 1620, 1628, 1632, 1640, 1644,
    1652, 1656, 1664, 1668, 1676, 1680, 1688, 1692, 1700, 1704, 1712, 1716,
    1724, 1728, 1736, 1740, 1748, 1752, 1760, 1764, 1772, 1776, 1784, 1788,
    1796, 1800, 1808, 1812, 1820, 1824, 1832, 1836, 1844, 1848, 1856, 1860,
    1868, 1872, 1880, 1884, 1892, 1896, 1904, 1908, 1916, 1920, 1928, 1932,
    1940, 1944, 1952, 1956, 1964, 1968, 1976, 1980, 1988, 1992, 2000
  ]

/-- Coverage: every even y in (60, 2000] with y % 4 ≠ 2 and
y % 12 ≠ 4 is in `smallBases`. -/
theorem smallBases_cover :
    (List.range 2001).all (fun y =>
      decide (¬ (Even y ∧ 60 < y ∧ y % 4 ≠ 2 ∧ y % 12 ≠ 4)
        ∨ y ∈ smallBases)) = true := by
  decide +kernel

set_option maxRecDepth 10000 in
/-- `BridgeInputs.closed_small_assembly`, discharged
unconditionally modulo the imported pieces checking. -/
theorem closed_small_assembly_of_rawSol (s : RawSol)
    (hy : s.y ≤ 2000) :
    s.t % 2520 = 1 ∧ s.y ∈ pronic19 := by
  have hsum := repunit_sum_eq_of_rawSol s (2 * s.t) rfl
  by_cases h60 : s.y ≤ 60
  · exact (GoormaghtighH2TrackBClosed.h2_trackB_closed s.hy h60
      (by have := s.ht; omega) hsum).elim
  by_cases hmod4 : s.y % 4 = 2
  · exact (closed_mod4_of_rawSol s hmod4).elim
  by_cases hmod12 : s.y % 12 = 4
  · exact (not_mod12_four s hmod12).elim
  have hmem : s.y ∈ smallBases := by
    have h := List.all_eq_true.mp smallBases_cover s.y
      (List.mem_range.mpr (by omega))
    simp only [decide_eq_true_eq] at h
    rcases h with h | h
    · exact absurd ⟨s.hy_even, by omega, hmod4, hmod12⟩ h
    · exact h
  simp only [smallBases, List.mem_cons, List.not_mem_nil,
    or_false] at hmem
  rcases hmem with h | h | h | h | h | h | h | h | h | h | h | h | h | h | h | h | h | h | h | h | h | h | h | h | h | h | h | h | h | h | h | h | h | h | h | h | h | h | h | h | h | h | h | h | h | h | h | h | h | h | h | h | h | h | h | h | h | h | h | h | h | h | h | h | h | h | h | h | h | h | h | h | h | h | h | h | h | h | h | h | h | h | h | h | h | h | h | h | h | h | h | h | h | h | h | h | h | h | h | h | h | h | h | h | h | h | h | h | h | h | h | h | h | h | h | h | h | h | h | h | h | h | h | h | h | h | h | h | h | h | h | h | h | h | h | h | h | h | h | h | h | h | h | h | h | h | h | h | h | h | h | h | h | h | h | h | h | h | h | h | h | h | h | h | h | h | h | h | h | h | h | h | h | h | h | h | h | h | h | h | h | h | h | h | h | h | h | h | h | h | h | h | h | h | h | h | h | h | h | h | h | h | h | h | h | h | h | h | h | h | h | h | h | h | h | h | h | h | h | h | h | h | h | h | h | h | h | h | h | h | h | h | h | h | h | h | h | h | h | h | h | h | h | h | h | h | h | h | h | h | h | h | h | h | h | h | h | h | h | h | h | h | h | h | h | h | h | h | h | h | h | h | h | h | h | h | h | h | h | h | h | h | h | h | h | h | h | h | h | h | h | h | h | h | h | h | h | h | h | h | h | h | h | h | h | h | h | h | h | h | h | h | h | h | h | h | h | h | h | h | h | h | h
  · rw [h] at hsum ⊢
    exact (GoormaghtighH2Frontier2000.h2_y68 (by have := s.ht; omega) hsum).elim
  · rw [h] at hsum ⊢
    exact GoormaghtighH2ClosedSmall52.closed_small_52 s.ht (by decide) hsum
  · rw [h] at hsum ⊢
    exact (GoormaghtighH2Frontier2000.h2_y80 (by have := s.ht; omega) hsum).elim
  · rw [h] at hsum ⊢
    exact (GoormaghtighH2Frontier2000.h2_y84 (by have := s.ht; omega) hsum).elim
  · rw [h] at hsum ⊢
    exact (GoormaghtighH2Frontier2000.h2_y92 (by have := s.ht; omega) hsum).elim
  · rw [h] at hsum ⊢
    exact (GoormaghtighH2Frontier2000.h2_y96 (by have := s.ht; omega) hsum).elim
  · rw [h] at hsum ⊢
    exact (GoormaghtighH2Frontier2000.h2_y104 (by have := s.ht; omega) hsum).elim
  · rw [h] at hsum ⊢
    exact (GoormaghtighH2Frontier2000.h2_y108 (by have := s.ht; omega) hsum).elim
  · rw [h] at hsum ⊢
    exact (GoormaghtighH2Frontier2000.h2_y116 (by have := s.ht; omega) hsum).elim
  · rw [h] at hsum ⊢
    exact (GoormaghtighH2Frontier2000.h2_y120 (by have := s.ht; omega) hsum).elim
  · rw [h] at hsum ⊢
    exact (GoormaghtighH2TrackB.h2_prime_power_impossible (p := 2) (e := 7) (by norm_num) (by have := s.ht; omega) (by norm_num) (by norm_num) (by norm_num) (GoormaghtighH2Free.h2_quad_eq (by norm_num) hsum)).elim
  · rw [h] at hsum ⊢
    exact GoormaghtighH2ClosedSmall52.closed_small_52 s.ht (by decide) hsum
  · rw [h] at hsum ⊢
    exact (GoormaghtighH2Frontier2000.h2_y140 (by have := s.ht; omega) hsum).elim
  · rw [h] at hsum ⊢
    exact (GoormaghtighH2Frontier2000.h2_y144 (by have := s.ht; omega) hsum).elim
  · rw [h] at hsum ⊢
    exact (GoormaghtighH2Frontier2000.h2_y152 (by have := s.ht; omega) hsum).elim
  · rw [h] at hsum ⊢
    exact GoormaghtighH2ClosedSmall52.closed_small_52 s.ht (by decide) hsum
  · rw [h] at hsum ⊢
    exact (GoormaghtighH2Frontier2000.h2_y164 (by have := s.ht; omega) hsum).elim
  · rw [h] at hsum ⊢
    exact (GoormaghtighH2Frontier2000.h2_y168 (by have := s.ht; omega) hsum).elim
  · rw [h] at hsum ⊢
    exact (GoormaghtighH2Frontier2000.h2_y176 (by have := s.ht; omega) hsum).elim
  · rw [h] at hsum ⊢
    exact GoormaghtighH2ClosedSmall52.closed_small_52 s.ht (by decide) hsum
  · rw [h] at hsum ⊢
    exact (GoormaghtighH2Frontier2000.h2_y188 (by have := s.ht; omega) hsum).elim
  · rw [h] at hsum ⊢
    exact GoormaghtighH2ClosedSmall52.closed_small_52 s.ht (by decide) hsum
  · rw [h] at hsum ⊢
    exact GoormaghtighH2ClosedSmall52.closed_small_52 s.ht (by decide) hsum
  · rw [h] at hsum ⊢
    exact (GoormaghtighH2Frontier2000.h2_y204 (by have := s.ht; omega) hsum).elim
  · rw [h] at hsum ⊢
    exact (GoormaghtighH2Frontier2000.h2_y212 (by have := s.ht; omega) hsum).elim
  · rw [h] at hsum ⊢
    exact (GoormaghtighH2Frontier2000.h2_y216 (by have := s.ht; omega) hsum).elim
  · rw [h] at hsum ⊢
    exact (GoormaghtighH2Frontier2000.h2_y224 (by have := s.ht; omega) hsum).elim
  · rw [h] at hsum ⊢
    exact (GoormaghtighH2Frontier2000.h2_y228 (by have := s.ht; omega) hsum).elim
  · rw [h] at hsum ⊢
    exact (GoormaghtighH2Frontier2000.h2_y236 (by have := s.ht; omega) hsum).elim
  · rw [h] at hsum ⊢
    exact GoormaghtighH2ClosedSmall52.closed_small_52 s.ht (by decide) hsum
  · rw [h] at hsum ⊢
    exact (GoormaghtighH2Frontier2000.h2_y248 (by have := s.ht; omega) hsum).elim
  · rw [h] at hsum ⊢
    exact (GoormaghtighH2Frontier2000.h2_y252 (by have := s.ht; omega) hsum).elim
  · rw [h] at hsum ⊢
    exact (GoormaghtighH2Frontier2000.h2_y260 (by have := s.ht; omega) hsum).elim
  · rw [h] at hsum ⊢
    exact (GoormaghtighH2Frontier2000.h2_y264 (by have := s.ht; omega) hsum).elim
  · rw [h] at hsum ⊢
    exact GoormaghtighH2ClosedSmall52.closed_small_52 s.ht (by decide) hsum
  · rw [h] at hsum ⊢
    exact (GoormaghtighH2Frontier2000.h2_y276 (by have := s.ht; omega) hsum).elim
  · rw [h] at hsum ⊢
    exact (GoormaghtighH2Frontier2000.h2_y284 (by have := s.ht; omega) hsum).elim
  · rw [h] at hsum ⊢
    exact (GoormaghtighH2Frontier2000.h2_y288 (by have := s.ht; omega) hsum).elim
  · rw [h] at hsum ⊢
    exact (GoormaghtighH2Frontier2000.h2_y296 (by have := s.ht; omega) hsum).elim
  · rw [h] at hsum ⊢
    exact (GoormaghtighH2Frontier2000.h2_y300 (by have := s.ht; omega) hsum).elim
  · rw [h] at hsum ⊢
    exact (GoormaghtighH2Frontier2000.h2_y308 (by have := s.ht; omega) hsum).elim
  · rw [h] at hsum ⊢
    exact GoormaghtighH2ClosedSmall52.closed_small_52 s.ht (by decide) hsum
  · rw [h] at hsum ⊢
    exact (GoormaghtighH2Frontier2000.h2_y320 (by have := s.ht; omega) hsum).elim
  · rw [h] at hsum ⊢
    exact (GoormaghtighH2Frontier2000.h2_y324 (by have := s.ht; omega) hsum).elim
  · rw [h] at hsum ⊢
    exact (GoormaghtighH2Frontier2000.h2_y332 (by have := s.ht; omega) hsum).elim
  · rw [h] at hsum ⊢
    exact (GoormaghtighH2Frontier2000.h2_y336 (by have := s.ht; omega) hsum).elim
  · rw [h] at hsum ⊢
    exact (GoormaghtighH2Frontier2000.h2_y344 (by have := s.ht; omega) hsum).elim
  · rw [h] at hsum ⊢
    exact (GoormaghtighH2Frontier2000.h2_y348 (by have := s.ht; omega) hsum).elim
  · rw [h] at hsum ⊢
    exact (GoormaghtighH2Frontier2000.h2_y356 (by have := s.ht; omega) hsum).elim
  · rw [h] at hsum ⊢
    exact (GoormaghtighH2Frontier2000.h2_y360 (by have := s.ht; omega) hsum).elim
  · rw [h] at hsum ⊢
    exact (GoormaghtighH2Frontier2000.h2_y368 (by have := s.ht; omega) hsum).elim
  · rw [h] at hsum ⊢
    exact (GoormaghtighH2Frontier2000.h2_y372 (by have := s.ht; omega) hsum).elim
  · rw [h] at hsum ⊢
    exact GoormaghtighH2ClosedSmall52.closed_small_52 s.ht (by decide) hsum
  · rw [h] at hsum ⊢
    exact (GoormaghtighH2Frontier2000.h2_y384 (by have := s.ht; omega) hsum).elim
  · rw [h] at hsum ⊢
    exact (GoormaghtighH2Frontier2000.h2_y392 (by have := s.ht; omega) hsum).elim
  · rw [h] at hsum ⊢
    exact (GoormaghtighH2Frontier2000.h2_y396 (by have := s.ht; omega) hsum).elim
  · rw [h] at hsum ⊢
    exact (GoormaghtighH2Frontier2000.h2_y404 (by have := s.ht; omega) hsum).elim
  · rw [h] at hsum ⊢
    exact (GoormaghtighH2Frontier2000.h2_y408 (by have := s.ht; omega) hsum).elim
  · rw [h] at hsum ⊢
    exact GoormaghtighH2ClosedSmall52.closed_small_52 s.ht (by decide) hsum
  · rw [h] at hsum ⊢
    exact GoormaghtighH2ClosedSmall52.closed_small_52 s.ht (by decide) hsum
  · rw [h] at hsum ⊢
    exact (GoormaghtighH2Frontier2000.h2_y428 (by have := s.ht; omega) hsum).elim
  · rw [h] at hsum ⊢
    exact GoormaghtighH2ClosedSmall52.closed_small_52 s.ht (by decide) hsum
  · rw [h] at hsum ⊢
    exact (GoormaghtighH2Frontier2000.h2_y440 (by have := s.ht; omega) hsum).elim
  · rw [h] at hsum ⊢
    exact (GoormaghtighH2Frontier2000.h2_y444 (by have := s.ht; omega) hsum).elim
  · rw [h] at hsum ⊢
    exact (GoormaghtighH2Frontier2000.h2_y452 (by have := s.ht; omega) hsum).elim
  · rw [h] at hsum ⊢
    exact (GoormaghtighH2Frontier2000.h2_y456 (by have := s.ht; omega) hsum).elim
  · rw [h] at hsum ⊢
    exact (GoormaghtighH2Frontier2000.h2_y464 (by have := s.ht; omega) hsum).elim
  · rw [h] at hsum ⊢
    exact (GoormaghtighH2Frontier2000.h2_y468 (by have := s.ht; omega) hsum).elim
  · rw [h] at hsum ⊢
    exact (GoormaghtighH2Frontier2000.h2_y476 (by have := s.ht; omega) hsum).elim
  · rw [h] at hsum ⊢
    exact (GoormaghtighH2Frontier2000.h2_y480 (by have := s.ht; omega) hsum).elim
  · rw [h] at hsum ⊢
    exact (GoormaghtighH2Frontier2000.h2_y488 (by have := s.ht; omega) hsum).elim
  · rw [h] at hsum ⊢
    exact (GoormaghtighH2Frontier2000.h2_y492 (by have := s.ht; omega) hsum).elim
  · rw [h] at hsum ⊢
    exact (GoormaghtighH2Frontier2000.h2_y500 (by have := s.ht; omega) hsum).elim
  · rw [h] at hsum ⊢
    exact (GoormaghtighH2Frontier2000.h2_y504 (by have := s.ht; omega) hsum).elim
  · rw [h] at hsum ⊢
    exact (GoormaghtighH2TrackB.h2_prime_power_impossible (p := 2) (e := 9) (by norm_num) (by have := s.ht; omega) (by norm_num) (by norm_num) (by norm_num) (GoormaghtighH2Free.h2_quad_eq (by norm_num) hsum)).elim
  · rw [h] at hsum ⊢
    exact (GoormaghtighH2Frontier2000.h2_y516 (by have := s.ht; omega) hsum).elim
  · rw [h] at hsum ⊢
    exact (GoormaghtighH2Frontier2000.h2_y524 (by have := s.ht; omega) hsum).elim
  · rw [h] at hsum ⊢
    exact (GoormaghtighH2Frontier2000.h2_y528 (by have := s.ht; omega) hsum).elim
  · rw [h] at hsum ⊢
    exact (GoormaghtighH2Frontier2000.h2_y536 (by have := s.ht; omega) hsum).elim
  · rw [h] at hsum ⊢
    exact (GoormaghtighH2Frontier2000.h2_y540 (by have := s.ht; omega) hsum).elim
  · rw [h] at hsum ⊢
    exact (GoormaghtighH2Frontier2000.h2_y548 (by have := s.ht; omega) hsum).elim
  · rw [h] at hsum ⊢
    exact GoormaghtighH2ClosedSmall52.closed_small_52 s.ht (by decide) hsum
  · rw [h] at hsum ⊢
    exact (GoormaghtighH2Frontier2000.h2_y560 (by have := s.ht; omega) hsum).elim
  · rw [h] at hsum ⊢
    exact (GoormaghtighH2Frontier2000.h2_y564 (by have := s.ht; omega) hsum).elim
  · rw [h] at hsum ⊢
    exact (GoormaghtighH2Frontier2000.h2_y572 (by have := s.ht; omega) hsum).elim
  · rw [h] at hsum ⊢
    exact GoormaghtighH2ClosedSmall52.closed_small_52 s.ht (by decide) hsum
  · rw [h] at hsum ⊢
    exact (GoormaghtighH2Frontier2000.h2_y584 (by have := s.ht; omega) hsum).elim
  · rw [h] at hsum ⊢
    exact (GoormaghtighH2Frontier2000.h2_y588 (by have := s.ht; omega) hsum).elim
  · rw [h] at hsum ⊢
    exact GoormaghtighH2ClosedSmall52.closed_small_52 s.ht (by decide) hsum
  · rw [h] at hsum ⊢
    exact GoormaghtighH2ClosedSmall52.closed_small_52 s.ht (by decide) hsum
  · rw [h] at hsum ⊢
    exact (GoormaghtighH2Frontier2000.h2_y608 (by have := s.ht; omega) hsum).elim
  · rw [h] at hsum ⊢
    exact (GoormaghtighH2Frontier2000.h2_y612 (by have := s.ht; omega) hsum).elim
  · rw [h] at hsum ⊢
    exact (GoormaghtighH2Frontier2000.h2_y620 (by have := s.ht; omega) hsum).elim
  · rw [h] at hsum ⊢
    exact (GoormaghtighH2Frontier2000.h2_y624 (by have := s.ht; omega) hsum).elim
  · rw [h] at hsum ⊢
    exact GoormaghtighH2ClosedSmall52.closed_small_52 s.ht (by decide) hsum
  · rw [h] at hsum ⊢
    exact (GoormaghtighH2Frontier2000.h2_y636 (by have := s.ht; omega) hsum).elim
  · rw [h] at hsum ⊢
    exact (GoormaghtighH2Frontier2000.h2_y644 (by have := s.ht; omega) hsum).elim
  · rw [h] at hsum ⊢
    exact (GoormaghtighH2Frontier2000.h2_y648 (by have := s.ht; omega) hsum).elim
  · rw [h] at hsum ⊢
    exact (GoormaghtighH2Frontier2000.h2_y656 (by have := s.ht; omega) hsum).elim
  · rw [h] at hsum ⊢
    exact (GoormaghtighH2Frontier2000.h2_y660 (by have := s.ht; omega) hsum).elim
  · rw [h] at hsum ⊢
    exact (GoormaghtighH2Frontier2000.h2_y668 (by have := s.ht; omega) hsum).elim
  · rw [h] at hsum ⊢
    exact (GoormaghtighH2Frontier2000.h2_y672 (by have := s.ht; omega) hsum).elim
  · rw [h] at hsum ⊢
    exact (GoormaghtighH2Frontier2000.h2_y680 (by have := s.ht; omega) hsum).elim
  · rw [h] at hsum ⊢
    exact (GoormaghtighH2Frontier2000.h2_y684 (by have := s.ht; omega) hsum).elim
  · rw [h] at hsum ⊢
    exact (GoormaghtighH2Frontier2000.h2_y692 (by have := s.ht; omega) hsum).elim
  · rw [h] at hsum ⊢
    exact (GoormaghtighH2Frontier2000.h2_y696 (by have := s.ht; omega) hsum).elim
  · rw [h] at hsum ⊢
    exact (GoormaghtighH2Frontier2000.h2_y704 (by have := s.ht; omega) hsum).elim
  · rw [h] at hsum ⊢
    exact (GoormaghtighH2Frontier2000.h2_y708 (by have := s.ht; omega) hsum).elim
  · rw [h] at hsum ⊢
    exact (GoormaghtighH2Frontier2000.h2_y716 (by have := s.ht; omega) hsum).elim
  · rw [h] at hsum ⊢
    exact GoormaghtighH2ClosedSmall52.closed_small_52 s.ht (by decide) hsum
  · rw [h] at hsum ⊢
    exact (GoormaghtighH2Frontier2000.h2_y728 (by have := s.ht; omega) hsum).elim
  · rw [h] at hsum ⊢
    exact (GoormaghtighH2Frontier2000.h2_y732 (by have := s.ht; omega) hsum).elim
  · rw [h] at hsum ⊢
    exact GoormaghtighH2ClosedSmall52.closed_small_52 s.ht (by decide) hsum
  · rw [h] at hsum ⊢
    exact (GoormaghtighH2Frontier2000.h2_y744 (by have := s.ht; omega) hsum).elim
  · rw [h] at hsum ⊢
    exact (GoormaghtighH2Frontier2000.h2_y752 (by have := s.ht; omega) hsum).elim
  · rw [h] at hsum ⊢
    exact GoormaghtighH2ClosedSmall52.closed_small_52 s.ht (by decide) hsum
  · rw [h] at hsum ⊢
    exact (GoormaghtighH2Frontier2000.h2_y764 (by have := s.ht; omega) hsum).elim
  · rw [h] at hsum ⊢
    exact (GoormaghtighH2Frontier2000.h2_y768 (by have := s.ht; omega) hsum).elim
  · rw [h] at hsum ⊢
    exact (GoormaghtighH2Frontier2000.h2_y776 (by have := s.ht; omega) hsum).elim
  · rw [h] at hsum ⊢
    exact (GoormaghtighH2Frontier2000.h2_y780 (by have := s.ht; omega) hsum).elim
  · rw [h] at hsum ⊢
    exact (GoormaghtighH2Frontier2000.h2_y788 (by have := s.ht; omega) hsum).elim
  · rw [h] at hsum ⊢
    exact (GoormaghtighH2Frontier2000.h2_y792 (by have := s.ht; omega) hsum).elim
  · rw [h] at hsum ⊢
    exact (GoormaghtighH2Frontier2000.h2_y800 (by have := s.ht; omega) hsum).elim
  · rw [h] at hsum ⊢
    exact (GoormaghtighH2Frontier2000.h2_y804 (by have := s.ht; omega) hsum).elim
  · rw [h] at hsum ⊢
    exact GoormaghtighH2ClosedSmall52.closed_small_52 s.ht (by decide) hsum
  · rw [h] at hsum ⊢
    exact GoormaghtighH2ClosedSmall52.closed_small_52 s.ht (by decide) hsum
  · rw [h] at hsum ⊢
    exact (GoormaghtighH2Frontier2000.h2_y824 (by have := s.ht; omega) hsum).elim
  · rw [h] at hsum ⊢
    exact (GoormaghtighH2Frontier2000.h2_y828 (by have := s.ht; omega) hsum).elim
  · rw [h] at hsum ⊢
    exact (GoormaghtighH2Frontier2000.h2_y836 (by have := s.ht; omega) hsum).elim
  · rw [h] at hsum ⊢
    exact (GoormaghtighH2Frontier2000.h2_y840 (by have := s.ht; omega) hsum).elim
  · rw [h] at hsum ⊢
    exact (GoormaghtighH2Frontier2000.h2_y848 (by have := s.ht; omega) hsum).elim
  · rw [h] at hsum ⊢
    exact GoormaghtighH2ClosedSmall52.closed_small_52 s.ht (by decide) hsum
  · rw [h] at hsum ⊢
    exact (GoormaghtighH2Frontier2000.h2_y860 (by have := s.ht; omega) hsum).elim
  · rw [h] at hsum ⊢
    exact (GoormaghtighH2Frontier2000.h2_y864 (by have := s.ht; omega) hsum).elim
  · rw [h] at hsum ⊢
    exact (GoormaghtighH2Frontier2000.h2_y872 (by have := s.ht; omega) hsum).elim
  · rw [h] at hsum ⊢
    exact (GoormaghtighH2Frontier2000.h2_y876 (by have := s.ht; omega) hsum).elim
  · rw [h] at hsum ⊢
    exact (GoormaghtighH2Frontier2000.h2_y884 (by have := s.ht; omega) hsum).elim
  · rw [h] at hsum ⊢
    exact (GoormaghtighH2Frontier2000.h2_y888 (by have := s.ht; omega) hsum).elim
  · rw [h] at hsum ⊢
    exact (GoormaghtighH2Frontier2000.h2_y896 (by have := s.ht; omega) hsum).elim
  · rw [h] at hsum ⊢
    exact (GoormaghtighH2Frontier2000.h2_y900 (by have := s.ht; omega) hsum).elim
  · rw [h] at hsum ⊢
    exact (GoormaghtighH2Frontier2000.h2_y908 (by have := s.ht; omega) hsum).elim
  · rw [h] at hsum ⊢
    exact (GoormaghtighH2Frontier2000.h2_y912 (by have := s.ht; omega) hsum).elim
  · rw [h] at hsum ⊢
    exact (GoormaghtighH2Frontier2000.h2_y920 (by have := s.ht; omega) hsum).elim
  · rw [h] at hsum ⊢
    exact (GoormaghtighH2Frontier2000.h2_y924 (by have := s.ht; omega) hsum).elim
  · rw [h] at hsum ⊢
    exact (GoormaghtighH2Frontier2000.h2_y932 (by have := s.ht; omega) hsum).elim
  · rw [h] at hsum ⊢
    exact (GoormaghtighH2Frontier2000.h2_y936 (by have := s.ht; omega) hsum).elim
  · rw [h] at hsum ⊢
    exact (GoormaghtighH2Frontier2000.h2_y944 (by have := s.ht; omega) hsum).elim
  · rw [h] at hsum ⊢
    exact (GoormaghtighH2Frontier2000.h2_y948 (by have := s.ht; omega) hsum).elim
  · rw [h] at hsum ⊢
    exact (GoormaghtighH2Frontier2000.h2_y956 (by have := s.ht; omega) hsum).elim
  · rw [h] at hsum ⊢
    exact (GoormaghtighH2Frontier2000.h2_y960 (by have := s.ht; omega) hsum).elim
  · rw [h] at hsum ⊢
    exact (GoormaghtighH2Frontier2000.h2_y968 (by have := s.ht; omega) hsum).elim
  · rw [h] at hsum ⊢
    exact GoormaghtighH2ClosedSmall52.closed_small_52 s.ht (by decide) hsum
  · rw [h] at hsum ⊢
    exact (GoormaghtighH2Frontier2000.h2_y980 (by have := s.ht; omega) hsum).elim
  · rw [h] at hsum ⊢
    exact (GoormaghtighH2Frontier2000.h2_y984 (by have := s.ht; omega) hsum).elim
  · rw [h] at hsum ⊢
    exact GoormaghtighH2ClosedSmall52.closed_small_52 s.ht (by decide) hsum
  · rw [h] at hsum ⊢
    exact (GoormaghtighH2Frontier2000.h2_y996 (by have := s.ht; omega) hsum).elim
  · rw [h] at hsum ⊢
    exact (GoormaghtighH2Frontier2000.h2_y1004 (by have := s.ht; omega) hsum).elim
  · rw [h] at hsum ⊢
    exact (GoormaghtighH2Frontier2000.h2_y1008 (by have := s.ht; omega) hsum).elim
  · rw [h] at hsum ⊢
    exact (GoormaghtighH2Frontier2000.h2_y1016 (by have := s.ht; omega) hsum).elim
  · rw [h] at hsum ⊢
    exact GoormaghtighH2ClosedSmall52.closed_small_52 s.ht (by decide) hsum
  · rw [h] at hsum ⊢
    exact (GoormaghtighH2Frontier2000.h2_y1028 (by have := s.ht; omega) hsum).elim
  · rw [h] at hsum ⊢
    exact GoormaghtighH2ClosedSmall52.closed_small_52 s.ht (by decide) hsum
  · rw [h] at hsum ⊢
    exact (GoormaghtighH2Frontier2000.h2_y1040 (by have := s.ht; omega) hsum).elim
  · rw [h] at hsum ⊢
    exact (GoormaghtighH2Frontier2000.h2_y1044 (by have := s.ht; omega) hsum).elim
  · rw [h] at hsum ⊢
    exact (GoormaghtighH2Frontier2000.h2_y1052 (by have := s.ht; omega) hsum).elim
  · rw [h] at hsum ⊢
    exact GoormaghtighH2ClosedSmall52.closed_small_52 s.ht (by decide) hsum
  · rw [h] at hsum ⊢
    exact (GoormaghtighH2Frontier2000.h2_y1064 (by have := s.ht; omega) hsum).elim
  · rw [h] at hsum ⊢
    exact (GoormaghtighH2Frontier2000.h2_y1068 (by have := s.ht; omega) hsum).elim
  · rw [h] at hsum ⊢
    exact (GoormaghtighH2Frontier2000.h2_y1076 (by have := s.ht; omega) hsum).elim
  · rw [h] at hsum ⊢
    exact (GoormaghtighH2Frontier2000.h2_y1080 (by have := s.ht; omega) hsum).elim
  · rw [h] at hsum ⊢
    exact (GoormaghtighH2Frontier2000.h2_y1088 (by have := s.ht; omega) hsum).elim
  · rw [h] at hsum ⊢
    exact (GoormaghtighH2Frontier2000.h2_y1092 (by have := s.ht; omega) hsum).elim
  · rw [h] at hsum ⊢
    exact GoormaghtighH2ClosedSmall52.closed_small_52 s.ht (by decide) hsum
  · rw [h] at hsum ⊢
    exact (GoormaghtighH2Frontier2000.h2_y1104 (by have := s.ht; omega) hsum).elim
  · rw [h] at hsum ⊢
    exact (GoormaghtighH2Frontier2000.h2_y1112 (by have := s.ht; omega) hsum).elim
  · rw [h] at hsum ⊢
    exact (GoormaghtighH2Frontier2000.h2_y1116 (by have := s.ht; omega) hsum).elim
  · rw [h] at hsum ⊢
    exact (GoormaghtighH2Frontier2000.h2_y1124 (by have := s.ht; omega) hsum).elim
  · rw [h] at hsum ⊢
    exact (GoormaghtighH2Frontier2000.h2_y1128 (by have := s.ht; omega) hsum).elim
  · rw [h] at hsum ⊢
    exact GoormaghtighH2ClosedSmall52.closed_small_52 s.ht (by decide) hsum
  · rw [h] at hsum ⊢
    exact (GoormaghtighH2Frontier2000.h2_y1140 (by have := s.ht; omega) hsum).elim
  · rw [h] at hsum ⊢
    exact (GoormaghtighH2Frontier2000.h2_y1148 (by have := s.ht; omega) hsum).elim
  · rw [h] at hsum ⊢
    exact GoormaghtighH2ClosedSmall52.closed_small_52 s.ht (by decide) hsum
  · rw [h] at hsum ⊢
    exact (GoormaghtighH2Frontier2000.h2_y1160 (by have := s.ht; omega) hsum).elim
  · rw [h] at hsum ⊢
    exact (GoormaghtighH2Frontier2000.h2_y1164 (by have := s.ht; omega) hsum).elim
  · rw [h] at hsum ⊢
    exact (GoormaghtighH2Frontier2000.h2_y1172 (by have := s.ht; omega) hsum).elim
  · rw [h] at hsum ⊢
    exact (GoormaghtighH2Frontier2000.h2_y1176 (by have := s.ht; omega) hsum).elim
  · rw [h] at hsum ⊢
    exact (GoormaghtighH2Frontier2000.h2_y1184 (by have := s.ht; omega) hsum).elim
  · rw [h] at hsum ⊢
    exact (GoormaghtighH2Frontier2000.h2_y1188 (by have := s.ht; omega) hsum).elim
  · rw [h] at hsum ⊢
    exact (GoormaghtighH2Frontier2000.h2_y1196 (by have := s.ht; omega) hsum).elim
  · rw [h] at hsum ⊢
    exact GoormaghtighH2ClosedSmall52.closed_small_52 s.ht (by decide) hsum
  · rw [h] at hsum ⊢
    exact (GoormaghtighH2Frontier2000.h2_y1208 (by have := s.ht; omega) hsum).elim
  · rw [h] at hsum ⊢
    exact (GoormaghtighH2Frontier2000.h2_y1212 (by have := s.ht; omega) hsum).elim
  · rw [h] at hsum ⊢
    exact (GoormaghtighH2Frontier2000.h2_y1220 (by have := s.ht; omega) hsum).elim
  · rw [h] at hsum ⊢
    exact (GoormaghtighH2Frontier2000.h2_y1224 (by have := s.ht; omega) hsum).elim
  · rw [h] at hsum ⊢
    exact (GoormaghtighH2Frontier2000.h2_y1232 (by have := s.ht; omega) hsum).elim
  · rw [h] at hsum ⊢
    exact (GoormaghtighH2Frontier2000.h2_y1236 (by have := s.ht; omega) hsum).elim
  · rw [h] at hsum ⊢
    exact (GoormaghtighH2Frontier2000.h2_y1244 (by have := s.ht; omega) hsum).elim
  · rw [h] at hsum ⊢
    exact (GoormaghtighH2Frontier2000.h2_y1248 (by have := s.ht; omega) hsum).elim
  · rw [h] at hsum ⊢
    exact (GoormaghtighH2Frontier2000.h2_y1256 (by have := s.ht; omega) hsum).elim
  · rw [h] at hsum ⊢
    exact GoormaghtighH2ClosedSmall52.closed_small_52 s.ht (by decide) hsum
  · rw [h] at hsum ⊢
    exact (GoormaghtighH2Frontier2000.h2_y1268 (by have := s.ht; omega) hsum).elim
  · rw [h] at hsum ⊢
    exact (GoormaghtighH2Frontier2000.h2_y1272 (by have := s.ht; omega) hsum).elim
  · rw [h] at hsum ⊢
    exact (GoormaghtighH2Frontier2000.h2_y1280 (by have := s.ht; omega) hsum).elim
  · rw [h] at hsum ⊢
    exact (GoormaghtighH2Frontier2000.h2_y1284 (by have := s.ht; omega) hsum).elim
  · rw [h] at hsum ⊢
    exact (GoormaghtighH2Frontier2000.h2_y1292 (by have := s.ht; omega) hsum).elim
  · rw [h] at hsum ⊢
    exact GoormaghtighH2ClosedSmall52.closed_small_52 s.ht (by decide) hsum
  · rw [h] at hsum ⊢
    exact (GoormaghtighH2Frontier2000.h2_y1304 (by have := s.ht; omega) hsum).elim
  · rw [h] at hsum ⊢
    exact (GoormaghtighH2Frontier2000.h2_y1308 (by have := s.ht; omega) hsum).elim
  · rw [h] at hsum ⊢
    exact (GoormaghtighH2Frontier2000.h2_y1316 (by have := s.ht; omega) hsum).elim
  · rw [h] at hsum ⊢
    exact (GoormaghtighH2Frontier2000.h2_y1320 (by have := s.ht; omega) hsum).elim
  · rw [h] at hsum ⊢
    exact (GoormaghtighH2Frontier2000.h2_y1328 (by have := s.ht; omega) hsum).elim
  · rw [h] at hsum ⊢
    exact GoormaghtighH2ClosedSmall52.closed_small_52 s.ht (by decide) hsum
  · rw [h] at hsum ⊢
    exact (GoormaghtighH2Frontier2000.h2_y1340 (by have := s.ht; omega) hsum).elim
  · rw [h] at hsum ⊢
    exact (GoormaghtighH2Frontier2000.h2_y1344 (by have := s.ht; omega) hsum).elim
  · rw [h] at hsum ⊢
    exact (GoormaghtighH2Frontier2000.h2_y1352 (by have := s.ht; omega) hsum).elim
  · rw [h] at hsum ⊢
    exact (GoormaghtighH2Frontier2000.h2_y1356 (by have := s.ht; omega) hsum).elim
  · rw [h] at hsum ⊢
    exact (GoormaghtighH2Frontier2000.h2_y1364 (by have := s.ht; omega) hsum).elim
  · rw [h] at hsum ⊢
    exact (GoormaghtighH2Frontier2000.h2_y1368 (by have := s.ht; omega) hsum).elim
  · rw [h] at hsum ⊢
    exact (GoormaghtighH2Frontier2000.h2_y1376 (by have := s.ht; omega) hsum).elim
  · rw [h] at hsum ⊢
    exact (GoormaghtighH2Frontier2000.h2_y1380 (by have := s.ht; omega) hsum).elim
  · rw [h] at hsum ⊢
    exact (GoormaghtighH2Frontier2000.h2_y1388 (by have := s.ht; omega) hsum).elim
  · rw [h] at hsum ⊢
    exact (GoormaghtighH2Frontier2000.h2_y1392 (by have := s.ht; omega) hsum).elim
  · rw [h] at hsum ⊢
    exact (GoormaghtighH2Frontier2000.h2_y1400 (by have := s.ht; omega) hsum).elim
  · rw [h] at hsum ⊢
    exact (GoormaghtighH2Frontier2000.h2_y1404 (by have := s.ht; omega) hsum).elim
  · rw [h] at hsum ⊢
    exact (GoormaghtighH2Frontier2000.h2_y1412 (by have := s.ht; omega) hsum).elim
  · rw [h] at hsum ⊢
    exact GoormaghtighH2ClosedSmall52.closed_small_52 s.ht (by decide) hsum
  · rw [h] at hsum ⊢
    exact (GoormaghtighH2Frontier2000.h2_y1424 (by have := s.ht; omega) hsum).elim
  · rw [h] at hsum ⊢
    exact (GoormaghtighH2Frontier2000.h2_y1428 (by have := s.ht; omega) hsum).elim
  · rw [h] at hsum ⊢
    exact (GoormaghtighH2Frontier2000.h2_y1436 (by have := s.ht; omega) hsum).elim
  · rw [h] at hsum ⊢
    exact (GoormaghtighH2Frontier2000.h2_y1440 (by have := s.ht; omega) hsum).elim
  · rw [h] at hsum ⊢
    exact (GoormaghtighH2Frontier2000.h2_y1448 (by have := s.ht; omega) hsum).elim
  · rw [h] at hsum ⊢
    exact GoormaghtighH2ClosedSmall52.closed_small_52 s.ht (by decide) hsum
  · rw [h] at hsum ⊢
    exact GoormaghtighH2ClosedSmall52.closed_small_52 s.ht (by decide) hsum
  · rw [h] at hsum ⊢
    exact (GoormaghtighH2Frontier2000.h2_y1464 (by have := s.ht; omega) hsum).elim
  · rw [h] at hsum ⊢
    exact (GoormaghtighH2Frontier2000.h2_y1472 (by have := s.ht; omega) hsum).elim
  · rw [h] at hsum ⊢
    exact (GoormaghtighH2Frontier2000.h2_y1476 (by have := s.ht; omega) hsum).elim
  · rw [h] at hsum ⊢
    exact (GoormaghtighH2Frontier2000.h2_y1484 (by have := s.ht; omega) hsum).elim
  · rw [h] at hsum ⊢
    exact (GoormaghtighH2Frontier2000.h2_y1488 (by have := s.ht; omega) hsum).elim
  · rw [h] at hsum ⊢
    exact (GoormaghtighH2Frontier2000.h2_y1496 (by have := s.ht; omega) hsum).elim
  · rw [h] at hsum ⊢
    exact GoormaghtighH2ClosedSmall52.closed_small_52 s.ht (by decide) hsum
  · rw [h] at hsum ⊢
    exact (GoormaghtighH2Frontier2000.h2_y1508 (by have := s.ht; omega) hsum).elim
  · rw [h] at hsum ⊢
    exact (GoormaghtighH2Frontier2000.h2_y1512 (by have := s.ht; omega) hsum).elim
  · rw [h] at hsum ⊢
    exact (GoormaghtighH2Frontier2000.h2_y1520 (by have := s.ht; omega) hsum).elim
  · rw [h] at hsum ⊢
    exact (GoormaghtighH2Frontier2000.h2_y1524 (by have := s.ht; omega) hsum).elim
  · rw [h] at hsum ⊢
    exact GoormaghtighH2ClosedSmall52.closed_small_52 s.ht (by decide) hsum
  · rw [h] at hsum ⊢
    exact (GoormaghtighH2Frontier2000.h2_y1536 (by have := s.ht; omega) hsum).elim
  · rw [h] at hsum ⊢
    exact (GoormaghtighH2Frontier2000.h2_y1544 (by have := s.ht; omega) hsum).elim
  · rw [h] at hsum ⊢
    exact (GoormaghtighH2Frontier2000.h2_y1548 (by have := s.ht; omega) hsum).elim
  · rw [h] at hsum ⊢
    exact (GoormaghtighH2Frontier2000.h2_y1556 (by have := s.ht; omega) hsum).elim
  · rw [h] at hsum ⊢
    exact GoormaghtighH2ClosedSmall52.closed_small_52 s.ht (by decide) hsum
  · rw [h] at hsum ⊢
    exact (GoormaghtighH2Frontier2000.h2_y1568 (by have := s.ht; omega) hsum).elim
  · rw [h] at hsum ⊢
    exact (GoormaghtighH2Frontier2000.h2_y1572 (by have := s.ht; omega) hsum).elim
  · rw [h] at hsum ⊢
    exact (GoormaghtighH2Frontier2000.h2_y1580 (by have := s.ht; omega) hsum).elim
  · rw [h] at hsum ⊢
    exact (GoormaghtighH2Frontier2000.h2_y1584 (by have := s.ht; omega) hsum).elim
  · rw [h] at hsum ⊢
    exact (GoormaghtighH2Frontier2000.h2_y1592 (by have := s.ht; omega) hsum).elim
  · rw [h] at hsum ⊢
    exact (GoormaghtighH2Frontier2000.h2_y1596 (by have := s.ht; omega) hsum).elim
  · rw [h] at hsum ⊢
    exact (GoormaghtighH2Frontier2000.h2_y1604 (by have := s.ht; omega) hsum).elim
  · rw [h] at hsum ⊢
    exact (GoormaghtighH2Frontier2000.h2_y1608 (by have := s.ht; omega) hsum).elim
  · rw [h] at hsum ⊢
    exact (GoormaghtighH2Frontier2000.h2_y1616 (by have := s.ht; omega) hsum).elim
  · rw [h] at hsum ⊢
    exact GoormaghtighH2ClosedSmall52.closed_small_52 s.ht (by decide) hsum
  · rw [h] at hsum ⊢
    exact (GoormaghtighH2Frontier2000.h2_y1628 (by have := s.ht; omega) hsum).elim
  · rw [h] at hsum ⊢
    exact (GoormaghtighH2Frontier2000.h2_y1632 (by have := s.ht; omega) hsum).elim
  · rw [h] at hsum ⊢
    exact GoormaghtighH2ClosedSmall52.closed_small_52 s.ht (by decide) hsum
  · rw [h] at hsum ⊢
    exact (GoormaghtighH2Frontier2000.h2_y1644 (by have := s.ht; omega) hsum).elim
  · rw [h] at hsum ⊢
    exact (GoormaghtighH2Frontier2000.h2_y1652 (by have := s.ht; omega) hsum).elim
  · rw [h] at hsum ⊢
    exact (GoormaghtighH2Frontier2000.h2_y1656 (by have := s.ht; omega) hsum).elim
  · rw [h] at hsum ⊢
    exact (GoormaghtighH2Frontier2000.h2_y1664 (by have := s.ht; omega) hsum).elim
  · rw [h] at hsum ⊢
    exact (GoormaghtighH2Frontier2000.h2_y1668 (by have := s.ht; omega) hsum).elim
  · rw [h] at hsum ⊢
    exact (GoormaghtighH2Frontier2000.h2_y1676 (by have := s.ht; omega) hsum).elim
  · rw [h] at hsum ⊢
    exact (GoormaghtighH2Frontier2000.h2_y1680 (by have := s.ht; omega) hsum).elim
  · rw [h] at hsum ⊢
    exact (GoormaghtighH2Frontier2000.h2_y1688 (by have := s.ht; omega) hsum).elim
  · rw [h] at hsum ⊢
    exact GoormaghtighH2ClosedSmall52.closed_small_52 s.ht (by decide) hsum
  · rw [h] at hsum ⊢
    exact (GoormaghtighH2Frontier2000.h2_y1700 (by have := s.ht; omega) hsum).elim
  · rw [h] at hsum ⊢
    exact (GoormaghtighH2Frontier2000.h2_y1704 (by have := s.ht; omega) hsum).elim
  · rw [h] at hsum ⊢
    exact (GoormaghtighH2Frontier2000.h2_y1712 (by have := s.ht; omega) hsum).elim
  · rw [h] at hsum ⊢
    exact (GoormaghtighH2Frontier2000.h2_y1716 (by have := s.ht; omega) hsum).elim
  · rw [h] at hsum ⊢
    exact (GoormaghtighH2Frontier2000.h2_y1724 (by have := s.ht; omega) hsum).elim
  · rw [h] at hsum ⊢
    exact (GoormaghtighH2Frontier2000.h2_y1728 (by have := s.ht; omega) hsum).elim
  · rw [h] at hsum ⊢
    exact (GoormaghtighH2Frontier2000.h2_y1736 (by have := s.ht; omega) hsum).elim
  · rw [h] at hsum ⊢
    exact (GoormaghtighH2Frontier2000.h2_y1740 (by have := s.ht; omega) hsum).elim
  · rw [h] at hsum ⊢
    exact (GoormaghtighH2Frontier2000.h2_y1748 (by have := s.ht; omega) hsum).elim
  · rw [h] at hsum ⊢
    exact (GoormaghtighH2Frontier2000.h2_y1752 (by have := s.ht; omega) hsum).elim
  · rw [h] at hsum ⊢
    exact (GoormaghtighH2Frontier2000.h2_y1760 (by have := s.ht; omega) hsum).elim
  · rw [h] at hsum ⊢
    exact (GoormaghtighH2Frontier2000.h2_y1764 (by have := s.ht; omega) hsum).elim
  · rw [h] at hsum ⊢
    exact (GoormaghtighH2Frontier2000.h2_y1772 (by have := s.ht; omega) hsum).elim
  · rw [h] at hsum ⊢
    exact GoormaghtighH2ClosedSmall52.closed_small_52 s.ht (by decide) hsum
  · rw [h] at hsum ⊢
    exact (GoormaghtighH2Frontier2000.h2_y1784 (by have := s.ht; omega) hsum).elim
  · rw [h] at hsum ⊢
    exact (GoormaghtighH2Frontier2000.h2_y1788 (by have := s.ht; omega) hsum).elim
  · rw [h] at hsum ⊢
    exact (GoormaghtighH2Frontier2000.h2_y1796 (by have := s.ht; omega) hsum).elim
  · rw [h] at hsum ⊢
    exact (GoormaghtighH2Frontier2000.h2_y1800 (by have := s.ht; omega) hsum).elim
  · rw [h] at hsum ⊢
    exact (GoormaghtighH2Frontier2000.h2_y1808 (by have := s.ht; omega) hsum).elim
  · rw [h] at hsum ⊢
    exact (GoormaghtighH2Frontier2000.h2_y1812 (by have := s.ht; omega) hsum).elim
  · rw [h] at hsum ⊢
    exact GoormaghtighH2ClosedSmall52.closed_small_52 s.ht (by decide) hsum
  · rw [h] at hsum ⊢
    exact (GoormaghtighH2Frontier2000.h2_y1824 (by have := s.ht; omega) hsum).elim
  · rw [h] at hsum ⊢
    exact (GoormaghtighH2Frontier2000.h2_y1832 (by have := s.ht; omega) hsum).elim
  · rw [h] at hsum ⊢
    exact (GoormaghtighH2Frontier2000.h2_y1836 (by have := s.ht; omega) hsum).elim
  · rw [h] at hsum ⊢
    exact (GoormaghtighH2Frontier2000.h2_y1844 (by have := s.ht; omega) hsum).elim
  · rw [h] at hsum ⊢
    exact (GoormaghtighH2Frontier2000.h2_y1848 (by have := s.ht; omega) hsum).elim
  · rw [h] at hsum ⊢
    exact (GoormaghtighH2Frontier2000.h2_y1856 (by have := s.ht; omega) hsum).elim
  · rw [h] at hsum ⊢
    exact GoormaghtighH2ClosedSmall52.closed_small_52 s.ht (by decide) hsum
  · rw [h] at hsum ⊢
    exact (GoormaghtighH2Frontier2000.h2_y1868 (by have := s.ht; omega) hsum).elim
  · rw [h] at hsum ⊢
    exact (GoormaghtighH2Frontier2000.h2_y1872 (by have := s.ht; omega) hsum).elim
  · rw [h] at hsum ⊢
    exact (GoormaghtighH2Frontier2000.h2_y1880 (by have := s.ht; omega) hsum).elim
  · rw [h] at hsum ⊢
    exact (GoormaghtighH2Frontier2000.h2_y1884 (by have := s.ht; omega) hsum).elim
  · rw [h] at hsum ⊢
    exact GoormaghtighH2ClosedSmall52.closed_small_52 s.ht (by decide) hsum
  · rw [h] at hsum ⊢
    exact GoormaghtighH2ClosedSmall52.closed_small_52 s.ht (by decide) hsum
  · rw [h] at hsum ⊢
    exact (GoormaghtighH2Frontier2000.h2_y1904 (by have := s.ht; omega) hsum).elim
  · rw [h] at hsum ⊢
    exact (GoormaghtighH2Frontier2000.h2_y1908 (by have := s.ht; omega) hsum).elim
  · rw [h] at hsum ⊢
    exact (GoormaghtighH2Frontier2000.h2_y1916 (by have := s.ht; omega) hsum).elim
  · rw [h] at hsum ⊢
    exact (GoormaghtighH2Frontier2000.h2_y1920 (by have := s.ht; omega) hsum).elim
  · rw [h] at hsum ⊢
    exact (GoormaghtighH2Frontier2000.h2_y1928 (by have := s.ht; omega) hsum).elim
  · rw [h] at hsum ⊢
    exact (GoormaghtighH2Frontier2000.h2_y1932 (by have := s.ht; omega) hsum).elim
  · rw [h] at hsum ⊢
    exact (GoormaghtighH2Frontier2000.h2_y1940 (by have := s.ht; omega) hsum).elim
  · rw [h] at hsum ⊢
    exact (GoormaghtighH2Frontier2000.h2_y1944 (by have := s.ht; omega) hsum).elim
  · rw [h] at hsum ⊢
    exact (GoormaghtighH2Frontier2000.h2_y1952 (by have := s.ht; omega) hsum).elim
  · rw [h] at hsum ⊢
    exact (GoormaghtighH2Frontier2000.h2_y1956 (by have := s.ht; omega) hsum).elim
  · rw [h] at hsum ⊢
    exact (GoormaghtighH2Frontier2000.h2_y1964 (by have := s.ht; omega) hsum).elim
  · rw [h] at hsum ⊢
    exact (GoormaghtighH2Frontier2000.h2_y1968 (by have := s.ht; omega) hsum).elim
  · rw [h] at hsum ⊢
    exact (GoormaghtighH2Frontier2000.h2_y1976 (by have := s.ht; omega) hsum).elim
  · rw [h] at hsum ⊢
    exact GoormaghtighH2ClosedSmall52.closed_small_52 s.ht (by decide) hsum
  · rw [h] at hsum ⊢
    exact (GoormaghtighH2Frontier2000.h2_y1988 (by have := s.ht; omega) hsum).elim
  · rw [h] at hsum ⊢
    exact GoormaghtighH2ClosedSmall52.closed_small_52 s.ht (by decide) hsum
  · rw [h] at hsum ⊢
    exact (GoormaghtighH2Frontier2000.h2_y2000 (by have := s.ht; omega) hsum).elim

/-- The five `BridgeInputs` fields remaining after discharging
`closed_small_assembly` (types verbatim from canonical bridge). -/
structure BridgeInputs5 where
  hg : Global Shape.Local
  pronic_large_t : ∀ s : RawSol, s.y ∈ pronic19 →
    2521 ≤ s.t → False
  closed_small_t : ∀ s : RawSol, 2000 < s.y → 4 ∣ s.y →
    s.t ≤ 5 → False
  curve_A : ∀ s : RawSol, s.y % 12 = 0 → 6 ≤ s.t → s.t ≤ 19 →
    False
  curve_B : ∀ s : RawSol, s.y % 12 = 8 →
    82 / 10 ≤ Real.log s.y →
    (s.t = 7 ∨ s.t = 13 ∨ s.t = 19) → False

/-- Wiring: five fields + proved `closed_small_assembly`
= `BridgeInputs`. -/
def BridgeInputs5.toBridgeInputs (H : BridgeInputs5) :
    BridgeInputs where
  hg := H.hg
  closed_small_assembly := closed_small_assembly_of_rawSol
  pronic_large_t := H.pronic_large_t
  closed_small_t := H.closed_small_t
  curve_A := H.curve_A
  curve_B := H.curve_B

/-- Full dispatch from the five remaining fields. -/
theorem no_rawSol5 (H : BridgeInputs5) (s : RawSol)
    (ht6 : s.y % 12 = 8 → s.t % 6 = 1) : False :=
  no_rawSol H.toBridgeInputs s ht6

#print axioms smallBases_cover
#print axioms closed_small_assembly_of_rawSol
#print axioms no_rawSol5

end Lane123Assembly
