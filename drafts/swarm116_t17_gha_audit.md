# swarm116 t17 GHA audit — run 50900521298 (light, read-only)

Run: heavy-slot, workflow_dispatch, attempt 1, completed/success,
2026-12-21T21:13:47Z–21:31:01Z.
Ref/head: `Goormaghtigh.goormaghtigh_conjecture.R1.H2` @
`850d7101c2459149b9d47b394e498366632b617b` (correct ref; not vacuous).
kind/target/args: `python` / `drafts/t17_v4_dispatch.py` / `--run-diag-slot`.

Verbatim key lines from `gh run view 50900521298 --log`:

```
kind: python
target: drafts/t17_v4_dispatch.py
args: --run-diag-slot
ker gate threshold=14 kerDim=5 slack=9 kerDimUpper=7 Md0ok=1 kerEqD0=0 gate=PASS_threshold_iso_upper
certifyMode=0 certifyResult=0 certFlag=GRH-CONDITIONAL (bnfinit uncertified; certify owed)
RESULT t17_selmer cert=exact-component-v4 schemaVersion=2 rank=26 kerDim=5 threshold=14 slack=9 kerDimUpper=7 gate=PASS_threshold_iso_upper Md0ok=1 kerEqD0=0 certOk=1 certifyMode=0 certifyResult=0 sigma_rank=35/35 cond1=1 g0ok=1 isoUsed=2 depUsed=0 exactCertAccepted=0 exactTests=70 exactMs=6888 exactControlTests=7 exactControlAccepted=7 clgp=[1, [], []] json=drafts/t17_selmer_fast_v4.json
warning: 2 iso witness(es): maximal-isotropic completion, ALGEBRAIC-B2a; quote kerDimUpper=kerDim+isoUsed, not bare kerDim
drafts/t17_selmer_fast_v4.json: PASS (0 errors, 4 warnings)
RESULT t17_v4_dispatch mode=run-diag-slot ok=1 fail=none verdict=genuine_routeA_closed kerDim=5 kerDimUpper=7 isoUsed=2 exactCertAccepted=0 exactTests=70 exactMs=6888 control=7/7 reasons={'accept': 7, 'unit_class': 63} GRH=1 closes=0
EXIT:0
```

(An earlier `EXIT:0` in the log is the toy stage; the final `EXIT:0`
above follows the dispatch RESULT.)

## Quotable or void?

**Quotable as a diagnostic finding; not an iso discharge.** Correct
ref + head, RESULT and EXIT:0 both present in slot log, verifier
PASS (0 errors, 4 warnings). Per the dispatcher's own diag semantics
(`drafts/t17_v4_dispatch.py` header), diag acceptance is not
`accept()`: `isoUsed=2 / exactCertAccepted=0` was the expected shape,
and `ok=1` means the diag completed cleanly (controls 7/7,
exactTests=70, exactMs=6888 ≥ 0 — the old gettime negative-ms bug is
gone), with the finding carried in `verdict=genuine_routeA_closed`.

Meaning: the exact-component certificate genuinely accepts none of
the 63 non-control p=2 candidates (all 63 rejected `unit_class`),
while all 7 Hensel-accepted controls pass the exact test — so the
Route A failure is genuine mathematics, not a production-shape bug.
That satisfies the stated precondition for Route B (m5/6 exact-only
pool); it does not itself run or authorise Route B.

## Effect on the t17 span gap

**None directly — the gap is unchanged by this run.** `isoUsed=2`
stands, so quote `kerDimUpper=7`, never bare `kerDim=5`; true s may
still be 7. Whether the orbit span is quoted at the older 4/5 or at
swarm112's 5/5-in-computed-kernel (crack30 x4=1 hit), it is span
inside a kernel whose dimension is only bounded above by 7 while the
2 ALGEBRAIC-B2a iso rows stand — so span-full in the true Selmer
group is not bought, cond2 halving stays locked behind iso
discharge, and `closes=0`, `GRH=1` (certify 0/0) throughout. The
only progress is route selection: Route A exact-cert is closed as a
genuine negative, Route B is the remaining iso-discharge path.

Friction footer: none material — `gh run view --log` grep for
RESULT/EXIT/kind/target sufficed; one caution, the log contains two
`EXIT:0` lines (toy stage + final), so quote the final one paired
with the dispatch RESULT, and the witnesses blob line is huge —
grep narrowly. No git/Lean/dispatch performed; this note only.
