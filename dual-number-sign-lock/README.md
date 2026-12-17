# Dual-Number Sign Lock

**Credit: Gemini (Google) Neon High — theorem guidance.**

Zone 5, Goormaghtigh H2 (`x^2+x+1=R_{2t}(y)`, even `y>=62`, `t>=6`, `ell=0`).
Components classical (Clifford 1873 dual numbers; Choi 2022; Nagell-Stolt);
combination apparently novel in context, no priority claim. See
`dual-number-sign-lock.md` for novelty audit.

## Theory

Pell orbit `2y^t+X sqrt(y-1)=alpha0 eps+^k`, `N(alpha0)=3y+1`,
`N(eps+)=+1`, `alpha0=u0+v0 sqrt(y-1)`, `eps+=T+W sqrt(y-1)`.

Positivity lock: `u0^2-(y-1)v0^2=3y+1>0` so both embeddings share sign
of `u0`; `U_k=2y^t>0` forces `u0>0`.

```math
\mathbb Z[\sqrt{y-1}]/(y-1)\cong(\mathbb Z/(y-1))[\delta]/(\delta^2),\qquad
U_k\equiv u_0T^k\pmod{y-1},\qquad u_0T^k\equiv2\pmod{y-1}
```

```math
q\mid y-1\ \text{odd prime}\implies \sigma_q\tau_q^{\,k}=1,\quad
u_0\equiv2\sigma_q,\ T\equiv\tau_q\pmod q
```

T1-5 square bases `y=z^2,z>=4`: Nagell bound `0<u0<z^2-1` collapses
congruence to `u0=2` impossible or `u0=2z, v0=+-1` principal only.

## Lean

`h2_dual_number_sign_lock.lean` — algebraic core, Mathlib only.
Status: LEAN-GREEN, check5.log (0 errors, standard axioms). Boundaries: Pell-class
decomposition and Nagell minimal representative are hypotheses, not
formalised; [62,600] computation not formalised. Zone 5/R1.H2 open.
