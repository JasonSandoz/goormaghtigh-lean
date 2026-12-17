# Dual-Number Sign Lock — novelty note

**Credit: Gemini (Google) Neon High — theorem guidance.**

## Verdict (2026-12-17 literature search)

Components are classical; the specific combination appears new in context.
No prior source was found stating this sign-lock for the Goormaghtigh H2
Pell orbit. This is **not** a claim of a new fundamental theorem, and
absence in search is not proof of novelty — a MathSciNet/zbMATH check by a
specialist would be needed before any priority claim.

Classical components:
- Dual numbers $a+b\varepsilon$, $\varepsilon^2=0$: Clifford, 1873.
  https://en.wikipedia.org/wiki/Dual_number
- Reduction of the fundamental Pell unit in
  $\mathbb Z[\sqrt D]/\langle D\rangle$ and its multiplicative order:
  Choi, *The order of the fundamental solution of $X^2-DY^2=1$ in
  $\mathbb Z[\sqrt D]/\langle D\rangle$*, Integers 22 (2022).
  http://www.sfu.ca/~schoia/paper/order.pdf
- Fundamental-solution bounds for $u^2-Dv^2=N$: Nagell–Tchebicheff,
  refined by Stolt; see Matthews–Robertson–Srinivasan.
  http://numbertheory.org/PDFS/nagell2.pdf

Apparently new combination (this project, unverified computation):
for $2y^t+X\sqrt{y-1}=\alpha_0\varepsilon_+^k$,
$N(\alpha_0)=3y+1$, $N(\varepsilon_+)=+1$:

```math
\mathbb Z[\sqrt{y-1}]/(y-1)\cong(\mathbb Z/(y-1))[\delta]/(\delta^2),\qquad
U_k\equiv u_0T^k\pmod{y-1},\qquad u_0T^k\equiv2\pmod{y-1}
```

```math
q\mid y-1\ \text{odd prime}\implies \sigma_q\tau_q^{\,k}=1,\quad
u_0\equiv2\sigma_q,\ T\equiv\tau_q\pmod q,\ \sigma_q,\tau_q\in\{\pm1\}
```

plus positivity lock $u_0>0$, and T1-5: on even square bases
$y=z^2$, $z\ge4$, Nagell bound $0<u_0<z^2-1$ turns the congruence into
$u_0=2$ (impossible) or $u_0=2z$, $v_0=\pm1$ (principal class only).

Searches run 2026-12-17: web/Google-style queries on dual numbers + Pell,
$\mathbb Z[\sqrt D]/(D)$, Goormaghtigh sign lock, Nagell fundamental
domain, repunit Pell mod $y-1$; GitHub code search for the name.
Hits were the classical sources above and unrelated dual-Pell-number
sequence literature (e.g. arXiv:1810.04786), no sign-lock statement.

Status: theory UNVERIFIED, Lean `h2_dual_number_sign_lock.lean`
UNCHECKED (queue item 21), Zone 5 / R1.H2 open.
