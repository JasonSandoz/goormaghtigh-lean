/- lane124_9 t18 AS (assembly) wiring -- crack104d resplit target AS,
    lane_next_t18 merged-chunk plan, abstract form.

    WHAT THIS FILE IS: the list-algebra assembly that turns the
    banked/pending t18 enlarged-bridge rows into the two headline
    statements, with every not-yet-banked row as an explicit
    hypothesis.  No big literals, no `decide`, core only.

    WHAT IT IS NOT: a discharge of t18 cond2/shape.  Hypotheses:
    - `hA3`  core shape conjuncts 1-4 (`shape_t18_enlarged_core`,
      drafts/lane123_8_t18bridge.lean): emitted, on ref at 03f0dea,
      slot harvest PENDING by lane124_1 -- NOT claimed EXIT:0 here,
      and this lane does not dispatch it (dedupe).
    - `hB k` eq_chunk{k} : im18_{k} = pi18_{k}: banked EXIT:0 8/8
      (lane117_t18b), but in files that collide on `pi18_{k}` names,
      so they cannot be co-imported yet; merged namespaced chunk
      files (lane_next_t18 step 1) are still owed.  Hence hypotheses,
      not imports.
    - `hC k` shape_chunk{k}_lengths: banked EXIT:0 8/8
      (lane117_t18c); same name-collision caveat.
    - `hn k` nodup_pi_chunk{k}: banked EXIT:0 8/8 in code-segment
      form (lane122_t18, axioms [propext, Quot.sound]); same caveat.
    - `hb k` D cross-chunk predicate bounds (bits 23/22/19, see
      below): NOT emitted anywhere yet; Python-verified only
      (lane_next_t18).  These are the exact remaining D obligation:
      3 bound decides per merged chunk.
    - `hA2` cond1 and `hSpan`: A2 banked EXIT:0 (51174872995, 11s),
      A1 span assembly banked 4/4; re-exported here as hypotheses
      for the same co-import reason (core files redefine
      sigma/gamma names).
    Saturation (t18 ell=5, 11/11, lane123_4) and the enlarged-Gamma
    index-1 cond2-vacuity are NOT inputs to shape/cond2 list
    equality and have no Lean row; they belong to Coleman fusion /
    S1c consumption downstream.  Nothing here claims them.

    Canonical-def caveat (lane_next_t18): pi/im below are the tree
    concatenations of chunk lists, NOT proved equal to the monolith
    literals pi2Gamma18Enlarged/imSigma18 (that is a 2048-row
    decide, banned shape 50969258636).  When merged chunks land,
    these concat defs become canonical and S1c consumes them.

    Instantiation recipe once merged chunks + core land: apply
    `t18_as_bundle` with hA3 := shape_t18_enlarged_core (after
    lane124_1 banks its slot EXIT:0), hB/hC/hn from the namespaced
    chunk files, hb from the D bound decides in those files,
    hA2/hSpan from the core file; dispatch that file with
    repo_deps="<core> <chunk0> ... <chunk7>".  Until then
    closes=0 and t18 cond2 stays unquoted. -/

namespace Lane1249T18AS

/-- Nodup of an append separated by a predicate (generic form of
    lane122_t18 `nodup_append_of_pred`, there stated for Nat codes;
    here rows are `List Bool`, predicate is a code-bit test composed
    with the row code, supplied by the merged chunk files). -/
theorem nodup_append_of_pred {α : Type} {p : α → Prop} {l1 l2 : List α}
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

/-- ∀∈ over an append from ∀∈ over both sides. -/
theorem forall_append {α : Type} {p : α → Prop} {l1 l2 : List α}
    (h1 : ∀ a ∈ l1, p a) (h2 : ∀ a ∈ l2, p a) :
    ∀ a ∈ l1 ++ l2, p a := by
  intro a ha
  rw [List.mem_append] at ha
  cases ha with
  | inl ha => exact h1 a ha
  | inr ha => exact h2 a ha

/-- The D assembly tree: chunk nodups + separating-predicate bounds
    give global nodup of the tree concatenation.  Predicate roles
    (lane_next_t18, Python-verified on lane122 literals):
    `p23` separates pairs (0,1)(2,3)(4,5)(6,7) -- holds on even
    chunks, fails on odd; `p22` separates quads (01,23)(45,67) --
    holds on chunks 0,1,4,5; `p19` separates halves (0123,4567) --
    holds on chunks 0-3.  Bounds are stated per chunk (3 per chunk,
    the exact D obligation for the merged chunk files); quad/half
    bounds are derived by `forall_append`, no extra decides. -/
theorem nodup_tree {p19 p22 p23 : List Bool → Prop}
    {c0 c1 c2 c3 c4 c5 c6 c7 : List (List Bool)}
    (hn : c0.Nodup ∧ c1.Nodup ∧ c2.Nodup ∧ c3.Nodup ∧
          c4.Nodup ∧ c5.Nodup ∧ c6.Nodup ∧ c7.Nodup)
    (hb0 : (∀ a ∈ c0, p23 a) ∧ (∀ a ∈ c0, p22 a) ∧ (∀ a ∈ c0, p19 a))
    (hb1 : (∀ a ∈ c1, ¬ p23 a) ∧ (∀ a ∈ c1, p22 a) ∧ (∀ a ∈ c1, p19 a))
    (hb2 : (∀ a ∈ c2, p23 a) ∧ (∀ a ∈ c2, ¬ p22 a) ∧ (∀ a ∈ c2, p19 a))
    (hb3 : (∀ a ∈ c3, ¬ p23 a) ∧ (∀ a ∈ c3, ¬ p22 a) ∧ (∀ a ∈ c3, p19 a))
    (hb4 : (∀ a ∈ c4, p23 a) ∧ (∀ a ∈ c4, p22 a) ∧ (∀ a ∈ c4, ¬ p19 a))
    (hb5 : (∀ a ∈ c5, ¬ p23 a) ∧ (∀ a ∈ c5, p22 a) ∧ (∀ a ∈ c5, ¬ p19 a))
    (hb6 : (∀ a ∈ c6, p23 a) ∧ (∀ a ∈ c6, ¬ p22 a) ∧ (∀ a ∈ c6, ¬ p19 a))
    (hb7 : (∀ a ∈ c7, ¬ p23 a) ∧ (∀ a ∈ c7, ¬ p22 a) ∧ (∀ a ∈ c7, ¬ p19 a)) :
    (((c0 ++ c1) ++ (c2 ++ c3)) ++ ((c4 ++ c5) ++ (c6 ++ c7))).Nodup := by
  obtain ⟨hn0, hn1, hn2, hn3, hn4, hn5, hn6, hn7⟩ := hn
  have pair01 : (c0 ++ c1).Nodup :=
    nodup_append_of_pred hb0.1 hb1.1 hn0 hn1
  have pair23 : (c2 ++ c3).Nodup :=
    nodup_append_of_pred hb2.1 hb3.1 hn2 hn3
  have pair45 : (c4 ++ c5).Nodup :=
    nodup_append_of_pred hb4.1 hb5.1 hn4 hn5
  have pair67 : (c6 ++ c7).Nodup :=
    nodup_append_of_pred hb6.1 hb7.1 hn6 hn7
  have quad0123 : ((c0 ++ c1) ++ (c2 ++ c3)).Nodup :=
    nodup_append_of_pred
      (forall_append hb0.2.1 hb1.2.1)
      (forall_append hb2.2.1 hb3.2.1)
      pair01 pair23
  have quad4567 : ((c4 ++ c5) ++ (c6 ++ c7)).Nodup :=
    nodup_append_of_pred
      (forall_append hb4.2.1 hb5.2.1)
      (forall_append hb6.2.1 hb7.2.1)
      pair45 pair67
  exact nodup_append_of_pred
    (forall_append (forall_append hb0.2.2 hb1.2.2)
      (forall_append hb2.2.2 hb3.2.2))
    (forall_append (forall_append hb4.2.2 hb5.2.2)
      (forall_append hb6.2.2 hb7.2.2))
    quad0123 quad4567

/-- cond2 headline from B rows alone: tree-concat im = tree-concat
    pi by append congruence.  No decide. -/
theorem cond2_tree
    {pi0 pi1 pi2 pi3 pi4 pi5 pi6 pi7 : List (List Bool)}
    {im0 im1 im2 im3 im4 im5 im6 im7 : List (List Bool)}
    (hB : im0 = pi0 ∧ im1 = pi1 ∧ im2 = pi2 ∧ im3 = pi3 ∧
          im4 = pi4 ∧ im5 = pi5 ∧ im6 = pi6 ∧ im7 = pi7) :
    ((im0 ++ im1) ++ (im2 ++ im3)) ++ ((im4 ++ im5) ++ (im6 ++ im7)) =
    ((pi0 ++ pi1) ++ (pi2 ++ pi3)) ++ ((pi4 ++ pi5) ++ (pi6 ++ pi7)) := by
  obtain ⟨h0, h1, h2, h3, h4, h5, h6, h7⟩ := hB
  rw [h0, h1, h2, h3, h4, h5, h6, h7]

/-- Full AS bundle: A3 core shape (PENDING harvest, hypothesis) +
    C chunk lengths + B chunk equalities + chunk nodups + D bounds
    + A2 cond1 / A1 span re-export, giving the 9-conjunct shape for
    the tree-concat pi/im, the cond2 equality, and cond1/span
    unchanged.  `sigma`/`gamma`/`cond1`/`span` are abstract: at
    instantiation they are sigmaCols18 / gammaCoords18Enlarged and
    the exact monolith cond1/span statements over
    allCoeffs 11 / combo / zero37. -/
theorem t18_as_bundle
    {sigma gamma : List (List Bool)}
    {cond1 span : Prop}
    {p19 p22 p23 : List Bool → Prop}
    {pi0 pi1 pi2 pi3 pi4 pi5 pi6 pi7 : List (List Bool)}
    {im0 im1 im2 im3 im4 im5 im6 im7 : List (List Bool)}
    (hA3 : (∀ col ∈ sigma, col.length = 37) ∧ sigma.length = 11 ∧
           (∀ v ∈ gamma, v.length = 11) ∧ gamma.length = 11)
    (hA2 : cond1) (hSpan : span)
    (hB : im0 = pi0 ∧ im1 = pi1 ∧ im2 = pi2 ∧ im3 = pi3 ∧
          im4 = pi4 ∧ im5 = pi5 ∧ im6 = pi6 ∧ im7 = pi7)
    (hCpi : (∀ v ∈ pi0, v.length = 37) ∧ (∀ v ∈ pi1, v.length = 37) ∧
            (∀ v ∈ pi2, v.length = 37) ∧ (∀ v ∈ pi3, v.length = 37) ∧
            (∀ v ∈ pi4, v.length = 37) ∧ (∀ v ∈ pi5, v.length = 37) ∧
            (∀ v ∈ pi6, v.length = 37) ∧ (∀ v ∈ pi7, v.length = 37))
    (hCim : (∀ v ∈ im0, v.length = 37) ∧ (∀ v ∈ im1, v.length = 37) ∧
            (∀ v ∈ im2, v.length = 37) ∧ (∀ v ∈ im3, v.length = 37) ∧
            (∀ v ∈ im4, v.length = 37) ∧ (∀ v ∈ im5, v.length = 37) ∧
            (∀ v ∈ im6, v.length = 37) ∧ (∀ v ∈ im7, v.length = 37))
    (hLenPi : pi0.length = 256 ∧ pi1.length = 256 ∧ pi2.length = 256 ∧
              pi3.length = 256 ∧ pi4.length = 256 ∧ pi5.length = 256 ∧
              pi6.length = 256 ∧ pi7.length = 256)
    (hLenIm : im0.length = 256 ∧ im1.length = 256 ∧ im2.length = 256 ∧
              im3.length = 256 ∧ im4.length = 256 ∧ im5.length = 256 ∧
              im6.length = 256 ∧ im7.length = 256)
    (hn : pi0.Nodup ∧ pi1.Nodup ∧ pi2.Nodup ∧ pi3.Nodup ∧
          pi4.Nodup ∧ pi5.Nodup ∧ pi6.Nodup ∧ pi7.Nodup)
    (hb0 : (∀ a ∈ pi0, p23 a) ∧ (∀ a ∈ pi0, p22 a) ∧ (∀ a ∈ pi0, p19 a))
    (hb1 : (∀ a ∈ pi1, ¬ p23 a) ∧ (∀ a ∈ pi1, p22 a) ∧ (∀ a ∈ pi1, p19 a))
    (hb2 : (∀ a ∈ pi2, p23 a) ∧ (∀ a ∈ pi2, ¬ p22 a) ∧ (∀ a ∈ pi2, p19 a))
    (hb3 : (∀ a ∈ pi3, ¬ p23 a) ∧ (∀ a ∈ pi3, ¬ p22 a) ∧ (∀ a ∈ pi3, p19 a))
    (hb4 : (∀ a ∈ pi4, p23 a) ∧ (∀ a ∈ pi4, p22 a) ∧ (∀ a ∈ pi4, ¬ p19 a))
    (hb5 : (∀ a ∈ pi5, ¬ p23 a) ∧ (∀ a ∈ pi5, p22 a) ∧ (∀ a ∈ pi5, ¬ p19 a))
    (hb6 : (∀ a ∈ pi6, p23 a) ∧ (∀ a ∈ pi6, ¬ p22 a) ∧ (∀ a ∈ pi6, ¬ p19 a))
    (hb7 : (∀ a ∈ pi7, ¬ p23 a) ∧ (∀ a ∈ pi7, ¬ p22 a) ∧ (∀ a ∈ pi7, ¬ p19 a)) :
    ((∀ col ∈ sigma, col.length = 37) ∧ sigma.length = 11 ∧
     (∀ v ∈ gamma, v.length = 11) ∧ gamma.length = 11 ∧
     (∀ v ∈ ((pi0 ++ pi1) ++ (pi2 ++ pi3)) ++ ((pi4 ++ pi5) ++ (pi6 ++ pi7)),
        v.length = 37) ∧
     (((pi0 ++ pi1) ++ (pi2 ++ pi3)) ++ ((pi4 ++ pi5) ++ (pi6 ++ pi7))).length
        = 2048 ∧
     (((pi0 ++ pi1) ++ (pi2 ++ pi3)) ++ ((pi4 ++ pi5) ++ (pi6 ++ pi7))).Nodup ∧
     (∀ v ∈ ((im0 ++ im1) ++ (im2 ++ im3)) ++ ((im4 ++ im5) ++ (im6 ++ im7)),
        v.length = 37) ∧
     (((im0 ++ im1) ++ (im2 ++ im3)) ++ ((im4 ++ im5) ++ (im6 ++ im7))).length
        = 2048 ∧
     (((im0 ++ im1) ++ (im2 ++ im3)) ++ ((im4 ++ im5) ++ (im6 ++ im7))).Nodup) ∧
    (((im0 ++ im1) ++ (im2 ++ im3)) ++ ((im4 ++ im5) ++ (im6 ++ im7)) =
     ((pi0 ++ pi1) ++ (pi2 ++ pi3)) ++ ((pi4 ++ pi5) ++ (pi6 ++ pi7))) ∧
    cond1 ∧ span := by
  have hcond2 := cond2_tree hB
  have hnodupPi := nodup_tree hn hb0 hb1 hb2 hb3 hb4 hb5 hb6 hb7
  have hnodupIm :
      (((im0 ++ im1) ++ (im2 ++ im3)) ++ ((im4 ++ im5) ++ (im6 ++ im7))).Nodup := by
    rw [hcond2]; exact hnodupPi
  obtain ⟨hA3a, hA3b, hA3c, hA3d⟩ := hA3
  obtain ⟨hc0, hc1, hc2, hc3, hc4, hc5, hc6, hc7⟩ := hCpi
  obtain ⟨hd0, hd1, hd2, hd3, hd4, hd5, hd6, hd7⟩ := hCim
  obtain ⟨hl0, hl1, hl2, hl3, hl4, hl5, hl6, hl7⟩ := hLenPi
  obtain ⟨hm0, hm1, hm2, hm3, hm4, hm5, hm6, hm7⟩ := hLenIm
  refine ⟨⟨hA3a, hA3b, hA3c, hA3d, ?_, ?_, hnodupPi, ?_, ?_, hnodupIm⟩,
    hcond2, hA2, hSpan⟩
  · exact forall_append (forall_append (forall_append hc0 hc1)
      (forall_append hc2 hc3))
      (forall_append (forall_append hc4 hc5) (forall_append hc6 hc7))
  · simp [List.length_append, hl0, hl1, hl2, hl3, hl4, hl5, hl6, hl7]
  · exact forall_append (forall_append (forall_append hd0 hd1)
      (forall_append hd2 hd3))
      (forall_append (forall_append hd4 hd5) (forall_append hd6 hd7))
  · simp [List.length_append, hm0, hm1, hm2, hm3, hm4, hm5, hm6, hm7]

#print axioms nodup_tree
#print axioms cond2_tree
#print axioms t18_as_bundle

end Lane1249T18AS
