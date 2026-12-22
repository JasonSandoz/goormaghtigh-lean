/- lane124-4 t18 D cross-chunk bridge (crack104d D, sortedness
   replaced by exact bit separation: chunk k rows all have
   bit23=k%2, bit22=(k/2)%2, bit19=k/4; verified in
   drafts/lane124_t18.py). Imports B0-B7 chunk modules only
   (repo_deps); no big literals, no decide over >256 rows.
   Global pi Nodup is hypothesis-form: chunk nodups are banked
   8/8 (lane122) but their files redefine pi18_k/code18, so they
   cannot be imported alongside B chunks; AS must supply h0-h7
   from merged chunk modules. im=pi global equality is closed
   here from eq_chunk0-7. -/
import drafts.lane114_t18_b0
import drafts.lane116_t18_b1
import drafts.lane116_t18_b2
import drafts.lane116_t18_b3
import drafts.lane116_t18_b4
import drafts.lane116_t18_b5
import drafts.lane116_t18_b6
import drafts.lane116_t18_b7

set_option maxRecDepth 10000

theorem lane124_nodup_append_of_pred {α : Type} {p : α → Prop}
    {l1 l2 : List α} (h1 : ∀ a ∈ l1, p a) (h2 : ∀ b ∈ l2, ¬ p b)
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

theorem lane124_bound_append {α : Type} {p : α → Prop}
    {l1 l2 : List α} (h1 : ∀ a ∈ l1, p a) (h2 : ∀ a ∈ l2, p a) :
    ∀ a ∈ l1 ++ l2, p a := by
  intro a ha
  have ha' : a ∈ l1 ++ l2 := ha
  rw [List.mem_append] at ha'
  cases ha' with
  | inl h => exact h1 a h
  | inr h => exact h2 a h

theorem lane124_bit0_23 : ∀ r ∈ pi18_0, r.get? 23 = some false := by
  decide +kernel
theorem lane124_bit0_22 : ∀ r ∈ pi18_0, r.get? 22 = some false := by
  decide +kernel
theorem lane124_bit0_19 : ∀ r ∈ pi18_0, r.get? 19 = some false := by
  decide +kernel
theorem lane124_bit1_23 : ∀ r ∈ pi18_1, ¬ r.get? 23 = some false := by
  decide +kernel
theorem lane124_bit1_22 : ∀ r ∈ pi18_1, r.get? 22 = some false := by
  decide +kernel
theorem lane124_bit1_19 : ∀ r ∈ pi18_1, r.get? 19 = some false := by
  decide +kernel
theorem lane124_bit2_23 : ∀ r ∈ pi18_2, r.get? 23 = some false := by
  decide +kernel
theorem lane124_bit2_22 : ∀ r ∈ pi18_2, ¬ r.get? 22 = some false := by
  decide +kernel
theorem lane124_bit2_19 : ∀ r ∈ pi18_2, r.get? 19 = some false := by
  decide +kernel
theorem lane124_bit3_23 : ∀ r ∈ pi18_3, ¬ r.get? 23 = some false := by
  decide +kernel
theorem lane124_bit3_22 : ∀ r ∈ pi18_3, ¬ r.get? 22 = some false := by
  decide +kernel
theorem lane124_bit3_19 : ∀ r ∈ pi18_3, r.get? 19 = some false := by
  decide +kernel
theorem lane124_bit4_23 : ∀ r ∈ pi18_4, r.get? 23 = some false := by
  decide +kernel
theorem lane124_bit4_22 : ∀ r ∈ pi18_4, r.get? 22 = some false := by
  decide +kernel
theorem lane124_bit4_19 : ∀ r ∈ pi18_4, ¬ r.get? 19 = some false := by
  decide +kernel
theorem lane124_bit5_23 : ∀ r ∈ pi18_5, ¬ r.get? 23 = some false := by
  decide +kernel
theorem lane124_bit5_22 : ∀ r ∈ pi18_5, r.get? 22 = some false := by
  decide +kernel
theorem lane124_bit5_19 : ∀ r ∈ pi18_5, ¬ r.get? 19 = some false := by
  decide +kernel
theorem lane124_bit6_23 : ∀ r ∈ pi18_6, r.get? 23 = some false := by
  decide +kernel
theorem lane124_bit6_22 : ∀ r ∈ pi18_6, ¬ r.get? 22 = some false := by
  decide +kernel
theorem lane124_bit6_19 : ∀ r ∈ pi18_6, ¬ r.get? 19 = some false := by
  decide +kernel
theorem lane124_bit7_23 : ∀ r ∈ pi18_7, ¬ r.get? 23 = some false := by
  decide +kernel
theorem lane124_bit7_22 : ∀ r ∈ pi18_7, ¬ r.get? 22 = some false := by
  decide +kernel
theorem lane124_bit7_19 : ∀ r ∈ pi18_7, ¬ r.get? 19 = some false := by
  decide +kernel

theorem lane124_nodup_pi_all_of_chunks (h0 : pi18_0.Nodup) (h1 : pi18_1.Nodup) (h2 : pi18_2.Nodup) (h3 : pi18_3.Nodup) (h4 : pi18_4.Nodup) (h5 : pi18_5.Nodup) (h6 : pi18_6.Nodup) (h7 : pi18_7.Nodup) :
    (((pi18_0 ++ pi18_1) ++ (pi18_2 ++ pi18_3)) ++ ((pi18_4 ++ pi18_5) ++ (pi18_6 ++ pi18_7))).Nodup :=
  (lane124_nodup_append_of_pred (lane124_bound_append (lane124_bound_append lane124_bit0_19 lane124_bit1_19) (lane124_bound_append lane124_bit2_19 lane124_bit3_19)) (lane124_bound_append (lane124_bound_append lane124_bit4_19 lane124_bit5_19) (lane124_bound_append lane124_bit6_19 lane124_bit7_19)) (lane124_nodup_append_of_pred (lane124_bound_append lane124_bit0_22 lane124_bit1_22) (lane124_bound_append lane124_bit2_22 lane124_bit3_22) (lane124_nodup_append_of_pred lane124_bit0_23 lane124_bit1_23 h0 h1) (lane124_nodup_append_of_pred lane124_bit2_23 lane124_bit3_23 h2 h3)) (lane124_nodup_append_of_pred (lane124_bound_append lane124_bit4_22 lane124_bit5_22) (lane124_bound_append lane124_bit6_22 lane124_bit7_22) (lane124_nodup_append_of_pred lane124_bit4_23 lane124_bit5_23 h4 h5) (lane124_nodup_append_of_pred lane124_bit6_23 lane124_bit7_23 h6 h7)))

theorem lane124_im_eq_pi_all :
    (((im18_0 ++ im18_1) ++ (im18_2 ++ im18_3)) ++ ((im18_4 ++ im18_5) ++ (im18_6 ++ im18_7))) = (((pi18_0 ++ pi18_1) ++ (pi18_2 ++ pi18_3)) ++ ((pi18_4 ++ pi18_5) ++ (pi18_6 ++ pi18_7))) := by
  rw [eq_chunk0, eq_chunk1, eq_chunk2, eq_chunk3, eq_chunk4,
    eq_chunk5, eq_chunk6, eq_chunk7]

theorem lane124_pi_lengths :
    pi18_0.length = 256 ∧ pi18_1.length = 256 ∧ pi18_2.length = 256 ∧ pi18_3.length = 256 ∧ pi18_4.length = 256 ∧ pi18_5.length = 256 ∧ pi18_6.length = 256 ∧ pi18_7.length = 256 := by
  decide +kernel

theorem lane124_pi_row_lengths :
    (∀ r ∈ pi18_0, r.length = 37) ∧ (∀ r ∈ pi18_1, r.length = 37) ∧ (∀ r ∈ pi18_2, r.length = 37) ∧ (∀ r ∈ pi18_3, r.length = 37) ∧ (∀ r ∈ pi18_4, r.length = 37) ∧ (∀ r ∈ pi18_5, r.length = 37) ∧ (∀ r ∈ pi18_6, r.length = 37) ∧ (∀ r ∈ pi18_7, r.length = 37) := by
  decide +kernel

#print axioms lane124_nodup_pi_all_of_chunks
#print axioms lane124_im_eq_pi_all
