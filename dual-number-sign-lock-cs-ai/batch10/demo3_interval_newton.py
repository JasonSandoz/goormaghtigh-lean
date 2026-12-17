"""Demo 3: interval Newton with an interval-dual derivative enclosure.

Combine the two algebras: an interval-dual number  X + D*eps  (eps^2=0,
X and D intervals).  Seeding D = [1,1] and evaluating f in interval-dual
arithmetic returns, in ONE pass,

    val = F(X)   -- a rigorous enclosure of {f(x) : x in X}
    der = F'(X)  -- a rigorous enclosure of {f'(x) : x in X}

(outward rounding is NOT implemented -- endpoints are plain floats, so
"rigorous" here means rigorous up to floating-point rounding of the
endpoint arithmetic; a production interval library rounds outward.
Stated plainly because the whole point of intervals is the guarantee.)

Interval Newton step from midpoint m of X:
    N(X) = m - f(m)/F'(X),   X_new = N(X) intersect X.
  * X_new empty            -> provably no root in X (prune).
  * N(X) strictly inside X -> provably exactly one root in X (certify).
  * 0 in F'(X)             -> cannot divide; bisect.
This is the quotient-constrain-prune pattern with a certificate: boxes
are discarded by proof, not by sampling.  Baseline for comparison:
interval exclusion + bisection only (prune if 0 not in F(X), else
bisect to the same tolerance) -- sound, but it cannot contract a box
faster than halving and cannot certify uniqueness.

Dependency-problem honesty: interval evaluation overestimates when a
variable occurs more than once (x - x over [0,1] gives [-1,1], not 0).
Factored forms below keep that mild; expanded forms would need more
boxes.  That overestimation is the price of the guarantee.
"""
from __future__ import annotations

import math
from dataclasses import dataclass

from common import median_time


# ---------------------------------------------------------------- intervals
@dataclass(frozen=True)
class Interval:
    lo: float
    hi: float

    @property
    def width(self):
        return self.hi - self.lo

    @property
    def mid(self):
        return 0.5 * (self.lo + self.hi)

    def __contains__(self, v):
        return self.lo <= v <= self.hi

    def __add__(self, o):
        o = _iv(o)
        return Interval(self.lo + o.lo, self.hi + o.hi)

    __radd__ = __add__

    def __neg__(self):
        return Interval(-self.hi, -self.lo)

    def __sub__(self, o):
        return self + (-_iv(o))

    def __rsub__(self, o):
        return _iv(o) - self

    def __mul__(self, o):
        o = _iv(o)
        ps = (self.lo * o.lo, self.lo * o.hi, self.hi * o.lo, self.hi * o.hi)
        return Interval(min(ps), max(ps))

    __rmul__ = __mul__

    def __truediv__(self, o):
        o = _iv(o)
        if 0.0 in o:
            raise ZeroDivisionError("interval divisor contains 0")
        return self * Interval(1.0 / o.hi, 1.0 / o.lo)

    def __rtruediv__(self, o):
        return _iv(o) / self

    def __pow__(self, n):
        if n == 0:
            return Interval(1.0, 1.0)
        if n % 2 == 1 or self.lo >= 0:
            return Interval(self.lo ** n, self.hi ** n)
        if self.hi <= 0:
            return Interval(self.hi ** n, self.lo ** n)
        return Interval(0.0, max(self.lo ** n, self.hi ** n))

    def intersect(self, o):
        lo, hi = max(self.lo, o.lo), min(self.hi, o.hi)
        return None if lo > hi else Interval(lo, hi)


def _iv(x):
    return x if isinstance(x, Interval) else Interval(float(x), float(x))


def sin_iv(x: Interval) -> Interval:
    # Endpoints plus any interior peak/trough at pi/2 + k*pi.
    vals = [math.sin(x.lo), math.sin(x.hi)]
    k = math.ceil((x.lo - math.pi / 2) / math.pi)
    while math.pi / 2 + k * math.pi <= x.hi:
        vals.append(math.sin(math.pi / 2 + k * math.pi))
        k += 1
    if x.width >= 2 * math.pi:
        return Interval(-1.0, 1.0)
    return Interval(min(vals), max(vals))


def cos_iv(x: Interval) -> Interval:
    return sin_iv(Interval(x.lo + math.pi / 2, x.hi + math.pi / 2))


def exp_iv(x: Interval) -> Interval:
    return Interval(math.exp(x.lo), math.exp(x.hi))


# ------------------------------------------------------------ interval-dual
@dataclass(frozen=True)
class IDual:
    """X + D*eps, eps^2 = 0, X/D intervals.  Seed D=[1,1] for F and F'."""
    val: Interval
    der: Interval = Interval(0.0, 0.0)

    def __add__(self, o):
        o = _id(o)
        return IDual(self.val + o.val, self.der + o.der)

    __radd__ = __add__

    def __neg__(self):
        return IDual(-self.val, -self.der)

    def __sub__(self, o):
        return self + (-_id(o))

    def __rsub__(self, o):
        return _id(o) - self

    def __mul__(self, o):
        o = _id(o)
        return IDual(self.val * o.val,
                     self.val * o.der + self.der * o.val)

    __rmul__ = __mul__

    def __truediv__(self, o):
        o = _id(o)
        return IDual(self.val / o.val,
                     (self.der * o.val - self.val * o.der) / (o.val * o.val))

    def __rtruediv__(self, o):
        return _id(o) / self

    def __pow__(self, n):
        if n == 0:
            return IDual(Interval(1.0, 1.0))
        return IDual(self.val ** n,
                     self.der * (n * (self.val ** (n - 1))))


def _id(x):
    if isinstance(x, IDual):
        return x
    return IDual(_iv(x))


def sin_id(x: IDual) -> IDual:
    return IDual(sin_iv(x.val), x.der * cos_iv(x.val))


def cos_id(x: IDual) -> IDual:
    return IDual(cos_iv(x.val), x.der * (-sin_iv(x.val)))


def exp_id(x: IDual) -> IDual:
    e = exp_iv(x.val)
    return IDual(e, x.der * e)


# ------------------------------------------------------------------- solvers
def interval_newton(f_id, f_float, box: Interval, tol=1e-12, max_boxes=100000):
    """Branch-and-bound with interval-Newton contraction + certification."""
    stack = [box]
    roots, certified = [], 0
    stats = {"boxes": 0, "pruned_empty": 0, "pruned_exclusion": 0,
             "bisected": 0, "contractions": 0}
    while stack:
        X = stack.pop()
        stats["boxes"] += 1
        if stats["boxes"] > max_boxes:
            raise RuntimeError("box budget exceeded")
        # Contract as far as interval Newton will take this box.
        while True:
            y = f_id(IDual(X, Interval(1.0, 1.0)))
            if 0.0 not in y.val:
                stats["pruned_exclusion"] += 1
                X = None
                break
            if 0.0 in y.der:
                break  # cannot divide; bisect below
            m = X.mid
            N = Interval(m, m) - Interval(f_float(m), f_float(m)) / y.der
            Xnew = N.intersect(X)
            if Xnew is None:
                stats["pruned_empty"] += 1
                X = None
                break
            stats["contractions"] += 1
            unique = N.lo > X.lo and N.hi < X.hi
            shrunk = Xnew.width < 0.9 * X.width
            X = Xnew
            if X.width <= tol:
                roots.append(X)
                certified += 1 if unique else 0
                X = None
                break
            if unique and not shrunk:
                # Certified unique root; keep contracting to tol.
                continue
            if not shrunk:
                break  # contraction stalled; bisect
        if X is None:
            continue
        if X.width <= tol:
            roots.append(X)
            continue
        stats["bisected"] += 1
        m = X.mid
        stack.append(Interval(X.lo, m))
        stack.append(Interval(m, X.hi))
    # Merge adjacent/overlapping boxes (a root exactly on a bisection
    # boundary, e.g. x=0 for sin(x)-x/2, is found from both sides) and
    # pad to tol width: contraction can collapse a box to a single float,
    # which would overclaim exactness without outward rounding.
    roots.sort(key=lambda r: r.lo)
    merged = []
    for r in roots:
        if merged and r.lo <= merged[-1].hi + 2 * tol:
            c = merged[-1]
            merged[-1] = Interval(c.lo, max(c.hi, r.hi))
        else:
            merged.append(r)
    merged = [Interval(r.mid - tol / 2, r.mid + tol / 2)
              if r.width < tol else r for r in merged]
    return merged, certified, stats


def exclusion_bisection(f_id, box: Interval, tol=1e-12, max_boxes=1000000):
    """Baseline: prune if 0 not in F(X), else bisect to tol. No Newton."""
    stack = [box]
    roots = []
    stats = {"boxes": 0, "pruned_exclusion": 0, "bisected": 0}
    while stack:
        X = stack.pop()
        stats["boxes"] += 1
        if stats["boxes"] > max_boxes:
            raise RuntimeError("box budget exceeded")
        if 0.0 not in f_id(IDual(X)).val:
            stats["pruned_exclusion"] += 1
            continue
        if X.width <= tol:
            roots.append(X)
            continue
        stats["bisected"] += 1
        m = X.mid
        stack.append(Interval(X.lo, m))
        stack.append(Interval(m, X.hi))
    # Merge adjacent kept boxes into root clusters.
    roots.sort(key=lambda r: r.lo)
    clusters = []
    for r in roots:
        if clusters and r.lo <= clusters[-1].hi + 2 * tol:
            c = clusters[-1]
            clusters[-1] = Interval(c.lo, max(c.hi, r.hi))
        else:
            clusters.append(r)
    return clusters, stats


PROBLEMS = [
    ("x^3-2x-5 on [-3,3]",
     lambda x: x ** 3 - 2 * x - 5,
     lambda x: x ** 3 - 2 * x - 5,
     Interval(-3.0, 3.0), [2.0945514815423265]),
    ("sin(x)-x/2 on [-10,10]",
     lambda x: sin_id(x) - x / 2,
     lambda x: math.sin(x) - x / 2,
     Interval(-10.0, 10.0),
     [-1.895494267033981, 0.0, 1.895494267033981]),
    ("(x-1)(x+2)(x-0.5) on [-5,5]",
     lambda x: (x - 1) * (x + 2) * (x - 0.5),
     lambda x: (x - 1) * (x + 2) * (x - 0.5),
     Interval(-5.0, 5.0), [-2.0, 0.5, 1.0]),
    ("exp(x)-3x on [-2,5] (2 roots)",
     lambda x: exp_id(x) - 3 * x,
     lambda x: math.exp(x) - 3 * x,
     Interval(-2.0, 5.0), [0.6190612867359451, 1.5121345516578426]),
]


def run():
    rows = []
    for name, f_id, f_float, box, known in PROBLEMS:
        roots, certified, st = interval_newton(f_id, f_float, box)
        clusters, stb = exclusion_bisection(f_id, box)
        # Every known root inside a found box, and counts match?
        def covered(found):
            return (len(found) == len(known) and all(
                any(r.lo - 1e-9 <= k <= r.hi + 1e-9 for r in found)
                for k in known))
        t_newton, _ = median_time(
            lambda: interval_newton(f_id, f_float, box),
            repeats=5, inner=2)
        t_base, _ = median_time(
            lambda: exclusion_bisection(f_id, box), repeats=5, inner=2)
        rows.append({
            "problem": name, "known_roots": known,
            "newton_roots": [[r.lo, r.hi] for r in roots],
            "newton_certified_unique": certified,
            "newton_stats": st, "newton_ok": covered(roots),
            "newton_max_width": max((r.width for r in roots), default=None),
            "baseline_clusters": [[c.lo, c.hi] for c in clusters],
            "baseline_stats": stb, "baseline_ok": covered(clusters),
            "box_ratio_baseline_over_newton":
                stb["boxes"] / max(1, st["boxes"]),
            "newton_us": t_newton * 1e6, "baseline_us": t_base * 1e6,
        })
    return {"rows": rows}


def main():
    res = run()
    print("== Demo 3: interval Newton (interval-dual F,F') vs "
          "exclusion+bisection ==")
    for r in res["rows"]:
        print(f"\n{r['problem']}")
        print(f"  interval Newton: {len(r['newton_roots'])} roots "
              f"({r['newton_certified_unique']} certified unique), "
              f"max width {r['newton_max_width']:.2e}, ok={r['newton_ok']}")
        print(f"    boxes {r['newton_stats']['boxes']}, "
              f"contractions {r['newton_stats']['contractions']}, "
              f"bisected {r['newton_stats']['bisected']}, "
              f"pruned excl {r['newton_stats']['pruned_exclusion']}, "
              f"pruned empty-N {r['newton_stats']['pruned_empty']}, "
              f"{r['newton_us']:.0f} us")
        for lo, hi in r["newton_roots"]:
            print(f"      root in [{lo:.12f}, {hi:.12f}]")
        print(f"  baseline       : {len(r['baseline_clusters'])} clusters, "
              f"ok={r['baseline_ok']}, boxes "
              f"{r['baseline_stats']['boxes']} "
              f"({r['box_ratio_baseline_over_newton']:.1f}x Newton), "
              f"bisected {r['baseline_stats']['bisected']}, "
              f"{r['baseline_us']:.0f} us, uniqueness NOT certified")
    print("\nCaveat: no outward rounding -- guarantee is up to endpoint "
          "roundoff.\nPlain Newton (demo 1) finds one root fast but "
          "proves nothing about\nroots it did not find; this pays boxes "
          "to prove completeness on the interval.")
    return res


if __name__ == "__main__":
    main()
