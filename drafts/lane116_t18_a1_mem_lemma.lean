/- lane116 t18 A1 mem lemma: allCoeffs verbatim from
   drafts/swarm121_t18_core_span.lean; no data. -/
set_option maxRecDepth 10000

namespace GoormaghtighH2StollCond2

def allCoeffs : Nat → List (List Bool)
  | Nat.zero => [[]]
  | Nat.succ n =>
      (allCoeffs n).flatMap fun c => [false :: c, true :: c]


theorem mem_allCoeffs_of_length :
    ∀ (n : Nat) (d : List Bool), d.length = n → d ∈ allCoeffs n
  | 0, [], _ => by simp [allCoeffs]
  | 0, _ :: _, h => by simp at h
  | _ + 1, [], h => by simp at h
  | n + 1, b :: d, h => by
      have hd : d ∈ allCoeffs n :=
        mem_allCoeffs_of_length n d (by simpa using h)
      have hmem : b :: d ∈ (allCoeffs n).flatMap
          (fun c => [false :: c, true :: c]) :=
        List.mem_flatMap.mpr ⟨d, hd, by cases b <;> simp⟩
      simpa [allCoeffs] using hmem

end GoormaghtighH2StollCond2
