# next t3 disc adjudication

Date: 2026-12-21. Scope: this file only. No Lean/git/heavy CAS run.
H2 open; closes nothing. Small-t t3, genus 2, rank-1 + p13 route,
not Exact-3 (threshold 0, expected kerDim=1, slack −1).

## Verdict

**Not a field mismatch. The acceptance constant was the wrong
discriminant.** GHA probe run 50848709075 reported:

```
RESULT t3_field_probe disc=89424 disc_ok=0 clgp_order=1 fu_count=2
  n2=1 n3=2 n23=2 gp=[2, 17, 3]
EXIT:0
```

- `nf.disc` in PARI is the **field discriminant** d_K.
  89424 = 2^4 · 3^5 · 23.
- The pre-registered constant 1430784 = 2^8 · 3^5 · 23 is the
  **polynomial discriminant** discr(g), g = x^5 + 4(x^4+…+1)
  (`h2_n6_chabauty.lean:255` states it as `Polynomial.discr`, and
  :104 factors it; the probe card copied the value without the
  polynomial/field distinction).
- discr(g) = [O_K : Z[z]]^2 · d_K, and 1430784 / 89424 = 16 = 4^2,
  so index [O_K : Z[z]] = 4. Consistent with the expected integral
  basis {1, z, z^2, z^3/2, z^4/2}: basis-change determinant 1/4.
- Ramified primes are identical either way: {2, 3, 23}. No Selmer
  ambient consequence: S, splitting counts and targets are unchanged.

## Corrected acceptance (supersedes disc_ok=1 as written)

1. RESULT present + EXIT:0 — **met** (run 50848709075).
2. Field disc = **89424 = 2^4·3^5·23** (not 1430784); polynomial
   discr(g) = 1430784 = 16 · d_K, index 4. Any rerun must assert
   `nf.disc==89424`, and if it prints discr(g) assert 1430784
   separately — never compare one against the other's constant.
3. zk matches {1,z,z^2,z^3/2,z^4/2} up to basis change — check from
   the run log's `zk=` line at fold time (not in RESULT).
4. clgp_order=1, fu_count=2 — **met**; unit equivalence to
   u1=-3-z, u2=(-2-4z-4z^2-z^3)/2 still to be recorded from the
   log's `fu=` line, not eyeballed.
5. n2=1, n3=2, n23=2 — **met**. Hence G2 amb = 3+n2+n3+n23 = 8,
   targets = [2, n3-1, n23-1] = [2,1,1], from this log only.

Kill conditions (hK>1, basis mismatch, n2≠1): none triggered.
disc_ok=0 alone is **not** a kill; it is the card's constant error.

## Next

- Fold run 50848709075 log into drafts (zk/fu lines + this verdict)
  same turn as any G2 dispatch.
- G2 fast Selmer cap900 on GHA heavy-slot, amb=8, targets=[2,1,1],
  expected FAIL_ker_above_threshold / kerDim=1 / slack=-1
  pre-registered; schema-v2 verifier `--allow-over-threshold`
  non-canonical. bnfcertify=1 already banked (toy2 log); runner
  GP [2,17,3] provenance rides the log.
- Fix the constant in `drafts/smallt_t3_probe_ready.gp` header +
  RESULT assert and in `smallt_t3_probe_script.md`/`t3_next_exact.md`
  before any rerun, in the same push as G2.

## Friction footer

- Trouble: probe card copied a polynomial-discriminant constant into
  a field-discriminant assert; disc_ok=0 read as a possible kill.
- Rule: every discriminant constant in a launch card names its kind
  (field d_K vs polynomial discr) and, when both appear, the index
  relating them; acceptance asserts compare like with like.
- Expected effect: no false kill adjudication slot; G2 proceeds on
  measured amb/targets.
