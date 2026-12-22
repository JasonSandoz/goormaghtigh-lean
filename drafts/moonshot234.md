# Moonshot234 — mod-2 Galois image / Frobenius traces vs Selmer/rank

Verdict: **KILLED**. `closes=0`, `delta_paid=0`. Script `drafts/moonshot234.py`, run EXIT:0.
No commit, no local Lean.

## Duplicate check
- `drafts/theories2/t19.md` already killed cutting Selmer by auxiliary-prime
  factorisation types / Chebotarev (vacuity: unramified at good odd `p` ⇒ local
  Kummer condition automatic).
- Image itself already known: field drafts deduce `Gal(f_t)=S_{2t-1}`
  (transposition from tame `e=2` ramification + large cycle/Jordan;
  e.g. `branchA_t16_t17_field_data.md`, `branchA_t18_t19_field_data.md`).
- Analytic-rank-from-traces already killed in `swarm117_moonshot84/101`.
This lane tested only the distinct sliver: Serre-type image consequences and
traces (mod 2 and full integer) as a *different* Selmer/rank mechanism.

## Setup
`C_t: X^2=f_t(y)`, `f_t=4R_{2t}(y)-3`, `deg n=2t-1=2g+1`.
`J[2]=V={even subsets of the n roots}`, `dim V=2g`, Gal permutes roots, so
image is `S_n ↪ Sp_{2g}(F_2)` — far from Serre-open-image-large; it is the
hyperelliptic permutation representation. For good odd `p`, Frob cycle type =
factor degrees of `f_t mod p`, `dim V^{Frob=1}=(#factors)-1`
`= dim J(Q_p)/2J(Q_p)`.

## Computation (t=12,17,18,19; good odd p≤400; exact, pure python)
1. **Mod-2 trace is coarser than factorisation, not new.**
   Asserted at every prime: `tr(Frob_p|V) = a_p mod 2 = 1+#{roots mod p} mod 2`,
   `a_p=p+1-#C_t(F_p)`. At fixed `a_p mod 2`, `dim V^{Frob=1}` still ranges
   e.g. t=12: `{1..7}` (even) / `{0..4}` (odd); t=18: `{1..7}` / `{0..6}`.
   So trace-mod-2 cannot even recover the local Selmer dimension that
   factorisation type gives for free.
2. **Full trace is not J[2] data.** Same factorisation type, different `a_p`
   occurs at every slice (t=12: 17 such types, e.g. type `(6,17)`, `a_p∈{-7,-3}`;
   t=17: type `(12,21)`, `a_p∈{-5,-1,9}`). Full `a_p` is Tate-module/L-factor
   data; using it for rank is the analytic (BSD/GRH) route, already killed.
   Nagao sums `(1/log X)Σ_{p≤X}-a_p log p/p` oscillate by ≳0.7–1.3 over
   X=50..400 (t=18: 3.41,3.87,4.71,4.64; t=17: 0.85,1.26,0.99,1.66) with no
   unconditional error term at conductor scale — no rank certificate, and
   nothing that touches `delta_class`/Coleman.
3. **Image ⇒ H¹ inflation vanishes, which is just existing descent.**
   `n` odd ⇒ permutation module `F_2^n = V ⊕ diagonal`, and Shapiro gives
   `H^1(S_n,F_2^n)=H^1(S_{n-1},F_2)=F_2=H^1(S_n,F_2)`, hence `H^1(S_n,V)=0`
   (brute cocycle check at n=5: dim 0). So restriction
   `H^1(Q,V)→H^1(K,V)` (K splitting field) is injective — exactly the
   descent-algebra identification already in use. Target
   `Hom(G_K^ab/2,V)` is huge; local conditions are the whole content.
   No dimension bound follows. Commutant `F_2` / `End(J)=Z`-type conclusions
   likewise give no rank bound (simple AVs have arbitrary rank; orbit
   divisors already supply the lower bounds).
4. **Twist invariance (structural kill).** Quadratic twist `X^2=d·f_t` has the
   same root set, hence identical `J[2]` Galois module and identical
   `a_p mod 2` (`a_p→χ_d(p)a_p`, `-1=1 mod 2`), while Selmer/rank are
   twist-sensitive in general. The mod-2 image alone therefore cannot pin
   Selmer dimension; any purported bound must re-import the bad set `S` and
   local conditions — i.e. the existing descent, with `delta_class` intact.

## Ceiling
None beyond existing state: no Selmer cut, no rank bound, no delta payment,
no Coleman input. Do not re-staff "Serre image / Frobenius traces" variants;
the three refutations are (i) trace-mod-2 ⊊ factorisation type,
(ii) full trace = L-data/BSD route, (iii) twist invariance of `J[2]`.

## Friction
- First H¹ brute-force returned dim −4: equation rows built with `|=` instead
  of `^=`, so repeated variables (h=id) failed to cancel. Fixed; dim 0.
  Rule: F2 equation rows always XOR-accumulate.
- Nagao sum initially unnormalised (missing `1/log X`), giving absurd 18–28;
  caught against kerDim scale. Rule: sanity-check heuristic sums against
  known kerDim before quoting.
- Duplicate surface is large (t19 + field drafts + moonshot84/101); briefs
  proposing Frobenius/image ideas should cite t19 §3 first.
