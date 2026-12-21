# swarm110 — t14 BDDF scorer fold prep (shards 0–7 success 12:43)

Light prep only: no git/Lean/heavy/GHA/CAS run here. Sources:
`drafts/swarm109_t14_bddf_dispatch.md` (acceptance + fold plan),
`drafts/bddf_t14_shards.py` (verifier; A=B_taper=32.5,
ceiling=45.9673, B0=5,000,000, S_fin=[2,3,487,48779677,
172948729,125247914016097,1659235422904441], index=8192),
`drafts/bddf_plateau_actual_t13_t14.py` (`ideals`/`contrib`:
S-odd gain definition), `drafts/bddf_plateau.py` (`f_plateau`).
State at prep time (parent-supplied): shards 0–7 success on
GHA at 12:43; 8–31 not yet in. **No margin is quotable from a
partial set** — fold below fires only at 32/32 accepted
(EXIT:0 + RESULT shard/lo/hi match + no ABORT + head/target
match, per dispatch card).

## 1. W_S (odd S ideals, p=3,487) — exact spec + light values

Definition (must match pricing, `bddf_plateau_actual_t13_t14.py`):
for each prime ideal 𝔭 above odd p∈S_fin with norm
Q=N𝔭=p^f ≤ B0=5e6, counted **once per distinct ideal**
(ramification e does not multiply), weight

  w(Q) = Σ_{m≥1, m·logQ < A+2B_taper} 4·logQ/(Q^m+1) · f(m·logQ),
  A=B_taper=32.5, f = plateau autocorrelation (`f_plateau`).

p=2 omitted (2|index, Dedekind invalid; omission is
skip-safe, terms ≥0), S primes >B0 omitted ⇒ W_S is a
**lower bound**, labelled `W_S_odd_lb`. Legitimacy: L is the
Cl_S quotient, S classes vanish (Poitou debt 3, load-bearing
here); never quote incl-S without that label.

Factorisation types of g₂₈=x²⁷+4(x²⁶+…+1) (Dedekind valid:
odd p ∤ index=8192), derived light in pure Python
(distinct-degree + root/derivative cross-check; scorer must
re-derive via GP `factormod`/`idealprimedec` and assert
Σe·f=27 per p before use — mismatch = STOP, do not score):

| p | ideals (f,e) | included Q=p^f≤5e6 | w(Q) each |
|---|---|---|---|
| 3 | (1,1),(2,1),(6,1)×4 | 3, 9, 729×4 | 1.7716783775, 0.9957979422, 0.0353329895 |
| 487 | (1,2) r=258, (1,1) r=422, (2,1), (22,1) | 487×2, 237169; f=22 Q≫B0 excluded | 0.0497867332, 0.0001928803 |

Checks: p=3 sole root r=2 (simple), 1+2+4·6=27; p=487 roots
258 (g′=0, e=2), 422 (simple), 2·1+1+2+22=27.

  W_S_odd_lb = 2.9088082777 (p=3) + 0.0997663467 (p=487)
             = **3.0085746244**  (9 ideals)

⚠ **Discrepancy to resolve at fold, not paper over:** priced
gain quoted in dispatch/decisions is 3.0125
(=+2.9419−(−0.0706)), i.e. 0.0039 above the value above at
exactly A=B_taper=32.5. Either pricing used a slightly
different (A,B_taper) or a different S convention. Scorer
must recompute W_S from the ideal list at the frozen
plateau and quote the recomputed number; do **not** hardcode
3.0125. At frozen plateau + priced envelope the expected
incl-S margin is +2.9380, not +2.9419 (see §3). The 0.0039
does not change sign/threshold conclusions, but an
unexplained constant in a certified scorer would.

Exact scorer spec (owed code, parent/heavy lane): enumerate
`idealprimedec(bnf,p)` for p=3,487 (or `factormod(g,p)`
degrees — same f list by Dedekind), assert the (f,e)
multisets above and Σe·f=27, drop Q>B0 and p=2, sum w(Q)
with `f_plateau(·,32.5,32.5)`, print
`W_S_odd_lb=… s_odd_ideals=9 p2_omitted=1`. Any extra/missing
ideal (e.g. counting the e=2 ideal twice, +0.0498) = STOP.

## 2. Verify-log command (after 32/32 acceptance + download)

Bank each run separately (artifact name `heavy-slot-log` is
identical for all runs; run id is the only key):

```sh
for K in $(seq 0 31); do
  gh run download <run_id_K> -n heavy-slot-log \
    -D drafts/banked_t14_shard${K}/
done
python3 drafts/bddf_t14_shards.py \
  --verify-log drafts/banked_t14_shard*/slot.log
```

Acceptance (all required): exactly the 32 recorded run ids,
one per shard; verifier RESULT with `rejected=0
unverified=0 pass=1 W_S_and_scorer_owed=1 delta_paid=0` and
`W_paired_plateau=<W>` at A=B_taper=32.5. Verifier exact-
checks per deduped (p,r): p prime ≤B0, p∉S_fin (double-count
guard — S weight enters only via W_S), e=0, g(r)=0 mod p,
α integral, α∈(p,z−r), |N(α)|=p; no bnf trust. Any
rejected/unverified, dupes beyond shard-boundary expectation,
or `skipped≫0` pattern = STOP, diagnose, never drop-and-score.
Producer `paired=` counts are never scored; only verifier W.

## 3. Margin quoting template (excl/incl-S, with rho)

Fill from verifier W ≡ W_paired_plateau and §1 W_S only:

```
t14 BDDF numeric fold: B0=5000000 A=B_taper=32.5 ceiling=45.9673
  shards=32/32 accepted (EXIT:0+RESULT each), verifier
  records=<N> verified=<N> rejected=0 unverified=0 pass=1
  W_paired_plateau=<W>            (deg-1 non-S, exact-verified)
  W_S_odd_lb=3.0086 (9 ideals p=3,487; p=2 + S>B0 omitted)
  margin_excl_S   = W − 45.9673            = <…>   (headline)
  margin_incl_S_odd = W + W_S_odd_lb − 45.9673 = <…>
      [L=Cl_S quotient; S gain load-bearing; Poitou debt 3]
  rho_deg1 = W / 45.8967 = <…>   (vs priced excl-S envelope
      W_all=45.8967 incl. higher-degree ideals; rho_deg1≤1)
  frac_needed_incl = (45.9673 − W_S_odd_lb)/W = <…>  (≤1 ⟺ incl>0)
  poitou_owed=1 delta_paid=0 grh=1 closes=0
```

Pre-registered readings (arithmetic, no discretion at fold):
- Excl-S margin ≤ −0.0706 **by construction** (W≤envelope
  45.8967<ceiling): a positive excl-S quote means a bug or
  S double-count — void and re-score, never publish.
- Incl-S >0 ⟺ W > 42.9587 ⟺ rho_deg1 > 0.9360. At full
  envelope capture (rho_deg1=1, unattainable since shards
  pair deg-1 only) incl-S = +2.9380 at frozen plateau
  (cf. priced +2.9419, §1 discrepancy).
- Incl-S ≤0 at 32/32 verified: plateau at B0=5e6 dead for
  t14 per swarm108 pre-registration; B0>5e6 / cap>900 rerun
  is a named Jason decision, priced from realised rho/slope
  — no silent raise, no re-shard on silence.
- Incl-S >0: t14 **numeric-only**; delta_class≤5 still
  unpaid until Poitou explicit formula in Lean + quotient/
  H_known accounting (debt 3 now on critical path) +
  certified-scorer extension. No GRH label moves, no leaf
  closes, nothing uploadable on this fold alone.
- Always quote both margins with (A,B_taper,B0,S-inclusion);
  a bare t14 margin misprices the lane by ~3.0.

RESULT swarm110_t14_scorer_prep shards_0_7=success_1243 fold_gated_32of32 W_S_odd_lb=3.0085746244 s_odd_ideals=9 p3=2.9088082777 p487=0.0997663467 priced_gain_discrepancy=0.0039_flagged expected_inclS_at_envelope=+2.9380 inclS_threshold_W=42.9587_rho_deg1=0.9360 exclS_positive=bug_or_doublecount verify=--verify-log_banked_shard_glob delta_paid=0 grh=1 poitou_owed=1
EXIT:0

## Friction footer

- Trouble: priced S gain (3.0125) is quoted in three sheets
  but its ideal list / exact (A,B_taper) provenance is in
  none; light recomputation at the frozen plateau gives
  3.0086 — a 0.0039 gap that would have been baked into the
  scorer as a magic constant. Rule: every priced gain that
  becomes load-bearing ships its summand list (here 9 ideals
  with (p,f,e,Q,w)) in the dispatch card, so the scorer
  recomputes rather than transcribes.
- Trouble: rho was quoted (0.9403) without its denominator;
  envelope-incl-S, envelope-excl-S and deg-1-capture rhos
  differ and only one is attainable by the shards. Rule:
  rho always carries its denominator in the same line
  (`rho_deg1=W/45.8967`).
- Measure: next t14 artefact is 24 remaining shard
  RESULT/EXIT lines (8–31), then one verifier RESULT + one
  scorer RESULT resolving the 0.0039; 0 further t14
  pricing/prep sheets until those land.
