# swarm120 — phi t10 row4 re-split generator + emit (no Lean/GHA/git)

Implemented `drafts/swarm119_phi_row4_resplit.md`: extended
`drafts/gen_phi_bridge.py` with a `--row4split` mode as sole
writer of `drafts/phi_t10_split/row4split/` (20 standalone
import-free files + `MANIFEST.sha256`). No Lean, GHA, or git
run in this task; row4 is **not** proved — that needs all 20
slots PASS + the assembly chain cited (swarm119 §5).

## Generator

```
python3 drafts/gen_phi_bridge.py --row4split          # emit, from repo root
python3 drafts/gen_phi_bridge.py --row4split --check  # byte-identical re-derivation
```

- Reads only the sha-pinned `drafts/phi_t10_split/row4.lean`
  (`6b701ab6…a5e8a5d`) and asserts the parent
  `MANIFEST.sha256` pin (`eae67f51…42a6b`); both verified
  byte-untouched after emit. `--row4split-dir` overrides the
  output dir (used for mutation tests on a /tmp copy).
- `p`, `h`, `mask` parsed from the `row_ok_4` statement;
  `unitCoeffs2` rows copied verbatim (asserted canonical);
  `cur_0..cur_8` and symbol bits recomputed with the Python
  Fp mirror of the Lean defs (shape/divisibility, all 8 gcds
  `= [1]`, mask recomputed 637 — sanity only; soundness is
  the decide theorems). Recomputed literals match swarm119
  §3b/§3c exactly (`cur` chain as spec'd, bits
  `[1,0,1,1,1,1,1,0,0,1]`) — cross-check, not transcription.
- Emit refuses unexpected files in the target dir, writes via
  tmp + `os.replace`; `--check` refuses on any drift (exit 2)
  and never writes. Existing bridge mode untouched:
  `--curve t10 --check` still `CHECK OK … EXIT:0`.

## Deviation from spec (one, recorded)

Swarm119 §3d's `List.Forall₂` is **not in the import-free
Init prelude** (Batteries/Mathlib inductive; verified against
the Lean 4.34.1 Init sources), so `assembly4.lean` defines a
local `SymbolBits` inductive with the same nil/cons shape and
the same induction proof (`symbolMaskAux_of_symbolBits`).
Everything else follows the spec, including the pre-emptive
`show symbolMaskAux 7 h [coeffs_0, …, coeffs_9] 1 = some 637`
so the cons chain never has to see through `unitCoeffs2`.
Also verified from Init sources: `&&` is `infixl:35`
(left-nested, conjuncts 1–9 are one subterm, as spec'd) and
`Bool.true_and` / `BEq.rfl` are core simp lemmas.

Assembly proof-script risks remain exactly the spec's
(un-tested until the slot): `irredFuel_succ_eq := rfl`,
`simp [symbolMaskAux, bitsValue, hc, ih]` match reduction,
`rw [irredFuel_succ_eq, …]` matching literal fuel against
`n + 1`, final `rfl` at `irredFuel 0 …`. All fixable inside
`assembly4.lean` + generator without touching decide pieces.

## Emitted files (emit EXIT:0, check EXIT:0)

`RESULT phi_t10_row4split_emit PASS`, then
`RESULT phi_t10_row4split_check PASS` (21/21 OK), and
`sha256sum -c drafts/phi_t10_split/row4split/MANIFEST.sha256`
from repo root: 20/20 OK, EXIT:0. Prefix = verbatim
`head -n N` of row4.lean; census = `grep -c 'decide +kernel'`.

| File | Prefix | Census | Lines | Bytes | sha256 |
|---|---|---|---|---|---|
| `shape_div.lean` | P321 | 2 | 346 | 13401 | `7b78057213f93956b9cf63b62d7d549bd01850487fd74efcb32b4f8b8697647d` |
| `irred1.lean` | P262 | 3 | 279 | 11013 | `d25d114465039beb939da34d1cdd47a310bf365576ec57f63c7f576d1b91c55b` |
| `irred2.lean` | P262 | 2 | 276 | 10960 | `ac0eae4411e8a6f2533d1aa4147daffbdbbaf9441fa96b01f3a446139eeef00b` |
| `irred3.lean` | P262 | 2 | 276 | 10987 | `795e1471e9aa2cbaa1e2e88e346ffce9a80c5373cea2f5fe3f963b6cac9fbbdc` |
| `irred4.lean` | P262 | 2 | 276 | 10987 | `530eb4c7ed22d7fd47b6b82b54b036c2e5ab721c8f413cb2ca88a7506534b957` |
| `irred5.lean` | P262 | 2 | 276 | 10987 | `682146dc34d4d197042b2156d3ee5f75ea64bf4836171832b0205d3fdb13a771` |
| `irred6.lean` | P262 | 2 | 276 | 10987 | `5b9105786cb4b586212f83c6c14d9ca6dab99b97b4200b035ee329f1f77b1da9` |
| `irred7.lean` | P262 | 2 | 276 | 10987 | `af87119617bec4f2f1dadceb37303bb509684e8790a8c36700f50246aac14cd6` |
| `irred8.lean` | P262 | 2 | 276 | 10981 | `938c62fcbf24c3b05f9fb486dce88d408e3cb3aca02cb8df239b0a98a60b32a2` |
| `symbol0.lean` | P284 | 1 | 293 | 11519 | `dc9cb0b26d5607d3fdd2fc6a19db76986eaf7be9b8c1cc05a3a52d4b83d9daf0` |
| `symbol1.lean` | P284 | 1 | 293 | 11522 | `af6e3de97b0f08e553d507bb4dc1028a3399674da7b670c11d355b7343a55de1` |
| `symbol2.lean` | P284 | 1 | 293 | 11546 | `cf793c19cf28e99e17f8895e32e1a44075479138cbe0f25f59202444498526ea` |
| `symbol3.lean` | P284 | 1 | 293 | 11558 | `a6ba5713a08a23f03474bc2924b045abd7f5e44039bbc5801ab80546129f79f3` |
| `symbol4.lean` | P284 | 1 | 293 | 11530 | `00bfd91edb6a8a5c9bfd47522838a35ab459ccea9f0aa1fa41600a5f703716bd` |
| `symbol5.lean` | P284 | 1 | 293 | 11533 | `5e330e2cd3cad00c0531d27d8b1ca9a4aa15e91ffd4955dbfd8e5b8759010af6` |
| `symbol6.lean` | P284 | 1 | 293 | 11538 | `a0804dbb9fd0f0407302dfd0c3444ab0a2f90247591a3641af525c9749a04e61` |
| `symbol7.lean` | P284 | 1 | 293 | 11552 | `38a94b5743f757c36409bdadbb5b2d4d2549bb4792f96aab238d504510639c0e` |
| `symbol8.lean` | P284 | 1 | 293 | 11546 | `2b687f14c01f602ab173aa02c186e4210d3995ee4c000b8c125b0867d456e7b5` |
| `symbol9.lean` | P284 | 1 | 293 | 11541 | `ee4a7bf18c7c1887e3ca502783cfd605857b0eb2c54365ec78876887dc0a2bee` |
| `assembly4.lean` | P321 | 0 | 500 | 23670 | `02044cd03635022a125626a2415352160c009c2bce2b9e53e33e20a415b13db8` |
| `MANIFEST.sha256` | — | — | 20 | 2196 | `ad22377f466ec9359505ac5d0b15ef1d78a8fdee0c64f730e3cdf3173198580d` |

Prefix pins (head of every piece, asserted in generator and
re-verified independently): P262 `299f8b27…9a679`,
P284 `094b29ea…d30a`, P321 `5fe3e009…ae8b6` (full values in
swarm119 §3). Census: shape_div 2, irred1 3, irred2–8 2
each, symbol0–9 1 each, assembly4 0. Theorem names 35,
unique across the 20 files; no `import` lines; `h` literal
byte-identical in every piece; original `row4.lean`
(`6b701ab6…`) and parent `MANIFEST.sha256` (`eae67f51…`)
unchanged.

Mutation spot-checks (on a /tmp copy via `--row4split-dir`,
real files untouched): flipping one `cur_3` coefficient in
`irred3.lean` → `DRIFT irred3.lean`, check FAIL, EXIT:2;
flipping `symbol1` bit `some 0 → some 1` → `DRIFT
symbol1.lean`, check FAIL, EXIT:2. Literals are bound to the
pinned inputs, not merely self-consistent.

## Next (main-held, not run here)

Commit/push generator + `row4split/` + this report, then 20
GHA heavy slots in parallel per target, correct
`--ref Goormaghtigh.goormaghtigh_conjecture.R1.H2`,
`timeout 600` unchanged, each requiring `RESULT … PASS` +
`EXIT:0` + `file_sha` matching the row4split manifest.
`assembly4.lean` can dispatch in parallel with the decide
pieces. No same-shape retry of `row4.lean`, no cap raise.
Row4 proved only at 20/20 with the chain
19 decide pieces → `row4_irreducible_of` /
`row4_symbolMask_of` → `row_ok_4_of` → `assembly.lean` `h4`
cited in the banking note.

## Friction footer

- Friction: swarm119 §3d named `List.Forall₂`, unavailable
  import-free; emitting the spec verbatim would have burned
  the assembly slot on an unknown identifier. Rule: verify
  every non-prefix name in an import-free spec against the
  Init sources before emitting; substitute a local inductive
  of the same shape and record the deviation in file +
  report (also added to the generator friction footer).
- Friction: first emit refused on the coeffs parser hitting
  the bare `[` opening line of `unitCoeffs2` — refuse-to-emit
  worked as designed (nothing written, named reason), one-line
  parser fix, re-emit clean. Rule kept: parse pinned text
  structurally with asserts, never by fixed line numbers
  alone (line 581 is asserted by regex, not trusted).
- Friction: assembly proof scripts are still untested (no
  Lean in scope); the decide pieces are self-binding but
  `assembly4` carries all proof-script risk in one slot.
  Mitigation already in spec: assembly fixes never touch
  decide-piece shas.
