\\ GRH-conditional PARI/GP rank-5 Chabauty-Coleman proof for C_17 (g=16, curve_A)
default(parisize, "512M");
read("drafts/universal_coleman_pari.gp");
{
t_val = 17;
init_curve(t_val);
div_names = ["D0", "D3", "D11", "crack21", "crack30"];
div_list = [
  [u, V0],
  orbit_div(3, t_val),
  orbit_div(11, t_val),
  from_yw([1, 0, -1, 0, 1, 0, -1, 0, 1, 1, -1, -1, 1, 1, -1, -1, 1],
          [3, 2, -2, -2, 0, 0, -2, -2, 2, 4, 0, -4, 0, 2, -2, -4]),
  from_yw([1, -1, -2, 1, 2, 0, -1, 0, 1],
          [5, -4, -10, 10, 16, 0, -8, -6])
];
run_coleman_curve("t17_coleman_rank5", t_val, 5, div_names, div_list, [11, 13], 2000, "GRH=1 (t17_selmer certify=0)");
}
quit;
