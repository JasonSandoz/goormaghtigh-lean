\\ GRH-conditional PARI/GP rank-4 Chabauty-Coleman proof for C_11 (g=10, curve_A)
default(parisize, "512M");
read("drafts/universal_coleman_pari.gp");
{
t_val = 11;
init_curve(t_val);
div_names = ["D0", "D3", "D7", "lll11"];
div_list = [
  [u, V0],
  orbit_div(3, t_val),
  orbit_div(7, t_val),
  from_yw([-1, 2, -2, 1, 0, -1, 3, -5, 1, 2, -2, 1], [-5, 6, -6, 0, -2, -4, 12, -10, -6, 4, -2])
];
run_coleman_curve("t11_coleman_rank4", t_val, 4, div_names, div_list, [5, 7, 11], 1600, "GRH=1 (t11_selmer certify=0)");
}
quit;
