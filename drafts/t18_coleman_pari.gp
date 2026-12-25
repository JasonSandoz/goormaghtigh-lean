\\ GRH-conditional PARI/GP rank-11 Chabauty-Coleman proof for C_18 (g=17, curve_A)
default(parisize, "512M");
read("drafts/universal_coleman_pari.gp");
{
t_val = 18;
init_curve(t_val);
div_names = ["D0", "D3", "D5", "D6", "D7", "D9", "D11", "D12", "D18", "crack21", "crack24"];
div_list = [
  [u, V0],
  orbit_div(3, t_val),
  orbit_div(5, t_val),
  orbit_div(6, t_val),
  orbit_div(7, t_val),
  orbit_div(9, t_val),
  orbit_div(11, t_val),
  orbit_div(12, t_val),
  orbit_div(18, t_val),
  from_yw([1, 1, 0, 1, 0, 0, 1, -1, 0, 0, 0, 1, 0, 0, 1],
          [-1, 0, -2, -4, 0, -2, 0, 0, -2, 0, 0, 0, 2, -2]),
  from_yw([1, 0, 0, 0, 0, 0, 2, 0, 1, 0, -1, -1, 1, -1, 1],
          [7, 6, 2, 0, 2, 2, 12, 8, 8, 4, -2, -8, 0, -2])
];
run_coleman_curve("t18_coleman_rank11", t_val, 11, div_names, div_list, [7, 11], 2200, "GRH=1 (t18_selmer certify=0)");
}
quit;
