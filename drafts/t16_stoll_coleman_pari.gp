\\ GRH-conditional Stoll Thm 2.1 (Gamma=<D0>) PARI/GP Chabauty-Coleman proof for C_16 (g=15, curve_A)
\\ Uses t16_selmer_routeb_export.json (kerDim=2, kerDimUpper=2, cond1=1, isoUsed=0)
\\ + stoll_q_t16_export.json (cond2=1, depth=4, |Y|=4, N=3800/3810, stable=1, Branch A y=0 mod 4)
\\ Note: proves ALL P in C_16(Q) with i(P) in sat(<D0>) lie in {oo, (0, 4^15), (0, -4^15)};
\\ combined with Stoll Thm 2.1, excludes every y=0 (mod 4) endgame point with y > 0.
default(parisize, "512M");
read("drafts/universal_coleman_pari.gp");
{
t_val = 16;
init_curve(t_val);
div_names = ["D0"];
div_list = [[u, V0]];
run_coleman_curve("t16_stoll_coleman_D0", t_val, 1, div_names, div_list, [11, 13], 2000, "GRH=1 (Stoll Thm 2.1 Gamma=<D0>: t16_selmer_routeb cond1=1 isoUsed=0 + stoll_q_t16 cond2=1)");
}
quit;
