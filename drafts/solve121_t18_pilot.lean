/- solve121 t18 (lane122 + nested-assembly toy) (lane118 resplit, 2-line lemma fix) nodup_pi resplit: PILOT (no data). Validates lemma
   syntax/core names (List.map_cons, List.mem_map,
   List.pairwise_cons, List.mem_append, List.mem_cons_self/of_mem),
   decidable forall-mem bound decides, segment nodup decide,
   map-eq decide and predicate-append assembly, in seconds.
   Dispatch FIRST after commit; then c0; then c1-c7. -/
set_option maxRecDepth 10000

/-- Injective Nat code for a Bool row: seed 1, head is least
    significant bit, so bit j of the code is row[j] and the code
    determines length and every bit. -/
def code18 : List Bool → Nat
  | [] => 1
  | b :: r => (if b then 1 else 0) + 2 * code18 r

theorem code18_pos : ∀ r : List Bool, 0 < code18 r
  | [] => by simp [code18]
  | b :: r => by
      have ih := code18_pos r
      cases b <;> simp [code18] <;> omega

theorem code18_inj : ∀ {a b : List Bool}, code18 a = code18 b → a = b := by
  intro a
  induction a with
  | nil =>
      intro b h
      cases b with
      | nil => rfl
      | cons c bs =>
          have hp := code18_pos bs
          cases c <;> simp [code18] at h <;> omega
  | cons a as ih =>
      intro b h
      cases b with
      | nil =>
          have hp := code18_pos as
          cases a <;> simp [code18] at h <;> omega
      | cons c bs =>
          cases a with
          | false =>
              cases c with
              | false =>
                  simp [code18] at h
                  have h2 : code18 as = code18 bs := by omega
                  rw [ih h2]
              | true =>
                  simp [code18] at h
                  omega
          | true =>
              cases c with
              | false =>
                  simp [code18] at h
                  omega
              | true =>
                  simp [code18] at h
                  have h2 : code18 as = code18 bs := by omega
                  rw [ih h2]

theorem nodup_of_map_code18 {l : List (List Bool)} :
    (l.map code18).Nodup → l.Nodup := by
  induction l with
  | nil => intro _; exact List.Pairwise.nil
  | cons a l ih =>
      intro h
      rw [List.map_cons] at h
      obtain ⟨ha, hl⟩ := List.pairwise_cons.mp h
      exact List.Pairwise.cons
        (fun x hx hax =>
          ha _ (List.mem_map.mpr ⟨x, hx, rfl⟩) (congrArg code18 hax))
        (ih hl)

/-- Nodup of an append whose two sides are separated by a predicate:
    every left element satisfies p, no right element does. Here p is
    "bit j of the code is 0" for j = 24, 25 or 26. -/
theorem nodup_append_of_pred {p : Nat → Prop} {l1 l2 : List Nat}
    (h1 : ∀ a ∈ l1, p a) (h2 : ∀ b ∈ l2, ¬ p b)
    (n1 : l1.Nodup) (n2 : l2.Nodup) : (l1 ++ l2).Nodup := by
  revert h1 n1
  induction l1 with
  | nil => intro _ _; simpa using n2
  | cons a l ih =>
      intro h1 n1
      obtain ⟨ha, hl⟩ := List.pairwise_cons.mp n1
      have h1' : ∀ x ∈ l, p x :=
        fun x hx => h1 x (List.mem_cons_of_mem a hx)
      have hpa : p a := h1 a List.mem_cons_self
      refine List.Pairwise.cons ?_ (ih h1' hl)
      intro x hx hax
      subst hax
      have hx' : a ∈ l ++ l2 := hx
      rw [List.mem_append] at hx'
      cases hx' with
      | inl hx => exact ha a hx rfl
      | inr hx => exact h2 a hx hpa

-- Toy segments separated by bit 24, mimicking the data files.
def pilot_seg0 : List Nat := [0, 8]
def pilot_seg1 : List Nat := [16777216, 16777224]

theorem pilot_bound_l :
    ∀ a ∈ pilot_seg0, (a / 16777216) % 2 < 1 := by decide +kernel
theorem pilot_bound_r :
    ∀ a ∈ pilot_seg1, ¬ (a / 16777216) % 2 < 1 := by decide +kernel
theorem pilot_seg0_nodup : pilot_seg0.Nodup := by decide +kernel
theorem pilot_seg1_nodup : pilot_seg1.Nodup := by decide +kernel

theorem pilot_assembly : (pilot_seg0 ++ pilot_seg1).Nodup :=
  nodup_append_of_pred pilot_bound_l pilot_bound_r
    pilot_seg0_nodup pilot_seg1_nodup

-- Whole chain on toy rows: transfer + map-eq shape.
theorem lane118_pilot_example :
    ([[true, false], [false, true], [true, true]] :
      List (List Bool)).Nodup :=
  nodup_of_map_code18 (by decide +kernel)

theorem lane118_pilot_inj_example :
    code18 [true, false, true] ≠ code18 [false, false, true] := by
  decide +kernel
#print axioms nodup_append_of_pred
#print axioms pilot_assembly
#print axioms lane118_pilot_example
-- solve121: nested 2-level assembly toy (chunk shape): bit25
-- separates quads, bit26 separates pairs; typed have ascription.
def pilot_nseg0 : List Nat := [0]
def pilot_nseg1 : List Nat := [67108864]
def pilot_nseg2 : List Nat := [33554432]
def pilot_nseg3 : List Nat := [100663296]
theorem pilot_nbound_quad_l :
    ∀ a ∈ (pilot_nseg0 ++ pilot_nseg1), (a / 33554432) % 2 < 1 := by
  decide +kernel
theorem pilot_nbound_quad_r :
    ∀ a ∈ (pilot_nseg2 ++ pilot_nseg3), ¬ (a / 33554432) % 2 < 1 := by
  decide +kernel
theorem pilot_nbound_pair0_l :
    ∀ a ∈ pilot_nseg0, (a / 67108864) % 2 < 1 := by decide +kernel
theorem pilot_nbound_pair0_r :
    ∀ a ∈ pilot_nseg1, ¬ (a / 67108864) % 2 < 1 := by decide +kernel
theorem pilot_nbound_pair1_l :
    ∀ a ∈ pilot_nseg2, (a / 67108864) % 2 < 1 := by decide +kernel
theorem pilot_nbound_pair1_r :
    ∀ a ∈ pilot_nseg3, ¬ (a / 67108864) % 2 < 1 := by decide +kernel
theorem pilot_nseg0_nodup : pilot_nseg0.Nodup := by decide +kernel
theorem pilot_nseg1_nodup : pilot_nseg1.Nodup := by decide +kernel
theorem pilot_nseg2_nodup : pilot_nseg2.Nodup := by decide +kernel
theorem pilot_nseg3_nodup : pilot_nseg3.Nodup := by decide +kernel
theorem pilot_nested_assembly :
    ((pilot_nseg0 ++ pilot_nseg1) ++
      (pilot_nseg2 ++ pilot_nseg3)).Nodup := by
  have h : ((pilot_nseg0 ++ pilot_nseg1) ++
      (pilot_nseg2 ++ pilot_nseg3)).Nodup :=
    nodup_append_of_pred pilot_nbound_quad_l pilot_nbound_quad_r
      (nodup_append_of_pred pilot_nbound_pair0_l pilot_nbound_pair0_r
        pilot_nseg0_nodup pilot_nseg1_nodup)
      (nodup_append_of_pred pilot_nbound_pair1_l pilot_nbound_pair1_r
        pilot_nseg2_nodup pilot_nseg3_nodup)
  exact h
#print axioms pilot_nested_assembly
