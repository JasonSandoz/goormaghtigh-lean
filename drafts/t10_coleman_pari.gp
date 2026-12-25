\\ GRH-conditional PARI/GP rank-2 Chabauty-Coleman proof for C_10 (g=9, curve_A)
default(parisize, "512M");
read("drafts/universal_coleman_pari.gp");
{
t_val = 10;
init_curve(t_val);
div_names = ["D0", "unred15"];
div_list = [
  [u, V0],
  from_yw([-1, -1, 0, 0, 0, 1, 1, 1, 0, 1, 0, 0, 0, 1, 0, 1], [-6, -18, -36, -34, -30, 3, -26, 11, 3, 12, -14, 10, -18, -11, -3] / 19)
];
run_coleman_curve("t10_coleman_rank2", t_val, 2, div_names, div_list, [5, 7, 11], 1400, "GRH=1 (t10_selmer certify=0)");
}
quit;
