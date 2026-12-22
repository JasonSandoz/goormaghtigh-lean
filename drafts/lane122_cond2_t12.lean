/-
  lane122 cond2 consumption split, t12 row alone (lane121 patch
  +474L split; NOT the 6442L monolith). Imports the verbatim venue
  slice drafts/lane122_cond2_prelude.lean via heavy-slot repo_deps
  and inserts the t12 enlarged row fragment verbatim inside
  namespace GoormaghtighH2StollCond2, exactly as the lane121 patch
  inserts it into the venue before its end-namespace line.
  Ceilings whole: tag=im_eq_pi2Gamma_enlarged, q_computed=0 vacuous
  enlarged, GRH=1, certify 0/0, isoUsed=depUsed=0,
  kerDim=kerDimUpper=7, s=kerDim=7, span 7/7, pi2=im sigma
  128=128, Stage-1 not true-annihilator, 5-saturation UNKNOWN;
  standalone slot 51156480742 EXIT:0. Never bare "t12 cond2=1".
  Wiring prep only: BridgeInputs unchanged (7), closes=0,
  delta_paid t9 only. S1a/S1c, Coleman logs, saturation,
  delta_class still owed. decide +kernel only.
-/
import drafts.lane122_cond2_prelude

namespace GoormaghtighH2StollCond2

-- lane119 t12 enlarged row fragment: insert inside namespace
-- GoormaghtighH2StollCond2 after the t18 enlarged section,
-- before `end GoormaghtighH2StollCond2`. Requires landed
-- sigmaCols12/sigmaD0_12/zero25 + helpers (reuse_sigma).
-- Header ceilings: see drafts/lane119_t12.lean.

/-! ## Enlarged Gamma: t12 (localDim 25, s = 7, kerSigmaDim = 0)
    tag = im_eq_pi2Gamma_enlarged, q_computed = 0; GRH-ambient,
    Stage-1 not true-annihilator (see header ceilings). Basis-only
    Gamma_enlarged = <D0, D3, D6, D7, D12, phi14_deg6,
    mumford_deg4>; non-basis D21,D23,D24 are
    relation/calibration checks, not generators. -/

/-- Basis coords of Gamma_enlarged at t12: D0, D3 (B/C, phi=2),
    D6 (C, phi=2), D7 (B, phi=6), D12 (C, phi=4),
    phi14_deg6 (Mumford deg 6, u|v^2-f_12 exact),
    mumford_deg4 (Mumford deg 4, u|v^2-f_12 exact);
    basis-only Gamma_enlarged, S1c wording in header. -/
def gammaCoords12Enlarged : List (List Bool) :=
  [
    [false, false, false, true, false, true, false],
    [false, true, false, false, false, false, true],
    [true, false, false, false, false, false, false],
    [true, false, true, true, false, true, true],
    [false, true, false, false, false, false, false],
    [true, false, false, false, true, true, true],
    [false, true, false, false, true, false, false]
  ]

/-- pi2(Gamma_enlarged) at t12: sorted enumeration,
    128 vectors of length 25. -/
def pi2Gamma12Enlarged : List (List Bool) :=
  [
    [false, false, false, false, false, false, false, false, false, false, false, false, false, false, false, false, false, false, false, false, false, false, false, false, false],
    [false, false, false, false, false, false, false, false, false, false, false, false, false, false, false, false, false, false, false, false, false, false, true, true, true],
    [false, false, false, false, false, false, false, false, false, false, false, false, false, false, false, false, false, false, false, false, false, true, false, false, true],
    [false, false, false, false, false, false, false, false, false, false, false, false, false, false, false, false, false, false, false, false, false, true, true, true, false],
    [false, false, false, false, false, false, false, false, false, false, false, false, false, false, false, false, false, false, false, false, true, false, false, true, true],
    [false, false, false, false, false, false, false, false, false, false, false, false, false, false, false, false, false, false, false, false, true, false, true, false, false],
    [false, false, false, false, false, false, false, false, false, false, false, false, false, false, false, false, false, false, false, false, true, true, false, true, false],
    [false, false, false, false, false, false, false, false, false, false, false, false, false, false, false, false, false, false, false, false, true, true, true, false, true],
    [false, false, false, false, false, false, false, false, false, false, false, false, false, false, false, false, false, false, false, true, false, false, false, true, false],
    [false, false, false, false, false, false, false, false, false, false, false, false, false, false, false, false, false, false, false, true, false, false, true, false, true],
    [false, false, false, false, false, false, false, false, false, false, false, false, false, false, false, false, false, false, false, true, false, true, false, true, true],
    [false, false, false, false, false, false, false, false, false, false, false, false, false, false, false, false, false, false, false, true, false, true, true, false, false],
    [false, false, false, false, false, false, false, false, false, false, false, false, false, false, false, false, false, false, false, true, true, false, false, false, true],
    [false, false, false, false, false, false, false, false, false, false, false, false, false, false, false, false, false, false, false, true, true, false, true, true, false],
    [false, false, false, false, false, false, false, false, false, false, false, false, false, false, false, false, false, false, false, true, true, true, false, false, false],
    [false, false, false, false, false, false, false, false, false, false, false, false, false, false, false, false, false, false, false, true, true, true, true, true, true],
    [false, false, false, false, false, false, false, false, false, false, false, false, false, false, false, false, false, false, true, false, false, false, false, false, true],
    [false, false, false, false, false, false, false, false, false, false, false, false, false, false, false, false, false, false, true, false, false, false, true, true, false],
    [false, false, false, false, false, false, false, false, false, false, false, false, false, false, false, false, false, false, true, false, false, true, false, false, false],
    [false, false, false, false, false, false, false, false, false, false, false, false, false, false, false, false, false, false, true, false, false, true, true, true, true],
    [false, false, false, false, false, false, false, false, false, false, false, false, false, false, false, false, false, false, true, false, true, false, false, true, false],
    [false, false, false, false, false, false, false, false, false, false, false, false, false, false, false, false, false, false, true, false, true, false, true, false, true],
    [false, false, false, false, false, false, false, false, false, false, false, false, false, false, false, false, false, false, true, false, true, true, false, true, true],
    [false, false, false, false, false, false, false, false, false, false, false, false, false, false, false, false, false, false, true, false, true, true, true, false, false],
    [false, false, false, false, false, false, false, false, false, false, false, false, false, false, false, false, false, false, true, true, false, false, false, true, true],
    [false, false, false, false, false, false, false, false, false, false, false, false, false, false, false, false, false, false, true, true, false, false, true, false, false],
    [false, false, false, false, false, false, false, false, false, false, false, false, false, false, false, false, false, false, true, true, false, true, false, true, false],
    [false, false, false, false, false, false, false, false, false, false, false, false, false, false, false, false, false, false, true, true, false, true, true, false, true],
    [false, false, false, false, false, false, false, false, false, false, false, false, false, false, false, false, false, false, true, true, true, false, false, false, false],
    [false, false, false, false, false, false, false, false, false, false, false, false, false, false, false, false, false, false, true, true, true, false, true, true, true],
    [false, false, false, false, false, false, false, false, false, false, false, false, false, false, false, false, false, false, true, true, true, true, false, false, true],
    [false, false, false, false, false, false, false, false, false, false, false, false, false, false, false, false, false, false, true, true, true, true, true, true, false],
    [false, false, false, false, false, false, false, false, false, false, false, false, false, false, false, true, true, false, false, false, false, false, false, false, true],
    [false, false, false, false, false, false, false, false, false, false, false, false, false, false, false, true, true, false, false, false, false, false, true, true, false],
    [false, false, false, false, false, false, false, false, false, false, false, false, false, false, false, true, true, false, false, false, false, true, false, false, false],
    [false, false, false, false, false, false, false, false, false, false, false, false, false, false, false, true, true, false, false, false, false, true, true, true, true],
    [false, false, false, false, false, false, false, false, false, false, false, false, false, false, false, true, true, false, false, false, true, false, false, true, false],
    [false, false, false, false, false, false, false, false, false, false, false, false, false, false, false, true, true, false, false, false, true, false, true, false, true],
    [false, false, false, false, false, false, false, false, false, false, false, false, false, false, false, true, true, false, false, false, true, true, false, true, true],
    [false, false, false, false, false, false, false, false, false, false, false, false, false, false, false, true, true, false, false, false, true, true, true, false, false],
    [false, false, false, false, false, false, false, false, false, false, false, false, false, false, false, true, true, false, false, true, false, false, false, true, true],
    [false, false, false, false, false, false, false, false, false, false, false, false, false, false, false, true, true, false, false, true, false, false, true, false, false],
    [false, false, false, false, false, false, false, false, false, false, false, false, false, false, false, true, true, false, false, true, false, true, false, true, false],
    [false, false, false, false, false, false, false, false, false, false, false, false, false, false, false, true, true, false, false, true, false, true, true, false, true],
    [false, false, false, false, false, false, false, false, false, false, false, false, false, false, false, true, true, false, false, true, true, false, false, false, false],
    [false, false, false, false, false, false, false, false, false, false, false, false, false, false, false, true, true, false, false, true, true, false, true, true, true],
    [false, false, false, false, false, false, false, false, false, false, false, false, false, false, false, true, true, false, false, true, true, true, false, false, true],
    [false, false, false, false, false, false, false, false, false, false, false, false, false, false, false, true, true, false, false, true, true, true, true, true, false],
    [false, false, false, false, false, false, false, false, false, false, false, false, false, false, false, true, true, false, true, false, false, false, false, false, false],
    [false, false, false, false, false, false, false, false, false, false, false, false, false, false, false, true, true, false, true, false, false, false, true, true, true],
    [false, false, false, false, false, false, false, false, false, false, false, false, false, false, false, true, true, false, true, false, false, true, false, false, true],
    [false, false, false, false, false, false, false, false, false, false, false, false, false, false, false, true, true, false, true, false, false, true, true, true, false],
    [false, false, false, false, false, false, false, false, false, false, false, false, false, false, false, true, true, false, true, false, true, false, false, true, true],
    [false, false, false, false, false, false, false, false, false, false, false, false, false, false, false, true, true, false, true, false, true, false, true, false, false],
    [false, false, false, false, false, false, false, false, false, false, false, false, false, false, false, true, true, false, true, false, true, true, false, true, false],
    [false, false, false, false, false, false, false, false, false, false, false, false, false, false, false, true, true, false, true, false, true, true, true, false, true],
    [false, false, false, false, false, false, false, false, false, false, false, false, false, false, false, true, true, false, true, true, false, false, false, true, false],
    [false, false, false, false, false, false, false, false, false, false, false, false, false, false, false, true, true, false, true, true, false, false, true, false, true],
    [false, false, false, false, false, false, false, false, false, false, false, false, false, false, false, true, true, false, true, true, false, true, false, true, true],
    [false, false, false, false, false, false, false, false, false, false, false, false, false, false, false, true, true, false, true, true, false, true, true, false, false],
    [false, false, false, false, false, false, false, false, false, false, false, false, false, false, false, true, true, false, true, true, true, false, false, false, true],
    [false, false, false, false, false, false, false, false, false, false, false, false, false, false, false, true, true, false, true, true, true, false, true, true, false],
    [false, false, false, false, false, false, false, false, false, false, false, false, false, false, false, true, true, false, true, true, true, true, false, false, false],
    [false, false, false, false, false, false, false, false, false, false, false, false, false, false, false, true, true, false, true, true, true, true, true, true, true],
    [false, false, false, false, false, false, false, false, false, false, false, false, false, true, false, false, false, false, false, false, false, false, false, false, false],
    [false, false, false, false, false, false, false, false, false, false, false, false, false, true, false, false, false, false, false, false, false, false, true, true, true],
    [false, false, false, false, false, false, false, false, false, false, false, false, false, true, false, false, false, false, false, false, false, true, false, false, true],
    [false, false, false, false, false, false, false, false, false, false, false, false, false, true, false, false, false, false, false, false, false, true, true, true, false],
    [false, false, false, false, false, false, false, false, false, false, false, false, false, true, false, false, false, false, false, false, true, false, false, true, true],
    [false, false, false, false, false, false, false, false, false, false, false, false, false, true, false, false, false, false, false, false, true, false, true, false, false],
    [false, false, false, false, false, false, false, false, false, false, false, false, false, true, false, false, false, false, false, false, true, true, false, true, false],
    [false, false, false, false, false, false, false, false, false, false, false, false, false, true, false, false, false, false, false, false, true, true, true, false, true],
    [false, false, false, false, false, false, false, false, false, false, false, false, false, true, false, false, false, false, false, true, false, false, false, true, false],
    [false, false, false, false, false, false, false, false, false, false, false, false, false, true, false, false, false, false, false, true, false, false, true, false, true],
    [false, false, false, false, false, false, false, false, false, false, false, false, false, true, false, false, false, false, false, true, false, true, false, true, true],
    [false, false, false, false, false, false, false, false, false, false, false, false, false, true, false, false, false, false, false, true, false, true, true, false, false],
    [false, false, false, false, false, false, false, false, false, false, false, false, false, true, false, false, false, false, false, true, true, false, false, false, true],
    [false, false, false, false, false, false, false, false, false, false, false, false, false, true, false, false, false, false, false, true, true, false, true, true, false],
    [false, false, false, false, false, false, false, false, false, false, false, false, false, true, false, false, false, false, false, true, true, true, false, false, false],
    [false, false, false, false, false, false, false, false, false, false, false, false, false, true, false, false, false, false, false, true, true, true, true, true, true],
    [false, false, false, false, false, false, false, false, false, false, false, false, false, true, false, false, false, false, true, false, false, false, false, false, true],
    [false, false, false, false, false, false, false, false, false, false, false, false, false, true, false, false, false, false, true, false, false, false, true, true, false],
    [false, false, false, false, false, false, false, false, false, false, false, false, false, true, false, false, false, false, true, false, false, true, false, false, false],
    [false, false, false, false, false, false, false, false, false, false, false, false, false, true, false, false, false, false, true, false, false, true, true, true, true],
    [false, false, false, false, false, false, false, false, false, false, false, false, false, true, false, false, false, false, true, false, true, false, false, true, false],
    [false, false, false, false, false, false, false, false, false, false, false, false, false, true, false, false, false, false, true, false, true, false, true, false, true],
    [false, false, false, false, false, false, false, false, false, false, false, false, false, true, false, false, false, false, true, false, true, true, false, true, true],
    [false, false, false, false, false, false, false, false, false, false, false, false, false, true, false, false, false, false, true, false, true, true, true, false, false],
    [false, false, false, false, false, false, false, false, false, false, false, false, false, true, false, false, false, false, true, true, false, false, false, true, true],
    [false, false, false, false, false, false, false, false, false, false, false, false, false, true, false, false, false, false, true, true, false, false, true, false, false],
    [false, false, false, false, false, false, false, false, false, false, false, false, false, true, false, false, false, false, true, true, false, true, false, true, false],
    [false, false, false, false, false, false, false, false, false, false, false, false, false, true, false, false, false, false, true, true, false, true, true, false, true],
    [false, false, false, false, false, false, false, false, false, false, false, false, false, true, false, false, false, false, true, true, true, false, false, false, false],
    [false, false, false, false, false, false, false, false, false, false, false, false, false, true, false, false, false, false, true, true, true, false, true, true, true],
    [false, false, false, false, false, false, false, false, false, false, false, false, false, true, false, false, false, false, true, true, true, true, false, false, true],
    [false, false, false, false, false, false, false, false, false, false, false, false, false, true, false, false, false, false, true, true, true, true, true, true, false],
    [false, false, false, false, false, false, false, false, false, false, false, false, false, true, false, true, true, false, false, false, false, false, false, false, true],
    [false, false, false, false, false, false, false, false, false, false, false, false, false, true, false, true, true, false, false, false, false, false, true, true, false],
    [false, false, false, false, false, false, false, false, false, false, false, false, false, true, false, true, true, false, false, false, false, true, false, false, false],
    [false, false, false, false, false, false, false, false, false, false, false, false, false, true, false, true, true, false, false, false, false, true, true, true, true],
    [false, false, false, false, false, false, false, false, false, false, false, false, false, true, false, true, true, false, false, false, true, false, false, true, false],
    [false, false, false, false, false, false, false, false, false, false, false, false, false, true, false, true, true, false, false, false, true, false, true, false, true],
    [false, false, false, false, false, false, false, false, false, false, false, false, false, true, false, true, true, false, false, false, true, true, false, true, true],
    [false, false, false, false, false, false, false, false, false, false, false, false, false, true, false, true, true, false, false, false, true, true, true, false, false],
    [false, false, false, false, false, false, false, false, false, false, false, false, false, true, false, true, true, false, false, true, false, false, false, true, true],
    [false, false, false, false, false, false, false, false, false, false, false, false, false, true, false, true, true, false, false, true, false, false, true, false, false],
    [false, false, false, false, false, false, false, false, false, false, false, false, false, true, false, true, true, false, false, true, false, true, false, true, false],
    [false, false, false, false, false, false, false, false, false, false, false, false, false, true, false, true, true, false, false, true, false, true, true, false, true],
    [false, false, false, false, false, false, false, false, false, false, false, false, false, true, false, true, true, false, false, true, true, false, false, false, false],
    [false, false, false, false, false, false, false, false, false, false, false, false, false, true, false, true, true, false, false, true, true, false, true, true, true],
    [false, false, false, false, false, false, false, false, false, false, false, false, false, true, false, true, true, false, false, true, true, true, false, false, true],
    [false, false, false, false, false, false, false, false, false, false, false, false, false, true, false, true, true, false, false, true, true, true, true, true, false],
    [false, false, false, false, false, false, false, false, false, false, false, false, false, true, false, true, true, false, true, false, false, false, false, false, false],
    [false, false, false, false, false, false, false, false, false, false, false, false, false, true, false, true, true, false, true, false, false, false, true, true, true],
    [false, false, false, false, false, false, false, false, false, false, false, false, false, true, false, true, true, false, true, false, false, true, false, false, true],
    [false, false, false, false, false, false, false, false, false, false, false, false, false, true, false, true, true, false, true, false, false, true, true, true, false],
    [false, false, false, false, false, false, false, false, false, false, false, false, false, true, false, true, true, false, true, false, true, false, false, true, true],
    [false, false, false, false, false, false, false, false, false, false, false, false, false, true, false, true, true, false, true, false, true, false, true, false, false],
    [false, false, false, false, false, false, false, false, false, false, false, false, false, true, false, true, true, false, true, false, true, true, false, true, false],
    [false, false, false, false, false, false, false, false, false, false, false, false, false, true, false, true, true, false, true, false, true, true, true, false, true],
    [false, false, false, false, false, false, false, false, false, false, false, false, false, true, false, true, true, false, true, true, false, false, false, true, false],
    [false, false, false, false, false, false, false, false, false, false, false, false, false, true, false, true, true, false, true, true, false, false, true, false, true],
    [false, false, false, false, false, false, false, false, false, false, false, false, false, true, false, true, true, false, true, true, false, true, false, true, true],
    [false, false, false, false, false, false, false, false, false, false, false, false, false, true, false, true, true, false, true, true, false, true, true, false, false],
    [false, false, false, false, false, false, false, false, false, false, false, false, false, true, false, true, true, false, true, true, true, false, false, false, true],
    [false, false, false, false, false, false, false, false, false, false, false, false, false, true, false, true, true, false, true, true, true, false, true, true, false],
    [false, false, false, false, false, false, false, false, false, false, false, false, false, true, false, true, true, false, true, true, true, true, false, false, false],
    [false, false, false, false, false, false, false, false, false, false, false, false, false, true, false, true, true, false, true, true, true, true, true, true, true]
  ]

/-- im(sigma) at t12: sorted enumeration, 128 vectors
    of length 25. -/
def imSigma12 : List (List Bool) :=
  [
    [false, false, false, false, false, false, false, false, false, false, false, false, false, false, false, false, false, false, false, false, false, false, false, false, false],
    [false, false, false, false, false, false, false, false, false, false, false, false, false, false, false, false, false, false, false, false, false, false, true, true, true],
    [false, false, false, false, false, false, false, false, false, false, false, false, false, false, false, false, false, false, false, false, false, true, false, false, true],
    [false, false, false, false, false, false, false, false, false, false, false, false, false, false, false, false, false, false, false, false, false, true, true, true, false],
    [false, false, false, false, false, false, false, false, false, false, false, false, false, false, false, false, false, false, false, false, true, false, false, true, true],
    [false, false, false, false, false, false, false, false, false, false, false, false, false, false, false, false, false, false, false, false, true, false, true, false, false],
    [false, false, false, false, false, false, false, false, false, false, false, false, false, false, false, false, false, false, false, false, true, true, false, true, false],
    [false, false, false, false, false, false, false, false, false, false, false, false, false, false, false, false, false, false, false, false, true, true, true, false, true],
    [false, false, false, false, false, false, false, false, false, false, false, false, false, false, false, false, false, false, false, true, false, false, false, true, false],
    [false, false, false, false, false, false, false, false, false, false, false, false, false, false, false, false, false, false, false, true, false, false, true, false, true],
    [false, false, false, false, false, false, false, false, false, false, false, false, false, false, false, false, false, false, false, true, false, true, false, true, true],
    [false, false, false, false, false, false, false, false, false, false, false, false, false, false, false, false, false, false, false, true, false, true, true, false, false],
    [false, false, false, false, false, false, false, false, false, false, false, false, false, false, false, false, false, false, false, true, true, false, false, false, true],
    [false, false, false, false, false, false, false, false, false, false, false, false, false, false, false, false, false, false, false, true, true, false, true, true, false],
    [false, false, false, false, false, false, false, false, false, false, false, false, false, false, false, false, false, false, false, true, true, true, false, false, false],
    [false, false, false, false, false, false, false, false, false, false, false, false, false, false, false, false, false, false, false, true, true, true, true, true, true],
    [false, false, false, false, false, false, false, false, false, false, false, false, false, false, false, false, false, false, true, false, false, false, false, false, true],
    [false, false, false, false, false, false, false, false, false, false, false, false, false, false, false, false, false, false, true, false, false, false, true, true, false],
    [false, false, false, false, false, false, false, false, false, false, false, false, false, false, false, false, false, false, true, false, false, true, false, false, false],
    [false, false, false, false, false, false, false, false, false, false, false, false, false, false, false, false, false, false, true, false, false, true, true, true, true],
    [false, false, false, false, false, false, false, false, false, false, false, false, false, false, false, false, false, false, true, false, true, false, false, true, false],
    [false, false, false, false, false, false, false, false, false, false, false, false, false, false, false, false, false, false, true, false, true, false, true, false, true],
    [false, false, false, false, false, false, false, false, false, false, false, false, false, false, false, false, false, false, true, false, true, true, false, true, true],
    [false, false, false, false, false, false, false, false, false, false, false, false, false, false, false, false, false, false, true, false, true, true, true, false, false],
    [false, false, false, false, false, false, false, false, false, false, false, false, false, false, false, false, false, false, true, true, false, false, false, true, true],
    [false, false, false, false, false, false, false, false, false, false, false, false, false, false, false, false, false, false, true, true, false, false, true, false, false],
    [false, false, false, false, false, false, false, false, false, false, false, false, false, false, false, false, false, false, true, true, false, true, false, true, false],
    [false, false, false, false, false, false, false, false, false, false, false, false, false, false, false, false, false, false, true, true, false, true, true, false, true],
    [false, false, false, false, false, false, false, false, false, false, false, false, false, false, false, false, false, false, true, true, true, false, false, false, false],
    [false, false, false, false, false, false, false, false, false, false, false, false, false, false, false, false, false, false, true, true, true, false, true, true, true],
    [false, false, false, false, false, false, false, false, false, false, false, false, false, false, false, false, false, false, true, true, true, true, false, false, true],
    [false, false, false, false, false, false, false, false, false, false, false, false, false, false, false, false, false, false, true, true, true, true, true, true, false],
    [false, false, false, false, false, false, false, false, false, false, false, false, false, false, false, true, true, false, false, false, false, false, false, false, true],
    [false, false, false, false, false, false, false, false, false, false, false, false, false, false, false, true, true, false, false, false, false, false, true, true, false],
    [false, false, false, false, false, false, false, false, false, false, false, false, false, false, false, true, true, false, false, false, false, true, false, false, false],
    [false, false, false, false, false, false, false, false, false, false, false, false, false, false, false, true, true, false, false, false, false, true, true, true, true],
    [false, false, false, false, false, false, false, false, false, false, false, false, false, false, false, true, true, false, false, false, true, false, false, true, false],
    [false, false, false, false, false, false, false, false, false, false, false, false, false, false, false, true, true, false, false, false, true, false, true, false, true],
    [false, false, false, false, false, false, false, false, false, false, false, false, false, false, false, true, true, false, false, false, true, true, false, true, true],
    [false, false, false, false, false, false, false, false, false, false, false, false, false, false, false, true, true, false, false, false, true, true, true, false, false],
    [false, false, false, false, false, false, false, false, false, false, false, false, false, false, false, true, true, false, false, true, false, false, false, true, true],
    [false, false, false, false, false, false, false, false, false, false, false, false, false, false, false, true, true, false, false, true, false, false, true, false, false],
    [false, false, false, false, false, false, false, false, false, false, false, false, false, false, false, true, true, false, false, true, false, true, false, true, false],
    [false, false, false, false, false, false, false, false, false, false, false, false, false, false, false, true, true, false, false, true, false, true, true, false, true],
    [false, false, false, false, false, false, false, false, false, false, false, false, false, false, false, true, true, false, false, true, true, false, false, false, false],
    [false, false, false, false, false, false, false, false, false, false, false, false, false, false, false, true, true, false, false, true, true, false, true, true, true],
    [false, false, false, false, false, false, false, false, false, false, false, false, false, false, false, true, true, false, false, true, true, true, false, false, true],
    [false, false, false, false, false, false, false, false, false, false, false, false, false, false, false, true, true, false, false, true, true, true, true, true, false],
    [false, false, false, false, false, false, false, false, false, false, false, false, false, false, false, true, true, false, true, false, false, false, false, false, false],
    [false, false, false, false, false, false, false, false, false, false, false, false, false, false, false, true, true, false, true, false, false, false, true, true, true],
    [false, false, false, false, false, false, false, false, false, false, false, false, false, false, false, true, true, false, true, false, false, true, false, false, true],
    [false, false, false, false, false, false, false, false, false, false, false, false, false, false, false, true, true, false, true, false, false, true, true, true, false],
    [false, false, false, false, false, false, false, false, false, false, false, false, false, false, false, true, true, false, true, false, true, false, false, true, true],
    [false, false, false, false, false, false, false, false, false, false, false, false, false, false, false, true, true, false, true, false, true, false, true, false, false],
    [false, false, false, false, false, false, false, false, false, false, false, false, false, false, false, true, true, false, true, false, true, true, false, true, false],
    [false, false, false, false, false, false, false, false, false, false, false, false, false, false, false, true, true, false, true, false, true, true, true, false, true],
    [false, false, false, false, false, false, false, false, false, false, false, false, false, false, false, true, true, false, true, true, false, false, false, true, false],
    [false, false, false, false, false, false, false, false, false, false, false, false, false, false, false, true, true, false, true, true, false, false, true, false, true],
    [false, false, false, false, false, false, false, false, false, false, false, false, false, false, false, true, true, false, true, true, false, true, false, true, true],
    [false, false, false, false, false, false, false, false, false, false, false, false, false, false, false, true, true, false, true, true, false, true, true, false, false],
    [false, false, false, false, false, false, false, false, false, false, false, false, false, false, false, true, true, false, true, true, true, false, false, false, true],
    [false, false, false, false, false, false, false, false, false, false, false, false, false, false, false, true, true, false, true, true, true, false, true, true, false],
    [false, false, false, false, false, false, false, false, false, false, false, false, false, false, false, true, true, false, true, true, true, true, false, false, false],
    [false, false, false, false, false, false, false, false, false, false, false, false, false, false, false, true, true, false, true, true, true, true, true, true, true],
    [false, false, false, false, false, false, false, false, false, false, false, false, false, true, false, false, false, false, false, false, false, false, false, false, false],
    [false, false, false, false, false, false, false, false, false, false, false, false, false, true, false, false, false, false, false, false, false, false, true, true, true],
    [false, false, false, false, false, false, false, false, false, false, false, false, false, true, false, false, false, false, false, false, false, true, false, false, true],
    [false, false, false, false, false, false, false, false, false, false, false, false, false, true, false, false, false, false, false, false, false, true, true, true, false],
    [false, false, false, false, false, false, false, false, false, false, false, false, false, true, false, false, false, false, false, false, true, false, false, true, true],
    [false, false, false, false, false, false, false, false, false, false, false, false, false, true, false, false, false, false, false, false, true, false, true, false, false],
    [false, false, false, false, false, false, false, false, false, false, false, false, false, true, false, false, false, false, false, false, true, true, false, true, false],
    [false, false, false, false, false, false, false, false, false, false, false, false, false, true, false, false, false, false, false, false, true, true, true, false, true],
    [false, false, false, false, false, false, false, false, false, false, false, false, false, true, false, false, false, false, false, true, false, false, false, true, false],
    [false, false, false, false, false, false, false, false, false, false, false, false, false, true, false, false, false, false, false, true, false, false, true, false, true],
    [false, false, false, false, false, false, false, false, false, false, false, false, false, true, false, false, false, false, false, true, false, true, false, true, true],
    [false, false, false, false, false, false, false, false, false, false, false, false, false, true, false, false, false, false, false, true, false, true, true, false, false],
    [false, false, false, false, false, false, false, false, false, false, false, false, false, true, false, false, false, false, false, true, true, false, false, false, true],
    [false, false, false, false, false, false, false, false, false, false, false, false, false, true, false, false, false, false, false, true, true, false, true, true, false],
    [false, false, false, false, false, false, false, false, false, false, false, false, false, true, false, false, false, false, false, true, true, true, false, false, false],
    [false, false, false, false, false, false, false, false, false, false, false, false, false, true, false, false, false, false, false, true, true, true, true, true, true],
    [false, false, false, false, false, false, false, false, false, false, false, false, false, true, false, false, false, false, true, false, false, false, false, false, true],
    [false, false, false, false, false, false, false, false, false, false, false, false, false, true, false, false, false, false, true, false, false, false, true, true, false],
    [false, false, false, false, false, false, false, false, false, false, false, false, false, true, false, false, false, false, true, false, false, true, false, false, false],
    [false, false, false, false, false, false, false, false, false, false, false, false, false, true, false, false, false, false, true, false, false, true, true, true, true],
    [false, false, false, false, false, false, false, false, false, false, false, false, false, true, false, false, false, false, true, false, true, false, false, true, false],
    [false, false, false, false, false, false, false, false, false, false, false, false, false, true, false, false, false, false, true, false, true, false, true, false, true],
    [false, false, false, false, false, false, false, false, false, false, false, false, false, true, false, false, false, false, true, false, true, true, false, true, true],
    [false, false, false, false, false, false, false, false, false, false, false, false, false, true, false, false, false, false, true, false, true, true, true, false, false],
    [false, false, false, false, false, false, false, false, false, false, false, false, false, true, false, false, false, false, true, true, false, false, false, true, true],
    [false, false, false, false, false, false, false, false, false, false, false, false, false, true, false, false, false, false, true, true, false, false, true, false, false],
    [false, false, false, false, false, false, false, false, false, false, false, false, false, true, false, false, false, false, true, true, false, true, false, true, false],
    [false, false, false, false, false, false, false, false, false, false, false, false, false, true, false, false, false, false, true, true, false, true, true, false, true],
    [false, false, false, false, false, false, false, false, false, false, false, false, false, true, false, false, false, false, true, true, true, false, false, false, false],
    [false, false, false, false, false, false, false, false, false, false, false, false, false, true, false, false, false, false, true, true, true, false, true, true, true],
    [false, false, false, false, false, false, false, false, false, false, false, false, false, true, false, false, false, false, true, true, true, true, false, false, true],
    [false, false, false, false, false, false, false, false, false, false, false, false, false, true, false, false, false, false, true, true, true, true, true, true, false],
    [false, false, false, false, false, false, false, false, false, false, false, false, false, true, false, true, true, false, false, false, false, false, false, false, true],
    [false, false, false, false, false, false, false, false, false, false, false, false, false, true, false, true, true, false, false, false, false, false, true, true, false],
    [false, false, false, false, false, false, false, false, false, false, false, false, false, true, false, true, true, false, false, false, false, true, false, false, false],
    [false, false, false, false, false, false, false, false, false, false, false, false, false, true, false, true, true, false, false, false, false, true, true, true, true],
    [false, false, false, false, false, false, false, false, false, false, false, false, false, true, false, true, true, false, false, false, true, false, false, true, false],
    [false, false, false, false, false, false, false, false, false, false, false, false, false, true, false, true, true, false, false, false, true, false, true, false, true],
    [false, false, false, false, false, false, false, false, false, false, false, false, false, true, false, true, true, false, false, false, true, true, false, true, true],
    [false, false, false, false, false, false, false, false, false, false, false, false, false, true, false, true, true, false, false, false, true, true, true, false, false],
    [false, false, false, false, false, false, false, false, false, false, false, false, false, true, false, true, true, false, false, true, false, false, false, true, true],
    [false, false, false, false, false, false, false, false, false, false, false, false, false, true, false, true, true, false, false, true, false, false, true, false, false],
    [false, false, false, false, false, false, false, false, false, false, false, false, false, true, false, true, true, false, false, true, false, true, false, true, false],
    [false, false, false, false, false, false, false, false, false, false, false, false, false, true, false, true, true, false, false, true, false, true, true, false, true],
    [false, false, false, false, false, false, false, false, false, false, false, false, false, true, false, true, true, false, false, true, true, false, false, false, false],
    [false, false, false, false, false, false, false, false, false, false, false, false, false, true, false, true, true, false, false, true, true, false, true, true, true],
    [false, false, false, false, false, false, false, false, false, false, false, false, false, true, false, true, true, false, false, true, true, true, false, false, true],
    [false, false, false, false, false, false, false, false, false, false, false, false, false, true, false, true, true, false, false, true, true, true, true, true, false],
    [false, false, false, false, false, false, false, false, false, false, false, false, false, true, false, true, true, false, true, false, false, false, false, false, false],
    [false, false, false, false, false, false, false, false, false, false, false, false, false, true, false, true, true, false, true, false, false, false, true, true, true],
    [false, false, false, false, false, false, false, false, false, false, false, false, false, true, false, true, true, false, true, false, false, true, false, false, true],
    [false, false, false, false, false, false, false, false, false, false, false, false, false, true, false, true, true, false, true, false, false, true, true, true, false],
    [false, false, false, false, false, false, false, false, false, false, false, false, false, true, false, true, true, false, true, false, true, false, false, true, true],
    [false, false, false, false, false, false, false, false, false, false, false, false, false, true, false, true, true, false, true, false, true, false, true, false, false],
    [false, false, false, false, false, false, false, false, false, false, false, false, false, true, false, true, true, false, true, false, true, true, false, true, false],
    [false, false, false, false, false, false, false, false, false, false, false, false, false, true, false, true, true, false, true, false, true, true, true, false, true],
    [false, false, false, false, false, false, false, false, false, false, false, false, false, true, false, true, true, false, true, true, false, false, false, true, false],
    [false, false, false, false, false, false, false, false, false, false, false, false, false, true, false, true, true, false, true, true, false, false, true, false, true],
    [false, false, false, false, false, false, false, false, false, false, false, false, false, true, false, true, true, false, true, true, false, true, false, true, true],
    [false, false, false, false, false, false, false, false, false, false, false, false, false, true, false, true, true, false, true, true, false, true, true, false, false],
    [false, false, false, false, false, false, false, false, false, false, false, false, false, true, false, true, true, false, true, true, true, false, false, false, true],
    [false, false, false, false, false, false, false, false, false, false, false, false, false, true, false, true, true, false, true, true, true, false, true, true, false],
    [false, false, false, false, false, false, false, false, false, false, false, false, false, true, false, true, true, false, true, true, true, true, false, false, false],
    [false, false, false, false, false, false, false, false, false, false, false, false, false, true, false, true, true, false, true, true, true, true, true, true, true]
  ]

theorem shape_t12_enlarged :
    (∀ col ∈ sigmaCols12, col.length = 25) ∧
    sigmaCols12.length = 7 ∧
    (∀ v ∈ gammaCoords12Enlarged, v.length = 7) ∧
    gammaCoords12Enlarged.length = 7 ∧
    (∀ v ∈ pi2Gamma12Enlarged, v.length = 25) ∧
    pi2Gamma12Enlarged.length = 128 ∧ pi2Gamma12Enlarged.Nodup ∧
    (∀ v ∈ imSigma12, v.length = 25) ∧
    imSigma12.length = 128 ∧ imSigma12.Nodup := by
  decide +kernel

theorem span_gamma_t12_enlarged_eq_univ :
    ∀ c ∈ allCoeffs 7,
      c ∈ (allCoeffs 7).map (combo gammaCoords12Enlarged) := by
  decide +kernel

theorem cond1_t12_enlarged :
    ∀ c ∈ allCoeffs 7, combo sigmaCols12 c = zero25 →
      c ∈ (allCoeffs 7).map (combo gammaCoords12Enlarged) := by
  decide +kernel

/-- Headline at t12: pi2(Gamma_enlarged) = im(sigma) as
    sorted lists; cond2 for every q-set follows at the S1c layer,
    not in this file. -/
theorem cond2_t12_im_eq_pi2Gamma_enlarged :
    imSigma12 = pi2Gamma12Enlarged := by
  decide +kernel

end GoormaghtighH2StollCond2

#print axioms GoormaghtighH2StollCond2.shape_t12_enlarged
#print axioms GoormaghtighH2StollCond2.span_gamma_t12_enlarged_eq_univ
#print axioms GoormaghtighH2StollCond2.cond1_t12_enlarged
#print axioms GoormaghtighH2StollCond2.cond2_t12_im_eq_pi2Gamma_enlarged
