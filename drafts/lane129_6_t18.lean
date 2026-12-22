/- lane129-6 t18 enlarged bridge: canonical pi<->gamma binding
    + bridge integration shard (next piece beyond S1c).

    State at emission: closes=0, delta_paid=t9 only, fields=6.
    Banked: cond2 tree form (lane125_6, run 51192864282 EXIT:0,
    cond2_t18_tree no axioms). Concrete S1c (lane127_4) is
    dispatch-ready NOT_RUN at emission; coordinator dispatches it
    this cycle -- this file does NOT duplicate that slot, it is
    the FOLLOW-ON target and imports lane127_4 as a repo_dep, so
    its slot also re-checks S1c as a dependency. t18 cond2 in
    S1c/bundle form is quotable only on a slot EXIT:0 + axioms
    gate for a target consuming it (lane127_4's own slot, or
    this file's slot via the dep chain); nothing here is quoted
    before then.

    Gap this closes (on EXIT:0): lane125_6's pi/im tree literals
    are canonical chunk concatenations, NOT proved to be the
    sigma/gamma enumerations. S1c consumption needs: a row is in
    piTree iff it is sigma(combo gamma c) for some coefficient
    vector c, and in imTree iff it is sigma(c). That is a
    MEMBERSHIP (set-level) binding, deliberately not list
    equality: the tree literals are sorted, the enumerations are
    in allCoeffs order, and the two lists differ as lists
    (mirror: lane129_6_t18.py). Membership + shape10 (length
    2048, Nodup, row length 37) is exactly what q-set/Y
    consumption uses; sorted order is NOT pinned, and neither
    are sigma/gamma entrywise: pi set = sigma(image gamma), so
    any surjective gamma / same-span sigma passes the set
    binding (mirror mutations). Entrywise identity rests on the
    imported A3 literals themselves + external artefact binding,
    not on this shard (see lane129_6_t18.md audit).

    Proof shape: 4 decide +kernel membership inclusions
    (2048 outer rows each, inner membership scan; same decide
    class as the banked span row), then pure list-logic
    composition with lane127_4's shape10/cond2-forall/cond1/span
    and lane125_6's cond2 tree equality. No 2048-row list
    equality decide, no sorry/native_decide, core only.
    If a decide times out/OOMs on slot: do not retry same shape;
    fallback is 8x256 chunking over pi18_k/im18_k (reverse
    direction) and coeff-prefix chunks (forward), priced in md.

    Dispatch (coordinator, after committing lane129_6_t18.*;
    all four deps already on ref at b456dad):
      gh workflow run heavy-slot.yml \
        --ref Goormaghtigh.goormaghtigh_conjecture.R1.H2 \
        -f kind=lean -f target=drafts/lane129_6_t18.lean \
        -f repo_deps="drafts/lane123_8_t18bridge.lean drafts/lane125_6_t18.lean drafts/lane126_4_t18.lean drafts/lane127_4_t18.lean" \
        -f inner_timeout_seconds=720 -f timeout_minutes=30
    repo_deps order audited: lane123_8 (sigma/gamma/combo/
    allCoeffs, no deps) -> lane125_6 (tree pi/im, no imports)
    -> lane126_4 (abstract S1c, no imports) -> lane127_4
    (imports the previous three). Accept: REPO_DEP EXIT:0 x4 +
    slot.log target/head/EXIT:0 + axioms subset of standard
    (propext/Quot.sound/Classical.choice), sorryAx = fail. -/
import drafts.lane123_8_t18bridge
import drafts.lane125_6_t18
import drafts.lane126_4_t18
import drafts.lane127_4_t18

set_option maxRecDepth 10000

namespace Lane1296T18

open GoormaghtighH2StollCond2

/-- Canonical pi enumeration: sigma after gamma, coefficients in
    allCoeffs order (first coordinate fastest). Not sorted. -/
def piEnum18 : List (List Bool) :=
  (allCoeffs 11).map
    (fun c => combo sigmaCols18 (combo gammaCoords18Enlarged c))

/-- Canonical im enumeration: sigma on all coefficient vectors. -/
def imEnum18 : List (List Bool) :=
  (allCoeffs 11).map (combo sigmaCols18)

/-- Every pi-enumeration row occurs in the pi tree literal. -/
theorem piEnum_subset_piTree :
    ∀ v ∈ piEnum18, v ∈ Lane1256T18.pi2Gamma18EnlargedTree := by
  decide +kernel

/-- Every pi tree row is a pi-enumeration row. -/
theorem piTree_subset_piEnum :
    ∀ v ∈ Lane1256T18.pi2Gamma18EnlargedTree, v ∈ piEnum18 := by
  decide +kernel

/-- Every im-enumeration row occurs in the im tree literal. -/
theorem imEnum_subset_imTree :
    ∀ v ∈ imEnum18, v ∈ Lane1256T18.imSigma18Tree := by
  decide +kernel

/-- Every im tree row is an im-enumeration row. -/
theorem imTree_subset_imEnum :
    ∀ v ∈ Lane1256T18.imSigma18Tree, v ∈ imEnum18 := by
  decide +kernel

/-- Canonical pi<->gamma binding, membership form. -/
theorem piTree_mem_iff_gamma :
    ∀ v : List Bool,
      v ∈ Lane1256T18.pi2Gamma18EnlargedTree ↔
      ∃ c ∈ allCoeffs 11,
        v = combo sigmaCols18 (combo gammaCoords18Enlarged c) := by
  intro v
  constructor
  · intro hv
    have h := piTree_subset_piEnum v hv
    rw [piEnum18, List.mem_map] at h
    obtain ⟨c, hc, hcv⟩ := h
    exact ⟨c, hc, hcv.symm⟩
  · rintro ⟨c, hc, rfl⟩
    apply piEnum_subset_piTree
    rw [piEnum18, List.mem_map]
    exact ⟨c, hc, rfl⟩

/-- Canonical im<->sigma binding, membership form. -/
theorem imTree_mem_iff_sigma :
    ∀ v : List Bool,
      v ∈ Lane1256T18.imSigma18Tree ↔
      ∃ c ∈ allCoeffs 11, v = combo sigmaCols18 c := by
  intro v
  constructor
  · intro hv
    have h := imTree_subset_imEnum v hv
    rw [imEnum18, List.mem_map] at h
    obtain ⟨c, hc, hcv⟩ := h
    exact ⟨c, hc, hcv.symm⟩
  · rintro ⟨c, hc, rfl⟩
    apply imEnum_subset_imTree
    rw [imEnum18, List.mem_map]
    exact ⟨c, hc, rfl⟩

/-- S1c consumption form: a q-set Y lies in im(sigma) iff every
    row of Y is sigma of a gamma combination. Uses cond2 tree
    equality to pass im -> pi, then the pi<->gamma binding. -/
theorem qset_mem_imTree_iff_gamma :
    ∀ Y : List (List Bool),
      (∀ y ∈ Y, y ∈ Lane1256T18.imSigma18Tree) ↔
      (∀ y ∈ Y, ∃ c ∈ allCoeffs 11,
        y = combo sigmaCols18 (combo gammaCoords18Enlarged c)) := by
  intro Y
  constructor
  · intro hY y hy
    have hpi : y ∈ Lane1256T18.pi2Gamma18EnlargedTree := by
      rw [← Lane1256T18.cond2_t18_tree]
      exact hY y hy
    exact (piTree_mem_iff_gamma y).mp hpi
  · intro hY y hy
    have hpi : y ∈ Lane1256T18.pi2Gamma18EnlargedTree :=
      (piTree_mem_iff_gamma y).mpr (hY y hy)
    rw [Lane1256T18.cond2_t18_tree]
    exact hpi

/-- Bridge integration: S1c concrete bundle (shape10, cond2
    tree, cond2 forall-q-set, cond1, span -- lane127_4/lane125_6)
    composed with the canonical pi/im bindings. This is the
    quotable t18 finite-layer package ON SLOT EXIT:0 + axioms;
    it does not close t18/H2 (saturation, Coleman fusion,
    delta_class, GRH label all downstream). closes=0. -/
theorem t18_bridge_integrated :=
  ⟨Lane1274T18.shape10_t18_concrete,
   Lane1256T18.cond2_t18_tree,
   Lane1274T18.cond2_t18_forall_qset,
   Lane1274T18.cond1_t18_enlarged,
   Lane1274T18.span_gamma_t18_enlarged_eq_univ,
   piTree_mem_iff_gamma,
   imTree_mem_iff_sigma,
   qset_mem_imTree_iff_gamma⟩

#print axioms piEnum_subset_piTree
#print axioms piTree_subset_piEnum
#print axioms imEnum_subset_imTree
#print axioms imTree_subset_imEnum
#print axioms piTree_mem_iff_gamma
#print axioms imTree_mem_iff_sigma
#print axioms qset_mem_imTree_iff_gamma
#print axioms t18_bridge_integrated

end Lane1296T18
