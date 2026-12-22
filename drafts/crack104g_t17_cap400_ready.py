#!/usr/bin/env python3
"""crack104g: t17 Route B cap400 ready wrapper. FAIL-CLOSED.

Cap is frozen at 120. Raising to 400 is Jason's decision, NOT
authorised. Without env JASON_T17_CAP400_AUTHORISED=1 (exact value)
this exits 2 and does nothing. Even with it, this wrapper only
PRINTS the one dispatch command for main to run -- it never
executes gh, git, Lean, or any CAS itself.
"""
import os
import sys

CAP_CURRENT = 120          # frozen; exporter EXACTCAP=120 default
CAP_PROPOSED = 400         # Jason's decision only, not authorised
AUTH_ENV = "JASON_T17_CAP400_AUTHORISED"

# Projection from existing sheets (swarm116_t17_routeB_prep):
# diag run 50900521298 exactMs=6888/70 tests ~= 98ms/test mean;
# at k=3 sensitivity for m5/m6: 70*98ms + 330*3*98ms ~= 104s.
PROJECTED_EXACT_S = 70 * 0.098 + 330 * 3 * 0.098  # ~= 103.9s

LAUNCH = (
    'gh workflow run heavy-slot.yml '
    '--ref Goormaghtigh.goormaghtigh_conjecture.R1.H2 '
    '-f kind=python -f target=drafts/t17_v4_dispatch.py '
    '-f args="--run-routeb-slot" '
    '-f inner_timeout_seconds=1500 -f timeout_minutes=60'
)


def main() -> int:
    if os.environ.get(AUTH_ENV) != "1":
        print(f"RESULT crack104g ok=0 fail=unauthorised "
              f"cap_current={CAP_CURRENT} cap_proposed={CAP_PROPOSED} "
              f"authorised=0 dispatched=0")
        print(f"REFUSED: t17 Route B cap {CAP_CURRENT}->{CAP_PROPOSED} "
              f"is Jason's decision; set {AUTH_ENV}=1 only after his "
              f"explicit yes. Nothing run.")
        return 2
    print(f"RESULT crack104g ok=1 authorised=1 cap_current={CAP_CURRENT} "
          f"cap_proposed={CAP_PROPOSED} "
          f"projected_exact_s={PROJECTED_EXACT_S:.1f} dispatched=0 "
          f"print_only=1")
    print("Main: run exactly this one command (wrapper does not):")
    print(LAUNCH)
    return 0


if __name__ == "__main__":
    sys.exit(main())
