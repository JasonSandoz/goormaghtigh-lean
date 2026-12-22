# lane124_3 — Coleman logD5 (C13 Route B) GHA

Verdict: **H2 OPEN, closes=0, promotions=0, logD5 NOT obtained.**
Pre-registered failure mode confirmed exactly: Sage 10.10 Coleman
unsupported over non-Qp base for this integral. Calibration half
is real and exact; Route B still missing logD5 row + Ann gate/lift.

## Spec (from lane123_6 §4, verified not invented)
prec10, internal guard8 (working 18), timeout600 frozen;
K=Q3(ζ5) unramified deg4; P=(ζ5,1), P′=(ζ5,−1) in (y,W),
monic X=ζ5/4, V=±1/4^13; logD5=(1/2)Tr_{K/Q3}(∫_{P′}^P),
same ω-factor 2·4^{i+1−13} and /2 as `sage_logD0_t13.py`
(the (1/2)Tr is the /2 — script documents no double division).
Acceptance was RESULT+EXIT:0, len24, Ann∩ + A(2) gate + 2×2 unit
minor, mutations. Script `lane124_3_coleman_logd5.py` implements
all of it (self-test EXIT:0: g13(ζ5)=1 exact in Z[ζ]/(Φ5),
Frobenius orbit = units mod5, monic/ω units).

## Runs (dedupe: new target, each dispatch new head after fix)
- 51183863945 head bceac9a EXIT:1 — calib D0 match mod3^8 AND
  mod3^10 (vals = pinned, mv=−2); Qq plain-int rejected;
  Qp.extension(Φ5): points OK, Coleman ValueError same-disc.
- 51184502318 head 295dc3e EXIT:1 — calib match again; Qq gen
  candidates a^16 etc. none order5; extension same-disc fail.
- 51184970702 head e2736f8 EXIT:1 — calib match again (47.7s);
  ζ5 found as Φ5 root in Qq(81) (order check True); points on
  curve OK; Coleman over Qq AND over Qp.extension(Φ5) both
  ValueError "not in the same residue disc".
Diagnosis: Sage's Coleman path Frobenius-shifts an endpoint;
over K, Frobenius moves ζ5→ζ5^3, i.e. to a different residue
disc, and its same-disc assertion fires. Over Qp (D0 calib) discs
are Frobenius-stable, hence works. No `frobenius_matrix`/tiny-
integral precedent in drafts/ to patch around it in-lane.

## Real vs prep
Real: D0 calibration reproduced pinned export mod3^10 (stronger
than required mod3^8) three times; ζ5/K/points construction
verified in both Qq(81) and Qp.extension(Φ5); failure mode
pinned to Sage disc assertion, not precision/caps (elapsed ~48s
of 600s). Prep/blocked: logD5 row, Ann intersection, gate, minor
— all coded in script, none executed past Coleman call.
Next (research slot, not cap raise): Frobenius-matrix Coleman
over the 4-disc orbit / divisor Coleman integral D5′→D5 over Qp,
or Sage patch; then rerun this script's acceptance unchanged.
Labels L1/L2/L3/S1/shape + Lean cert still owed regardless.

```
RESULT lane124_3_coleman_logd5 logD5=0 promotions=0 closes=0 reason=coleman_over_extension_unsupported calib_mod3pow10=1 runs=51183863945,51184502318,51184970702
EXIT:1
```

## Friction footer
- Trouble: plain-python int rejected by Qq (preparsed-Sage
  assumption); Qq generator not primitive enough for a^16 trick
  (a^80≠1 at prec18 — Teichmüller lift needed / Φ5 roots work).
  Rule: Sage scripts use Integer() and roots-of-Φ for ζ.
- Trouble: brief/spec assumed Sage Coleman over unramified
  extension; disc-orbit obstruction is structural. Rule: any
  non-Qp Coleman brief first probes disc Frobenius-stability.
- Guessed: nothing load-bearing. Not verified: logD5 existence
  of gate row on Ann (gate trap still possible once row exists).
