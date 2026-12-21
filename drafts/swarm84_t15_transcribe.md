# swarm84 5/10 — t15B per-rep L16/L32 transcription checklist/state

Date: 2026-12-21. Scope ONLY this file. NO Lean/git/heavy/dispatch
run by author (working-tree grep/read only; no `gh` download).
Question: is the t15B per-rep L16/L32 transcription
checklist/state recorded anywhere yet at current head?

## Answer: NO — still unrecorded (checked this slot)

Searched working tree `drafts/*.md` + `STATUS.md` /
`OBLIGATIONS.md` / `README.md` / `agents.md` / `plan.md` for
`L16|L32|6306|50850926820` (this file excluded), plus a
filename find for `*t15b*` / `*50850926820*` / `slot.log`.
Caveat: git was out of scope, so "current head" = files as
present in the working tree; STATUS top (09:02 PST fold)
quotes head `c35d450`. Nothing newer than swarm83 changes
the state:

- `drafts/swarm83_t15b_exit4.md` §3 already flagged the gap
  at `81bb8c3`: "no L16 or L32 value is recorded in any fold
  sheet", only pooled worst loss 6306. Still true now.
- Every post-run sheet since (`fold_t15b_exit4.md`,
  `go_t15.md`, `now_*`/`next_*`/`after_*`/`then_*`/`later_*`/
  `final_*`, `swarm83_critical_path.md`, STATUS top item (2))
  repeats only: run 50850926820, toy/calib PASS, tree EXIT:4
  precision exhaustion, rep32 depth2, `loss_from_N=6306`
  censored, DISCARD, labels. No per-rep numbers anywhere.
- Newest t15 file, `drafts/t15_structural_loss.py`
  (17:03), does **not** transcribe them either: it quotes
  the fold numbers and hard-codes the attribution
  (`rep32_Lmax_censored>=6306`, node 5620 / worst 6306)
  that swarm83 §3 said is inference, not recorded
  extraction. No L16 at all. Treat its rep32 attribution
  as assumed-pending-transcription, not evidence.
- No banked artefact locally: find returns only prep/fold
  sheets + wrapper; no `t15b_tree.log`, no `slot.log`.
  Consistent with `drafts/swarm83_bank_ledger.md`: run
  50850926820 UNBANKED (artefact 378,961 B, expires
  2027-03-21). The numbers exist only in the GHA artefact
  (`slot.log` extraction block + `t15b_tree.log`), which
  the wrapper `extraction()` printed on tree rc 4
  (`drafts/t15_b_gha_wrapper.py:223-270`).

Labels whole, ride every number: GRH-conditional
(certifyMode=0/certifyResult=0, certify unattempted),
cond1=1, s=kerDim=5, kerSigmaDim=0, isoUsed=0,
kerDimUpper=5, slack=7, Stage-1/halving subset-diag
reps16,32, N=6200 ceiling cap1800, not true-Ann, export
DISCARD, no verifier on DISCARD, no cond2/constancy claim.
H2 OPEN. EXIT:4 = precision exhaustion, never cond2 failure;
no rerun/higher-N/prod authorised by this slot.

## State table (recorded vs owed)

| # | Item (source of requirement) | Recorded? | Where / what is owed |
|---|---|---|---|
| 1 | Run id, chain, caps, labels | YES | `fold_t15b_exit4.md`, STATUS top (2): 50850926820, toy600→calib600→tree reps16,32 N=6200 cap1800, DISCARD |
| 2 | Toy + calib RESULT verbatim, EXIT:0 | YES | `fold_t15b_exit4.md` (runtime 23.527 / 23.479, `y0=16 calib=1`) |
| 3 | Tree FAIL + EXIT:4 + CHAIN DONE verbatim | YES | fold sheet: FAIL rep32 depth2 root/D0/D0 deg_a=14 `min_abs_prec=580 loss_from_N=5620`; CHAIN DONE 16:57:24Z treeEXIT:4 + DISCARD path |
| 4 | Pooled censored bound | YES | Lmax ≥ 6306 > budget 6132 (=6200−68); deg_w=14 loss 6306 (`min_abs_prec=-106<T=68`), deg_w=13 loss 5686 — **rep attribution not recorded** |
| 5 | **L16** (rep16 own max `loss_from_N`, NODE + embedded diagnostics) | **NO** | No number anywhere. Owed from artefact extraction / tree log |
| 6 | **L32** as labelled per-rep quantity (rep32 own max, NOT pooled) | **NO** | Only FAIL-node 5620 (rep32) + unattributed 6306/5686. "L32 ≥ 6306" is inference (swarm83 §3); `t15_structural_loss.py` assumes it — do not quote as measured |
| 7 | NODE max by (rep,stage) top-10; top3 losses | NO | Wrapper printed both; neither transcribed. (6306/5686/5620 are diagnostic/FAIL losses, not shown to be the NODE top3) |
| 8 | Deepest depth per rep; rep16 completed? terminal depth; check rep32 ≥ rep16 depth else binding path unexercised (fold card §2) | NO | Only rep32 FAIL depth2 known; rep16 depth/completion unrecorded, check unverifiable |
| 9 | DISCARD sha256 + size, or explicit absent | NO | Path only, in CHAIN DONE line. Wrapper prints sha/size or `export_DISCARD=absent` — transcribe whichever |
| 10 | Wall per step / elapsed, peak RSS, NODE count | NO | Only total run span 16:51:48→16:57:27Z / 303s (`swarm83_runs2.md`); no step wall, RSS, or NODE count in any fold |
| 11 | Provenance block: headSha, pin sha256s (driver `5aacec3d…a7f9`, helper, Selmer), gp version, `memGateB=SUBSTITUTED-GHA`, GATE/normAudit lines (fold card §1.3) | NO (for this run) | Dispatch head `cabb6b7` recorded pre-run; artefact-side verification lines not transcribed |
| 12 | Y16 vs Y32, `stable=`, subset depth/\|Y\| | N/A-unrecorded | EXIT:4 before any RESULT; if tree log carries partial Y/stable lines, record as partial-or-absent, never as constancy |

Definition discipline (pre-registered, do not blur):
L16/L32 = each rep's **own** max loss (swarm77: pooled
16/32 max conflates L16 into Np and the ceiling question);
on EXIT:4 both are **censored lower bounds**, not measured
Lmax, and Lmax candidate = max(NODE max, embedded
deg_w=14 loss, 6200 − abs_prec), never NODE max alone
(fold card §2). Prod formula Np = ceil10(L32 + 83) stays
unpriced above ≥6390 until item 6 lands — and even then
only as a censored bound.

## Transcription checklist (for main; not run here)

1. `gh run view 50850926820 --json status,conclusion,headSha`
   — headSha = dispatch head; conclusion alone ≠ acceptance.
2. `gh run download 50850926820 -n heavy-slot-log -D /tmp/t15b`
   (bank it fresh-dated + sha256 per swarm83 bank ledger;
   artefact expires 2027-03-21, recoverable until then —
   no rerun needed or authorised).
3. From `slot.log`: transcribe verbatim the wrapper
   extraction block (NODE max by rep/stage top-10, deepest
   depth per rep, top3, RESULT/FAIL/EXIT tail, DISCARD
   sha256/size-or-absent) + provenance lines (item 11) +
   per-step EXIT/elapsed/peak RSS.
4. From `t15b_tree.log`: attribute the deg_w=14 (6306) and
   deg_w=13 (5686) diagnostics to a rep from log context;
   derive L16/L32 per the definition above, labelled
   censored; NODE count; rep16 completion/terminal depth.
5. Stop-and-report triggers (swarm83 §5): 6306 belongs to
   rep16 (binding-rep assumption inverted), or L16 > 6132
   (both reps censored; per-class-N cheap leg gone), or
   Y16≠Y32 / stable=0 partial lines. Any pin drift /
   preflight anomaly: quote nothing, adjudicate first.
6. Fold targets same turn: STATUS top item (2) +
   `fold_t15b_exit4.md` supersede-in-place with items 5–11;
   correct/qualify `t15_structural_loss.py` rep32
   attribution to match; stale-phrase grep for
   "L32 ≥ 6306" without "pooled/rep-attribution" qualifier.
   No cond2 row, DISCARD never verified to upgrade it.

Until step 6 lands, every quote must read: pooled
Lmax ≥ 6306 censored, per-rep L16/L32 unrecorded,
artefact owed.

FOLD: t15B per-rep L16/L32 transcription is recorded NOWHERE at current working-tree head (STATUS fold c35d450) — swarm83 §3 gap at 81bb8c3 unchanged by all later sheets incl. t15_structural_loss.py (which assumes rep32 attribution of pooled 6306 without extraction); recorded = run 50850926820 toy/calib PASS, tree EXIT:4, FAIL rep32 depth2 loss 5620, unattributed deg_w losses 6306/5686, pooled Lmax≥6306 censored >6132, labels whole GRH-conditional/cond1=1/s=kerDim=5/kerSigmaDim=0/isoUsed=0/kerDimUpper=5/slack=7/Stage-1 subset-diag reps16,32/not-true-Ann/DISCARD/no-cond2-claim; owed from UNBANKED GHA artefact (expires 2027-03-21, no rerun): L16, labelled L32, NODE top10/top3, deepest depth per rep + rep16 completion, DISCARD sha/size-or-absent, step wall/RSS/NODE count, provenance block — checklist above, stop-and-report if 6306 is rep16's or L16>6132.

Friction: the gap was already diagnosed in swarm83 §3 with a fixing rule (fold acceptance = extraction block verbatim), yet the next t15 artefact (`t15_structural_loss.py`) built on the unattributed pooled number and hard-coded `rep32_Lmax_censored>=6306` — diagnosis without a blocking gate decays into assumed fact within one swarm. Smallest fixing rule: any sheet/code quoting a diag loss must cite the extraction transcription (file:line) or carry the literal tag `rep-attribution-unrecorded`; grep for the tag + bare `L32`/`rep32_Lmax` at fold time. Measure: transcription lands (items 5–11 filled) or the tag appears on every 6306 quote in the next fold.
