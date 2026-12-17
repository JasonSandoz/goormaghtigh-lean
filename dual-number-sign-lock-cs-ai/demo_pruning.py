"""Demo 2 -- quotient, constrain, prune (the sign-lock pattern in CS form).

Abstract interpretation / CSP pruning: quotient the state space until the
dynamics collapse to a sign, read off a cheap necessary condition
sigma * tau^k = 1, and prune whole branches before expensive exact work.
Includes a machine-checkable pruning certificate: a small untrusted
producer emits it, a tiny independent checker validates it.
"""
from dataclasses import dataclass


@dataclass(frozen=True)
class SignConstraint:
    """One prime q | y-1 of the sign lock: sigma * tau^k must equal 1."""

    q: int
    sigma: int   # u0 / 2 mod q, in {+1, -1}
    tau: int     # T mod q, in {+1, -1}

    def allowed_parities(self):
        """Parities of k (0 even, 1 odd) satisfying sigma * tau^k = 1."""
        return {p for p in (0, 1) if self.sigma * self.tau ** p == 1}


def prune_class(constraints):
    """Intersect allowed parities over all constraints.

    Returns (status, parities): 'killed' if no parity survives,
    'locked' if exactly one parity survives, 'open' if both do.
    This is the abstract-interpretation step: if the abstract condition
    fails, no concrete solution exists in this class -- sound pruning.
    """
    allowed = {0, 1}
    for c in constraints:
        allowed &= c.allowed_parities()
    status = {0: "killed", 1: "locked", 2: "open"}[len(allowed)]
    return status, allowed


def make_certificate(classes):
    """Untrusted producer: classes = {name: [SignConstraint, ...]}."""
    cert = {}
    for name, constraints in classes.items():
        status, allowed = prune_class(constraints)
        cert[name] = {
            "constraints": [(c.q, c.sigma, c.tau) for c in constraints],
            "status": status,
            "allowed_parities": sorted(allowed),
        }
    return cert


def check_certificate(cert):
    """Tiny trusted checker: recompute everything from the constraints."""
    for name, entry in cert.items():
        constraints = [SignConstraint(q, s, t)
                       for q, s, t in entry["constraints"]]
        if any(s not in (1, -1) or t not in (1, -1)
               for _, s, t in entry["constraints"]):
            return False, f"{name}: sign not in {{+1,-1}}"
        status, allowed = prune_class(constraints)
        if status != entry["status"] or sorted(allowed) != entry["allowed_parities"]:
            return False, f"{name}: certificate does not recompute"
    return True, "ok"


def search_with_pruning(classes, k_max):
    """Count (class, k) pairs surviving pruning vs brute-force total.

    The expensive exact check per surviving pair is represented by a
    counter; pruning is what avoids paying it for killed/locked branches.
    """
    total = len(classes) * (k_max + 1)
    survivors = 0
    for constraints in classes.values():
        _, allowed = prune_class(constraints)
        survivors += sum(1 for k in range(k_max + 1) if k % 2 in allowed)
    return survivors, total


def main():
    print("== Sign-lock pruning (synthetic classes, labelled as such) ==")
    # Synthetic sign data illustrating the three outcomes; not claimed
    # to be the actual H2 classes (those live in the companion folder).
    classes = {
        "class A (killed)": [SignConstraint(7, 1, -1),
                             SignConstraint(13, -1, -1)],
        "class B (odd only)": [SignConstraint(7, -1, -1),
                               SignConstraint(13, 1, 1)],
        "class C (even only)": [SignConstraint(7, 1, -1)],
        "class D (open)": [SignConstraint(7, 1, 1)],
    }
    for name, constraints in classes.items():
        status, allowed = prune_class(constraints)
        print(f"{name:22s} -> {status:6s} allowed parities {sorted(allowed)}")
    assert prune_class(classes["class A (killed)"])[0] == "killed"
    assert prune_class(classes["class B (odd only)"])[1] == {1}
    assert prune_class(classes["class C (even only)"])[1] == {0}
    assert prune_class(classes["class D (open)"])[1] == {0, 1}

    print("\n== Search-space reduction ==")
    survivors, total = search_with_pruning(classes, k_max=999)
    print(f"brute force pairs: {total}, after pruning: {survivors} "
          f"({100.0 * (1 - survivors / total):.1f}% of exact checks avoided)")
    assert survivors < total

    print("\n== Pruning certificate: producer / checker split ==")
    cert = make_certificate(classes)
    ok, msg = check_certificate(cert)
    print("genuine certificate:", ok, msg)
    assert ok
    tampered = {k: dict(v) for k, v in cert.items()}
    tampered["class A (killed)"]["status"] = "open"   # forge a resurrection
    tampered["class A (killed)"]["allowed_parities"] = [0, 1]
    ok, msg = check_certificate(tampered)
    print("tampered certificate:", ok, msg)
    assert not ok
    print("\nAll pruning checks passed.")


if __name__ == "__main__":
    main()
