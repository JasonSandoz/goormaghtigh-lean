/- lane127-4 t18 bridge: concrete S1c instantiation (merged/S1c row).

    Diagnosis of GHA 51187581721 (slot.log downloaded to
    ~/workspace/gh_tmp/lane127_4/run51187581721/, byte-identical
    size to banked lane126_4 log): target was the redundant
    row-bit D form drafts/lane124_t18_d.lean, EXIT:1 in 3s,
    24x unknown `List.get?` in a core-only file. D is already
    DISCHARGED in code form (lane124_8, 51183717631 EXIT:0);
    that form is retired, not fixed. GHA 51189651898 is the
    assembly dep7b slot (lane126_5), not a t18 slot.

    This file is the fixed artefact for the owed merged/S1c row:
    it instantiates lane126_4's abstract S1c bundle with the
    concrete banked/pending rows, over ONE sigma/gamma copy.
    A3 (lane123_8), cond1 (swarm121_t18_cond1) and span
    (swarm121_t18_core_span) all declare the same defs under
    namespace GoormaghtighH2StollCond2, so co-importing all
    three would clash; instead import the A3 copy only and
    re-prove cond1/span verbatim over it (defs byte-identical
    across the three files, checked by lane127_4_t18.py; each
    decide is the same 2048-coeff enumeration banked EXIT:0
    in its own slot, A2 cond1 = 51174872995).
    AS rest + cond2 come from lane125_6 merged tree file
    (shape_t18_enlarged_tree_rest, cond2_t18_tree); until that
    file's slot is EXIT:0, t18 cond2 stays unquoted and this
    file is NOT_RUN. Canonical-def caveat unchanged: tree
    pi/im, not swarm111 monolith literals; pi<->gamma
    enumeration binding remains S1c-side. closes=0.

    Dispatch (coordinator, after committing lane125_6_t18.*,
    lane126_4_t18.* and this file; lane123_8 already on ref):
      gh workflow run heavy-slot.yml \
        --ref Goormaghtigh.goormaghtigh_conjecture.R1.H2 \
        -f kind=lean -f target=drafts/lane127_4_t18.lean \
        -f repo_deps="drafts/lane123_8_t18bridge.lean drafts/lane125_6_t18.lean drafts/lane126_4_t18.lean" \
        -f inner_timeout_seconds=720 -f timeout_minutes=30
    Accept: repo-deps.log REPO_DEP EXIT:0 x3 + slot.log
    target/head/EXIT:0 + axioms subset of standard, no sorryAx.
    This subsumes the separate lane125_6/lane126_4 slots for
    the S1c row (their theorems are built as repo_deps and
    consumed here); dispatching them separately is optional
    belt-and-braces, not required. -/
import drafts.lane123_8_t18bridge
import drafts.lane125_6_t18
import drafts.lane126_4_t18

set_option maxRecDepth 10000

namespace Lane1274T18

open GoormaghtighH2StollCond2

/-- cond1 re-proved over the A3 core copy; statement verbatim
    from swarm121_t18_cond1.lean (banked 51174872995 EXIT:0). -/
theorem cond1_t18_enlarged :
    ∀ c ∈ allCoeffs 11, combo sigmaCols18 c = zero37 →
      c ∈ (allCoeffs 11).map (combo gammaCoords18Enlarged) := by
  decide +kernel

/-- Span re-proved over the A3 core copy; statement verbatim
    from swarm121_t18_core_span.lean (A1, banked EXIT:0). -/
theorem span_gamma_t18_enlarged_eq_univ :
    ∀ c ∈ allCoeffs 11,
      c ∈ (allCoeffs 11).map (combo gammaCoords18Enlarged) := by
  decide +kernel

/-- Full 10-conjunct shape, concrete: A3 core (1-4) + AS tree
    rest (5-10), monolith order, tree pi/im. -/
theorem shape10_t18_concrete :
    (∀ col ∈ sigmaCols18, col.length = 37) ∧
    sigmaCols18.length = 11 ∧
    (∀ v ∈ gammaCoords18Enlarged, v.length = 11) ∧
    gammaCoords18Enlarged.length = 11 ∧
    (∀ v ∈ Lane1256T18.pi2Gamma18EnlargedTree, v.length = 37) ∧
    Lane1256T18.pi2Gamma18EnlargedTree.length = 2048 ∧
    Lane1256T18.pi2Gamma18EnlargedTree.Nodup ∧
    (∀ v ∈ Lane1256T18.imSigma18Tree, v.length = 37) ∧
    Lane1256T18.imSigma18Tree.length = 2048 ∧
    Lane1256T18.imSigma18Tree.Nodup :=
  Lane1264T18.shape10_of_core_rest
    shape_t18_enlarged_core
    Lane1256T18.shape_t18_enlarged_tree_rest

/-- cond2 for every q-set Y, concrete tree form (S1c layer). -/
theorem cond2_t18_forall_qset :
    ∀ Y : List (List Bool),
      (∀ y ∈ Y, y ∈ Lane1256T18.imSigma18Tree) ↔
      (∀ y ∈ Y, y ∈ Lane1256T18.pi2Gamma18EnlargedTree) :=
  fun Y => Lane1264T18.cond2_forall_qset_of_im_eq_pi
    Lane1256T18.cond2_t18_tree Y

/-- S1c bundle, concrete: shape10 ∧ cond2 ∧ cond2-forall-qset
    ∧ cond1 ∧ span, all rows concrete (no opaque Props). -/
theorem t18_s1c_concrete :=
  Lane1264T18.t18_s1c_bundle
    shape_t18_enlarged_core
    Lane1256T18.shape_t18_enlarged_tree_rest
    Lane1256T18.cond2_t18_tree
    cond1_t18_enlarged
    span_gamma_t18_enlarged_eq_univ

#print axioms cond1_t18_enlarged
#print axioms span_gamma_t18_enlarged_eq_univ
#print axioms shape10_t18_concrete
#print axioms cond2_t18_forall_qset
#print axioms t18_s1c_concrete

end Lane1274T18
