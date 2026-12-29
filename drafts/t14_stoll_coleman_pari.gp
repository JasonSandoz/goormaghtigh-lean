\\ GRH-conditional Stoll Thm 2.1 (Gamma=<D0>) PARI/GP Chabauty-Coleman proof for C_14 (g=13, curve_A)
\\ Uses t14_selmer_fast_v3 (cond1=1, isoUsed=0) + stoll_q_t14_export.json (cond2=1, depth=4, Branch A y=0 mod 4)
\\ Note: proves ALL P in C_14(Q) with i(P) in sat(<D0>) lie in {oo, (0, 4^13), (0, -4^13)};
\\ combined with Stoll Thm 2.1, excludes every y=0 (mod 4) endgame point with y > 0.
default(parisize, "512M");
read("drafts/universal_coleman_pari.gp");
{
t_val = 14;
init_curve(t_val);
div_names = ["D0"];
div_list = [[u, V0]];
run_coleman_curve("t14_stoll_coleman_D0", t_val, 1, div_names, div_list, [11, 7, 5], 2200, "GRH=1 (Stoll Thm 2.1 Gamma=<D0>: t14_selmer_fast_v3 cond1=1 isoUsed=0 + stoll_q_t14 cond2=1)");
}
quit;
