# swarm116 t12 — ramified `gcd(u,f12)≠1` ruling: analysis and P1–P4 consistency

Date: 2026-12-21. Light audit only: no execution, git, Lean, GHA, or
CAS by author; this file only. H2 OPEN; `delta_paid=0`, `closes=0`,
GRH labels whole. Adjudicates the open item in
`swarm116_t12_P4_spec.md` §2.6 ("main agent to ratify before
dispatch") against `swarm116_t12_Planes_spec.md` §§1,3,4,
`swarm116_t12_P1_script_spec.md` §2.5, and
`swarm116_t12_P2P3_spec.md` §1.5. Producer precedents read:
`drafts/crack19.py` (exact stage), `drafts/mumford_gap.py`
(`beta_of_u`, `w=0` flag, v-first scoring).

## 0. Verdict in one paragraph

The proposed P4 rejection is **definitionally consistent** with
P1–P3 but **not mathematically forced** by the Planes hit contract,
and as currently specified it is **not accounting-consistent**:
P4's single `reject_ramified` counter conflates two cases P1–P3
count separately, and discarding ramified divisors unscored makes
the ruling irreversible without a rerun. Recommendation: **dispatch
need not wait for ratification if** P4 (and, cheaply, P1–P3 for
`w=0`) logs ramified records *with coords and `e(c)` computed* in a
separate bucket that never banks toward the two-hit rule until
ratified. Then ratification is a rebucketing, not a rescore, and
every null is quoted with the qualifier in §5. The mathematical
question that actually needs ratifying is narrower than §2.6
states: only the **full-ramified** case (§2), because partial
ramification in P4 is redundancy-safe (§3).

## 1. What "ramified" is in each lane

Setup: `f12 = [1]+[4]*23`, deg 23, `f12(0)=1`. A candidate is
ramified iff `gcd(u,f12)≠1`. Two subcases, distinguished in
P1–P3 and conflated in P4 §2.6:

- **Full:** `u | f12`. P1–P3 counter `reject_w_zero`
  (`w = f12 mod u = 0`).
- **Partial:** `1 < deg gcd(u,f12) < deg u`. P1–P3 counter
  `reject_norm_zero` (`w≠0` but `Norm(w)=0`, since
  `gcd(w,u)=gcd(f12,u)`).

P4 equivalence (§2.6) is correct: given exact `u | v²−f12`,
`gcd(u,f12)≠1 ⟺ gcd(u,v_mod)≠1`, where `v_mod = v mod u`
(`gcd(u,v)=gcd(u,v_mod)`; an irreducible factor of `u` dividing
`f12` divides `v²`, hence `v`, and conversely divides
`v²−(v²−f12)=f12`). Subcase test in P4 terms: full ⟺ `v_mod=0`
(squarefree `u | f12` and `u | v²−f12` give `u | v²`, hence
`u | v`; converse immediate); partial ⟺ `v_mod≠0` with
`gcd(u,v_mod)≠1`. Implement `gcd(u,f12)` as the primary test and
`v_mod=0` as the full/partial split, so the definition does not
depend on the `v_mod` convention (`gcd(u,0)=u`).

Not ramified, do not conflate: `c0=0`. Since `f12(0)=1`,
`gcd(y,f12)=1`; the `c0≠0` exclusion (Planes §1, P4 §2.3, P1–P3 by
construction) is a separate rule, and P4's `v=1` calibration factor
`y` is excluded by `c0=0`, not by ramification. Likewise a squared
factor in `v²−f12` (`exp_i≥2`, P4 §2.3) is a property of the
factorisation, not of `u`: `u` containing that factor once is
squarefree and may be ramified or not independently.

## 2. The ruling is a convention, not a consequence of the hit contract

Planes §1 defines a raising hit by: `u` monic, `1≤deg u≤11`,
`c0≠0`, `u` squarefree, `deg v<deg u`, exact `u | v²−f12`, coords
in the pinned basis, `e(c)≠(0,0)`. **A ramified `u` can satisfy
every clause** (`v_mod` supplies `v`). Nothing in the coords path
excludes it either: `beta_of_u` depends only on `u`
(`delta = (−1)^m u(theta)` mod squares), so coords and `e(c)` are
computable for ramified `u` exactly as for unramified. The
exclusion enters only through producer precedent: crack19 lumps
`w=0`, norm 0, and non-separable into `ramified` and skips scoring;
mumford_gap flags `w=0` separately in its deg 3–5 boxes. P1–P3
specs inherited that precedent as `reject_w_zero`/`reject_norm_zero`;
P4 §2.6 proposes inheriting it again. That is a defensible
consistency choice, but Planes §§3–4 as written define P4
"qualifying divisors" by degree and `c0` only, so the exclusion
**narrows the P4 kill** relative to Planes §4 and must appear in
the quoted null (§5), not just in the script.

What a full-ramified divisor *is*: `u | f12` squarefree means the
divisor is a sum of Weierstrass points minus `deg(u)·∞`, a
Q-rational 2-torsion class in `J(Q)` (each `W−∞` has order 2 via
`div(y−r)=2W−2∞` at a root `r` of `f12`). So the ratification
question is exactly: **may a torsion class count toward the
enlarged-Γ span / cond2-vacuity argument, or must Γ's span be
achieved by free-part generators?** That is a main-agent
mathematical call about the Stoll cond2/saturation package, not
something the producer specs can settle by precedent. Note it is
not settled by "`e(c)` must vanish for torsion" either: no spec or
precedent read here proves that, and `beta_of_u` will happily
return coords; whether they land in-span is an empirical outcome
of scoring, which is why §4 recommends scoring into a side bucket.

## 3. Partial ramification: redundant in P4, cell-defining in P1–P3

Let `g = gcd(u,f12)`, `u' = u/g`, `u` squarefree. Then `g` is
full-ramified, `gcd(u',f12)=1` (squarefreeness: `g` captures every
common factor), `g(0)≠0` (as `g | f12`, `f12(0)=1`), and
`beta` is multiplicative mod squares, so coords add:
`c(u) = c(g) + c(u')` in F2⁷ (when both lie in the ambient span;
the `z`-factor parity discrepancy is a square), hence
`e(c(u)) = e(c(g)) + e(c(u'))` by linearity of `e`.

- **In P4**, `g` and `u'` are themselves subset divisors of the
  same `v²−f12` (P4 §2.3 enumerates all squarefree subsets), with
  `1≤deg g`, `deg u' < deg u ≤ 11`. So a partial-ramified raising
  `u` carries no `e` type beyond its two components: `u'` is
  scored normally, and the only information the ruling can lose is
  `e(c(g))` — the full-ramified question of §2 again. Rejecting
  partial `u` in P4 is therefore redundancy-safe **provided `g`
  is logged with its `e` computed**; if `g` is discarded unscored,
  a type carried only by the torsion component is silently lost.
- **In P1–P3**, `u'` need not lie in the lane's cell (degree or
  profile may fall outside), so rejection there is not redundancy;
  it defines the cell. Asymmetry of epistemic status, same label:
  a P4 ramified record is a *known exact divisor* by construction,
  whereas a P1–P3 `reject_norm_zero` candidate is **not known to
  be a divisor at all** — norm 0 passes the screen trivially, but
  `f12` being a square mod `u` on the unramified part was never
  tested, because rejection precedes reconstruction. Only
  `reject_w_zero` in P1–P3 is a known exact divisor (`v=0` works).
  Null wording must not describe `reject_norm_zero` counts as
  rejected divisors (§5).

## 4. The `v=0` census settles the empirical half for free

P4's canonical space contains `v=0` (cubic set; deg-0 group, global
index 0, shard P4a under P4 §1 ordering). Its qualifying divisors
are exactly the squarefree divisors of `f12` of deg 1–11 with
`c0≠0` — i.e. **every full-ramified candidate any lane could ever
meet** at deg ≤11, including all P1–P3 `w=0` objects and every
partial component `g` from §3. Two consequences:

1. If `v=0`'s divisors are scored into the side bucket and all
   have `e=(0,0)`, the ruling is empirically moot for full
   ramification at t12: no torsion divisor raises, in any lane,
   and P1–P4 nulls need no ramification qualifier beyond the
   partial-`u'` argument of §3.
2. If some have `e≠(0,0)`, the §2 ratification question is live
   and the candidate hit is already in hand from P4a's first `v`,
   with no rerun — but only if it was scored and logged, not
   counted and discarded.

`v=0` is also the natural ramified calibration P4 §3 currently
lacks (its calibrations exercise `c0=0`, degree, and in-span
unramified factors, none ramified): assert every qualifying
divisor of `v=0` is full-ramified with `v_mod=0`, relation check
(P4 §2.2) passing, all landing in the ramified bucket, none in
`tested`-adjacent hit counters.

## 5. Required amendments for consistency (spec-level, no rerun risk)

1. **P4 counters split and scored.** Replace `reject_ramified`
   with `reject_ramified_full` / `reject_ramified_partial`, plus
   `ramified_in_span` and `raising_ramified_by_e` (counts per
   `(1,0),(0,1),(1,1)`, shard-local distinct `u`, merged by exact
   `u` like other records, P1–P3 ownership predicate applied so a
   ramified `u` owned by an earlier lane is credited there and
   never double-counted). Ramified records carry the full hit
   record fields (P4 §2) with `ramified=full|partial`; they never
   bank toward the two-distinct-`e` early stop and never enter
   `raising_new_P4`/`raising_owned_P1/P2/P3` until ratified.
   RESULT line gains these fields; P4 §4 merge dedups them across
   shards by exact `u` as with raising/in-span.
2. **P1–P3 `w=0` logged, not just counted.** `reject_w_zero`
   candidates are exact divisors with `v=0`; log the `u` list
   (or score `e(c)` via `beta_of_u` into the same side bucket —
   cheaper than a later recovery rerun). `reject_norm_zero` stays
   a counter, but log the `u` list too if the §2 ruling ever goes
   the other way, since those candidates would then owe a
   reconstruction attempt. Without the lists, a reversed ruling
   forces rerunning P1–P3 exact stages; with them, only P4-style
   rebucketing plus partial reconstruction.
3. **Counter precedence pinned.** A candidate can be both
   ramified and nonsquarefree. crack19's order is `w=0`, then
   norm 0, then nonsquarefree — and the nonsquarefree check is
   reached only after the exact-norm-square pass, so crack19's
   lumped counter undercounts nonsquarefree candidates. P1 §2.5 /
   P2P3 §1.5 say nonsquarefree is "checked before reconstruction"
   without fixing its position relative to the norm tests. Pin
   one order in all lanes (recommend crack19's, counters labelled
   exact-stage, not cell totals) or the three reject counters will
   not be comparable across lanes implementing the specs
   independently. P4's `reject_nonsquarefree` is an analytic count
   of non-generated divisors (P4 §2.3), a different denominator
   from P1–P3's candidate counter; do not sum them.
4. **Null wording.** Until §2 is ratified (or §4.1 discharges it):
   - P4 null kills "the 959 canonical `v` factorisations'
     qualifying **unramified** divisors; ramified divisors logged
     separately (`reject_ramified_full/partial`, `raising_
     ramified_by_e` as reported)".
   - P1/P2/P3 nulls kill their cells' **unramified** exact
     divisors; `w=0` objects are exact torsion divisors set aside
     by ruling, `norm_zero` objects are untested-as-divisors.
   - A combined P1–P4 null is "no raising unramified generator in
     the union of cells", not Planes §4's unqualified "no raising
     generator in the union" — unless `v=0` scoring (§4.1) plus
     §3 upgrades it, in which case say so explicitly with the
     `v=0` counts cited.
5. **Dispatch gating.** P4 §2.6's "ratify before dispatch" can be
   downgraded to "ratify before quoting a span number or an
   unqualified null" **iff** amendment 1 is in the script header.
   Without amendment 1, keep the gate: an unscored discard makes
   the null conditional in a way no later paperwork can repair.

## 6. What this does not change

Counts, enumeration, shards, screen `e(c)=(c[4],c[3]^c[5])`,
two-hit rule, caps, and kill ceilings in Planes/P1/P2P3/P4 specs
are untouched. Nothing here searches for a generator, scores a
divisor, or moves span 5/7, `delta_paid=0`, `closes=0`, or the
GRH label. The §2 torsion question, if it becomes live via §4.2,
also interacts with saturation (owed regardless) and must not be
quoted as cond2 vacuity on producer evidence alone — independent
verifier slot first, as for any hit.

RESULT swarm116_t12_ramified_ruling ruling=convention_not_forced_by_Planes_hit_contract definition_consistent_P1P4=1 accounting_consistent_as_specified=0 full_vs_partial_split_required=1 partial_P4_redundancy_safe_if_g_scored=1 partial_P13_cell_defining=1 norm_zero_not_known_divisor=1 w_zero_exact_torsion_divisor=1 v0_census_all_full_ramified_deg_le11=1 dispatch_gate_downgradable_iff_ramified_scored_side_bucket=1 counter_precedence_pin_required=1 null_qualifier_unramified_required=1 GRH=1 delta_paid=0 closes=0 EXIT:0

## Friction footer

- Slowed by: the ramified exclusion lives in producer precedent
  (crack19's lumped `ramified`, mumford_gap's `w=0` flag), not in
  the Planes hit contract, so each lane spec re-derives it with
  different counter granularity — P1–P3 split full/partial, P4
  §2.6 lumps them, and neither states counter precedence against
  nonsquarefree or that `norm_zero` candidates are not known
  divisors. The torsion-vs-free-part question the ruling actually
  turns on is stated in none of the four specs.
- Guessed: nothing computational; the `v=0` census and §3
  additivity are exact from the specs' definitions, but whether
  any full-ramified divisor at t12 has `e≠(0,0)`, and whether
  torsion may count toward enlarged-Γ cond2 vacuity, are open —
  the first is settled by P4a's first `v` if scored, the second
  is the main agent's mathematical call. `f12` separability was
  not assumed: the census claim is for squarefree divisors, which
  is the only kind any lane admits.
- Rule that would help: producer specs state exclusion rulings
  (ramified full/partial, `c0=0`, nonsquarefree) as one shared
  table with counter precedence, epistemic status (known divisor
  vs untested candidate), and whether excluded objects are scored
  into a side bucket — so a ruling reversal is rebucketing, never
  a rerun, and nulls inherit the qualifier automatically. Fourth
  recurrence of exclusion/calibration provenance friction in the
  t12 lanes.
