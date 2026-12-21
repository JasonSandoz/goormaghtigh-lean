\\ certify_one.gp -- env-parametrised bnfcertify ladder rung (one file, no per-field copies)
\\ Env: T (int, field parameter), MODE (full|quotient|diag)
\\   full     = bnfcertify(bnf)    : cert=1 => class group + units, delta=0, unconditional
\\   quotient = bnfcertify(bnf,1)  : cert=1 => class half of delta=0 ONLY, never "field certified";
\\                                   unit half (delta_unit) still owed, see drafts/grh_slack_next.md
\\   diag     = full + default(debug,1) : stage-localisation diagnostic, same reading as full
\\ Field: g = x^(2t-1) + 4*sum(i=0,2t-2,x^i), bnf = bnfinit(g,1) (flag 1 = exact compact units).
\\ Provenance asserts BEFORE the expensive call (abort, never certify a different bnf than the
\\   Selmer exporter used): expected clgp order 2 at t9, 1 at t>=6 (incl. C13/C19 t=13/19),
\\   #fu = t-1 (signature (1,t-1)). cert itself is reported, never asserted.
\\ Log contract: START (t, mode, gp version), stage lines before/after each expensive call so
\\   an expiry log localises the hang, one RESULT line. Missing RESULT = failure even on EXIT:0
\\   (GP can exit 0 on syntax error). Main agent only, one heavy CAS job at a time, caps and
\\   log names pre-registered in drafts/certify_ladder_scripts.md / drafts/grh_slack_next.md;
\\   expiry = record and stop, never extend cap or debug level silently.
\\ Toy rung FIRST (proves definitions load + START/stage/RESULT path; t3 => exp=0, no clgp/fu
\\   assert, cert reported only), cap 60s, only then any capped ladder/diag slot:
\\   cd ~/workspace/goormaghtigh-lean
\\   T=3 MODE=full timeout 60 gp -q drafts/certify_one.gp > drafts/pari_20261219_t3_certify_toy1.log 2>&1; echo EXIT:$?
\\   grep -E "START|stage|RESULT" drafts/pari_20261219_t3_certify_toy1.log
\\ GP traps honoured: function-wrapped in main(), the sole top-level definition is ONE line
\\   (multi-line top-level defs parse-fail in this setup), file ends quit;.
default(parisize,2000000000);
main()={my(t=eval(getenv("T")),mode=getenv("MODE"),t0=getwalltime());print("START certify t=",t," mode=",mode," gp=",version());if(mode!="full"&&mode!="quotient"&&mode!="diag",print("RESULT t",t,"_certify ABORT bad_mode=",mode);return);if(mode=="diag",default(debug,1);print("stage debug_on level=1 elapsed_ms=",getwalltime()-t0));print("stage poly_start deg=",2*t-1," elapsed_ms=",getwalltime()-t0);my(g=x^(2*t-1)+4*sum(i=0,2*t-2,x^i));print("stage poly_done deg=",poldegree(g)," elapsed_ms=",getwalltime()-t0);print("stage bnfinit_start flag=1 elapsed_ms=",getwalltime()-t0);my(bnf=bnfinit(g,1));print("stage bnfinit_done bnfinit_ms=",getwalltime()-t0," clgp=",bnf.clgp[1]," fu=",#bnf.fu," reg=",bnf.reg);my(exp=if(t==9,2,if(t>=6,1,0)));if(exp>0&&bnf.clgp[1]!=exp,print("RESULT t",t,"_certify ABORT clgp_mismatch got=",bnf.clgp[1]," exp=",exp," elapsed_ms=",getwalltime()-t0);return);if(exp>0&&#bnf.fu!=t-1,print("RESULT t",t,"_certify ABORT fu_mismatch got=",#bnf.fu," exp=",t-1," elapsed_ms=",getwalltime()-t0);return);print("stage asserts_pass exp_clgp=",exp," exp_fu=",t-1," elapsed_ms=",getwalltime()-t0);print("stage certify_start mode=",mode," elapsed_ms=",getwalltime()-t0);my(c=if(mode=="quotient",bnfcertify(bnf,1),bnfcertify(bnf)));print("RESULT t",t,"_certify mode=",mode," cert=",c," clgp=",bnf.clgp[1]," fu=",#bnf.fu," total_ms=",getwalltime()-t0)};
\\ Friction footer:
\\ - Trouble: ladder existed as prose with no runnable script (per-field hand-copy drift risk);
\\   t9-t12/C13 expiry logs are stageless (START + clgp/fu only), so the cliff is mapped in
\\   size but not in stage; GP multi-line-def parse failure and exit-0-on-syntax-error both bit.
\\ - Rule: one env-parametrised script, one-line top-level def, START/stage/RESULT with gp
\\   version and a stage print before AND after each expensive call (bnfinit, certify),
\\   provenance asserts before certifying, outcome reported never asserted, toy rung first,
\\   caps/log names pre-registered; diag (debug) at smallest expired field before any longer run.
\\ - Expected effect: every expiry log self-localises (poly vs bnfinit vs certify-internal,
\\   the last via diag debug output or its recorded absence), no blind rerun gets scheduled.
main();
quit;
