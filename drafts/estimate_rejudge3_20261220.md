# H2 estimate re-judge 3 — 2026-12-20 ~02:17 PST (swarm21 9/10)

Scope: this file only. No Lean, no git, no heavy CAS; nothing
committed/pushed/submitted. Judgement estimate, not a result.
H2 remains **open**. Prior: `drafts/estimate_rejudge2_20261220.md`
(~02:10 PST) at **~81% unconditional (75–86%) / ~54%
LTS-submittable (47–60%)**, which counted t5 prod cond2, Coleman
t8 p3 Stage-1, and the t10 v3 Selmer export, and explicitly did
**not** count t9 v3 (in flight then) or any t≥9 cond2 row. This
sheet prices exactly the two landings since: **t9 v3 cond1=0**
(negative) and **t10 diagnostic halving** (positive). Nothing
else is re-counted.

## Headline

- **~79% unconditional** (range 71–85%), down from ~81%.
- **~52% LTS-submittable** (range 44–59%), down from ~54%.

The point estimate moves only −2/−2, but the **range widens
downward**: t10 diag retires most of the cond2-scaling fear
(+~1), while t9 cond1=0 introduces a failure mode the prior
sheets had priced at near-zero — a full-basis export where
Stoll condition (1) itself fails — and until artefact-vs-genuine
is adjudicated, the left tail is fatter than the point move
suggests. If t9 adjudicates as exporter artefact with a corrected
cond1=true re-export, restore ~81–82%/~54–55% (t10 diag credit
kept); if genuine, see §1.1 downside branch (~74–76%/~47–49%
before a Γ-enlargement or Coleman rescue is priced).

## 1. What moved

### 1.1 t9 v3 cond1=0 — first cond1 failure, halving blocked (−~3)

Landed: `RESULT t9_selmer … rank=28 kerDim=4 threshold=6
slack=2 kerDimUpper=4 gate=PASS_threshold Md0ok=1 kerEqD0=0
certifyMode=0 certifyResult=0 sigma_rank=19/19 cond1=0 g0ok=1
isoUsed=0 depUsed=0 clgp order 2`, EXIT:0
(`pari_20261220_t9_selmer_v3.log`, `t9_selmer_fast_v3.json`);
verifier PASS, 0 errors, 2 warnings, VERIFY_EXIT:0
(`t9_v3_verify.log`). GRH-conditional throughout (bnfinit
uncertified, certify owed; t9 certify EXIT:124 on record).

What cond1=0 is, exactly (per `t9_halving_diag_pricing.md` §1,
swarm20): s=kerDim=4, kerSigmaDim=1, ker σ = ⟨v⟩ with
v=(1,0,1,1) ∉ {0, d0Coords=(1,0,0,1)}, and σ(d0)≠0 so d0∉ker σ
at all. Condition (1) ker σ ⊆ {0,d0} fails in the strong form.
Consequences already priced in that sheet and adopted here:
driver `validate_selmer` hard-refuses (EXIT:2 before toy/calib/
tree — no N fixes it, no `--force`/JSON patch allowed), a
cond2-shaped tree off this export would be unquotable, and t9
halving is NO-GO at every N pending adjudication (conditional
diag price N=1800 stands ready behind Gate 0).

Why −3 and not more: (a) it contradicts the 2026-12-19 t9 run
(same rank/kerDim/clgp, kerSigmaDim=0, cond1=1), and ker σ is
basis-invariant given the Selmer subspace, so at least one run
is artefactual — artefact is a live, arguably leading,
hypothesis; (b) kerDim=4 ≤ threshold=6 with slack 2 is
unchanged, so the Selmer-size gate did not move; (c) no other
curve's cond1 is impugned by this alone (t10 v3 cond1=1 landed
clean in the same window; t4/t5/t6/t8/C19 full-basis cond1=1
stand). Why not less: every prior sheet's cond2-rollout cap
assumed cond1 as a formality at export time; t9 is the first
s=4 curve and the first GRH curve where it was actually tested
at full basis past t8, and it failed. That reprices cond1 risk
at the remaining unexported full-basis curves (t11/t12/t14–t18,
s up to 11) from ~0 to a real per-curve hazard, and if genuine
at t9 the Stoll route there needs Γ enlarged by a class with
δ-image v (generator search, unpriced) or a Coleman true-Ann
detour — either is a new workstream, not a re-run. The
`gate=PASS_threshold` + verifier PASS + sigma_rank=19/19
(rankAug, not rank Σ=3) sitting next to cond1=0 is also a
quoting hazard: none of those three is a cond1/cond2 PASS.

### 1.2 t10 diagnostic halving PASS-shaped — scaling fear retired (+~1)

Landed: toy + calib EXIT:0 at N=140
(`halving_t10_toy_v6_20261220.log`,
`halving_t10_calib_v6_20261220.log`), then diagnostic tree
`RESULT stoll_q t=10 s=2 cond2=1 tag=q_computed depth=4 |Y|=4
N=2000/2010 stable=1 constancy=mod4 calib=1 GRH=1 isoUsed=0`,
EXIT:0 (`halving_t10_diag_v6_n2000_20261220.log`, export
`stoll_q_t10_diag_v6_n2000_export.json`), ~2 min wall
(10:13:03Z start, log complete by 10:15Z). Max NODE loss
Lmax=1271 (deepest node loss 1093; the 1271 is a double-half
node), so prod is priced Np=ceil10(48+1271+15)=1340 and a
production run at N=1340 was already in flight at writing
(`halving_t10_prod_v6_n1340_20261220.log`, START 10:17:21Z, no
RESULT/EXIT yet — **not counted here**).

Credit is capped at +1 by the prior sheet's own pre-registration
(rejudge2 §4: up-trigger is "cond2 **prod** at any t≥9"; "diags
quoted as prod" are explicitly not moves). What the diag does
earn: first t≥9 halving tree of any kind, and the scaling data
is benign — depth 4 / |Y|=4 exactly as at t5/t6/t8, Lmax=1271
barely above t8's 1225 despite e=19 vs 15, constancy mod4,
stable across the 2000/2010 pair, minutes not hours. The
"depth/loss at e≥19 unmeasured" clause in rejudge2 §2 is
retired; cond2 rollout past t8 now looks like repetition, not
exploration, **where cond1 holds** — which is precisely the
qualifier §1.1 just made load-bearing. Labels travelling:
GRH=1 in the RESULT itself, diag ≠ prod (no PASS claim quotable
until prod + Q-verifier land), t10 Selmer ambient GRH-conditional
(certify owed), quadpair/divpoly witnesses exporter-asserted.
Closes nothing: not t10, not Branch A, not H2.

Net: +1 (t10 diag) −3 (t9 cond1=0) = −2 on both numbers. LTS
moves in lockstep this round because neither landing is
packaging-consumable yet (diag not prod; t9 blocked), so no
LTS-specific premium/discount applies.

## 2. What did not move (explicit non-moves)

- t10 prod cond2: in flight, no RESULT — the pre-registered
  up-trigger has **not** fired. Do not move again for the diag.
- GRH removal t9–t18/C13/C19: untouched; both landings are
  GRH-conditional and change no label. Certify timeouts stand.
- Coleman beyond t8 p3 Stage-1: unchanged (no t6 row, no
  promotion/true-Ann/Lean instantiation yet).
- Theory identification B1/B2/C1/C2 + S1a/S1b/S1c, assembly
  wiring/pronic/curve_B, C13 [269], C19 isoUsed=1/
  kerDimUpper=7, t16/t17 iso rows, t5 LMAX 851-vs-854: unchanged.
- Cond2 prod count at t≥9: still zero. Curves with cond2
  settled at finite-row level: exactly the unconditional set
  plus C13/C19 (GRH-labelled) as before.

## 3. Caps (why not higher), binding order

1. **Cond1 hazard at full-basis GRH curves (new, promoted).**
   t9 shows export→cond1 is not a formality. Until adjudicated,
   every remaining curve (t11/t12/t14–t18, and C13/C19 re-checks
   at their exported strength) carries a small chance of needing
   Γ-enlargement or a Coleman detour instead of halving. This
   now shares the top cap with cond2 rollout proper.
2. **Cond2 rollout completion.** Scaling fear largely retired
   by t10 diag, but prod rows at t≥9 are still 0-for-9 and each
   curve is its own export→diag→prod sequence on one heavy-CAS
   slot; one genuine cond2 failure still forces fallback.
3. **GRH removal past t8.** δ≤slack at ~11 curves where certify
   timed out; nothing landed. (t9's clgp order 2 makes its
   class half concretely nontrivial, not just unproven.)
4. **Theory identification (B1/B2/C1/C2, S1*).** Finite rows
   still not consumed by the main proof; caps LTS hardest.
5. **Coleman promotion/assembly + LTS packaging volume.**
   Stage-1 only; LTS inherits all caps plus its own — hence
   ~52%, not ~79%.

## 4. Next estimate moves (pre-registered)

Up: t9 adjudicated artefact + corrected cond1=true re-export
verifier-PASS (restore +~2–3, the §1.1 charge mostly refunded);
t10 prod cond2=1 + Q-verifier ok (the rejudge2 trigger, +~1–2,
first GRH-labelled prod row); cond1=true full-basis exports at
t11/t12 (hazard-rate evidence, small each); t6 Coleman row PASS;
any δ≤slack GRH removal at t9+; B1/B2/C1/C2 any one discharged.
Down: t9 cond1=0 adjudicated genuine with no cheap Γ class
(−~3–5, new workstream); cond1=0 at a second curve (−~4+, route
-level problem); t10 prod genuine cond2 failure (not EXIT:4
guard refusal); δ>slack at a large-t curve; [269] audit failing.
Not moves: t10 diag re-quoted, more exports without cond1
reading, toys/calibrations, verifier PASSes on counted rows,
pricing/spec sheets (incl. `t9_halving_diag_pricing.md` itself),
docs fold-in.

## Friction footer

- Trouble: the two landings pull opposite directions and both
  arrived wrapped in PASS-shaped tokens — t9 `gate=PASS_threshold`
  + verifier PASS beside cond1=0, t10 diag `cond2=1` beside
  GRH=1 and diag≠prod. STATUS.md (02:13) already flags t9 but
  pre-dates the t10 diag RESULT (02:15), so no single sheet
  carried both; pricing required log tails, not status prose.
  t10 prod launched (02:17) before this sheet could pre-register
  its trigger — the §4 wording above is written to still bind.
- Guessed: artefact-vs-genuine odds implicit in −3 (roughly
  60/40 artefact, given the 2026-12-19 contradiction and clean
  t10 in the same window); that cond1 hazard generalises to
  unexported curves at all (could be t9-specific, e.g. clgp
  order 2); Lmax=1271 read as max NODE loss incl. double-half
  nodes, matching the prod log's own `Lmax1271@2000diag` pin.
- Rule: estimate sheets state prior number + what it counted +
  pre-registered triggers, and score landings against those
  triggers before inventing new ones (worked: diag capped at
  +1 by rejudge2 §4, prod trigger left unfired). New: any
  RESULT line quoted in an estimate sheet must carry its
  disqualifying token in the same sentence (cond1=0, GRH=1,
  diag≠prod) — PASS-shaped neighbours are not evidence.
