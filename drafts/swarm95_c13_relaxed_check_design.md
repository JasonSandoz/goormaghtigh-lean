# swarm95 — C13 prime 269 Option C: relaxed-class finite check design

Scope ONLY this file. Light only: no Lean/git/heavy/GHA/downloads
by author; no computation run. Inputs:
`drafts/swarm95_c13_269_g1_decision.md` (§§1/4C/5, esp. the
strict/relaxed reduction and the two interpretation lines),
`drafts/prime269_audit.md` (§§1–3: `β₀`, `P_twin`, (★), kernel
pass), `drafts/swarm95_c13_269_spec.md` (§§0/3 acceptance,
labels), `drafts/swarm95_c13_269_redundancy_probe.md` (P0/P1,
§3 negative controls). This note designs the check and closes
the norm-adjustment and quotient-completeness steps on paper.
It authorizes no run and discharges nothing. Labels stay
verbatim until §6 lines print fresh: `[269]`, GRH,
`delta_paid=0`, `poitou_owed=1`, `grh=1`. H2 OPEN.

## 0. Headline

Option C is a **one-column extension** of the exported system,
not an enlarged-S re-export. The exported ambient `U_S`
(dim 45) plus one explicit global element `γ` carrying the
`β₀` parity direction at 269 spans every possible true or
relaxed Selmer element (§2, quotient completeness). Evaluating
the existing row functionals plus the (★) functional on `γ`
gives a 46-column system whose kernel is exactly `Sel_L`
(§4). The single undecided bit of G1 §1 — does the extra
relaxed class localize in `L ∖ U` or in `(U+L) ∖ (U ∪ L)` —
is the value of (★) on the extra relaxed kernel vector.

Two decisive outcomes, no third:

- `star_extra=1`: `dim Sel_L = 2`, `Sel_L = ker M`, same
  representatives `α₀, α₁`; `[269]` discharged via spec §3
  Option A lines (§6), GRH + B2a labels survive, σ/cond2/
  Slot V stand unchanged.
- `star_extra=0`: `dim Sel_L = 3`, exported kerDim 2 is
  wrong, explicit extra Selmer element in hand;
  STOP-and-report, σ/cond2/Slot V/Poitou instantiation
  reopen. This is a result, not a failed check, and must not
  be reverted or relabelled.

Anything else (no `γ`, wrong rank, control failure, timeout)
is STOP with the ceiling unchanged: `dim Sel_L ∈ {2, 3}`
given GRH + B2a, `[269]` stands, fall through to Option B
(enlarged-S) or D (carry `omitted_complete`) per G1 §5.

The one trap this design exists to avoid: **`β₀ = 14 − θ` is
a local witness, not the 46th column.** It has the right
269-parity, but globally it is not in the relaxed ambient
(§2.3). A check that appends `β₀` itself proves nothing.

## 1. Setup (all on record, nothing recomputed here)

C13: `K = Q(θ)`, `[K:Q] = 25`, `S_fin = [2, 3, 538073,
1167482317, 3456875449, 140841385373621]`, exported ambient
`U_S` dim 45 with basis `a₀…a₄₄`, matrix `M` 45×45, rank 43,
`ker M = ⟨α₀, α₁⟩`, `α₀ = a₀a₂`, `α₁ = a₆a₁₀a₁₁`,
`d₀ = α₀α₁` (audit §§1/3). `index = 1101824 = 2^12·269`;
269 unramified in `K`, model-bad, index prime — no step may
use Dedekind at 269 or reduce in the power basis mod 269
(probe §0; `α₁`'s generators already have denominator 269).

At 269: `c = #{P | 269}` (unknown on record; P0 enumerates),
`U = U_269`, `L = Im_269`, both maximal isotropic dim `c−1`
in `ker N_269` (dim `2c−2`), `U ∩ L` codimension 1 in each,
`β₀ = 14 − θ ∈ L ∖ U` with `v_{P_twin}(β₀) = 1` at the
unique `f = 2` prime `P_twin | 269`, `v_P(β₀) = 0` at all
other `P | 269` (audit §2). For `α ∈ U ∩ ker N_269`:

    α ∈ L  ⟺  ⟨α, β₀⟩_269 = 1        (★)

and `⟨α₀, β₀⟩_269 = ⟨α₁, β₀⟩_269 = 1` exactly (audit §3).
Strict/relaxed (G1 §1): `Sel_strict = ker M` dim 2,
`Sel_relaxed` dim 3 by Greenberg–Wiles on the strict/relaxed
dual pair, `ker M ⊆ Sel_L ⊆ Sel_relaxed`, `dim Sel_L ∈
{2, 3}`. In this design Greenberg–Wiles is a **consistency
control only** (§4.3); the discharge implication does not
load on it, and PT-269 dimension invariance (G1 = NO) is not
used anywhere.

Dependencies allowed: GRH-labelled ambient identification
`U_S = K(S,2)` (bnfcertify EXIT:124 @3600s on record, no
rerun), B2a (Cassels maximal isotropy, beta-span `= Im_v` at
`v ∈ S_fin`, unramified criterion outside `S_fin ∪ {269}`).
Forbidden (spec §1.3 as interpreted in G1 §5.2, which must be
on record before acceptance): delta_class bound, the owed
BDDF Poitou row, C13 descent conclusion, GRH beyond its
existing labelled ambient use.

## 2. Quotient completeness and norm adjustment (on paper)

Write `S_K` for primes of `K` above `S_fin`,
`K(S,2) = {α ∈ K*/K*² : v_P(α) even ∀ P ∉ S_K}`, and
`K(S∪269,2)` analogously with primes above 269 also allowed
odd. Parity map `φ : K(S∪269,2) → F₂^c`,
`φ(α) = (v_P(α) mod 2)_{P|269}`; `ker φ = K(S,2)`. Let
`e_twin ∈ F₂^c` be the unit vector at `P_twin`, so
`φ(β₀) = e_twin` as a local parity statement (audit §2).

### 2.1 Parity of the local conditions

`φ(U) = 0` by definition. `φ(L) = {0, e_twin}`: `L ∩ U` has
codimension 1 in `L` and `β₀ ∈ L` has parity `e_twin`, so
every element of `L` is in `L ∩ U` (parity 0) or in
`β₀·(L ∩ U)` (parity `e_twin`). Same for `U + L`:
`φ(U+L) = {0, e_twin}`. No other parity vector — in
particular no `e_P` for `P ≠ P_twin`, no sum of two — can
occur for a true or relaxed Selmer element, whatever `c` is.
This is why one extra direction suffices and `45 + c`
columns are not needed. (Norm alone would allow more:
`Σ f_P·v_P(α) ≡ v_269(Nα) = 0 mod 2` is one equation on
`F₂^c`; the local condition is what cuts it to `{0, e_twin}`,
using `f_{P_twin} = 2`.)

### 2.2 The quotient statement

**Claim Q.** Let `γ ∈ K*/K*²` satisfy

  (i)   `γ ∈ K(S∪269,2)` (even valuations outside
        `S_K ∪ {P | 269}`);
  (ii)  `φ(γ) = e_twin` (odd at `P_twin`, even at every
        other `P | 269`).

Then `⟨U_S, γ⟩` contains `Sel_L` and `Sel_relaxed`, and
`γ ∉ U_S`, so the quotient is exactly one extra direction.

Proof. Let `α ∈ Sel_L` (relaxed identical). Outside
`S_fin ∪ {269}` the local condition is unramified (B2a), so
`α ∈ K(S∪269,2)`; at 269, `α_269 ∈ L`, so by §2.1
`φ(α) ∈ {0, e_twin}`. If `φ(α) = 0` then `α ∈ K(S,2) =
U_S` (GRH-labelled identification — this is the only place
GRH enters). If `φ(α) = e_twin` then `α/γ` has even
valuations at every `P | 269` and outside `S_K`, i.e.
`α/γ ∈ K(S,2) = U_S`, so `α ∈ γ·U_S`. `γ ∉ U_S` since
`U_S` elements have `φ = 0 ≠ e_twin`. ∎

Note Q needs no norm hypothesis on `γ` and no dimension
formula. It also shows what a completeness failure would
have to look like: a Selmer element outside `⟨U_S, γ⟩`
refutes B2a-unramified, §2.1, or `U_S = K(S,2)` — each
already a named label, none silently assumed away.

### 2.3 Why `β₀` is not `γ`, and the norm adjustment

`β₀` satisfies (ii) locally but (i) is not on record and
must not be assumed: `(β₀)` has odd-valuation primes
outside `S_K ∪ {P | 269}` in general (its norm
`Nβ₀ = f(14)/4` up to the repo sign convention is not
`S_fin`-supported squarefree part on record), so
`β₀ ∉ K(S∪269,2)` until a verifier proves otherwise.
Appending `β₀` as a column would test a coset that contains
no Selmer element and miss the coset that might. The
adjustment problem is exactly: find `γ` satisfying (i)+(ii),
i.e. kill `β₀`'s outside odd valuations by a factor that is
even at 269 — equivalently, in ideal terms,

    (γ) = P_twin · 𝔰 · 𝔟²,   𝔰 an S_K-ideal, 𝔟 fractional,

i.e. `[P_twin] ∈ Cl_S(K)²` in the S-class group
`Cl_S(K) = Cl(K)/⟨S_K prime classes⟩`. Existence is a
genuine arithmetic condition, not a formality; §3 prices
solving it, §4.3 handles the inconsistent case where the
solver reports it has no solution.

Norm adjustment. Prefer `γ` also with `Nγ ∈ Q*²`, so the
norm rows of the extended system read cleanly. This is a
normalization, not a hypothesis of Q: `v_ℓ(Nγ)` is already
even for `ℓ ∉ S_fin ∪ {269}` by (i), and
`v_269(Nγ) ≡ Σ f_P φ(γ)_P = f_{P_twin} = 2 ≡ 0 mod 2`, so
the squarefree part of `Nγ` is `S_fin`-supported (plus sign).
Multiplying `γ` by an ambient element `a ∈ U_S` preserves
(i)+(ii); normalization is possible iff that squarefree
part lies in the norm image `N(U_S) ⊆ Q*/Q*²`, checkable
from the exported norm rows. If it does not, **keep the
unnormalized `γ`** and let the norm rows in §4 decide:
combinations `γ·a` with `N(γa)` a square are exactly what
the extended kernel computes, and discarding `γ` for norm
reasons would silently assume the answer. Record which case
occurred (`norm=square|adjusted|unnormalized`) in the
RESULT line; all three are acceptance-eligible.

## 3. Constructing `γ` (design; not run, not authorized)

C0 = probe P0, unchanged: `idealprimedec(nf, 269)`, list
`(e_P, f_P)`, `Σ e_P f_P = 25`, every `e_P = 1`, identify
`P_twin` (`f = 2`, `θ ≡ 14 mod P_twin`), machine-check
`v_{P_twin}(β₀) = 1`, `v_P(β₀) = 0` elsewhere above 269,
some `f_P` odd; cross-check by `factorpadic`, never
Dedekind. `ok=1` or STOP.

C1 = solve `[P_twin] ∈ Cl_S(K)²` and produce explicit `γ`,
using the **same GRH-labelled bnf data** the export already
relies on (no bnfcertify rerun, no cap raise, no new GRH
strength). Preferred route: discrete log of `[P_twin]` in
the bnf class-group presentation modulo `S_K` prime classes,
solve the square-root linear system, then
`bnfisprincipal(P_twin·𝔰·𝔟⁻²)`-type extraction of `γ` with
explicit `𝔰, 𝔟`. Fallback route `bnfsunit` at
`S_fin ∪ {269}` and extract the `e_twin` element: this
computes the full `45 + c` ambient and may cost what
Option B's ambient step costs, so it is a **pricing gate**,
not a silent escalation — if C1 cannot be done light from
cached/recomputable bnf data, STOP and main chooses heavy-C
vs Option B on record (C still saves downstream
re-derivation if `dim = 2`; B is deterministic). Timeout is
EXIT:124 reported as such; caps frozen.

C2 = verifier, independent of the solver, exact: given
explicit `γ` (coefficients + denominators), `𝔰`, `𝔟`, check
as ideals in the maximal order `(γ) = P_twin·𝔰·𝔟²`
(this one equality certifies (i) and (ii) simultaneously —
no prime-by-prime search), check `Nγ` squarefree part and
sign, check `γ ∉ U_S` via `φ`. Valuations via ideal
arithmetic only; any power-basis reduction mod 269 in the
verifier is a STOP (index prime). A bare solver printout
without C2 is not an artefact (spec §1.3).

## 4. The finite check

### 4.1 Rows

Pin the consumed export (hash/date; stale-basis control,
probe §3.4). Row functionals, evaluated on `γ` by the same
code path that must first reproduce `M` exactly from the
`a_j` (control: reproduced `M` byte-/entry-identical to
export, rank 43, ker supports `{0,2}`, `{6,10,11}`):

- norm rows: `v_ℓ(N·) mod 2` for `ℓ ∈ S_fin`, sign row —
  as in `M`;
- local rows at `v ∈ S_fin`: Cassels pairing against the
  exported beta spans (dims `12/8/5/5/3/5 = dim Im_v`, B2a)
  — as in `M`;
- (★) row: `★(x) = ⟨x, β₀⟩_269 = ∏_{P|269} nfhilbert(nf,
  x, β₀, P)`, on all 45 `a_j` (probe P1; tame-formula
  cross-check `Legendre(Norm_{F_269²/F_269}(x mod P_twin))`
  for units) and on `γ` (Hilbert product; `γ` is not a unit
  at `P_twin`, tame shortcut does not apply to the `γ`
  entry).

`M_rel = [M | m_γ]` (45×46, relaxed system: no (★) row),
`M_true = M_rel` plus (★) row (46×46).

### 4.2 Kernel = Selmer (on paper)

`ker M_true = Sel_L` given Q + B2a + GRH-ambient. Inclusion
⊆: `x ∈ ⟨U_S, γ⟩` in the kernel has norm a square
(norm rows + §2.3 parity outside `S_fin`), lies in `Im_v`
for `v ∈ S_fin` (local rows, B2a), is unramified outside
`S_fin ∪ {269}` (Q(i) for both cosets), and at 269:
`φ(x) ∈ {0, e_twin}` and `★(x) = 1` imply `x_269 ∈ L`,
because writing `x = β₀^ε·u` locally with `ε = φ(x)_{twin}`,
`u ∈ U ∩ ker N_269` (using `Nβ₀ ∈ Q_269*²`, audit §2:
`f(14)` is a `Q_269`-square), (★) for `u` reads
`⟨u, β₀⟩ = ⟨x, β₀⟩/⟨β₀, β₀⟩^ε`, and `⟨β₀, β₀⟩_269 =
⟨β₀, −1⟩_269 = 1` by the tame formula (`−1` a unit,
`Norm_{F_269²/F_269}(−1) = 1`). So `u ∈ L ∩ U` by (★) and
`x ∈ L`. Inclusion ⊇: `Sel_L ⊆ ⟨U_S, γ⟩` by Q, and every
row vanishes on a Selmer element by B2a/(★) — (★) vanishing
is `β₀ ∈ L` plus isotropy of `L`. Same argument without
the (★) row: `ker M_rel = Sel_relaxed`. ∎

### 4.3 Expected values and the inconsistency STOPs

Pre-registered expectations, all required for PASS:
`rank M_rel = 43`, `ker M_rel` dim 3 with basis
`α₀, α₁, ξ = γ·a` (`a ∈ U_S` explicit), `★(α₀) = ★(α₁) = 0`
(audit §3 reproduced), `★` nonzero somewhere on the ambient
norm kernel (probe P1(i) internal control). Then
`dim Sel_L = 2` iff `★(ξ) = 1`, `= 3` iff `★(ξ) = 0`;
`★(ξ)` is independent of the choice of `ξ` mod `ker M`
since `★` vanishes there, and of `γ` mod `U_S` (column
operation; §5 control).

Deviations are STOP, never PASS-by-reinterpretation:
`rank M_rel = 44` (relaxed dim 2, contradicting the
Greenberg–Wiles strict/relaxed codimension), C1 reporting
`[P_twin] ∉ Cl_S(K)²` (no `γ`; same contradiction — a
relaxed element of parity `e_twin` would itself be a `γ`),
`★` identically zero on ambient, `★(αᵢ) ≠ 0`, reproduced
`M` ≠ exported `M`. Each means an input (ambient
identification, B2a row characterization, `γ`, machinery)
is wrong in a way that could also void §4.2; the ceiling
stays `dim Sel_L ∈ {2, 3}`, labels stand, audit/fall
through to B. In particular the no-`γ` branch is **not** a
discharge: its certificate would rest on the same bnf
completeness whose GRH label is still carried.

## 5. Negative controls (all must fail correctly)

1. Internal: `★` nonzero on ambient norm kernel; mutation
   `α₀·a_j` with `⟨a_j, β₀⟩ = −1` (norm-adjusted) rejected
   by `M_true` (probe §3.1).
2. `β₀`-as-column: C2 verifier run on `β₀` must reject it
   as a `γ` (fails (i) and/or norm support). If it accepts,
   the verifier is broken — STOP, all C output void.
3. Wrong-prime: identical template pretending ramified
   `538073 ∈ S_fin` (beta span 5) is omitted must fail at
   kernel-pass/row stage (probe §3.2); record failing line.
4. Invariance: replace `γ` by `γ·α₀`; `rank M_rel`,
   `ker` dims, `★(ξ)` unchanged. Replace `γ` by an ambient
   element; C2 parity check must reject.
5. Sign/convention: `β₀` vs `−β₀`, `θ` vs `z = 1/θ` give
   same `★` on units and same `★(ξ)` (probe §3.3).
6. Reciprocity sanity: Hilbert-symbol product over
   `S_fin ∪ {269, ∞}` equals 1 on ambient norm-kernel pairs
   and on `(ξ, β₀)`-type pairs used in §4.2.

## 6. Acceptance (exact RESULT/EXIT)

Fresh run only; stale lines never carry over. Dim-2 outcome
prints, verbatim and in order:

```
RESULT c13_269_relaxed gamma_parity=e_twin norm=<square|adjusted|unnormalized> ok=1
RESULT c13_269_relaxed rank_rel=43 ker_rel=3 star_extra=1 ker_true=2 ok=1
RESULT c13_269_redundancy PASS
RESULT sfin_reconfirm C13 PASS-WITH-269-REDUNDANCY
EXIT:0
```

(the last two are spec §3 Option A lines; Option C is an
Option A discharge — export byte-identical,
`omittedModelBadPrimes == [269]` stays, discharge record in
the instantiation brief cites the C0/C1/C2 + §4 artefacts;
metadata-only A2 re-export only with field-by-field diff).
Dim-3 outcome prints:

```
RESULT c13_269_relaxed rank_rel=43 ker_rel=3 star_extra=0 ker_true=3 ok=1
RESULT c13_269_relaxed STOP dimSel=3 exported_kerDim=2
EXIT:1
```

with `ξ` explicit in the artefact; downstream reopening is
main/Jason's call, not this check's. Any §4.3 deviation,
control failure, missing/duplicated line, or traceback:
`RESULT c13_269_relaxed STOP reason=<named>` + `EXIT:1`;
timeout: same STOP line + `EXIT:124`. No PASS line may
print without C0+C2 `ok=1`, reproduced-`M` control, and
§5 controls on record. Acceptance discharges `[269]` only;
GRH, `delta_paid=0`, `poitou_owed=1`, `grh=1` survive it,
and no Poitou-row instantiation may be presented as
unconditional on the GRH/B2a labels.

## 7. Pricing, gates, decision owed

Design sign-off + adversarial review of §§2/4.2: 1–2 light
slots. C0, P1/(★) row, C2, matrix algebra: light CAS,
serialized main-agent slots, minutes each. C1: light iff
bnf data cached/recomputable within existing caps; the
`bnfsunit(S_fin ∪ {269})` fallback is the pricing gate
(§3) — heavy-C vs Option B decided on record before any
heavy slot, caps frozen either way, no Lean, no cap raises
(R3/cap raises need Jason). Kill conditions: §4.3 STOPs,
C1 pricing gate refused, review does not sign §§2/4.2 —
each falls through to the Option B decision per G1 §5.3,
not to silent extension. Decision owed (main/Jason):
record G1 §5 lines 1–2 (PT-269 rejected; §1.3
interpretation), then choose C (this design) vs B vs D.

Ceilings, stated once: before §6 lines, allowed claim is
"`ker M ⊆ Sel_L`, `dim Sel_L ∈ {2, 3}` given GRH + B2a,
relaxed-class bit undecided, `[269]` + GRH labels stand";
forbidden: "dimension invariance", "`β₀` column appended",
"no `γ` so complete", dropping `[269]`. After dim-2 PASS:
"`Sel_L = ker M` dim 2 modulo GRH + B2a, `[269]`
discharged, σ/cond2/Slot V unchanged". After dim-3 STOP:
"`dim Sel_L = 3` modulo GRH + B2a, exported row wrong,
downstream reopened" — and nothing stronger in either case.

FOLD: Option C = exported 45-column system + one explicit
`γ` with `(γ) = P_twin·𝔰·𝔟²` (parity `e_twin` at 269, even
outside `S_fin ∪ {269}`, norm square or honestly
unnormalized), which by quotient completeness (§2: local
parity at 269 is only `{0, e_twin}`) spans all of
`Sel_L`/`Sel_relaxed` over `U_S`; `β₀` itself is not `γ`.
Extended kernel with (★) row is exactly `Sel_L` (§4.2);
`rank_rel=43/ker_rel=3` is the Greenberg–Wiles consistency
control, `star_extra` is the one bit deciding
`dim Sel_L = 2` (spec §3 Option A PASS lines, `[269]`
discharged, GRH/B2a/`delta_paid=0 poitou_owed=1 grh=1`
survive) vs `dim Sel_L = 3` (STOP, exported row wrong).
No-`γ`/rank-44/control failure = inconsistency STOP,
ceiling `dim Sel_L ∈ {2, 3}` unchanged, fall through to B.

Friction footer:
- Trouble: G1 §4C's phrase "`β₀`-type explicit elements are
  candidates" invites appending `β₀` itself as the 46th
  column; `β₀` has correct 269-parity but uncontrolled
  outside valuations and norm, so that check would test the
  wrong coset and could print a vacuous dim-2 PASS — the
  same shape of error as PT-269 (local statement silently
  promoted to global), one level down.
- Smallest fixing rule: any extra-direction column must
  carry a verifier-checked global certificate
  `(γ) = P_twin·𝔰·𝔟²` plus norm squarefree part before its
  row values are computed; local witnesses (`β₀`) may define
  functionals, never columns. Pre-register the consistency
  expectations (`rank_rel=43`, no-`γ` = STOP not PASS) so an
  inconsistent input set cannot be cherry-picked into a
  discharge.
- Measure: C either prints the §6 dim-2 line set with C2
  `ok=1` and controls on record, prints the dim-3 STOP with
  explicit `ξ`, or stops at a named gate with ceiling
  `dim Sel_L ∈ {2, 3}` and labels intact; any PASS quoting
  a `β₀` column, a bare solver printout, or a no-`γ`
  completeness claim is a HOLD.
