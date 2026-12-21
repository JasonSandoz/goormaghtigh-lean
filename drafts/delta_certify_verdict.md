# Delta certify verdict — t9 cap1800 + t12 diag cap600 (2026-12-21)

Scored from artefact `slot.log` only (bundle sibling logs ignored).

## t9 certify cap1800 — CERTIFIED, delta_class(t9)=0

- Run 50854840015, completed/success, head `6076f52e5650ca8fd606389acf374307a1035cb2`
- slot.log sha256 `ead2820ff6d28b297cbf1a6e4d07b5bfa137ac72855540cf09bcc0df99bc5b24`, EXIT:0, elapsed 1050s, peak RSS 25728 kB
- Verbatim:
  - `RESULT t9_certify mode=diag cert=1 clgp=2 fu=8 total_ms=1050520`
  - `RESULT t9_r4c_wrapper exit=0 cap=1800 elapsed_s=1051 passing_p=47676527/47685028 gp_result=present`
- Phase 1 to 47676527/47685028 (99.98%), Phase 2 Testing primes <= 355598, both phases complete inside cap1800 (Phase 1 ~930s at ~51k/s heartbeat rate, Phase 2 ~120s).
- Monitor: `RESULT delta_t9_certify_monitor verdict=CERTIFIED pct=99.98 delta_paid=1 grh=0 closes=none`
- **Consequence: bnfcertify=1 at t9, GRH removed for t9 class group/units, delta_class(t9)=0 <= B=2.** Tightest remaining B=2 field is now t12 alone. Closes no curve/leaf by itself (cond2 enlarged-Gamma, Coleman, assembly still owed).

## t12 diag cap600 — EXPIRY Phase 1, no cert

- Run 50854910017, completed/failure, head `6076f52e5650ca8fd606389acf374307a1035cb2`, env T=12 MODE=diag, GP [2,17,3]
- slot.log sha256 `5fa160f808135c8f21dca012ad46d3c1c228adfddd6e4e0f45865706a01e05c6`, EXIT:124, elapsed 600s, peak RSS 52264 kB
- bnfinit done 892ms: clgp=1 fu=11 reg=88947716976483.406725767866184523584086 (regulator now landed for hR ratio check)
- Phase 1 bound: Testing primes <= 943925415577302 (9.44e14). At cap600: passing p = 5044021 / 943925415577302 = 0.00053%, 351 passing lines, rate ~8.4k p-units/s endpoint.
- No RESULT cert line. **Full t12 bnfcertify is infeasible by extrapolation (~1e8 s at endpoint rate); delta_class(t12) <= B=2 remains open, GRH label retained.** BDDF/shard routes are the t12 path, not cap escalation.

Friction: /tmp 99% full (512M, stale bank dirs) broke first artefact download; used workspace scratch + deleted same turn. Rule: artefact downloads to workspace scratch, assert slot.log sha, delete bundle after extraction.
