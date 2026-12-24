import drafts.lane128_8_pronic

/-!
# Lane129_8 — orientation dispatch PROVED for r=2 bases 72/272/992

Head b456dad. Lean-UNCHECKED (no local Lean this lane); mirror
`drafts/lane129_8_pronic.py` EXIT:0. Dispatch after commit (exact
command + transitive repo_deps in order in the .md); acceptance
slot RESULT+EXIT:0, standard axioms only. No BHV, no Matveev.
No sorry/native_decide.

Math: the r=2 pronic bases are exactly those with BOTH sides
prime powers: 72=8·9=2³·3², 272=16·17=2⁴·17, 992=31·32=31·2⁵
(mirror-verified: no other pronic19 base has both sides prime
powers). For such a base there are only 4 sign patterns and no
mixed patterns:
* per-side dichotomy at FULL side precision: checked
  `h2_gamma_split_at_prime` with `p^e = k` (resp. `q^f = k+1`)
  gives `k^(2t) ∣ phi cA γ ∨ k^(2t) ∣ phi (conjRoot cA) γ` for
  any Hensel root cA, similarly for k+1 (`side_split_prime_power`);
* aligned patterns (+,+) and (−,−): CRT-combine the two roots
  (`crt_combine_two_int`, via checked `crt_lift`) to a y-level
  root C with `y^(2t) ∣ phi C γ` (resp. conjRoot), killed by
  lane128_8 `aligned_false` (checked aligned core);
* split patterns (+,−) and (−,+) are exactly the two disjuncts
  of `PronicOrientationDispatchHyp`, transferred from the chosen
  Hensel roots to arbitrary roots by checked `hensel_unique` +
  `dvd_phi_iff_of_congr` / conjugate transfer.
Hence `dispatch_prime_power_sides` (general k=p^e, k+1=q^f) and
`dispatch_r2`: dispatch is DISCHARGED for y ∈ {72,272,992}, any
odd t (in fact the proof never uses ℓ ≥ 1 or oddness beyond the
exponent shape; RawSol t ≥ 3 feeds the aligned core).

Consequences (modulo slot check):
* `pronic_r2_odd_false`: no RawSol at y ∈ {72,272,992} with t odd
  (dispatch + lane128 collapse + non-Wieferich witnesses
  p=17/3/3). No label.
* `pronic_272_992_false`: no RawSol at y ∈ {272,992} at ANY t
  (272%3=992%3=2 forces t odd, checked free kill). These two
  bases are closed outright. y=72 even t is NOT touched here.
* Label narrowing: `PronicOrientationDispatch16Hyp` (dispatch
  only for pronic19 ∖ {72,272,992}, 16 bases) implies the full
  `PronicOrientationDispatchHyp` (`dispatch_of_dispatch16`),
  hence the restated field (`pronic_restated_of_dispatch16`).
  The remaining dispatch content is exactly the 48 mixed
  patterns (up to conjugation) at the other 16 bases.
`pronic_large_t` remains LABELLED/undischarged overall,
supplier_wired=0, fields=6, closes=0. This lane discharges the
dispatch label at 3 of 19 bases, not the field.
-/

namespace Lane1298Pronic

open GoormaghtighQuadBridge
open GoormaghtighHensel
open GoormaghtighH2TrackB
open Lane1258Pronic
open Lane1288Pronic

/-- CRT combination of two Hensel roots (adapted from
`composite_helpers.crt_combine_two`, coprimality taken in ℤ
directly so k, k+1 needs only the Bézout pair (-1, 1)). -/
theorem crt_combine_two_int {a M D1 D2 : ℕ} (hM : 1 ≤ M)
    (hD1 : D1 ∣ a) (hD2 : D2 ∣ a)
    (hcop : IsCoprime (D1 : ℤ) (D2 : ℤ))
    {c1 c2 : ℤ}
    (hpoly1 : (D1 : ℤ) ^ M ∣ polyA a c1)
    (hcongr1 : (D1 : ℤ) ∣ c1 - root0 a)
    (hpoly2 : (D2 : ℤ) ^ M ∣ polyA a c2)
    (hcongr2 : (D2 : ℤ) ∣ c2 - root0 a) :
    ∃ C : ℤ, ((D1 * D2 : ℕ) : ℤ) ^ M ∣ polyA a C ∧
      ((D1 * D2 : ℕ) : ℤ) ∣ C - root0 a ∧
      (D1 : ℤ) ^ M ∣ C - c1 ∧ (D2 : ℤ) ^ M ∣ C - c2 := by
  have hcopM : IsCoprime ((D1 : ℤ) ^ M) ((D2 : ℤ) ^ M) :=
    hcop.pow_left.pow_right
  obtain ⟨C, hC_poly, hC_c1, hC_c2, _⟩ := crt_lift hcopM hpoly1 hpoly2
    (isCoprime_pow_polyDerivA hD1 hcongr1 M)
    (isCoprime_pow_polyDerivA hD2 hcongr2 M)
  refine ⟨C, ?_, ?_, hC_c1, hC_c2⟩
  · push_cast; rw [mul_pow]; exact hC_poly
  · have h1 : (D1 : ℤ) ∣ C - root0 a := by
      have h1' : (D1 : ℤ) ∣ C - c1 :=
        dvd_trans (dvd_pow_self (D1 : ℤ) (by omega)) hC_c1
      simpa only [sub_add_sub_cancel] using dvd_add h1' hcongr1
    have h2 : (D2 : ℤ) ∣ C - root0 a := by
      have h2' : (D2 : ℤ) ∣ C - c2 :=
        dvd_trans (dvd_pow_self (D2 : ℤ) (by omega)) hC_c2
      simpa only [sub_add_sub_cancel] using dvd_add h2' hcongr2
    push_cast
    exact mul_dvd_of_isCoprime hcop h1 h2

/-- Conjugate-root phi transfer along a root congruence. -/
theorem dvd_phi_conj_transfer {a M : ℕ} {D C c : ℤ} {α : QuadElt}
    (hC : D ^ M ∣ C - c) (h : D ^ M ∣ phi (conjRoot a c) α) :
    D ^ M ∣ phi (conjRoot a C) α := by
  have hbar : D ^ M ∣ conjRoot a C - conjRoot a c := by
    have heq : conjRoot a C - conjRoot a c = -(C - c) := by
      dsimp [conjRoot]; ring
    rw [heq]; exact dvd_neg.mpr hC
  exact (dvd_phi_iff_of_congr hbar α).mpr h

/-- Aligned sign patterns at the two sides CRT-combine to a
y-level aligned orientation, which is impossible. This is the
CRT-combination lemma lane128_8 called for, at D1=k, D2=k+1. -/
theorem aligned_combine_false {s : PronicRawSol} {k : ℕ}
    (hk : 2 ≤ k) (hy : s.y = k * (k + 1))
    {c1 c2 : ℤ}
    (hpoly1 : (k : ℤ) ^ (2 * s.t) ∣ polyA (k * (k + 1)) c1)
    (hcongr1 : (k : ℤ) ∣ c1 - root0 (k * (k + 1)))
    (hpoly2 : ((k + 1 : ℕ) : ℤ) ^ (2 * s.t)
      ∣ polyA (k * (k + 1)) c2)
    (hcongr2 : ((k + 1 : ℕ) : ℤ) ∣ c2 - root0 (k * (k + 1)))
    (hsign :
      ((k : ℤ) ^ (2 * s.t) ∣ phi c1 (gammaElt (k * (k + 1)) s.x)
        ∧ ((k + 1 : ℕ) : ℤ) ^ (2 * s.t)
          ∣ phi c2 (gammaElt (k * (k + 1)) s.x))
      ∨ ((k : ℤ) ^ (2 * s.t)
          ∣ phi (conjRoot (k * (k + 1)) c1)
              (gammaElt (k * (k + 1)) s.x)
        ∧ ((k + 1 : ℕ) : ℤ) ^ (2 * s.t)
          ∣ phi (conjRoot (k * (k + 1)) c2)
              (gammaElt (k * (k + 1)) s.x))) :
    False := by
  have ht3 := s.ht
  have hcop : IsCoprime (k : ℤ) ((k + 1 : ℕ) : ℤ) :=
    ⟨-1, 1, by push_cast; ring⟩
  obtain ⟨C, hCpoly, hCcongr, hCc1, hCc2⟩ :=
    crt_combine_two_int (a := k * (k + 1)) (M := 2 * s.t)
      (D1 := k) (D2 := k + 1) (by omega)
      ⟨k + 1, rfl⟩ ⟨k, by ring⟩ hcop
      hpoly1 hcongr1 hpoly2 hcongr2
  have hsol := rawsol_quad s
  rw [hy] at hsol
  have hy2 : 2 ≤ k * (k + 1) := by
    have h : 2 * 3 ≤ k * (k + 1) := Nat.mul_le_mul hk (by omega)
    omega
  have hcopM : IsCoprime ((k : ℤ) ^ (2 * s.t))
      (((k + 1 : ℕ) : ℤ) ^ (2 * s.t)) := hcop.pow_left.pow_right
  have heq : ((k * (k + 1) : ℕ) : ℤ) ^ (2 * s.t)
      = (k : ℤ) ^ (2 * s.t) * ((k + 1 : ℕ) : ℤ) ^ (2 * s.t) := by
    push_cast; rw [mul_pow]
  rcases hsign with ⟨h1, h2⟩ | ⟨h1, h2⟩
  · have hphi : ((k * (k + 1) : ℕ) : ℤ) ^ (2 * s.t)
        ∣ phi C (gammaElt (k * (k + 1)) s.x) := by
      rw [heq]
      exact mul_dvd_of_isCoprime hcopM
        ((dvd_phi_iff_of_congr hCc1
          (gammaElt (k * (k + 1)) s.x)).mpr h1)
        ((dvd_phi_iff_of_congr hCc2
          (gammaElt (k * (k + 1)) s.x)).mpr h2)
    exact aligned_false (y := k * (k + 1)) (x := s.x) (t := s.t)
      hy2 (by omega) hsol hCpoly hCcongr
      (Or.inl hphi)
  · have hphi : ((k * (k + 1) : ℕ) : ℤ) ^ (2 * s.t)
        ∣ phi (conjRoot (k * (k + 1)) C)
            (gammaElt (k * (k + 1)) s.x) := by
      rw [heq]
      exact mul_dvd_of_isCoprime hcopM
        (dvd_phi_conj_transfer hCc1 h1)
        (dvd_phi_conj_transfer hCc2 h2)
    exact aligned_false (y := k * (k + 1)) (x := s.x) (t := s.t)
      hy2 (by omega) hsol hCpoly hCcongr
      (Or.inr hphi)

/-- Per-side dichotomy at full side precision when the side
`D ∣ k(k+1)` is a prime power `D = p^e`: checked prime
dichotomy `h2_gamma_split_at_prime` applies verbatim since
`D^(2t) = p^(e·2t)`. -/
theorem side_split_prime_power {s : PronicRawSol} {k D p e : ℕ}
    (hy : s.y = k * (k + 1)) (hD : D ∣ k * (k + 1))
    (hp : Nat.Prime p) (he : 1 ≤ e) (hDe : D = p ^ e)
    {c : ℤ}
    (hpoly : (D : ℤ) ^ (2 * s.t) ∣ polyA (k * (k + 1)) c)
    (hcongr : (D : ℤ) ∣ c - root0 (k * (k + 1))) :
    (D : ℤ) ^ (2 * s.t) ∣ phi c (gammaElt (k * (k + 1)) s.x)
      ∨ (D : ℤ) ^ (2 * s.t)
        ∣ phi (conjRoot (k * (k + 1)) c)
            (gammaElt (k * (k + 1)) s.x) := by
  have hsol := rawsol_quad s
  rw [hy] at hsol
  have hDcast : (D : ℤ) = (p : ℤ) ^ e := by
    rw [hDe]; exact Nat.cast_pow p e
  have hpe_y : p ^ e ∣ k * (k + 1) := by
    rw [← hDe]; exact hD
  have heq : (p : ℤ) ^ (e * (2 * s.t)) = (D : ℤ) ^ (2 * s.t) := by
    rw [pow_mul, ← hDcast]
  have hpoly' : (p : ℤ) ^ (e * (2 * s.t))
      ∣ polyA (k * (k + 1)) c := by
    rw [heq]; exact hpoly
  have hpdvd : (p : ℤ) ∣ (D : ℤ) := by
    rw [hDe]
    exact_mod_cast dvd_pow_self p (by omega)
  have hcongr' : (p : ℤ) ∣ c - root0 (k * (k + 1)) :=
    dvd_trans hpdvd hcongr
  rcases h2_gamma_split_at_prime hp he hpe_y hsol hpoly' hcongr'
    with h | h
  · exact Or.inl (by rwa [heq] at h)
  · exact Or.inr (by rwa [heq] at h)

/-- Orientation dispatch DISCHARGED when both sides are prime
powers `k = p^e`, `k+1 = q^f`. Conclusion is verbatim the
`PronicOrientationDispatchHyp.dispatch` conclusion. -/
theorem dispatch_prime_power_sides {s : PronicRawSol}
    {k ℓ p e q f : ℕ} (hk : 2 ≤ k)
    (hy : s.y = k * (k + 1)) (ht : s.t = 2 * ℓ + 1)
    (hp : Nat.Prime p) (he : 1 ≤ e) (hk_eq : k = p ^ e)
    (hq : Nat.Prime q) (hf : 1 ≤ f) (hk1_eq : k + 1 = q ^ f) :
    ((∀ CA0 : ℤ, (k : ℤ) ^ (2 * (2 * ℓ + 1))
        ∣ polyA (k * (k + 1)) CA0
      → (k : ℤ) ∣ CA0 - root0 (k * (k + 1))
      → (k : ℤ) ^ (2 * (2 * ℓ + 1))
        ∣ phi CA0 (gammaElt (k * (k + 1)) s.x))
    ∧ (∀ CB0 : ℤ, ((k + 1 : ℕ) : ℤ) ^ (2 * (2 * ℓ + 1))
        ∣ polyA (k * (k + 1)) CB0
      → ((k + 1 : ℕ) : ℤ) ∣ CB0 - root0 (k * (k + 1))
      → ((k + 1 : ℕ) : ℤ) ^ (2 * (2 * ℓ + 1))
        ∣ phi (conjRoot (k * (k + 1)) CB0)
            (gammaElt (k * (k + 1)) s.x)))
    ∨ ((∀ CA0 : ℤ, (k : ℤ) ^ (2 * (2 * ℓ + 1))
        ∣ polyA (k * (k + 1)) CA0
      → (k : ℤ) ∣ CA0 - root0 (k * (k + 1))
      → (k : ℤ) ^ (2 * (2 * ℓ + 1))
        ∣ phi (conjRoot (k * (k + 1)) CA0)
            (gammaElt (k * (k + 1)) s.x))
    ∧ (∀ CB0 : ℤ, ((k + 1 : ℕ) : ℤ) ^ (2 * (2 * ℓ + 1))
        ∣ polyA (k * (k + 1)) CB0
      → ((k + 1 : ℕ) : ℤ) ∣ CB0 - root0 (k * (k + 1))
      → ((k + 1 : ℕ) : ℤ) ^ (2 * (2 * ℓ + 1))
        ∣ phi CB0 (gammaElt (k * (k + 1)) s.x))) := by
  rw [← ht]
  obtain ⟨cA, hApoly, hAcongr⟩ := hensel_lift
    (a := k * (k + 1)) (d := k) ⟨k + 1, rfl⟩ (2 * s.t)
  obtain ⟨cB, hBpoly, hBcongr⟩ := hensel_lift
    (a := k * (k + 1)) (d := k + 1) ⟨k, by ring⟩ (2 * s.t)
  have hA := side_split_prime_power (s := s) (k := k) (D := k)
    (p := p) (e := e) hy ⟨k + 1, rfl⟩ hp he hk_eq hApoly hAcongr
  have hB := side_split_prime_power (s := s) (k := k) (D := k + 1)
    (p := q) (e := f) hy ⟨k, by ring⟩ hq hf hk1_eq hBpoly hBcongr
  rcases hA with hApos | hAneg <;> rcases hB with hBpos | hBneg
  · -- (+,+) aligned: CRT-combine and kill
    exact (aligned_combine_false hk hy hApoly hAcongr hBpoly
      hBcongr (Or.inl ⟨hApos, hBpos⟩)).elim
  · -- (+,-) k-split
    refine Or.inl ⟨fun CA0 hpoly hcongr => ?_,
      fun CB0 hpoly hcongr => ?_⟩
    · exact (dvd_phi_iff_of_congr
        (hensel_unique (a := k * (k + 1)) (d := k) (n := 2 * s.t)
          ⟨k + 1, rfl⟩ hpoly hApoly hcongr hAcongr)
        (gammaElt (k * (k + 1)) s.x)).mpr hApos
    · exact dvd_phi_conj_transfer
        (hensel_unique (a := k * (k + 1)) (d := k + 1) (n := 2 * s.t)
          ⟨k, by ring⟩ hpoly hBpoly hcongr hBcongr)
        hBneg
  · -- (-,+) conjugate k-split
    refine Or.inr ⟨fun CA0 hpoly hcongr => ?_,
      fun CB0 hpoly hcongr => ?_⟩
    · exact dvd_phi_conj_transfer
        (hensel_unique (a := k * (k + 1)) (d := k) (n := 2 * s.t)
          ⟨k + 1, rfl⟩ hpoly hApoly hcongr hAcongr)
        hAneg
    · exact (dvd_phi_iff_of_congr
        (hensel_unique (a := k * (k + 1)) (d := k + 1) (n := 2 * s.t)
          ⟨k, by ring⟩ hpoly hBpoly hcongr hBcongr)
        (gammaElt (k * (k + 1)) s.x)).mpr hBpos
  · -- (-,-) aligned conjugate: CRT-combine and kill
    exact (aligned_combine_false hk hy hApoly hAcongr hBpoly
      hBcongr (Or.inr ⟨hAneg, hBneg⟩)).elim

/-- Pronic root is unique: `k(k+1) = a(a+1) → k = a`. -/
theorem pronic_inj {k a : ℕ} (h : k * (k + 1) = a * (a + 1)) :
    k = a := by
  apply le_antisymm
  · by_contra hlt
    push_neg at hlt
    have hle : (a + 1) * (a + 2) ≤ k * (k + 1) :=
      Nat.mul_le_mul hlt (by omega)
    have hexp : (a + 1) * (a + 2) = a * (a + 1) + (2 * a + 2) := by
      ring
    omega
  · by_contra hlt
    push_neg at hlt
    have hle : (k + 1) * (k + 2) ≤ a * (a + 1) :=
      Nat.mul_le_mul hlt (by omega)
    have hexp : (k + 1) * (k + 2) = k * (k + 1) + (2 * k + 2) := by
      ring
    omega

/-- Dispatch discharged at the three r=2 bases. -/
theorem dispatch_r2 {s : PronicRawSol} {k ℓ : ℕ}
    (hy : s.y = k * (k + 1))
    (hr2 : s.y = 72 ∨ s.y = 272 ∨ s.y = 992)
    (ht : s.t = 2 * ℓ + 1) (_hℓ : 1 ≤ ℓ) :
    ((∀ CA0 : ℤ, (k : ℤ) ^ (2 * (2 * ℓ + 1))
        ∣ polyA (k * (k + 1)) CA0
      → (k : ℤ) ∣ CA0 - root0 (k * (k + 1))
      → (k : ℤ) ^ (2 * (2 * ℓ + 1))
        ∣ phi CA0 (gammaElt (k * (k + 1)) s.x))
    ∧ (∀ CB0 : ℤ, ((k + 1 : ℕ) : ℤ) ^ (2 * (2 * ℓ + 1))
        ∣ polyA (k * (k + 1)) CB0
      → ((k + 1 : ℕ) : ℤ) ∣ CB0 - root0 (k * (k + 1))
      → ((k + 1 : ℕ) : ℤ) ^ (2 * (2 * ℓ + 1))
        ∣ phi (conjRoot (k * (k + 1)) CB0)
            (gammaElt (k * (k + 1)) s.x)))
    ∨ ((∀ CA0 : ℤ, (k : ℤ) ^ (2 * (2 * ℓ + 1))
        ∣ polyA (k * (k + 1)) CA0
      → (k : ℤ) ∣ CA0 - root0 (k * (k + 1))
      → (k : ℤ) ^ (2 * (2 * ℓ + 1))
        ∣ phi (conjRoot (k * (k + 1)) CA0)
            (gammaElt (k * (k + 1)) s.x))
    ∧ (∀ CB0 : ℤ, ((k + 1 : ℕ) : ℤ) ^ (2 * (2 * ℓ + 1))
        ∣ polyA (k * (k + 1)) CB0
      → ((k + 1 : ℕ) : ℤ) ∣ CB0 - root0 (k * (k + 1))
      → ((k + 1 : ℕ) : ℤ) ^ (2 * (2 * ℓ + 1))
        ∣ phi CB0 (gammaElt (k * (k + 1)) s.x))) := by
  rcases hr2 with h | h | h
  · have hk : k = 8 := pronic_inj (k := k) (a := 8) (by omega)
    subst hk
    exact dispatch_prime_power_sides (s := s) (k := 8) (ℓ := ℓ)
      (p := 2) (e := 3) (q := 3) (f := 2) (by decide) hy ht
      (by decide) (by decide) (by decide)
      (by decide) (by decide) (by decide)
  · have hk : k = 16 := pronic_inj (k := k) (a := 16) (by omega)
    subst hk
    exact dispatch_prime_power_sides (s := s) (k := 16) (ℓ := ℓ)
      (p := 2) (e := 4) (q := 17) (f := 1) (by decide) hy ht
      (by decide) (by decide) (by decide)
      (by decide) (by decide) (by decide)
  · have hk : k = 31 := pronic_inj (k := k) (a := 31) (by omega)
    subst hk
    exact dispatch_prime_power_sides (s := s) (k := 31) (ℓ := ℓ)
      (p := 31) (e := 1) (q := 2) (f := 5) (by decide) hy ht
      (by decide) (by decide) (by decide)
      (by decide) (by decide) (by decide)

/-- LABELLED remainder, narrowed: dispatch only at the 16
pronic19 bases other than 72/272/992 (the 48 mixed patterns up
to conjugation live there). NOT discharged. -/
structure PronicOrientationDispatch16Hyp : Prop where
  dispatch16 : ∀ (s : PronicRawSol) (k ℓ : ℕ),
    s.y = k * (k + 1) → s.y ∈ pronic19 → s.y ∉ [72, 272, 992] →
    s.t = 2 * ℓ + 1 → 1 ≤ ℓ →
    ((∀ CA0 : ℤ, (k : ℤ) ^ (2 * (2 * ℓ + 1))
        ∣ polyA (k * (k + 1)) CA0
      → (k : ℤ) ∣ CA0 - root0 (k * (k + 1))
      → (k : ℤ) ^ (2 * (2 * ℓ + 1))
        ∣ phi CA0 (gammaElt (k * (k + 1)) s.x))
    ∧ (∀ CB0 : ℤ, ((k + 1 : ℕ) : ℤ) ^ (2 * (2 * ℓ + 1))
        ∣ polyA (k * (k + 1)) CB0
      → ((k + 1 : ℕ) : ℤ) ∣ CB0 - root0 (k * (k + 1))
      → ((k + 1 : ℕ) : ℤ) ^ (2 * (2 * ℓ + 1))
        ∣ phi (conjRoot (k * (k + 1)) CB0)
            (gammaElt (k * (k + 1)) s.x)))
    ∨ ((∀ CA0 : ℤ, (k : ℤ) ^ (2 * (2 * ℓ + 1))
        ∣ polyA (k * (k + 1)) CA0
      → (k : ℤ) ∣ CA0 - root0 (k * (k + 1))
      → (k : ℤ) ^ (2 * (2 * ℓ + 1))
        ∣ phi (conjRoot (k * (k + 1)) CA0)
            (gammaElt (k * (k + 1)) s.x))
    ∧ (∀ CB0 : ℤ, ((k + 1 : ℕ) : ℤ) ^ (2 * (2 * ℓ + 1))
        ∣ polyA (k * (k + 1)) CB0
      → ((k + 1 : ℕ) : ℤ) ∣ CB0 - root0 (k * (k + 1))
      → ((k + 1 : ℕ) : ℤ) ^ (2 * (2 * ℓ + 1))
        ∣ phi CB0 (gammaElt (k * (k + 1)) s.x)))

/-- 16-base dispatch label ⇒ full dispatch label (r=2 bases are
proved, not labelled). -/
theorem dispatch_of_dispatch16
    (h : PronicOrientationDispatch16Hyp) :
    PronicOrientationDispatchHyp :=
  ⟨fun s k ℓ hyk hy ht hℓ => by
    by_cases hr2 : s.y = 72 ∨ s.y = 272 ∨ s.y = 992
    · exact dispatch_r2 hyk hr2 ht hℓ
    · exact h.dispatch16 s k ℓ hyk hy
        (fun hmem => by
          simp only [List.mem_cons, List.mem_singleton,
            List.not_mem_nil, or_false] at hmem
          rcases hmem with h1 | h1 | h1 <;> omega)
        ht hℓ⟩

/-- Restated field from the narrowed 16-base label only. -/
theorem pronic_restated_of_dispatch16
    (h : PronicOrientationDispatch16Hyp) :
    ∀ s : PronicRawSol, s.y ∈ pronic19 → s.t % 2520 = 1 → False :=
  pronic_restated_of_dispatch (dispatch_of_dispatch16 h)

/-- Dispatch disjunction + non-Wieferich witness ⇒ False
(lane128 collapse consumers). -/
theorem false_of_dispatch_disj {s : PronicRawSol} {k ℓ p : ℕ}
    (hk : 2 ≤ k) (hy : s.y = k * (k + 1)) (ht : s.t = 2 * ℓ + 1)
    (hℓ : 1 ≤ ℓ) (hp : Nat.Prime p) (hpdvd : p ∣ 2 * k + 1)
    (hnw : ¬ p ^ 2 ∣ 2 ^ (p - 1) - 1)
    (hdisj :
      ((∀ CA0 : ℤ, (k : ℤ) ^ (2 * (2 * ℓ + 1))
          ∣ polyA (k * (k + 1)) CA0
        → (k : ℤ) ∣ CA0 - root0 (k * (k + 1))
        → (k : ℤ) ^ (2 * (2 * ℓ + 1))
          ∣ phi CA0 (gammaElt (k * (k + 1)) s.x))
      ∧ (∀ CB0 : ℤ, ((k + 1 : ℕ) : ℤ) ^ (2 * (2 * ℓ + 1))
          ∣ polyA (k * (k + 1)) CB0
        → ((k + 1 : ℕ) : ℤ) ∣ CB0 - root0 (k * (k + 1))
        → ((k + 1 : ℕ) : ℤ) ^ (2 * (2 * ℓ + 1))
          ∣ phi (conjRoot (k * (k + 1)) CB0)
              (gammaElt (k * (k + 1)) s.x)))
      ∨ ((∀ CA0 : ℤ, (k : ℤ) ^ (2 * (2 * ℓ + 1))
          ∣ polyA (k * (k + 1)) CA0
        → (k : ℤ) ∣ CA0 - root0 (k * (k + 1))
        → (k : ℤ) ^ (2 * (2 * ℓ + 1))
          ∣ phi (conjRoot (k * (k + 1)) CA0)
              (gammaElt (k * (k + 1)) s.x))
      ∧ (∀ CB0 : ℤ, ((k + 1 : ℕ) : ℤ) ^ (2 * (2 * ℓ + 1))
          ∣ polyA (k * (k + 1)) CB0
        → ((k + 1 : ℕ) : ℤ) ∣ CB0 - root0 (k * (k + 1))
        → ((k + 1 : ℕ) : ℤ) ^ (2 * (2 * ℓ + 1))
          ∣ phi CB0 (gammaElt (k * (k + 1)) s.x)))) :
    False := by
  rcases hdisj with ⟨hA, hB⟩ | ⟨hA, hB⟩
  · exact false_of_pm hk hp hpdvd hnw hℓ
      (pm_of_ksplit hk hy ht hA hB)
  · exact false_of_pm hk hp hpdvd hnw hℓ
      (pm_of_conj_ksplit hk hy ht hA hB)

/-- No RawSol at y ∈ {72,272,992} with t odd. Unlabelled. -/
theorem pronic_r2_odd_false {s : PronicRawSol}
    (hr2 : s.y = 72 ∨ s.y = 272 ∨ s.y = 992) (hodd : Odd s.t) :
    False := by
  obtain ⟨ℓ, ht⟩ := hodd
  have hℓ : 1 ≤ ℓ := by
    have ht3 := s.ht
    omega
  rcases hr2 with h | h | h
  · exact false_of_dispatch_disj (s := s) (k := 8) (ℓ := ℓ) (p := 17)
      (by decide) (by omega) ht hℓ (by decide) (by decide)
      (by decide)
      (dispatch_r2 (s := s) (k := 8) (ℓ := ℓ) (by omega)
        (Or.inl h) ht hℓ)
  · exact false_of_dispatch_disj (s := s) (k := 16) (ℓ := ℓ) (p := 3)
      (by decide) (by omega) ht hℓ (by decide) (by decide)
      (by decide)
      (dispatch_r2 (s := s) (k := 16) (ℓ := ℓ) (by omega)
        (Or.inr (Or.inl h)) ht hℓ)
  · exact false_of_dispatch_disj (s := s) (k := 31) (ℓ := ℓ) (p := 3)
      (by decide) (by omega) ht hℓ (by decide) (by decide)
      (by decide)
      (dispatch_r2 (s := s) (k := 31) (ℓ := ℓ) (by omega)
        (Or.inr (Or.inr h)) ht hℓ)

/-- No RawSol at y ∈ {272,992} at any t: y % 3 = 2 forces t odd
(checked free kill), odd case is `pronic_r2_odd_false`. These
two bases are closed outright, no label. y=72 even t remains. -/
theorem pronic_272_992_false {s : PronicRawSol}
    (h : s.y = 272 ∨ s.y = 992) : False := by
  rcases h with h | h
  · exact pronic_r2_odd_false (Or.inr (Or.inl h))
      (odd_t_of_pronic19_mod3 s (by omega))
  · exact pronic_r2_odd_false (Or.inr (Or.inr h))
      (odd_t_of_pronic19_mod3 s (by omega))

#print axioms crt_combine_two_int
#print axioms aligned_combine_false
#print axioms side_split_prime_power
#print axioms dispatch_prime_power_sides
#print axioms dispatch_r2
#print axioms dispatch_of_dispatch16
#print axioms pronic_restated_of_dispatch16
#print axioms pronic_r2_odd_false
#print axioms pronic_272_992_false

end Lane1298Pronic
