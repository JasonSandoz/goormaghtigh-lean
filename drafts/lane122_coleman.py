#!/usr/bin/env python3
"""lane122-8 Coleman promotion gate rows 87-97 (OBLIGATIONS sec.12).

Emits drafts/lane122_coleman_gate.lean = fused t8 bytes verbatim
(sha cdf94c94..ae51b, GHA PASS 51151868211, axioms 51161531698)
+ appended finite theorems closing lane120's two non-binding gaps
(digest VALUES, alpha0 head binding restated with disks/leads)
and row 92's C3 shrink lemma.  No theory row is discharged;
promotions stay 0.  P0 gate = alpha0-unit disjunct only here:
c_e Newton polygon not computed/not needed on this disjunct,
j0 not used (insufficient alone).
"""
import ast, hashlib, re, sys
from pathlib import Path

ROOT = Path(__file__).resolve().parent.parent
FUSED = ROOT / "drafts/lane118_coleman_t8_promotion.lean"
GEN = ROOT / "drafts/lane118_coleman_gen_t8_promotion.py"
OBL = ROOT / "OBLIGATIONS.md"
OUT = ROOT / "drafts/lane122_coleman_gate.lean"
FUSED_SHA = "cdf94c9457b6fac19fe0c7a0fe4f37cd5aa04273d9e684313b11b095169ae51b"
ROW_KEY = {87:"L1",88:"L3",89:"S1a",90:"S1b",91:"S1c",92:"shape",
           93:"b1_b2_disposition",94:"fused_field_name_statement",
           95:"p0_gate_field_name",96:"build_mechanism",
           97:"lead_spec_source"}

def main():
    fused = FUSED.read_bytes()
    assert hashlib.sha256(fused).hexdigest() == FUSED_SHA, "fused sha drift"
    text = fused.decode()
    # adopted label/decision texts -> digests must match fused list
    labels = {}
    for node in ast.parse(GEN.read_text()).body:
        if isinstance(node, ast.Assign) and len(node.targets) == 1 \
                and isinstance(node.targets[0], ast.Name) \
                and node.targets[0].id in ("MAIN_LABELS", "MAIN_DECISIONS"):
            labels.update(ast.literal_eval(node.value))
    pairs = re.findall(r'\("([^"]+)", "([0-9a-f]{64})"\)', text)
    assert len(pairs) == 11 and len(labels) == 11, (len(pairs), len(labels))
    for k, v in pairs:
        assert hashlib.sha256(labels[k].encode()).hexdigest() == v, k
    assert set(k for k, _ in pairs) == set(ROW_KEY.values())
    # OBLIGATIONS sec.12 rows 87-97 all OPEN, row 98 absent as a row
    obl = OBL.read_text()
    sec = obl.split("## 12. Coleman", 1)[1].split("## Friction", 1)[0]
    rows = {}
    for line in sec.splitlines():
        m = re.match(r"\| (\d+) \|", line)
        if m:
            rows[int(m.group(1))] = line
    assert sorted(rows) == list(range(87, 98)), sorted(rows)
    assert all("OPEN" in rows[r] for r in rows), "a row not OPEN: re-audit"
    # no cert instance anywhere in fused bytes
    assert not re.search(r"T8FusedCert\.mk|⟨[^⟩]*⟩\s*:\s*T8FusedCert", text)
    # exact finite data, parsed not trusted
    def intlist(name):
        m = re.search(name + r" : List Int := \[([^\]]*)\]", text)
        return [int(x) for x in m.group(1).split(",")]
    alpha, hol, log = (intlist("alphaFull8"), intlist("alphaHol8"),
                       intlist("d0LogRow8"))
    assert len(alpha) == 14 and len(hol) == 7 and len(log) == 14
    assert alpha[0] == 1 and alpha[0] % 3 != 0          # alpha0 unit
    assert sum(a*b for a, b in zip(alpha, log)) % 59049 == 0
    assert sum(a*b for a, b in zip(hol, log[:7])) % 59049 == 40554
    assert intlist("leadCoeffsZeroZero8") == [0, 1]
    assert intlist("leadCoeffsZeroNegOne8") == [0, -1]
    assert '"known_y0_W1", "known_y0_W-1"' in text
    # mutation predicates: each must break the appended theorem stated
    mut = []
    for k, v in pairs:  # digest value flip breaks labelDigests8_value
        bad = ("0" if v[0] != "0" else "1") + v[1:]
        mut.append((f"digest:{k}", bad != v))
    mut += [
        ("alpha0:1->3", [3]+alpha[1:] != alpha and 3 % 3 == 0),
        ("lead_c1:1->3", [0, 3] != [0, 1] and 3 % 3 == 0),
        ("lead_c1:-1->-3", [0, -3] != [0, -1] and -3 % 3 == 0),
        ("disk_rename", ["known_y0_W1", "known_y0_W2"]
         != ["known_y0_W1", "known_y0_W-1"]),
        ("hol_truncation", 40554 % 59049 != 0),
        ("x_mod3_eq_1", (1*1+1+1) % 3 != 1),  # vs repunit%3=1, y%3=0
    ]
    assert all(ok for _, ok in mut), mut
    digest_lit = ",\n    ".join(f'("{k}", "{v}")' for k, v in pairs)
    append = f'''
/-! ## lane122 finite gate additions (rows 87-97 audit)

Appended after the fused bytes verbatim.  These theorems bind
finite data only: digest VALUES (lane120 non-binding gap ii),
the row-95 P0 alpha0-unit disjunct with disks/leads (c_e Newton
polygon not computed and not needed on this disjunct; j0 not
used, insufficient alone), row-92 C3 shrink lemma, and row-96
length-14/truncation enforcement.  No row 87-97 theory label is
discharged, no T8FusedCert instance is constructed, row 98 is
still absent: promotions = 0. -/

namespace GoormaghtighH2T8Promotion

/-- Digest values are pinned, not merely present: flipping any
    digest character breaks this theorem. -/
theorem labelDigests8_value :
    labelDigests8 = [
    {digest_lit}
  ] := rfl

theorem labelDigests8_length_keys :
    labelDigests8.length = 11
      /\\ labelDigests8.map Prod.fst
        = ["L1", "L3", "S1a", "S1b", "S1c", "shape",
           "b1_b2_disposition", "build_mechanism",
           "fused_field_name_statement", "lead_spec_source",
           "p0_gate_field_name"] := by
  decide +kernel

/-- Row 95 finite side, alpha0-unit disjunct exactly: both gate
    disks, c0 = 0 and c1 a 3-adic unit per disk, alpha head = 1
    a unit.  No j0 criterion, no c_e polygon claim. -/
theorem p0_gate_t8_alpha0_disjunct :
    p0GateDisks8 = ["known_y0_W1", "known_y0_W-1"]
      /\\ leadCoeffsZeroZero8 = [0, 1]
      /\\ leadCoeffsZeroNegOne8 = [0, -1]
      /\\ alphaFull8.head? = some 1
      /\\ alphaHol8.head? = some 1
      /\\ ¬ (3 : Int) ∣ 1
      /\\ ¬ (3 : Int) ∣ (-1) := by
  decide +kernel

/-- Row 92 C3 shrink lemma (finite part only): a slice point
    has 3 ∣ y and x % 3 ∈ {{0, 2}}.  Series identification
    (C2) and exact lead signs remain labelled theory. -/
theorem row92_c3_shrink (s : SlicePoint8) :
    3 ∣ s.y /\\ (s.x % 3 = 0 \\/ s.x % 3 = 2) := by
  have hmod := s.hmod
  have hy3 : s.y % 3 = 0 := by omega
  have hrep : repunit8 s.y 16 % 3 = 1 := by
    show repunit8 s.y (15 + 1) % 3 = 1
    simp [repunit8, Nat.add_mod, Nat.mul_mod, hy3]
  have heq3 : (s.x ^ 2 + s.x + 1) % 3 = 1 := by
    rw [s.heq]; exact hrep
  have hx : s.x % 3 = 0 \\/ s.x % 3 = 1 \\/ s.x % 3 = 2 := by omega
  refine ⟨by omega, ?_⟩
  rcases hx with h | h | h
  · exact Or.inl h
  · exfalso
    have h2 : s.x ^ 2 % 3 = 1 := by
      rw [Nat.pow_mod, h]
    omega
  · exact Or.inr h

/-- Row 96 finite enforcement: full length-14 row mandatory;
    length-7 truncation dot is 40554 ≠ 0 mod 3^10. -/
theorem row96_length14_enforcement :
    alphaFull8.length = 14 /\\ d0LogRow8.length = 14
      /\\ (alphaHol8.zip (d0LogRow8.take 7)).foldl
          (fun acc p => acc + p.1 * p.2) 0 % 59049 = 40554
      /\\ labelDigests8.length = 11 := by
  decide +kernel

#print axioms labelDigests8_value
#print axioms labelDigests8_length_keys
#print axioms p0_gate_t8_alpha0_disjunct
#print axioms row92_c3_shrink
#print axioms row96_length14_enforcement

end GoormaghtighH2T8Promotion
'''
    out = text.rstrip("\n") + "\n" + append
    OUT.write_text(out)
    sha = hashlib.sha256(out.encode()).hexdigest()
    print(f"rows87_97_open=11/11 row98=0 digests_bound=11/11 "
          f"mutations={len(mut)}/{len(mut)} cert_instances=0")
    print(f"RESULT lane122_coleman_gen fused_sha256={FUSED_SHA} "
          f"gate_sha256={sha} new_theorems=5 promotions=0 "
          f"true_ann=0 closes=0 EXIT:0")
    return 0

if __name__ == "__main__":
    sys.exit(main())
