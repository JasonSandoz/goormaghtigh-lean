# swarm78 3/10 — R4b t9 diag launch card audit vs STATUS defaults

Scope ONLY this file. NO Lean/git/heavy CAS/dispatch run by this agent.
Audited: `drafts/t9_r4b_launch_exact.md` (sha256 `0e4d253b…a42b6`,
author-measured), `drafts/defaults_launch.md`, STATUS.md top fold
(2026-12-21 defaults fold, swarm76 9/10), `.github/workflows/heavy-slot.yml`,
`drafts/r1h1_gha_queue.md` item 4, `drafts/swarm77_gate_queue.md` slot 1,
`drafts/certify_one.gp`, `drafts/pari_20261219_t9_diag.log`.

## Verdict (one line)

**Local card: spendable in substance** (cap600 + differing-discipline
condition genuinely met), subject to 4 copy-paste hardening fixes below
and a fresh gate-B pass at the launch minute. **GHA dispatch as queued
in `r1h1_gha_queue.md` item 4: NOT spendable** — the current workflow
cannot pass `T=9 MODE=diag` to `certify_one.gp` at all, and has no
cap600 enforcement; dispatching it as written would either abort
immediately (unset env) or, if env were somehow set, run up to the
30-min job timeout in breach of cap600. Exact GHA args therefore do
not exist yet; §4 gives the exact args that become valid only after a
wrapper lands and is pushed with Jason approval.

## 1. STATUS defaults vs card — match table

STATUS (defaults fold): Jason 2026-12-21 08:15 PST "Defaults go,
remember your rules tho", line `1:R4b 2:defer 3:B+C 4:B+D 5:hold-R3`.
Pick 1: t9 `MODE=diag`, cap600s, stage prints/heartbeat, main-held,
memory-gated under pick 4; diagnostic only, buys stage evidence pricing
longer certify runs, changes no GRH label by itself; **launch card must
state how its discipline differs from the earlier t9 diag expiry @600s
or the slot is not spent**; R4d held until R4b reports, R4c/e not
authorized; timeout recorded as timeout, field stays GRH-labelled, cap
never auto-escalates/extends in-slot. Pick 4 gate B: MemAvailable
≥1024 MiB **and** SwapFree ≥512 MiB at launch minute, logged, with
heartbeat/trap/peak-RSS recorded, caps unchanged (R4b cap600); below
either = do not launch, record, wait; thresholds never lowered in-slot.
Launch order: R4b first, one heavy CAS at a time, main-held.
Acceptance: RESULT + JSON/export + verifier PASS same slot, never a
RESULT line alone. Nothing committed/pushed/submitted without Jason's
fresh approval for that action.

| Requirement | Card | Audit |
|---|---|---|
| t9 `MODE=diag`, cap600 | `T=9 MODE=diag … timeout 600 gp -q drafts/certify_one.gp` | ✅ exact; env propagates through `/usr/bin/time`/`timeout` to `gp` |
| Differing discipline vs earlier expiry, stated or slot unspent | §"Differing discipline": prior log already had debug=1+stage prints; new = gate-B readings, peak RSS, heartbeat timestamps, passing-p rate under known memory + pre-registered extrapolation | ✅ condition met, honestly framed (see §2) |
| Gate B ≥1024/≥512 MiB, launch-minute, logged, no lowering | Stated hard; card-writing reading 425,960 kB MemAvailable = below gate, "not launchable at writing" | ✅ in prose; ⚠️ snippet does not enforce it (§3 fix a) |
| Heartbeat/trap/peak-RSS | Peak RSS via `/usr/bin/time -v` ✅; heartbeat = start/end wall-clock only; **no trap, no periodic heartbeat** | ⚠️ partial vs pick 4 wording (§3 fix d) |
| Main-held, one heavy CAS, R4b first | Stated; swarm77 queue slot 1 agrees | ✅ (local lane) |
| R4d held, R4c/e unauthorized, no auto-escalate/extend | Stated verbatim | ✅ |
| Timeout = timeout, GRH label stays, diagnostic only | Stated; but acceptance § says cert=1 ⇒ "GRH label shrinks for t9 only" | ⚠️ tension with "changes no GRH label by itself" (§3 fix e) |
| Acceptance bundle same slot | RESULT/EXIT + log-as-export+sha+gate line+RSS+last passing-p + main verifier greps/rate recompute | ✅ (no JSON exists for certify; log-as-export is explicit, acceptable) |
| Fresh log, never overwrite 2026-12-19 log | `drafts/pari_20261221_t9_certify_diag2.log` (absent at audit ✅) | ⚠️ snippet truncates if it exists (§3 fix b) |
| Script pin | `certify_one.gp` sha256 `ed07a4fe…49df8` | ✅ author-verified full: `ed07a4fea721608df320d55e592ce222283a21472e1f3232ca6bb16d6fb49df8`; ⚠️ snippet only prints sha, doesn't abort on mismatch (§3 fix c) |
| No commit/push/submit | Card runs nothing, main-held local | ✅ local; GHA route would need push approval (§4) |

Audit-minute memory (2026-12-21 ~08:37 PST, **not** a launch licence —
gate is read at the launch minute): MemAvailable 1,733,708 kB
(~1693 MiB ✅ ≥1024), SwapFree 1,048,572 kB (~1024 MiB ✅ ≥512).
Gate B passes at audit minute, unlike at card-writing (~416 MiB) and
swarm77 writing (~263 MiB); it can close again before main launches.

## 2. cap600 + discipline vs earlier expiry — verified

Earlier expiry log author-verified: `drafts/pari_20261219_t9_diag.log`
sha256 `82e6bf41b69858a2e818985b38b7a067e9320d875c9c4d33e0b25999d6f7d23d`
(card's `82e6bf41…f7d23d` ✅), `START certify t=9 mode=diag gp=[2,17,4]`,
bnfinit_done 347ms clgp=2 fu=8, asserts pass, `PHASE 1 [CLASS GROUP]`
testing primes ≤47,685,028, **818** `passing p` lines (card ✅), last
`passing p = 12502027 / 47685028`, `EXIT:124`. Rate author-recomputed:
12,502,027/47,685,028 = 26.22%; linear Phase-1 extrapolation
600/0.2622 ≈ **2,289s** (card ~2,290s ✅).

So the card's central honesty claim holds: stage localisation is
already known (Phase 1 prime testing, ~26% through the bound at cap);
a naive rerun buys nothing. What the repeat measurably adds is exactly
what was missing in 2026-12-19: (i) gate-B readings proving the run
started with known headroom, (ii) peak RSS (reprices gate B per pick 4),
(iii) start/end timestamps, (iv) passing-p rate under known memory —
same ~12.5M ⇒ memory contention was not the story and any longer blind
run is priced at ≥~2,289s for Phase 1 alone (Phase 2/units still
unpriced after it); materially faster ⇒ contention was the story.
Caveat main should carry into the reading: the extrapolation is
**linear-in-p**, but per-prime cost need not be constant across the
bound, so ~2,289s is a pricing floor for Phase 1, not a prediction of
total certify time; do not quote it as "t9 certifies in ~38 min".

## 3. Fixes main must apply to the local snippet before spending

The prose is right; the shell block is copy-paste-fragile in four ways
that each silently defeat a stated guard:

a. **Gate not enforced.** The block prints meminfo, then unconditionally
   writes `memGate=pass(>=1024Mi,>=512Mi)` into the log header and
   launches. Pasted as-is below gate, it launches anyway and forges a
   pass line. Fix: compute both readings, `test` ≥1048576/≥524288 kB,
   abort-and-record below either, and write the actual readings +
   verdict (pass/fail) — never a literal `pass`.
b. **Log truncation.** `> $LOG` overwrites an existing
   `pari_20261221_t9_certify_diag2.log` (e.g. a first attempt's expiry).
   Fix: `test ! -e "$LOG" || exit` (O_EXCL discipline as elsewhere).
c. **Pin not enforced.** `sha256sum` output is eyeball-only. Fix:
   compare against full `ed07a4fe…49df8` above and abort on mismatch,
   per card's own "mismatch = stop".
d. **Heartbeat/trap.** Pick 4 says heartbeat/trap/peak-RSS recorded;
   card gives start/end only, no trap. Minimum honest closure: either
   add a trap that appends `EXIT`/timestamp on interrupt, or record on
   the card that the 818-line `passing p` stream + start/end is the
   heartbeat for this slot and trap is waived by main on the record —
   do not leave the gap silent. (Periodic timestamped heartbeat would
   need a wrapper; not worth forking the pinned script for it.)
e. **cert=1 reading.** Reconcile with STATUS "changes no GRH label by
   itself": diag = full `bnfcertify(bnf)` (script header: cert=1 ⇒
   class + units, δ=0), so card's "δ_class half paid" understates and
   "GRH label shrinks" overstates the in-slot effect. Pre-register:
   cert=1 + verifier bundle ⇒ main folds t9 δ=0/unconditional into
   STATUS/plan/README/OBLIGATIONS same turn; until that fold, t9 stays
   quoted GRH-labelled. cond1 defect untouched either way (card ✅).

With a–e applied, local launch is exactly the card's command:
`T=9 MODE=diag /usr/bin/time -v timeout 600 gp -q drafts/certify_one.gp`
(Sage-env `gp` via PATH export; START line's gp version is provenance,
quote it, not the card), fresh log, then the card's grep bundle +
rate/RSS verifier in the same slot.

## 4. Exact GHA args — none valid today; what would make them valid

`r1h1_gha_queue.md` item 4 queues: "R4b t9 diag: certify_one.gp per
`drafts/t9_r4b_launch_exact.md` (sha ed07a4fe…, cap600) — dispatch only
with exact args copied from that sheet; timeout 30." **That sheet
contains no GHA args** — only the local shell block above — and the
workflow (`.github/workflows/heavy-slot.yml`, read in full) cannot
express it:

- Inputs are only `kind|target|args|timeout_minutes`. The `gp` branch
  runs `/usr/bin/time -v gp -q "${{ inputs.target }}" ${{ inputs.args }}`
  — `args` become GP argv, **not environment**. `certify_one.gp` reads
  `T`/`MODE` via `getenv` (script line: `t=eval(getenv("T")),mode=getenv("MODE")`);
  with neither set, dispatch `kind=gp target=drafts/certify_one.gp`
  aborts on bad/unset mode and spends a slot proving nothing. There is
  no `args` string that fixes this (`args="T=9 MODE=diag"` passes those
  as file arguments to gp, not env).
- **No cap600.** Nothing in the workflow wraps the slot in `timeout 600`;
  `timeout_minutes=30` is the job timeout. If env were set, the run
  could legally consume 30 min — a cap extension STATUS forbids
  ("never extended in-slot", R4c longer t9 not authorized) — and a
  job-timeout kill may lose the very rate/RSS evidence the slot buys.
- **Discipline/comparability changes.** Runner GP is apt pari-gp (queue
  sheet itself notes ≠ Sage-env 2.17.4), runner RAM ~15 GiB vs local
  balloon: gate-B readings are meaningless there, and a passing-p rate
  on the runner does **not** answer the card's question (was local
  memory contention the story?) nor reprice local gate B via peak RSS
  the same way. STATUS authorizes a main-held, B-gated local run;
  moving R4b to GHA is a re-sequencing main must record (and arguably
  a different diagnostic: runner-rate pricing for a future GHA certify,
  which is R4c-shaped and not authorized by defaults).
- Target must exist at pushed head on the branch before dispatch
  (queue sheet's own rule); whether `drafts/certify_one.gp` +
  workflow are at pushed head was **not** verified here (no git in
  scope) — main must check; any needed commit/push needs Jason's fresh
  approval for that push ("defaults go" is not it).

Exact args become available only after a wrapper is landed + pushed.
Smallest sufficient wrapper (new file, main/swarm scope, not this
audit): a Python driver that sets `T=9 MODE=diag` in the child env,
runs `timeout 600 gp -q drafts/certify_one.gp` under `/usr/bin/time -v`,
echoes gate-equivalent header (runner `free -h` already logged by
workflow), last passing-p + count, and exits with the child's code
(124 on expiry). Then, and only then, exact dispatch is:

```sh
gh workflow run heavy-slot.yml \
  --ref Goormaghtigh.goormaghtigh_conjecture.R1.H2 \
  -f kind=python \
  -f target=drafts/t9_r4b_wrapper.py \
  -f args="" \
  -f timeout_minutes=30
# then: gh run watch <id> to completion, download heavy-slot-log
# artifact, verify slot.log EXIT + RESULT/passing-p/RSS bundle —
# one dispatch at a time (concurrency group cancels pending runs).
```

(`timeout_minutes=30` is then only install+overhead headroom; the
binding cap600 lives inside the wrapper. `kind=gp` with a `.gp`
wrapper that `setenv`s before `\r certify_one.gp` is an alternative,
but GP `setenv` semantics + quit-chaining are unverified here — the
Python wrapper reuses the exact local command and is the auditable
choice.) Until wrapper+push+recorded re-sequencing exist, item 4 of
the GHA queue should be marked **blocked/not-dispatchable**, not
"dispatch with exact args copied" — there are none to copy.

## 5. Recommendation to main

Spend R4b **locally** per the card with fixes a–e, at the first
launch-minute gate-B pass (passing at audit minute, re-read decides),
one heavy CAS at a time, R4b before t15 B. Do not dispatch R4b to GHA
under defaults; if main wants the runner-rate variant, record it as a
separate decision (it prices a future GHA certify, not local gate B,
and edges toward unauthorized R4c) and land the wrapper first.
Either way: expiry ⇒ recorded timeout, t9 stays GRH-labelled, no
auto-escalation; R4d stays held until R4b reports.

## Friction footer

- Trouble: two queues now point at the same slot with incompatible
  mechanics — swarm77/local card (gate B, Sage gp, cap600 in shell)
  vs r1h1 GHA queue item 4 ("exact args copied from that sheet") where
  the sheet has no GHA args and the workflow cannot pass env or cap.
  The GHA item reads dispatch-ready and is not; a main acting on it
  burns a slot on an unset-env abort or breaches cap600.
- Also: card prose guards (gate, pin, fresh log) are not enforced by
  its own shell block — the `memGate=pass` literal would forge the
  evidence pick 4 exists to collect.
- Rule: a queued slot is dispatch-ready only when its sheet contains
  the literal dispatch command for the named lane and every guard in
  prose is an aborting test in that command; cross-lane queue items
  (local→GHA) must re-derive env/cap/gate mechanics for the new lane
  or be marked blocked. Apply to t15 B item 5 next (same pattern:
  local cap1800 card, GHA timeout 60, env/driver args unexamined here).
- Expected effect: no slot spent on mechanics the workflow cannot
  express; gate evidence is measured, never literal.
- Guessed: nothing in pins/rates (author-measured above); wrapper
  filename `drafts/t9_r4b_wrapper.py` is proposed, does not exist;
  pushed-head contents unverified (git out of scope).
