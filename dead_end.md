# Dead ends

Theories/routes tried and shown not to work, so they are not retried. Add dated entries with the reason and evidence.

- 2026-12-18: Composite-t pullback — d∣t gives divisibility R_{2d}(y)∣x²+x+1 only, no solution of lower curve. Do not use as reduction.
- 2026-12-18: Jacobian cyclotomic factorisation for C_t, t=6..22 — f_t=4R_{2t}(y)-3 irreducible over ℚ (sympy), no factorisation. Architecture A τ(2t-1)-1 is rank prior only, wrong as unit count at t=6.
- 2026-12-18: t=9 norm-only Thue — R_6(y) Eisenstein norm iff y+1 norm, infinitely many y (y=a²-1). Mixed-β coupling is the real content; norm alone gives no bound.
- 2026-12-18: BHV hypothesis as formalized (no Q≠0) — false at (R,Q,ℓ)=(-1,0,15). Repair before use; formalizing BHV itself infeasible.
- 2026-12-18: Spectral q=4 — slope S_+(4)≈0.6196 < 2/3 fails. q=7/4 is the working choice.
- 2026-12-18: c5_mod3_sieve (t=5) — order claimed 36, actual 72; odd-index argument fails.
- 2026-12-18: Odd-p MW sieve as Selmer dodge for C13/C19 — still needs rank bound + MW generators; no repo template vs p=2 exact-3.
- 2026-12-18: Branch-B t∈{7,13,19} for THIS leaf — that restriction came from R1.H2.R1 preloads (t≡1 mod 6, divisors 1 mod 6); R1.H2.R2.H2 has no such preload, mod-3 gives no t cut for y≡8 (mod 12). Branch B needs t∈{6,…,21} + t=22 finite. Do not import the {7,13,19} dispatch here.
- 2026-12-18: "y≤2000 closed" as single theorem — piecewise assembly only; 52 bases lacked per-base theorems (33 QR-cover killed in draft, 19 pronic reduced to t≥2521). Spectral tail does not bound t for y≤2000, so pronic/BHV conditionality cannot be discharged by the tail.
- 2026-12-18: t=22 range y≲3010 — audit constants; formalized adapter gives y≤3640 (log y<8.2). Sieve kills full formalized range (137 candidates branch A; branch B 27 values y≡20 mod 60).
- 2026-12-18: Repo dim(unit Selmer)=3 for C6 as cited fact — unit coefficients missing from repo, unreproducible as stated; recompute via PARI (h_K=1 certified deg 11; C7 deg 13 h=1 certified; zone3 t=3,4,5 h=1 certified).
