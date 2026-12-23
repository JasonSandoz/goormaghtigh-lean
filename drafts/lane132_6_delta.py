#!/usr/bin/env python3
"""lane132_6: delta_class x fake-Selmer pricing, C19/t17/t18.
Inputs are banked sheets (see .md); this script only recomputes
ceiling/margin/crossing arithmetic + finite eps-rescue model."""
import math, sys
sys.path.insert(0, "drafts")
from bddf_plateau import int_f_inf

I = int_f_inf(32.5, 32.5)
assert abs(I - 39.0) < 1e-9, I  # plateau integral at density params

# name, kerDimUpper_old(sheet), kerDimUpper_now, thr, ceil_old, margin_inclS_est_old
# t17 iso discharged kerUpper 7->5 (51136831968); C19 iso 7->6 (51168049992);
# t18 unchanged 11. Margins: swarm129 exact-W_S sheets, W_all est 40.1+-1.5,
# B0=1e6, A=Bt=32.5. Ceiling pole term = 4*I/d, d=2^(B+1), B=thr-kerUpper.
ROWS = [
    ("t17", 7, 5, 14, 62.2534, -18.27),
    ("t18", 11, 11, 15, 72.8263, -25.59),
    ("C19", 7, 6, 16, 74.5317, -30.35),
]
out = {}
for name, kold, knew, thr, ceil_old, marg_old in ROWS:
    Bold, Bnew = thr - kold, thr - knew
    dceil = 4 * I * (1 / 2**(Bnew + 1) - 1 / 2**(Bold + 1))
    ceil_new, marg_new = ceil_old + dceil, marg_old - dceil
    # STRONG target delta=0 <=> B=0, d=2 (same W, same params: labelled)
    dceil_strong = 4 * I * (1 / 2 - 1 / 2**(Bold + 1))
    marg_strong = marg_old - dceil_strong
    cross = 1e6 * math.exp(-marg_new / 3.5)       # slope~3.5, labelled est
    cross_strong = 1e6 * math.exp(-marg_strong / 3.5)
    out[name] = (Bnew, ceil_new, marg_new, cross, marg_strong, cross_strong)
    print(f"{name} B {Bold}->{Bnew} ceil {ceil_old:.4f}->{ceil_new:.4f} "
          f"margin_est {marg_old:.2f}->{marg_new:.2f} (+-1.5) "
          f"cross_est={cross:.2e} strong_margin_est={marg_strong:.2f} "
          f"strong_cross_est={cross_strong:.2e}")
    assert marg_new < -15 and marg_strong < -90  # no rescue either target

# Finite eps-rescue model: point class = beta_c * eps, eps in unknown
# complement of dim delta. Separator phi(beta_c)=c5+c6 (C19, p=7 deg18);
# point needs phi=0. Unknown phi(eps) in F2^delta -> F2 unrestricted a priori.
for delta in range(0, 4):
    rescues = sum(1 for mask in range(2**delta)
                  for cphi in (1,) if cphi ^ (1 if mask else 0) == 0)
    # delta=0: no eps, missing coset excluded. delta>=1: some eps rescues.
    print(f"delta={delta} missing_coset_rescuable={rescues > 0}")
    assert (rescues > 0) == (delta >= 1)

# Mutations: stale B must not reproduce new ceiling; slope sign; d formula
assert abs(out["t17"][1] - 62.2534) > 0.4
assert out["t18"][2] == -25.59
assert 2**(out["C19"][0] + 1) == 2048
print("RESULT lane132_6_delta "
      + " ".join(f"{n}_B={v[0]} {n}_margin_est={v[2]:.2f} {n}_cross_est={v[3]:.1e} "
                 f"{n}_strong_margin_est={v[4]:.1f}" for n, v in out.items())
      + " pinning_needs_delta0=1 weak_B_ge1_rescues=1 delta_paid=0 closes=0 grh=1")
print("EXIT:0")
