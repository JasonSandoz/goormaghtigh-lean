\\ GRH-conditional PARI/GP rank-5 Chabauty-Coleman proof for C_15 (g=14, curve_A)
default(parisize, "512M");
read("drafts/universal_coleman_pari.gp");
{
t_val = 15;
init_curve(t_val);
div_names = ["D0", "D3", "D6", "D9", "D15"];
div_list = [
  [u, V0],
  orbit_div(3, t_val),
  orbit_div(6, t_val),
  orbit_div(9, t_val),
  orbit_div(15, t_val)
];
run_coleman_curve("t15_coleman_rank5", t_val, 5, div_names, div_list, [5, 7, 11], 1800, "GRH=1 (t15_selmer certify=0)");
}
quit;
