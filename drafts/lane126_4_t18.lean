/- lane126-4 t18 S1c instantiation chunk (abstract, core only).
    Inputs are hypotheses typed exactly as the banked/pending rows:
    A3 shape core conjuncts 1-4 (lane123_8, run 51182627109 EXIT:0),
    AS tree rest conjuncts 5-10 + cond2 tree equality (lane125_6
    merged AS, emitted, slot pending commit), cond1 (swarm121,
    51174872995 EXIT:0) and span (lane116 A1) as opaque Props.
    Output: the full 10-conjunct shape in monolith
    shape_t18_enlarged order (tree pi/im in place of monolith
    literals; canonical-def caveat of lane124_9/lane125_6 applies),
    cond2 equality, and cond2 for every q-set Y (S1c layer:
    pi2(Gamma_enlarged) = im(sigma) as lists, so any Y contained
    in im is contained in pi and conversely; q not computed,
    S1b not applicable).  No decide, no sorry, no native_decide.
    This does not discharge AS or close t18/H2: closes=0. -/

namespace Lane1264T18

/-- S1c q-set form of cond2 from list equality im = pi. -/
theorem cond2_forall_qset_of_im_eq_pi {im pi : List (List Bool)}
    (h : im = pi) (Y : List (List Bool)) :
    (∀ y ∈ Y, y ∈ im) ↔ (∀ y ∈ Y, y ∈ pi) := by
  constructor
  · intro hY y hy
    rw [← h]
    exact hY y hy
  · intro hY y hy
    rw [h]
    exact hY y hy

/-- Full 10-conjunct shape (monolith order) from A3 core (1-4)
    and AS tree rest (5-10). -/
theorem shape10_of_core_rest
    {sigmaCols18 gammaCoords18Enlarged piTree imTree :
      List (List Bool)}
    (hcore :
      (∀ col ∈ sigmaCols18, col.length = 37) ∧
      sigmaCols18.length = 11 ∧
      (∀ v ∈ gammaCoords18Enlarged, v.length = 11) ∧
      gammaCoords18Enlarged.length = 11)
    (hrest :
      (∀ v ∈ piTree, v.length = 37) ∧
      piTree.length = 2048 ∧
      piTree.Nodup ∧
      (∀ v ∈ imTree, v.length = 37) ∧
      imTree.length = 2048 ∧
      imTree.Nodup) :
    (∀ col ∈ sigmaCols18, col.length = 37) ∧
    sigmaCols18.length = 11 ∧
    (∀ v ∈ gammaCoords18Enlarged, v.length = 11) ∧
    gammaCoords18Enlarged.length = 11 ∧
    (∀ v ∈ piTree, v.length = 37) ∧
    piTree.length = 2048 ∧ piTree.Nodup ∧
    (∀ v ∈ imTree, v.length = 37) ∧
    imTree.length = 2048 ∧ imTree.Nodup :=
  ⟨hcore.1, hcore.2.1, hcore.2.2.1, hcore.2.2.2,
   hrest.1, hrest.2.1, hrest.2.2.1,
   hrest.2.2.2.1, hrest.2.2.2.2.1, hrest.2.2.2.2.2⟩

/-- S1c bundle: shape10 + cond2 + cond2-for-every-q-set,
    with cond1/span passed through as opaque banked Props. -/
theorem t18_s1c_bundle
    {sigmaCols18 gammaCoords18Enlarged piTree imTree :
      List (List Bool)}
    {Pcond1 Pspan : Prop}
    (hcore :
      (∀ col ∈ sigmaCols18, col.length = 37) ∧
      sigmaCols18.length = 11 ∧
      (∀ v ∈ gammaCoords18Enlarged, v.length = 11) ∧
      gammaCoords18Enlarged.length = 11)
    (hrest :
      (∀ v ∈ piTree, v.length = 37) ∧
      piTree.length = 2048 ∧
      piTree.Nodup ∧
      (∀ v ∈ imTree, v.length = 37) ∧
      imTree.length = 2048 ∧
      imTree.Nodup)
    (hcond2 : imTree = piTree)
    (hcond1 : Pcond1) (hspan : Pspan) :
    ((∀ col ∈ sigmaCols18, col.length = 37) ∧
     sigmaCols18.length = 11 ∧
     (∀ v ∈ gammaCoords18Enlarged, v.length = 11) ∧
     gammaCoords18Enlarged.length = 11 ∧
     (∀ v ∈ piTree, v.length = 37) ∧
     piTree.length = 2048 ∧ piTree.Nodup ∧
     (∀ v ∈ imTree, v.length = 37) ∧
     imTree.length = 2048 ∧ imTree.Nodup) ∧
    imTree = piTree ∧
    (∀ Y : List (List Bool),
      (∀ y ∈ Y, y ∈ imTree) ↔ (∀ y ∈ Y, y ∈ piTree)) ∧
    Pcond1 ∧ Pspan :=
  ⟨shape10_of_core_rest hcore hrest, hcond2,
   fun Y => cond2_forall_qset_of_im_eq_pi hcond2 Y,
   hcond1, hspan⟩

#print axioms cond2_forall_qset_of_im_eq_pi
#print axioms shape10_of_core_rest
#print axioms t18_s1c_bundle

end Lane1264T18
