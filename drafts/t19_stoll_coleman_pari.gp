\\ GRH-conditional Stoll Thm 2.1 (Gamma=<D0>) PARI/GP Chabauty-Coleman proof for C_19 (g=18, curve_B)
\\ Uses solve121_c19iso_export.json (cond1=1, isoUsed=0) + stoll_q_c19_export.json (cond2=1, depth=1, Branch B y=4 mod 8)
default(parisize, "512M");
read("drafts/universal_coleman_pari.gp");
{
t_val = 19;
init_curve(t_val);
div_names = ["D0"];
div_list = [[u, V0]];
run_coleman_curve("t19_stoll_coleman_D0", t_val, 1, div_names, div_list, [5, 7, 11], 2000, "GRH=1 (Stoll Thm 2.1 Gamma=<D0>: solve121_c19iso cond1=1 isoUsed=0 + stoll_q_c19 cond2=1 Branch B)");
}
quit;
