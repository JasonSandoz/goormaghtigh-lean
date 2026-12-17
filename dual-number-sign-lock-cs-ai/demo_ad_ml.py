"""Demo 1 -- dual numbers in ML / scientific computing.

Forward-mode AD gives exact derivatives (no finite-difference truncation),
exact gradients for a small neural-net loss, and hyper-dual numbers give
exact second derivatives / Hessians.  Every number is checked against a
closed-form analytic value.
"""
import math

from dual_numbers import (Dual, exp_dual, exp_hyper, gradient, hessian,
                          jvp, second_derivative, sin_dual, tanh_dual)


def f(x):
    """f(x) = exp(sin(x)) * x^2 ; works for float and Dual alike via dispatch."""
    if isinstance(x, Dual):
        return exp_dual(sin_dual(x)) * x ** 2
    return math.exp(math.sin(x)) * x ** 2


def f_prime_analytic(x):
    return math.exp(math.sin(x)) * (2 * x + x ** 2 * math.cos(x))


def loss(params):
    """Tiny 2-input neural net: tanh(w1*x1 + w2*x2 + b)^2 + 0.1*(w1^2+w2^2)."""
    w1, w2, b = params
    x1, x2 = 0.7, -1.3
    h = tanh_dual(w1 * x1 + w2 * x2 + b)
    return h * h + 0.1 * (w1 * w1 + w2 * w2)


def main():
    print("== Exact derivative vs finite differences ==")
    x = 1.3
    val, der = jvp(f, x)
    exact = f_prime_analytic(x)
    print(f"f({x})        = {val:.15f}")
    print(f"AD  f'({x})   = {der:.15f}   error {abs(der - exact):.3e}")
    for h in (1e-4, 1e-6, 1e-8):
        fd = (f(x + h) - f(x - h)) / (2 * h)
        print(f"FD  h={h:.0e}    = {fd:.15f}   error {abs(fd - exact):.3e}")
    assert abs(der - exact) < 1e-12

    print("\n== Exact gradient of a neural-net loss (backprop check) ==")
    params = [0.4, -0.9, 0.2]
    grad = gradient(loss, params)
    # Closed form by hand:
    w1, w2, b = params
    x1, x2 = 0.7, -1.3
    h = math.tanh(w1 * x1 + w2 * x2 + b)
    dh = 1.0 - h * h
    expected = [2 * h * dh * x1 + 0.2 * w1,
                2 * h * dh * x2 + 0.2 * w2,
                2 * h * dh]
    print("AD gradient       =", [round(g, 12) for g in grad])
    print("analytic gradient =", [round(g, 12) for g in expected])
    assert all(abs(g - e) < 1e-12 for g, e in zip(grad, expected))

    print("\n== Hyper-dual: exact second derivative + Hessian ==")
    val, d1, d2 = second_derivative(lambda t: exp_hyper(t) * t ** 3, 0.5)
    # g(x)=e^x x^3, g'=e^x(x^3+3x^2), g''=e^x(x^3+6x^2+6x)
    e = math.exp(0.5)
    assert abs(d1 - e * (0.125 + 0.75)) < 1e-12
    assert abs(d2 - e * (0.125 + 1.5 + 3.0)) < 1e-12
    print(f"g(0.5)={val:.12f}  g'={d1:.12f}  g''={d2:.12f}  (all exact)")

    def quad(v):
        x, y = v
        return x * x * y + exp_hyper(x) * y  # hyper-dual inputs

    hess = hessian(quad, [0.3, 1.1])
    # f=x^2 y + e^x y; f_xx=2y+e^x y, f_xy=2x+e^x, f_yy=0
    ex = math.exp(0.3)
    expected_h = [[2 * 1.1 + ex * 1.1, 0.6 + ex], [0.6 + ex, 0.0]]
    print("Hessian           =", [[round(v, 10) for v in row] for row in hess])
    assert all(abs(hess[i][j] - expected_h[i][j]) < 1e-12
               for i in range(2) for j in range(2))
    print("\nAll AD/ML checks passed.")


if __name__ == "__main__":
    main()
