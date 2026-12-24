import drafts.lane168_7_pronic_merge
import drafts.lane169_7_pronic_ruleA15
import drafts.lane170_7_pronic_gcd20

/-!
# lane171_7 pronic mixed48 assembly wiring (UNCHECKED)

Consumes all 48 mixed-pattern certs: RuleA15 (lane169_7, 15, kill side
swapped at 156->39 and 1332->333 ONLY), hard13 (lane167_7 via lane168_7
merge, 13, kill = smaller A 13/13), gcd20 (lane170_7, 20, kill = smaller
A 20/20, swapped=0 -- RuleA swap behaviour does NOT transfer).
Domain: pronic16 (lane168_7 `Lane1668Pronic.pronic16`, shrunk from
pronic19; r=2 bases 72/272/992 handled in lane168_7 `toBridgeInputs`).

`mixed48KillTable` entries are (y, S, T) in KILL-SIDE order: extraction
must supply CA for S (kill side) and CB for T, in that order -- at
(156,39,4) and (1332,333,4) S is the LARGER factor.  Pos data:
S^(2t) | phi CA gamma, T^(2t) | phi (conjRoot y CB) gamma; neg data
swaps conjRoot to CA.  This matches every cert signature verbatim
(mirror-checked in lane171_7_pronic_assembly.py).

NOT supplied here (pronic_large_t stays LABELLED, fields=5, closes=0):
(1) Lean check of this shard AND of lane167/168/169/170 (all UNCHECKED;
    lane127_8 k-split additionally known EXIT:1 dedent, lane135_8 patch
    unapplied -- lane177x_7 census, not duplicated here);
(2) extraction: RawSol -> per-prime-power signs -> CA/CB + divisibilities
    for general coprime S*T=y (no such theorem in tree; lane129_8 is
    r=2 only), casing aligned16 / k-split16 / mixed48 and routing
    mixed48 to `mixed48_false_of_extraction` below; RawSol.heq ->
    hsol int-equation conversion is part of that owed step;
(3) aligned16 + k-split16 kills wired (lane127_8/128_8/129_8 chain);
(4) assembly: BridgeInputsShrunk16 -> BridgeInputs already in lane168_7
    (UNCHECKED) + field deletion at use site in
    h2_spectral_bridge_full.lean, STATUS/OBLIGATIONS fold;
(5) bridge72 alternative (lane138_4 copy, fields=4 in copy only,
    UNCHECKED, S0 exception owed) -- distinct from this route, do not
    merge the two fields=4 claims;
(6) BHV/Matveev alternative: sequence-level only in-tree
    (h2_pronic_universal / h2_pronic_complete_bhv); bridge from H2
    solution at pronic y, t>=2521 to (Psi*Phi^l).y=+-1 unwired, BHV
    formalisation not attempted, and BHVOddLehmerHyp is FALSE as
    quantified (Q=0) per BridgeInputs comment -- never wire unrepaired.
First-check risks: rcases 48-way + Prod.mk.inj/subst per branch;
decide over 48-entry table; importing lane168+169+170 rechecks all
certs in one slot (norm_num up to 1482-digit Cd) -- split dispatch
per family first (cards in lane167/169/170 .md), then this shard.
-/

-- audit6_2 fix copy of lane171_7 (slot9): rcases branch binder
-- h -> heq; it shadowed the MixedPos/NegData binder h, capturing
-- all 960 h.<field> uses. Proof-only; statements unchanged.
-- fix9_1 fix copy of lane171_7 (slot9): MixedPos/NegData carry
-- CA CB : ℤ data, so they are Type, not Prop, and cannot be Or
-- operands in Pronic16Extraction : Prop (source L556). Wrap both
-- in Nonempty; consumer rcases destructures ⟨hpos⟩ | ⟨hneg⟩.
open GoormaghtighQuadBridge GoormaghtighHensel GoormaghtighH2Spectral

namespace Lane1717PronicAssembly

/-- (y, kill side S, other side T), kill-side order. RuleA15 first
(15, swapped S>T at 156/1332), then hard13 (13), then gcd20 (20). -/
def mixed48KillTable : List (ℕ × ℕ × ℕ) :=
  [(156, 39, 4),
   (380, 4, 95),
   (420, 12, 35),
   (420, 15, 28),
   (552, 3, 184),
   (600, 3, 200),
   (756, 4, 189),
   (1056, 11, 96),
   (1332, 333, 4),
   (1560, 5, 312),
   (1640, 8, 205),
   (1892, 4, 473),
   (1980, 9, 220),
   (1980, 20, 99),
   (1980, 11, 180),
   (156, 3, 52),
   (380, 5, 76),
   (552, 8, 69),
   (600, 8, 75),
   (756, 7, 108),
   (1056, 3, 352),
   (1332, 9, 148),
   (1560, 8, 195),
   (1640, 5, 328),
   (1892, 11, 172),
   (1980, 4, 495),
   (1980, 36, 55),
   (1980, 5, 396),
   (132, 4, 33),
   (132, 3, 44),
   (240, 3, 80),
   (240, 5, 48),
   (420, 4, 105),
   (420, 3, 140),
   (420, 5, 84),
   (420, 7, 60),
   (812, 4, 203),
   (812, 7, 116),
   (1260, 4, 315),
   (1260, 9, 140),
   (1260, 5, 252),
   (1260, 20, 63),
   (1260, 7, 180),
   (1260, 28, 45),
   (1560, 3, 520),
   (1560, 24, 65),
   (1560, 15, 104),
   (1560, 13, 120)]

theorem mixed48KillTable_length : mixed48KillTable.length = 48 := by
  decide

theorem mixed48KillTable_wellformed :
    ∀ p ∈ mixed48KillTable,
      p.1 ∈ Lane1668Pronic.pronic16 ∧ p.2.1 * p.2.2 = p.1 := by
  decide

/-- The only two swapped kill sides in all 48 (both RuleA15). -/
theorem mixed48_swapped_exact :
    mixed48KillTable.filter (fun p => decide (p.2.2 < p.2.1)) =
      [(156, 39, 4), (1332, 333, 4)] := by
  decide

/-- Orientation data extraction must supply, kill-side order, pos sign. -/
structure MixedPosData (y S T x t : ℕ) where
  ht : 2 ≤ t
  hsol : ((y : ℤ) - 1) * (2 * (x : ℤ) + 1) ^ 2 + (3 * (y : ℤ) + 1)
      = 4 * (y : ℤ) ^ (2 * t)
  CA : ℤ
  CB : ℤ
  hCAp : (S : ℤ) ^ (2 * t) ∣ polyA y CA
  hCAc : (S : ℤ) ∣ CA - root0 y
  hCBp : (T : ℤ) ^ (2 * t) ∣ polyA y CB
  hCBc : (T : ℤ) ∣ CB - root0 y
  hA : (S : ℤ) ^ (2 * t) ∣ phi CA (gammaElt y x)
  hB : (T : ℤ) ^ (2 * t) ∣ phi (conjRoot y CB) (gammaElt y x)

/-- Orientation data, neg (conjugate) sign. -/
structure MixedNegData (y S T x t : ℕ) where
  ht : 2 ≤ t
  hsol : ((y : ℤ) - 1) * (2 * (x : ℤ) + 1) ^ 2 + (3 * (y : ℤ) + 1)
      = 4 * (y : ℤ) ^ (2 * t)
  CA : ℤ
  CB : ℤ
  hCAp : (S : ℤ) ^ (2 * t) ∣ polyA y CA
  hCAc : (S : ℤ) ∣ CA - root0 y
  hCBp : (T : ℤ) ^ (2 * t) ∣ polyA y CB
  hCBc : (T : ℤ) ∣ CB - root0 y
  hA : (S : ℤ) ^ (2 * t) ∣ phi (conjRoot y CA) (gammaElt y x)
  hB : (T : ℤ) ^ (2 * t) ∣ phi CB (gammaElt y x)

theorem mixed48_false_pos {y S T x t : ℕ}
    (hmem : (y, S, T) ∈ mixed48KillTable) (ht2520 : t % 2520 = 1)
    (h : MixedPosData y S T x t) : False := by
  simp only [mixed48KillTable, List.mem_cons, List.not_mem_nil,
    or_false] at hmem
  rcases hmem with heq | heq | heq | heq | heq | heq | heq | heq | heq | heq | heq | heq | heq | heq | heq | heq | heq | heq | heq | heq | heq | heq | heq | heq | heq | heq | heq | heq | heq | heq | heq | heq | heq | heq | heq | heq | heq | heq | heq | heq | heq | heq | heq | heq | heq | heq | heq | heq
  · obtain ⟨h1, h2⟩ := Prod.mk.inj heq
    obtain ⟨h2, h3⟩ := Prod.mk.inj h2
    subst h1; subst h2; subst h3
    exact Lane1697RuleA15.ruleA15_156_39_pos h.ht h.hsol h.CA h.CB h.hCAp h.hCAc h.hCBp h.hCBc h.hA h.hB
  · obtain ⟨h1, h2⟩ := Prod.mk.inj heq
    obtain ⟨h2, h3⟩ := Prod.mk.inj h2
    subst h1; subst h2; subst h3
    exact Lane1697RuleA15.ruleA15_380_4_pos h.ht h.hsol h.CA h.CB h.hCAp h.hCAc h.hCBp h.hCBc h.hA h.hB
  · obtain ⟨h1, h2⟩ := Prod.mk.inj heq
    obtain ⟨h2, h3⟩ := Prod.mk.inj h2
    subst h1; subst h2; subst h3
    exact Lane1697RuleA15.ruleA15_420_12_pos h.ht h.hsol h.CA h.CB h.hCAp h.hCAc h.hCBp h.hCBc h.hA h.hB
  · obtain ⟨h1, h2⟩ := Prod.mk.inj heq
    obtain ⟨h2, h3⟩ := Prod.mk.inj h2
    subst h1; subst h2; subst h3
    exact Lane1697RuleA15.ruleA15_420_15_pos h.ht h.hsol h.CA h.CB h.hCAp h.hCAc h.hCBp h.hCBc h.hA h.hB
  · obtain ⟨h1, h2⟩ := Prod.mk.inj heq
    obtain ⟨h2, h3⟩ := Prod.mk.inj h2
    subst h1; subst h2; subst h3
    exact Lane1697RuleA15.ruleA15_552_3_pos h.ht h.hsol h.CA h.CB h.hCAp h.hCAc h.hCBp h.hCBc h.hA h.hB
  · obtain ⟨h1, h2⟩ := Prod.mk.inj heq
    obtain ⟨h2, h3⟩ := Prod.mk.inj h2
    subst h1; subst h2; subst h3
    exact Lane1697RuleA15.ruleA15_600_3_pos h.ht h.hsol h.CA h.CB h.hCAp h.hCAc h.hCBp h.hCBc h.hA h.hB
  · obtain ⟨h1, h2⟩ := Prod.mk.inj heq
    obtain ⟨h2, h3⟩ := Prod.mk.inj h2
    subst h1; subst h2; subst h3
    exact Lane1697RuleA15.ruleA15_756_4_pos h.ht h.hsol h.CA h.CB h.hCAp h.hCAc h.hCBp h.hCBc h.hA h.hB
  · obtain ⟨h1, h2⟩ := Prod.mk.inj heq
    obtain ⟨h2, h3⟩ := Prod.mk.inj h2
    subst h1; subst h2; subst h3
    exact Lane1697RuleA15.ruleA15_1056_11_pos h.ht h.hsol h.CA h.CB h.hCAp h.hCAc h.hCBp h.hCBc h.hA h.hB
  · obtain ⟨h1, h2⟩ := Prod.mk.inj heq
    obtain ⟨h2, h3⟩ := Prod.mk.inj h2
    subst h1; subst h2; subst h3
    exact Lane1697RuleA15.ruleA15_1332_333_pos h.ht h.hsol h.CA h.CB h.hCAp h.hCAc h.hCBp h.hCBc h.hA h.hB
  · obtain ⟨h1, h2⟩ := Prod.mk.inj heq
    obtain ⟨h2, h3⟩ := Prod.mk.inj h2
    subst h1; subst h2; subst h3
    exact Lane1697RuleA15.ruleA15_1560_5_pos h.ht h.hsol h.CA h.CB h.hCAp h.hCAc h.hCBp h.hCBc h.hA h.hB
  · obtain ⟨h1, h2⟩ := Prod.mk.inj heq
    obtain ⟨h2, h3⟩ := Prod.mk.inj h2
    subst h1; subst h2; subst h3
    exact Lane1697RuleA15.ruleA15_1640_8_pos h.ht h.hsol h.CA h.CB h.hCAp h.hCAc h.hCBp h.hCBc h.hA h.hB
  · obtain ⟨h1, h2⟩ := Prod.mk.inj heq
    obtain ⟨h2, h3⟩ := Prod.mk.inj h2
    subst h1; subst h2; subst h3
    exact Lane1697RuleA15.ruleA15_1892_4_pos h.ht h.hsol h.CA h.CB h.hCAp h.hCAc h.hCBp h.hCBc h.hA h.hB
  · obtain ⟨h1, h2⟩ := Prod.mk.inj heq
    obtain ⟨h2, h3⟩ := Prod.mk.inj h2
    subst h1; subst h2; subst h3
    exact Lane1697RuleA15.ruleA15_1980_9_pos h.ht h.hsol h.CA h.CB h.hCAp h.hCAc h.hCBp h.hCBc h.hA h.hB
  · obtain ⟨h1, h2⟩ := Prod.mk.inj heq
    obtain ⟨h2, h3⟩ := Prod.mk.inj h2
    subst h1; subst h2; subst h3
    exact Lane1697RuleA15.ruleA15_1980_20_pos h.ht h.hsol h.CA h.CB h.hCAp h.hCAc h.hCBp h.hCBc h.hA h.hB
  · obtain ⟨h1, h2⟩ := Prod.mk.inj heq
    obtain ⟨h2, h3⟩ := Prod.mk.inj h2
    subst h1; subst h2; subst h3
    exact Lane1697RuleA15.ruleA15_1980_11_pos h.ht h.hsol h.CA h.CB h.hCAp h.hCAc h.hCBp h.hCBc h.hA h.hB
  · obtain ⟨h1, h2⟩ := Prod.mk.inj heq
    obtain ⟨h2, h3⟩ := Prod.mk.inj h2
    subst h1; subst h2; subst h3
    exact Lane1677Hard13.hard13_156_3_pos h.ht ht2520 h.hsol h.CA h.CB h.hCAp h.hCAc h.hCBp h.hCBc h.hA h.hB
  · obtain ⟨h1, h2⟩ := Prod.mk.inj heq
    obtain ⟨h2, h3⟩ := Prod.mk.inj h2
    subst h1; subst h2; subst h3
    exact Lane1677Hard13.hard13_380_5_pos h.ht ht2520 h.hsol h.CA h.CB h.hCAp h.hCAc h.hCBp h.hCBc h.hA h.hB
  · obtain ⟨h1, h2⟩ := Prod.mk.inj heq
    obtain ⟨h2, h3⟩ := Prod.mk.inj h2
    subst h1; subst h2; subst h3
    exact Lane1677Hard13.hard13_552_8_pos h.ht ht2520 h.hsol h.CA h.CB h.hCAp h.hCAc h.hCBp h.hCBc h.hA h.hB
  · obtain ⟨h1, h2⟩ := Prod.mk.inj heq
    obtain ⟨h2, h3⟩ := Prod.mk.inj h2
    subst h1; subst h2; subst h3
    exact Lane1677Hard13.hard13_600_8_pos h.ht ht2520 h.hsol h.CA h.CB h.hCAp h.hCAc h.hCBp h.hCBc h.hA h.hB
  · obtain ⟨h1, h2⟩ := Prod.mk.inj heq
    obtain ⟨h2, h3⟩ := Prod.mk.inj h2
    subst h1; subst h2; subst h3
    exact Lane1677Hard13.hard13_756_7_pos h.ht ht2520 h.hsol h.CA h.CB h.hCAp h.hCAc h.hCBp h.hCBc h.hA h.hB
  · obtain ⟨h1, h2⟩ := Prod.mk.inj heq
    obtain ⟨h2, h3⟩ := Prod.mk.inj h2
    subst h1; subst h2; subst h3
    exact Lane1677Hard13.hard13_1056_3_pos h.ht ht2520 h.hsol h.CA h.CB h.hCAp h.hCAc h.hCBp h.hCBc h.hA h.hB
  · obtain ⟨h1, h2⟩ := Prod.mk.inj heq
    obtain ⟨h2, h3⟩ := Prod.mk.inj h2
    subst h1; subst h2; subst h3
    exact Lane1677Hard13.hard13_1332_9_pos h.ht ht2520 h.hsol h.CA h.CB h.hCAp h.hCAc h.hCBp h.hCBc h.hA h.hB
  · obtain ⟨h1, h2⟩ := Prod.mk.inj heq
    obtain ⟨h2, h3⟩ := Prod.mk.inj h2
    subst h1; subst h2; subst h3
    exact Lane1677Hard13.hard13_1560_8_pos h.ht ht2520 h.hsol h.CA h.CB h.hCAp h.hCAc h.hCBp h.hCBc h.hA h.hB
  · obtain ⟨h1, h2⟩ := Prod.mk.inj heq
    obtain ⟨h2, h3⟩ := Prod.mk.inj h2
    subst h1; subst h2; subst h3
    exact Lane1677Hard13.hard13_1640_5_pos h.ht ht2520 h.hsol h.CA h.CB h.hCAp h.hCAc h.hCBp h.hCBc h.hA h.hB
  · obtain ⟨h1, h2⟩ := Prod.mk.inj heq
    obtain ⟨h2, h3⟩ := Prod.mk.inj h2
    subst h1; subst h2; subst h3
    exact Lane1677Hard13.hard13_1892_11_pos h.ht ht2520 h.hsol h.CA h.CB h.hCAp h.hCAc h.hCBp h.hCBc h.hA h.hB
  · obtain ⟨h1, h2⟩ := Prod.mk.inj heq
    obtain ⟨h2, h3⟩ := Prod.mk.inj h2
    subst h1; subst h2; subst h3
    exact Lane1677Hard13.hard13_1980_4_pos h.ht ht2520 h.hsol h.CA h.CB h.hCAp h.hCAc h.hCBp h.hCBc h.hA h.hB
  · obtain ⟨h1, h2⟩ := Prod.mk.inj heq
    obtain ⟨h2, h3⟩ := Prod.mk.inj h2
    subst h1; subst h2; subst h3
    exact Lane1677Hard13.hard13_1980_36_pos h.ht ht2520 h.hsol h.CA h.CB h.hCAp h.hCAc h.hCBp h.hCBc h.hA h.hB
  · obtain ⟨h1, h2⟩ := Prod.mk.inj heq
    obtain ⟨h2, h3⟩ := Prod.mk.inj h2
    subst h1; subst h2; subst h3
    exact Lane1677Hard13.hard13_1980_5_pos h.ht ht2520 h.hsol h.CA h.CB h.hCAp h.hCAc h.hCBp h.hCBc h.hA h.hB
  · obtain ⟨h1, h2⟩ := Prod.mk.inj heq
    obtain ⟨h2, h3⟩ := Prod.mk.inj h2
    subst h1; subst h2; subst h3
    exact Lane1707Gcd20.gcd20_132_4_pos h.ht ht2520 h.hsol h.CA h.CB h.hCAp h.hCAc h.hCBp h.hCBc h.hA h.hB
  · obtain ⟨h1, h2⟩ := Prod.mk.inj heq
    obtain ⟨h2, h3⟩ := Prod.mk.inj h2
    subst h1; subst h2; subst h3
    exact Lane1707Gcd20.gcd20_132_3_pos h.ht ht2520 h.hsol h.CA h.CB h.hCAp h.hCAc h.hCBp h.hCBc h.hA h.hB
  · obtain ⟨h1, h2⟩ := Prod.mk.inj heq
    obtain ⟨h2, h3⟩ := Prod.mk.inj h2
    subst h1; subst h2; subst h3
    exact Lane1707Gcd20.gcd20_240_3_pos h.ht ht2520 h.hsol h.CA h.CB h.hCAp h.hCAc h.hCBp h.hCBc h.hA h.hB
  · obtain ⟨h1, h2⟩ := Prod.mk.inj heq
    obtain ⟨h2, h3⟩ := Prod.mk.inj h2
    subst h1; subst h2; subst h3
    exact Lane1707Gcd20.gcd20_240_5_pos h.ht ht2520 h.hsol h.CA h.CB h.hCAp h.hCAc h.hCBp h.hCBc h.hA h.hB
  · obtain ⟨h1, h2⟩ := Prod.mk.inj heq
    obtain ⟨h2, h3⟩ := Prod.mk.inj h2
    subst h1; subst h2; subst h3
    exact Lane1707Gcd20.gcd20_420_4_pos h.ht ht2520 h.hsol h.CA h.CB h.hCAp h.hCAc h.hCBp h.hCBc h.hA h.hB
  · obtain ⟨h1, h2⟩ := Prod.mk.inj heq
    obtain ⟨h2, h3⟩ := Prod.mk.inj h2
    subst h1; subst h2; subst h3
    exact Lane1707Gcd20.gcd20_420_3_pos h.ht ht2520 h.hsol h.CA h.CB h.hCAp h.hCAc h.hCBp h.hCBc h.hA h.hB
  · obtain ⟨h1, h2⟩ := Prod.mk.inj heq
    obtain ⟨h2, h3⟩ := Prod.mk.inj h2
    subst h1; subst h2; subst h3
    exact Lane1707Gcd20.gcd20_420_5_pos h.ht ht2520 h.hsol h.CA h.CB h.hCAp h.hCAc h.hCBp h.hCBc h.hA h.hB
  · obtain ⟨h1, h2⟩ := Prod.mk.inj heq
    obtain ⟨h2, h3⟩ := Prod.mk.inj h2
    subst h1; subst h2; subst h3
    exact Lane1707Gcd20.gcd20_420_7_pos h.ht ht2520 h.hsol h.CA h.CB h.hCAp h.hCAc h.hCBp h.hCBc h.hA h.hB
  · obtain ⟨h1, h2⟩ := Prod.mk.inj heq
    obtain ⟨h2, h3⟩ := Prod.mk.inj h2
    subst h1; subst h2; subst h3
    exact Lane1707Gcd20.gcd20_812_4_pos h.ht ht2520 h.hsol h.CA h.CB h.hCAp h.hCAc h.hCBp h.hCBc h.hA h.hB
  · obtain ⟨h1, h2⟩ := Prod.mk.inj heq
    obtain ⟨h2, h3⟩ := Prod.mk.inj h2
    subst h1; subst h2; subst h3
    exact Lane1707Gcd20.gcd20_812_7_pos h.ht ht2520 h.hsol h.CA h.CB h.hCAp h.hCAc h.hCBp h.hCBc h.hA h.hB
  · obtain ⟨h1, h2⟩ := Prod.mk.inj heq
    obtain ⟨h2, h3⟩ := Prod.mk.inj h2
    subst h1; subst h2; subst h3
    exact Lane1707Gcd20.gcd20_1260_4_pos h.ht ht2520 h.hsol h.CA h.CB h.hCAp h.hCAc h.hCBp h.hCBc h.hA h.hB
  · obtain ⟨h1, h2⟩ := Prod.mk.inj heq
    obtain ⟨h2, h3⟩ := Prod.mk.inj h2
    subst h1; subst h2; subst h3
    exact Lane1707Gcd20.gcd20_1260_9_pos h.ht ht2520 h.hsol h.CA h.CB h.hCAp h.hCAc h.hCBp h.hCBc h.hA h.hB
  · obtain ⟨h1, h2⟩ := Prod.mk.inj heq
    obtain ⟨h2, h3⟩ := Prod.mk.inj h2
    subst h1; subst h2; subst h3
    exact Lane1707Gcd20.gcd20_1260_5_pos h.ht ht2520 h.hsol h.CA h.CB h.hCAp h.hCAc h.hCBp h.hCBc h.hA h.hB
  · obtain ⟨h1, h2⟩ := Prod.mk.inj heq
    obtain ⟨h2, h3⟩ := Prod.mk.inj h2
    subst h1; subst h2; subst h3
    exact Lane1707Gcd20.gcd20_1260_20_pos h.ht ht2520 h.hsol h.CA h.CB h.hCAp h.hCAc h.hCBp h.hCBc h.hA h.hB
  · obtain ⟨h1, h2⟩ := Prod.mk.inj heq
    obtain ⟨h2, h3⟩ := Prod.mk.inj h2
    subst h1; subst h2; subst h3
    exact Lane1707Gcd20.gcd20_1260_7_pos h.ht ht2520 h.hsol h.CA h.CB h.hCAp h.hCAc h.hCBp h.hCBc h.hA h.hB
  · obtain ⟨h1, h2⟩ := Prod.mk.inj heq
    obtain ⟨h2, h3⟩ := Prod.mk.inj h2
    subst h1; subst h2; subst h3
    exact Lane1707Gcd20.gcd20_1260_28_pos h.ht ht2520 h.hsol h.CA h.CB h.hCAp h.hCAc h.hCBp h.hCBc h.hA h.hB
  · obtain ⟨h1, h2⟩ := Prod.mk.inj heq
    obtain ⟨h2, h3⟩ := Prod.mk.inj h2
    subst h1; subst h2; subst h3
    exact Lane1707Gcd20.gcd20_1560_3_pos h.ht ht2520 h.hsol h.CA h.CB h.hCAp h.hCAc h.hCBp h.hCBc h.hA h.hB
  · obtain ⟨h1, h2⟩ := Prod.mk.inj heq
    obtain ⟨h2, h3⟩ := Prod.mk.inj h2
    subst h1; subst h2; subst h3
    exact Lane1707Gcd20.gcd20_1560_24_pos h.ht ht2520 h.hsol h.CA h.CB h.hCAp h.hCAc h.hCBp h.hCBc h.hA h.hB
  · obtain ⟨h1, h2⟩ := Prod.mk.inj heq
    obtain ⟨h2, h3⟩ := Prod.mk.inj h2
    subst h1; subst h2; subst h3
    exact Lane1707Gcd20.gcd20_1560_15_pos h.ht ht2520 h.hsol h.CA h.CB h.hCAp h.hCAc h.hCBp h.hCBc h.hA h.hB
  · obtain ⟨h1, h2⟩ := Prod.mk.inj heq
    obtain ⟨h2, h3⟩ := Prod.mk.inj h2
    subst h1; subst h2; subst h3
    exact Lane1707Gcd20.gcd20_1560_13_pos h.ht ht2520 h.hsol h.CA h.CB h.hCAp h.hCAc h.hCBp h.hCBc h.hA h.hB

theorem mixed48_false_neg {y S T x t : ℕ}
    (hmem : (y, S, T) ∈ mixed48KillTable) (ht2520 : t % 2520 = 1)
    (h : MixedNegData y S T x t) : False := by
  simp only [mixed48KillTable, List.mem_cons, List.not_mem_nil,
    or_false] at hmem
  rcases hmem with heq | heq | heq | heq | heq | heq | heq | heq | heq | heq | heq | heq | heq | heq | heq | heq | heq | heq | heq | heq | heq | heq | heq | heq | heq | heq | heq | heq | heq | heq | heq | heq | heq | heq | heq | heq | heq | heq | heq | heq | heq | heq | heq | heq | heq | heq | heq | heq
  · obtain ⟨h1, h2⟩ := Prod.mk.inj heq
    obtain ⟨h2, h3⟩ := Prod.mk.inj h2
    subst h1; subst h2; subst h3
    exact Lane1697RuleA15.ruleA15_156_39_neg h.ht h.hsol h.CA h.CB h.hCAp h.hCAc h.hCBp h.hCBc h.hA h.hB
  · obtain ⟨h1, h2⟩ := Prod.mk.inj heq
    obtain ⟨h2, h3⟩ := Prod.mk.inj h2
    subst h1; subst h2; subst h3
    exact Lane1697RuleA15.ruleA15_380_4_neg h.ht h.hsol h.CA h.CB h.hCAp h.hCAc h.hCBp h.hCBc h.hA h.hB
  · obtain ⟨h1, h2⟩ := Prod.mk.inj heq
    obtain ⟨h2, h3⟩ := Prod.mk.inj h2
    subst h1; subst h2; subst h3
    exact Lane1697RuleA15.ruleA15_420_12_neg h.ht h.hsol h.CA h.CB h.hCAp h.hCAc h.hCBp h.hCBc h.hA h.hB
  · obtain ⟨h1, h2⟩ := Prod.mk.inj heq
    obtain ⟨h2, h3⟩ := Prod.mk.inj h2
    subst h1; subst h2; subst h3
    exact Lane1697RuleA15.ruleA15_420_15_neg h.ht h.hsol h.CA h.CB h.hCAp h.hCAc h.hCBp h.hCBc h.hA h.hB
  · obtain ⟨h1, h2⟩ := Prod.mk.inj heq
    obtain ⟨h2, h3⟩ := Prod.mk.inj h2
    subst h1; subst h2; subst h3
    exact Lane1697RuleA15.ruleA15_552_3_neg h.ht h.hsol h.CA h.CB h.hCAp h.hCAc h.hCBp h.hCBc h.hA h.hB
  · obtain ⟨h1, h2⟩ := Prod.mk.inj heq
    obtain ⟨h2, h3⟩ := Prod.mk.inj h2
    subst h1; subst h2; subst h3
    exact Lane1697RuleA15.ruleA15_600_3_neg h.ht h.hsol h.CA h.CB h.hCAp h.hCAc h.hCBp h.hCBc h.hA h.hB
  · obtain ⟨h1, h2⟩ := Prod.mk.inj heq
    obtain ⟨h2, h3⟩ := Prod.mk.inj h2
    subst h1; subst h2; subst h3
    exact Lane1697RuleA15.ruleA15_756_4_neg h.ht h.hsol h.CA h.CB h.hCAp h.hCAc h.hCBp h.hCBc h.hA h.hB
  · obtain ⟨h1, h2⟩ := Prod.mk.inj heq
    obtain ⟨h2, h3⟩ := Prod.mk.inj h2
    subst h1; subst h2; subst h3
    exact Lane1697RuleA15.ruleA15_1056_11_neg h.ht h.hsol h.CA h.CB h.hCAp h.hCAc h.hCBp h.hCBc h.hA h.hB
  · obtain ⟨h1, h2⟩ := Prod.mk.inj heq
    obtain ⟨h2, h3⟩ := Prod.mk.inj h2
    subst h1; subst h2; subst h3
    exact Lane1697RuleA15.ruleA15_1332_333_neg h.ht h.hsol h.CA h.CB h.hCAp h.hCAc h.hCBp h.hCBc h.hA h.hB
  · obtain ⟨h1, h2⟩ := Prod.mk.inj heq
    obtain ⟨h2, h3⟩ := Prod.mk.inj h2
    subst h1; subst h2; subst h3
    exact Lane1697RuleA15.ruleA15_1560_5_neg h.ht h.hsol h.CA h.CB h.hCAp h.hCAc h.hCBp h.hCBc h.hA h.hB
  · obtain ⟨h1, h2⟩ := Prod.mk.inj heq
    obtain ⟨h2, h3⟩ := Prod.mk.inj h2
    subst h1; subst h2; subst h3
    exact Lane1697RuleA15.ruleA15_1640_8_neg h.ht h.hsol h.CA h.CB h.hCAp h.hCAc h.hCBp h.hCBc h.hA h.hB
  · obtain ⟨h1, h2⟩ := Prod.mk.inj heq
    obtain ⟨h2, h3⟩ := Prod.mk.inj h2
    subst h1; subst h2; subst h3
    exact Lane1697RuleA15.ruleA15_1892_4_neg h.ht h.hsol h.CA h.CB h.hCAp h.hCAc h.hCBp h.hCBc h.hA h.hB
  · obtain ⟨h1, h2⟩ := Prod.mk.inj heq
    obtain ⟨h2, h3⟩ := Prod.mk.inj h2
    subst h1; subst h2; subst h3
    exact Lane1697RuleA15.ruleA15_1980_9_neg h.ht h.hsol h.CA h.CB h.hCAp h.hCAc h.hCBp h.hCBc h.hA h.hB
  · obtain ⟨h1, h2⟩ := Prod.mk.inj heq
    obtain ⟨h2, h3⟩ := Prod.mk.inj h2
    subst h1; subst h2; subst h3
    exact Lane1697RuleA15.ruleA15_1980_20_neg h.ht h.hsol h.CA h.CB h.hCAp h.hCAc h.hCBp h.hCBc h.hA h.hB
  · obtain ⟨h1, h2⟩ := Prod.mk.inj heq
    obtain ⟨h2, h3⟩ := Prod.mk.inj h2
    subst h1; subst h2; subst h3
    exact Lane1697RuleA15.ruleA15_1980_11_neg h.ht h.hsol h.CA h.CB h.hCAp h.hCAc h.hCBp h.hCBc h.hA h.hB
  · obtain ⟨h1, h2⟩ := Prod.mk.inj heq
    obtain ⟨h2, h3⟩ := Prod.mk.inj h2
    subst h1; subst h2; subst h3
    exact Lane1677Hard13.hard13_156_3_neg h.ht ht2520 h.hsol h.CA h.CB h.hCAp h.hCAc h.hCBp h.hCBc h.hA h.hB
  · obtain ⟨h1, h2⟩ := Prod.mk.inj heq
    obtain ⟨h2, h3⟩ := Prod.mk.inj h2
    subst h1; subst h2; subst h3
    exact Lane1677Hard13.hard13_380_5_neg h.ht ht2520 h.hsol h.CA h.CB h.hCAp h.hCAc h.hCBp h.hCBc h.hA h.hB
  · obtain ⟨h1, h2⟩ := Prod.mk.inj heq
    obtain ⟨h2, h3⟩ := Prod.mk.inj h2
    subst h1; subst h2; subst h3
    exact Lane1677Hard13.hard13_552_8_neg h.ht ht2520 h.hsol h.CA h.CB h.hCAp h.hCAc h.hCBp h.hCBc h.hA h.hB
  · obtain ⟨h1, h2⟩ := Prod.mk.inj heq
    obtain ⟨h2, h3⟩ := Prod.mk.inj h2
    subst h1; subst h2; subst h3
    exact Lane1677Hard13.hard13_600_8_neg h.ht ht2520 h.hsol h.CA h.CB h.hCAp h.hCAc h.hCBp h.hCBc h.hA h.hB
  · obtain ⟨h1, h2⟩ := Prod.mk.inj heq
    obtain ⟨h2, h3⟩ := Prod.mk.inj h2
    subst h1; subst h2; subst h3
    exact Lane1677Hard13.hard13_756_7_neg h.ht ht2520 h.hsol h.CA h.CB h.hCAp h.hCAc h.hCBp h.hCBc h.hA h.hB
  · obtain ⟨h1, h2⟩ := Prod.mk.inj heq
    obtain ⟨h2, h3⟩ := Prod.mk.inj h2
    subst h1; subst h2; subst h3
    exact Lane1677Hard13.hard13_1056_3_neg h.ht ht2520 h.hsol h.CA h.CB h.hCAp h.hCAc h.hCBp h.hCBc h.hA h.hB
  · obtain ⟨h1, h2⟩ := Prod.mk.inj heq
    obtain ⟨h2, h3⟩ := Prod.mk.inj h2
    subst h1; subst h2; subst h3
    exact Lane1677Hard13.hard13_1332_9_neg h.ht ht2520 h.hsol h.CA h.CB h.hCAp h.hCAc h.hCBp h.hCBc h.hA h.hB
  · obtain ⟨h1, h2⟩ := Prod.mk.inj heq
    obtain ⟨h2, h3⟩ := Prod.mk.inj h2
    subst h1; subst h2; subst h3
    exact Lane1677Hard13.hard13_1560_8_neg h.ht ht2520 h.hsol h.CA h.CB h.hCAp h.hCAc h.hCBp h.hCBc h.hA h.hB
  · obtain ⟨h1, h2⟩ := Prod.mk.inj heq
    obtain ⟨h2, h3⟩ := Prod.mk.inj h2
    subst h1; subst h2; subst h3
    exact Lane1677Hard13.hard13_1640_5_neg h.ht ht2520 h.hsol h.CA h.CB h.hCAp h.hCAc h.hCBp h.hCBc h.hA h.hB
  · obtain ⟨h1, h2⟩ := Prod.mk.inj heq
    obtain ⟨h2, h3⟩ := Prod.mk.inj h2
    subst h1; subst h2; subst h3
    exact Lane1677Hard13.hard13_1892_11_neg h.ht ht2520 h.hsol h.CA h.CB h.hCAp h.hCAc h.hCBp h.hCBc h.hA h.hB
  · obtain ⟨h1, h2⟩ := Prod.mk.inj heq
    obtain ⟨h2, h3⟩ := Prod.mk.inj h2
    subst h1; subst h2; subst h3
    exact Lane1677Hard13.hard13_1980_4_neg h.ht ht2520 h.hsol h.CA h.CB h.hCAp h.hCAc h.hCBp h.hCBc h.hA h.hB
  · obtain ⟨h1, h2⟩ := Prod.mk.inj heq
    obtain ⟨h2, h3⟩ := Prod.mk.inj h2
    subst h1; subst h2; subst h3
    exact Lane1677Hard13.hard13_1980_36_neg h.ht ht2520 h.hsol h.CA h.CB h.hCAp h.hCAc h.hCBp h.hCBc h.hA h.hB
  · obtain ⟨h1, h2⟩ := Prod.mk.inj heq
    obtain ⟨h2, h3⟩ := Prod.mk.inj h2
    subst h1; subst h2; subst h3
    exact Lane1677Hard13.hard13_1980_5_neg h.ht ht2520 h.hsol h.CA h.CB h.hCAp h.hCAc h.hCBp h.hCBc h.hA h.hB
  · obtain ⟨h1, h2⟩ := Prod.mk.inj heq
    obtain ⟨h2, h3⟩ := Prod.mk.inj h2
    subst h1; subst h2; subst h3
    exact Lane1707Gcd20.gcd20_132_4_neg h.ht ht2520 h.hsol h.CA h.CB h.hCAp h.hCAc h.hCBp h.hCBc h.hA h.hB
  · obtain ⟨h1, h2⟩ := Prod.mk.inj heq
    obtain ⟨h2, h3⟩ := Prod.mk.inj h2
    subst h1; subst h2; subst h3
    exact Lane1707Gcd20.gcd20_132_3_neg h.ht ht2520 h.hsol h.CA h.CB h.hCAp h.hCAc h.hCBp h.hCBc h.hA h.hB
  · obtain ⟨h1, h2⟩ := Prod.mk.inj heq
    obtain ⟨h2, h3⟩ := Prod.mk.inj h2
    subst h1; subst h2; subst h3
    exact Lane1707Gcd20.gcd20_240_3_neg h.ht ht2520 h.hsol h.CA h.CB h.hCAp h.hCAc h.hCBp h.hCBc h.hA h.hB
  · obtain ⟨h1, h2⟩ := Prod.mk.inj heq
    obtain ⟨h2, h3⟩ := Prod.mk.inj h2
    subst h1; subst h2; subst h3
    exact Lane1707Gcd20.gcd20_240_5_neg h.ht ht2520 h.hsol h.CA h.CB h.hCAp h.hCAc h.hCBp h.hCBc h.hA h.hB
  · obtain ⟨h1, h2⟩ := Prod.mk.inj heq
    obtain ⟨h2, h3⟩ := Prod.mk.inj h2
    subst h1; subst h2; subst h3
    exact Lane1707Gcd20.gcd20_420_4_neg h.ht ht2520 h.hsol h.CA h.CB h.hCAp h.hCAc h.hCBp h.hCBc h.hA h.hB
  · obtain ⟨h1, h2⟩ := Prod.mk.inj heq
    obtain ⟨h2, h3⟩ := Prod.mk.inj h2
    subst h1; subst h2; subst h3
    exact Lane1707Gcd20.gcd20_420_3_neg h.ht ht2520 h.hsol h.CA h.CB h.hCAp h.hCAc h.hCBp h.hCBc h.hA h.hB
  · obtain ⟨h1, h2⟩ := Prod.mk.inj heq
    obtain ⟨h2, h3⟩ := Prod.mk.inj h2
    subst h1; subst h2; subst h3
    exact Lane1707Gcd20.gcd20_420_5_neg h.ht ht2520 h.hsol h.CA h.CB h.hCAp h.hCAc h.hCBp h.hCBc h.hA h.hB
  · obtain ⟨h1, h2⟩ := Prod.mk.inj heq
    obtain ⟨h2, h3⟩ := Prod.mk.inj h2
    subst h1; subst h2; subst h3
    exact Lane1707Gcd20.gcd20_420_7_neg h.ht ht2520 h.hsol h.CA h.CB h.hCAp h.hCAc h.hCBp h.hCBc h.hA h.hB
  · obtain ⟨h1, h2⟩ := Prod.mk.inj heq
    obtain ⟨h2, h3⟩ := Prod.mk.inj h2
    subst h1; subst h2; subst h3
    exact Lane1707Gcd20.gcd20_812_4_neg h.ht ht2520 h.hsol h.CA h.CB h.hCAp h.hCAc h.hCBp h.hCBc h.hA h.hB
  · obtain ⟨h1, h2⟩ := Prod.mk.inj heq
    obtain ⟨h2, h3⟩ := Prod.mk.inj h2
    subst h1; subst h2; subst h3
    exact Lane1707Gcd20.gcd20_812_7_neg h.ht ht2520 h.hsol h.CA h.CB h.hCAp h.hCAc h.hCBp h.hCBc h.hA h.hB
  · obtain ⟨h1, h2⟩ := Prod.mk.inj heq
    obtain ⟨h2, h3⟩ := Prod.mk.inj h2
    subst h1; subst h2; subst h3
    exact Lane1707Gcd20.gcd20_1260_4_neg h.ht ht2520 h.hsol h.CA h.CB h.hCAp h.hCAc h.hCBp h.hCBc h.hA h.hB
  · obtain ⟨h1, h2⟩ := Prod.mk.inj heq
    obtain ⟨h2, h3⟩ := Prod.mk.inj h2
    subst h1; subst h2; subst h3
    exact Lane1707Gcd20.gcd20_1260_9_neg h.ht ht2520 h.hsol h.CA h.CB h.hCAp h.hCAc h.hCBp h.hCBc h.hA h.hB
  · obtain ⟨h1, h2⟩ := Prod.mk.inj heq
    obtain ⟨h2, h3⟩ := Prod.mk.inj h2
    subst h1; subst h2; subst h3
    exact Lane1707Gcd20.gcd20_1260_5_neg h.ht ht2520 h.hsol h.CA h.CB h.hCAp h.hCAc h.hCBp h.hCBc h.hA h.hB
  · obtain ⟨h1, h2⟩ := Prod.mk.inj heq
    obtain ⟨h2, h3⟩ := Prod.mk.inj h2
    subst h1; subst h2; subst h3
    exact Lane1707Gcd20.gcd20_1260_20_neg h.ht ht2520 h.hsol h.CA h.CB h.hCAp h.hCAc h.hCBp h.hCBc h.hA h.hB
  · obtain ⟨h1, h2⟩ := Prod.mk.inj heq
    obtain ⟨h2, h3⟩ := Prod.mk.inj h2
    subst h1; subst h2; subst h3
    exact Lane1707Gcd20.gcd20_1260_7_neg h.ht ht2520 h.hsol h.CA h.CB h.hCAp h.hCAc h.hCBp h.hCBc h.hA h.hB
  · obtain ⟨h1, h2⟩ := Prod.mk.inj heq
    obtain ⟨h2, h3⟩ := Prod.mk.inj h2
    subst h1; subst h2; subst h3
    exact Lane1707Gcd20.gcd20_1260_28_neg h.ht ht2520 h.hsol h.CA h.CB h.hCAp h.hCAc h.hCBp h.hCBc h.hA h.hB
  · obtain ⟨h1, h2⟩ := Prod.mk.inj heq
    obtain ⟨h2, h3⟩ := Prod.mk.inj h2
    subst h1; subst h2; subst h3
    exact Lane1707Gcd20.gcd20_1560_3_neg h.ht ht2520 h.hsol h.CA h.CB h.hCAp h.hCAc h.hCBp h.hCBc h.hA h.hB
  · obtain ⟨h1, h2⟩ := Prod.mk.inj heq
    obtain ⟨h2, h3⟩ := Prod.mk.inj h2
    subst h1; subst h2; subst h3
    exact Lane1707Gcd20.gcd20_1560_24_neg h.ht ht2520 h.hsol h.CA h.CB h.hCAp h.hCAc h.hCBp h.hCBc h.hA h.hB
  · obtain ⟨h1, h2⟩ := Prod.mk.inj heq
    obtain ⟨h2, h3⟩ := Prod.mk.inj h2
    subst h1; subst h2; subst h3
    exact Lane1707Gcd20.gcd20_1560_15_neg h.ht ht2520 h.hsol h.CA h.CB h.hCAp h.hCAc h.hCBp h.hCBc h.hA h.hB
  · obtain ⟨h1, h2⟩ := Prod.mk.inj heq
    obtain ⟨h2, h3⟩ := Prod.mk.inj h2
    subst h1; subst h2; subst h3
    exact Lane1707Gcd20.gcd20_1560_13_neg h.ht ht2520 h.hsol h.CA h.CB h.hCAp h.hCAc h.hCBp h.hCBc h.hA h.hB

/-- The owed extraction, stated exactly (definition only, NOT supplied):
from a RawSol at a pronic16 base, either mixed48 orientation data in
kill-side order, or a remainder kill (aligned16 / k-split16, supplied
by the lane127_8/128_8 chain once checked) already giving False. -/
def Pronic16Extraction : Prop :=
  ∀ s : RawSol, s.y ∈ Lane1668Pronic.pronic16 →
    s.t % 2520 = 1 → 2521 ≤ s.t →
    (∃ S T, (s.y, S, T) ∈ mixed48KillTable ∧
      (Nonempty (MixedPosData s.y S T s.x s.t) ∨ Nonempty (MixedNegData s.y S T s.x s.t)))
    ∨ False

/-- Assembly consumer: extraction (owed) + 48 certs (UNCHECKED) =
shrunk pronic field.  Fields stay 5 until extraction is proved,
this shard checks EXIT:0, and the field is deleted at the use site. -/
theorem pronic16_large_t_of_extraction (H : Pronic16Extraction) :
    ∀ s : RawSol, s.y ∈ Lane1668Pronic.pronic16 →
      s.t % 2520 = 1 → 2521 ≤ s.t → False := by
  intro s hy hmod ht
  rcases H s hy hmod ht with ⟨S, T, hmem, hdata⟩ | hfalse
  · rcases hdata with hpos | hneg
    · obtain ⟨hpos⟩ := hpos; exact mixed48_false_pos hmem hmod hpos
    · obtain ⟨hneg⟩ := hneg; exact mixed48_false_neg hmem hmod hneg
  · exact hfalse

#print axioms mixed48KillTable_length
#print axioms mixed48_swapped_exact
#print axioms mixed48_false_pos
#print axioms mixed48_false_neg
#print axioms pronic16_large_t_of_extraction

end Lane1717PronicAssembly
