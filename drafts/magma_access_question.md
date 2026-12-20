# Magma access question for Jason — what it would buy, draft ask

Date: 2026-12-19. Swarm agent 1 of 10, disjoint scope: this file
only. No Lean, no git, no CAS run. Uncommitted until both walls
finished (Jason). Context: `drafts/sage_availability.md` §4–§5
(recommendation 4: ask Jason, else drop Magma as a phantom route),
`drafts/mw_generators_rank_gt1.md` §3.2/§7, `drafts/h2_critical_path.md`
gate G3, `drafts/cassels_tate_target.md`, `drafts/coleman_c7_data_spec.md`
§5 R1.

## 0. Headline

- Magma is **not on this machine and not installable without a
  licence** (proprietary, subscription/institutional; downloads
  subscriber-only; Simons scheme covers US non-profit educational/
  scientific institutions, not individuals generally —
  `sage_availability.md` §4). The free online calculator is a toy
  cross-check only: no genus-6–18 Coleman/descent at precision, weak
  provenance. It does not count as access.
- Asking is **parallel, not blocking**: PARI Wall 1 and the Sage
  Coleman probe proceed either way. But the answer changes planning
  now — if no licence exists, every "Magma/Jason decision" escalation
  gate in the generator-search and Coleman designs is a dead end and
  should be deleted, not carried.
- Biggest single buy: **MW generator search at genus 12/18**
  (`RankBounds`/`TwoDescent`), the known hard step with no
  Sage/PARI equivalent. Second: independent Coleman cross-check
  (Balakrishnan–Tuitman package) if the Sage p=3 lead gate fails.

## 1. Draft ask (copy-paste, short form)

> Quick access question that affects H2 planning: do you have access
> to a Magma licence — institutional, departmental, or via a
> collaborator who could run scripts for us?
>
> Why it matters: our two hard computational steps are (1) finding
> Mordell–Weil generators at genus 12/18 (C13/C19) — Magma's
> 2-descent (`RankBounds`/`TwoDescent`) is the standard tool and
> Sage/PARI have no equivalent at these genera, so without it we're
> running a heuristic Mumford-divisor search that can fail to find
> generators that exist; and (2) Coleman integration cross-checks
> if the Sage p=3 route fails its lead gate.
>
> If yes: we'd send self-contained Magma scripts (curve equations
> only, nothing sensitive) and need back the outputs plus Magma
> version — or shell access on a licensed machine if that's easier
> and licence-compliant. First jobs would be small calibration runs
> on C7 before anything at genus 12/18.
>
> If no: also useful to know — we'll drop Magma from the plan
> entirely and commit to the PARI + Sage + Stoll-bypass routes
> instead of keeping it as a fallback that doesn't exist.
>
> No rush and nothing blocks on it today; PARI/Sage work continues
> either way. It just decides whether several escalation gates in
> the current plan are real.

## 2. What Magma would buy, ranked

1. **Rank bounds + MW generators + saturation (genus 12/18, also
   Branch A).** `RankBounds`/`TwoDescent` on hyperelliptic Jacobians
   returns Selmer generators and, when points are found, MW
   generators with saturation (`mw_generators_rank_gt1.md` tooling
   note). This is the single biggest accelerator: Coleman
   annihilator rows need a finite-index subgroup H of J(Q), C13
   needs up to 2 extra classes beyond D0 and C19 up to 5 (parity
   cuts the *proof* target by one, not the generator count), and
   the in-house substitute is a height-bounded Mumford sieve whose
   exhaustion proves nothing (`c13_generator_search_design.md`).
   Saturation status (esp. 3-saturation) also feeds ortho_mod/lead
   congruences honestly instead of UNKNOWN provenance.
   Caveat: genus 12/18 descent is unbenchmarked for our curves —
   Magma being the standard tool does not guarantee it finishes;
   C7 (genus 6, known answer s=1) is the calibration run first.
2. **Independent Coleman integration (odd p).** Balakrishnan–Tuitman
   general-curve package with precision bounds
   (`coleman_c7_data_spec.md` §5 R1). Buys: cross-check of Sage
   BBK p=3 data with independent code/precision semantics, and a
   second chance if Sage's API/precision or the v3(c0)=0 lead gate
   fails. Caveats: p=2 support must be verified, not assumed —
   "run Magma Coleman at p=2" is a go/no-go research task, and
   annihilator rows depend on the prime, so odd-p data does not
   substitute for mod-2 rows.
3. **Rank/Selmer reconnaissance cross-check.** Independent
   `RankBounds` output against our PARI fake-Selmer matrices
   (18×18 / 45×45 / 52×52 targets) catches normalisation bugs
   (B2a pairing convention, D0 anchor) far cheaper than debugging
   downstream. Especially valuable on C7 where the answer is
   already certified (h_K=1, s=1 expected).
4. **Sha visualisation / CT-adjacent evidence.** If generator search
   stalls, Magma descent data is the escalation named in
   `mw_generators_rank_gt1.md` §7 and `cassels_tate_target.md`.
   Caveat: `CasselsTatePairing` in Magma is elliptic-curve only
   per our draft (flagged verify-before-relying); do not promise
   a genus-12/18 CT matrix from Magma access alone.
5. **Branch A scaling.** 13 distinct curves, zero-slack Selmer
   prior, generator span needed per curve. A working Magma
   descent pipeline turns per-curve generator search from bespoke
   sieve design into a scripted run — if genus scaling cooperates
   (t=8 pilot first, same gate as Sage).

## 3. What Magma would not buy

- **No Lean discharge.** Outputs are still external data entering
  through labelled certificate fields (B1/B2a/B2b/B3, C1–C3) with
  provenance: tool, version, script, parameters, GRH/precision
  flags. Magma results do not shrink Wall 2 formalisation.
- **No guaranteed p=2 Coleman** (see §2.2 caveat) and no Exact-3
  shortcut.
- **No class-group certification shortcut assumed here.** PARI
  `bnfcertify` remains the Wall 1 route (C7 certified, C13 running,
  C19 queued); any Magma class-group proof claim would need its
  own semantics audit like `wall1_bnfcertify_semantics.md` before
  use.
- **No substitute for the Stoll σ-matrix export.** That ships in
  the PARI exporters regardless; Magma access does not retroactively
  add condition-(1) data to a run that omitted it.

## 4. Forms of access that would actually work

In descending order of usefulness:

1. **Licence-compliant shell access** on a machine we can script
   (institutional server, Jason's own licensed install we can SSH
   to, etc.). Needs: Magma version, CPU/RAM, whether batch/long
   jobs are OK, how outputs come back. We never need Jason's
   credentials shared in chat — access arranged by Jason directly.
2. **Collaborator/Jason runs our scripts** and returns stdout +
   version + timing. Workable if turnaround is days, not weeks;
   scripts must be self-contained and print RESULT lines (same
   discipline as PARI exporters). Curve equations are not secret,
   but sending anything out still gets Jason's explicit OK per run
   batch.
3. **Institutional eligibility we don't know about** (e.g. Simons
   scheme via an affiliated institution). Jason would know; we
   cannot apply as individuals.
4. **Free online calculator: not sufficient.** Toy cross-checks
   only; do not plan data production on it.

## 5. First jobs if the answer is yes (calibration order)

1. C7 `RankBounds`/`TwoDescent`: expect rank bound 1, generator
   D0 class; compare against PARI Selmer export when it lands.
   Measures genus-6 cost and output shapes.
2. C7 Coleman (BT package) at p=3, low precision: compare c0
   valuation against Sage probe; check p=2 acceptance explicitly
   (go/no-go, record exact error if no).
3. C13 `RankBounds`: the real gate. Time/RSS recorded; if it
   returns generators, generator sieve design is shelved.
4. C19 and Branch A t=8 pilot, only after C13 scaling is known.
Each run: script + version + parameters + RESULT line archived in
`drafts/` with provenance header, same as PARI logs; STATUS updated
same turn.

## 6. If the answer is no

- Delete/annotate every Magma escalation gate:
  `h2_critical_path.md` G3, `mw_generators_rank_gt1.md` §7,
  `c13/c19_generator_search_design.md` escalation, 
  `cassels_tate_target.md` Magma route, `coleman_c7_data_spec.md`
  R1. Replace with the real fallback chain: Sage p=3/p=5 →
  subdisk refinement → Stoll bypass (σ-matrix) → larger-height
  sieve → p=2 formal-group implementation.
- No other plan change: PARI Wall 1, Sage install/probe, and Lean
  bridge work are already the primary route.

## Friction footer

- Slowed by: Magma capability claims are scattered across six
  drafts with differing confidence (RankBounds solid per
  mw_generators; CT pairing elliptic-only and flagged unverified;
  p=2 Coleman explicitly a research task). Had to rank buys by
  evidence strength rather than repeat the strongest wording.
- Guessed: genus-12/18 Magma descent feasibility/cost (no licence
  to benchmark; C7 calibration specified instead of an estimate);
  whether Jason has any institutional affiliation that could hold
  a licence (unknowable from repo, hence the ask).
- Rule that would help: escalation gates naming an external tool
  or person should state access status (have / asked / phantom)
  in the gate itself, so phantom fallbacks get pruned at design
  time instead of accumulating across drafts.
