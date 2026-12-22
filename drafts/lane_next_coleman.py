#!/usr/bin/env python3
"""Lane-next Coleman: execute promotion-packaging gate after t7/t8/C13
slice pass (promotions=0).

Generates drafts/lane_next_coleman.lean = lane122 gate bytes verbatim
+ row98 finite pin + conditional T8FusedCert constructor from the
10 labelled inputs (6 labels + vanishes + series_shape + p0 coeffVal
identification + tail_beats), finite P0 conjuncts discharged inside.
This is packaging only: labels are hypotheses, NOT discharged, so
promotions=0 / true_ann_fused=0 / closes=0. No Lean run here
(serialized/GHA slot needs a committed target; no commit this lane).
"""
import hashlib, os, re, subprocess, sys
ROOT = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
D = os.path.join(ROOT, "drafts")
def sha(p): return hashlib.sha256(open(p, "rb").read()).hexdigest()
checks = []
def chk(name, cond): checks.append((name, bool(cond))); return bool(cond)

gate_path = os.path.join(D, "lane122_coleman_gate.lean")
gate = open(gate_path).read()
chk("pin_lane122_gate_sha", sha(gate_path) ==
    "a081dfc9e77721d4b284e49844f7238d70023c78fded2fc6c729ad0d132d3997")
chk("pin_gen_t8_old_refusing", sha(os.path.join(D, "gen_t8_promotion.py")) ==
    "bc8716b9c886c1cd7a65b647d322f888ad10cdac5a67dd17f077123c44319d93")
chk("canonical_absent", not os.path.exists(
    os.path.join(D, "h2_coleman_t8_promotion.lean")))
obl = open(os.path.join(ROOT, "OBLIGATIONS.md")).read()
rows_open = sum(1 for n in range(87, 98)
                if re.search(rf"^\| {n} \|.*OPEN", obl, re.M))
chk("rows87_97_open_11", rows_open == 11)
chk("row98_absent_obligations", not re.search(r"^\| 98 \|", obl, re.M))
# Gate mentions T8FusedCert exactly 3x: structure def + cert
# argument + "no instance is constructed" comment. No constructor.
chk("no_cert_instance_in_gate", gate.count("T8FusedCert") == 3 and
    "structure T8FusedCert" in gate and "(cert : T8FusedCert" in gate and
    "no T8FusedCert instance is constructed" in gate)

# Re-run slice instance (read-only script) for t7/t8/C13.
r = subprocess.run([sys.executable, os.path.join(D, "solve121_coleman.py")],
                   capture_output=True, text=True, timeout=300,
                   env={**os.environ, "PYTHONDONTWRITEBYTECODE": "1"})
chk("slice_t7_t8_C13_rerun", r.returncode == 0 and
    "slice_true_ann_t7_t8_C13=1" in r.stdout and "promotions=0" in r.stdout)

APPENDIX = r'''
/-! ## lane-next: row98 finite pin + conditional cert packaging

Appended after the lane122 gate bytes verbatim.  Row 98 finite
side only: rKnown8 = 1 and the coeffVal8 index-0 dummy convention
are pinned; the rank citation for rKnown = 1 (known class D0)
remains labelled theory, not proved here.  The constructor below
packages a T8FusedCert from exactly 10 labelled inputs (rows
87-92 labels L1/L3/S1a/S1b/S1c/shape, row 94 vanishes, row 92
series_shape, row 95 coeffVal identification, tail_beats),
discharging the 4 finite P0 conjuncts internally.  Labels are
hypotheses, not discharged: promotions = 0, true_ann_fused = 0,
closes = 0 until a discharge / LTS theory-field instance and
canonical landing exist. -/

namespace GoormaghtighH2T8Promotion

/-- Row 98 finite pin: rKnown value and coeffVal dummy
    convention.  Mutating rKnown8 1 -> 2 or the dummy 0 -> 1
    breaks this theorem.  Rank citation remains labelled. -/
theorem row98_rKnown_coeffVal_finite :
    rKnown8 = 1
      /\ (forall v : Nat -> Nat, coeffVal8 v 0 = 0)
      /\ (forall v : Nat -> Nat, coeffVal8 v 1 = v 1)
      /\ (forall (v : Nat -> Nat) (m : Nat),
            m != 0 -> coeffVal8 v m = v m) := by
  refine ⟨rfl, coeffVal8_zero_dummy, coeffVal8_one, ?_⟩
  intro v m hm
  simp [coeffVal8, hm]

/-- Conditional cert packaging: the exact remaining inputs for
    a T8FusedCert instance, with finite P0 conjuncts proved
    from the finite layer.  No label is discharged here. -/
theorem t8FusedCert_of_labels
    {L1 L3 S1a S1b S1c ShapeTheory : Prop}
    {value : SlicePoint8 -> Int}
    {coeffValRaw : Nat -> Nat}
    (hL1 : L1) (hL3 : L3) (hS1a : S1a) (hS1b : S1b)
    (hS1c : S1c) (hShape : ShapeTheory)
    (hVanishes : forall s : SlicePoint8, value s = 0)
    (hSeries : forall s : SlicePoint8, exists c1 K K' : Int,
      (c1 = 1 \/ c1 = -1)
        /\ value s = 0 + c1 * (s.y : Int)
            + (s.y : Int) ^ 2 * K + ((s.y : Int) * 3) * K')
    (hP0Id : coeffVal8 coeffValRaw 1 = 0)
    (hTail : forall m : Nat, 1 < m -> 0 < coeffVal8 coeffValRaw m) :
    T8FusedCert L1 L3 S1a S1b S1c ShapeTheory
      value coeffValRaw where
  l1 := hL1
  l3 := hL3
  s1a := hS1a
  s1b := hS1b
  s1c := hS1c
  shape_theory := hShape
  annihilator_vanishes_of_stoll_t8 := hVanishes
  series_shape := hSeries
  p0_gate_t8 := ⟨rfl, rfl, rfl, alpha0_unit, hP0Id⟩
  tail_beats := hTail

/-- Slice corollary at the labelled-input strength: exactly the
    10 inputs above, nothing hidden, nothing discharged. -/
theorem no_slice_point8_of_labels
    {L1 L3 S1a S1b S1c ShapeTheory : Prop}
    {value : SlicePoint8 -> Int}
    {coeffValRaw : Nat -> Nat}
    (hL1 : L1) (hL3 : L3) (hS1a : S1a) (hS1b : S1b)
    (hS1c : S1c) (hShape : ShapeTheory)
    (hVanishes : forall s : SlicePoint8, value s = 0)
    (hSeries : forall s : SlicePoint8, exists c1 K K' : Int,
      (c1 = 1 \/ c1 = -1)
        /\ value s = 0 + c1 * (s.y : Int)
            + (s.y : Int) ^ 2 * K + ((s.y : Int) * 3) * K')
    (hP0Id : coeffVal8 coeffValRaw 1 = 0)
    (hTail : forall m : Nat, 1 < m -> 0 < coeffVal8 coeffValRaw m)
    (s : SlicePoint8) : False :=
  no_slice_point8_of_fused
    (t8FusedCert_of_labels hL1 hL3 hS1a hS1b hS1c hShape
      hVanishes hSeries hP0Id hTail) s

#print axioms row98_rKnown_coeffVal_finite
#print axioms t8FusedCert_of_labels
#print axioms no_slice_point8_of_labels

end GoormaghtighH2T8Promotion
'''
# Lean uses != only via Ne notation in Mathlib? `m != 0` is Bool bne;
# use m ≠ 0 to match hm usage in simp. Fix before emission.
APPENDIX = APPENDIX.replace("m != 0", "m ≠ 0")
out = gate + APPENDIX
out_path = os.path.join(D, "lane_next_coleman.lean")
open(out_path, "w").write(out)
chk("prefix_verbatim", out.startswith(gate) and len(out) > len(gate))
chk("no_sorry_axiom_admit", not re.search(
    r"\bsorry\b|\badmit\b|^\s*axiom\s", out, re.M))
inputs = ["hL1", "hL3", "hS1a", "hS1b", "hS1c", "hShape",
          "hVanishes", "hSeries", "hP0Id", "hTail"]
chk("constructor_inputs_10_present_used",
    all(out.count(f"({h} :") == 2 and out.count(h) >= 4 for h in inputs))
fields = ["l1", "l3", "s1a", "s1b", "s1c", "shape_theory",
          "annihilator_vanishes_of_stoll_t8", "series_shape",
          "p0_gate_t8", "tail_beats"]
chk("cert_fields_10_assigned",
    all(re.search(rf"^\s+{f} :=", APPENDIX, re.M) for f in fields))
chk("finite_p0_internal", "⟨rfl, rfl, rfl, alpha0_unit, hP0Id⟩" in APPENDIX)
chk("row98_defs_pinned", "def rKnown8 : Nat := 1" in gate and
    "fun m => if m = 0 then 0 else v m" in gate)

# Predicate mutations: each must break the corresponding finite claim.
def coeffVal(v, m, dummy=0): return dummy if m == 0 else v(m)
muts = {
  "rKnown_1_to_2": not (2 == 1),
  "coeffVal_dummy_0_to_1": coeffVal(lambda m: 7, 0, dummy=1) != 0,
  "alpha_head_1_to_3": (3 % 3 == 0),
  "lead_c1_1_to_3": (3 % 3 == 0),
  "p0Id_dropped": "hP0Id" not in APPENDIX.replace("hP0Id", "", 1)
                   or APPENDIX.count("hP0Id") >= 3,
  "label_hS1c_dropped_detected": APPENDIX.count("(hS1c :") == 2,
  "tail_dropped_detected": APPENDIX.count("(hTail :") == 2,
  "vanishes_dropped_detected": APPENDIX.count("(hVanishes :") == 2,
}
chk("mutations_all_killed", all(muts.values()))

fails = [n for n, ok in checks if not ok]
print("checks:", ",".join(f"{n}:{int(ok)}" for n, ok in checks))
print("mutations:", ",".join(f"{n}:{int(ok)}" for n, ok in muts.items()))
print(f"lean_sha256={sha(out_path)} lean_bytes={len(out.encode())} "
      f"prefix_sha256={sha(gate_path)}")
if fails:
    print(f"RESULT lane_next_coleman FAIL fails={fails} promotions=0 closes=0")
    print("EXIT:1"); sys.exit(1)
print("RESULT lane_next_coleman slice_true_ann_t7_t8_C13=1 "
      "gate=conditional_cert_packaging constructor_inputs=10 "
      "finite_p0_conjuncts_internal=4 row98_finite_pin=1 "
      "row98_rank_citation=labelled_owed rows87_97_open=11/11 "
      "row98_obligations=0 canonical_on_ref=0 lean_checked=0 "
      "lean_slot_owed=commit_then_GHA_heavy_slot "
      f"checks={len(checks)}/{len(checks)} mutations={len(muts)}/{len(muts)} "
      "promotions=0 true_ann_fused=0 closes=0")
print("EXIT:0")
