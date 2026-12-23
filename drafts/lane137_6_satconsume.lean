/-!
  lane137_6_satconsume.lean -- UNCHECKED (no local Lean this lane).
  Elementary hypothesis-map encoding for lane136_8 saturation 12/12.
  This is a MAP, not a discharge: the structures below name which
  gate takes saturation as a field.  No instance is constructed,
  no slice closes, promotions = 0.

  Reading: `Cond2Finite` (Stoll cond1/cond2 finite layer: ker sigma
  shape and Y cap im sigma <= pi2 Gamma, or vacuity im sigma =
  pi2 Gamma_enlarged) has NO saturation field -- cond2 production
  and vacuity consume none of rank/2-sat/Coleman-ell-sat
  (swarm110_saturation_pricing).  Route A S1c (Gamma = <D0>,
  Stoll Thm 2.1 saturation FORM) is a conclusion about i(P) lying
  in the saturation of <D0>, not the hypothesis Gamma cap ell*J(Q)
  = ell*Gamma; it is likewise not a consumer of lane136_8.
  The sole consumer is Route B Coleman fusion: annihilator
  primitivity / ortho_mod at precision against basis-Gamma logs
  needs index prime to Coleman ell, i.e. exact rank (a = r, ID
  label travels) AND ell-saturation of the SAME basis whose logs
  are annihilated (lane128_9 gate (iv)+Route B; lane132_7 Tier 2).
  Annihilator span over Q_ell needs only finite index.
-/

namespace Lane1376SatConsume

/-- Stoll finite layer.  Deliberately no saturation field. -/
structure Cond2Finite where
  cond1 : Prop
  cond2 : Prop

/-- Route B Coleman fusion gate at one slice, Coleman prime `ell`.
    Every field is a separate debt; saturation discharges only
    `sat_ell`, and only for the named basis. -/
structure RouteBGate (ell : Nat) where
  /-- Known basis spans J(Q) tensor Q: a = r (GRH/certify ID label
      is carried by whoever supplies this field). -/
  exact_rank : Prop
  /-- Gamma cap ell * J(Q) = ell * Gamma for the named basis. -/
  sat_ell : Prop
  /-- Logs of every basis generator computed and pinned. -/
  basis_logs : Prop
  /-- Ann intersection row + unit minor (gate + lift labels). -/
  ann_intersection : Prop

/-- Saturation is a Route B field, extractable only as itself:
    it implies none of the other Route B debts. -/
theorem routeB_sat {ell : Nat} (h : RouteBGate ell) : h.sat_ell :=
  h.sat_ell

/-- Integer core of primitivity transfer: if the index `n` of
    Gamma in J(Q) is prime to Coleman `ell` and `ell` divides
    `n * a` (a = pairing value, using n * P in Gamma), then
    `ell` divides `a`.  Without coprimality this fails
    (ell = n = a = 3), which is exactly the saturation debt.
    `Nat.Coprime.dvd_of_dvd_mul_left` is used in checked repo
    files (h2_t22_finite.lean). -/
theorem primitivity_transfer {ell n a : Nat}
    (hcop : Nat.Coprime ell n) (h : ell ∣ n * a) : ell ∣ a :=
  Nat.Coprime.dvd_of_dvd_mul_left hcop h

#print axioms routeB_sat
#print axioms primitivity_transfer

end Lane1376SatConsume
