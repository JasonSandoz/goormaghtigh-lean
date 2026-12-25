\\ GRH-conditional PARI/GP rank-7 Chabauty-Coleman proof for C_12 (g=11, curve_A)
default(parisize, "512M");
read("drafts/universal_coleman_pari.gp");
{
t_val = 12;
init_curve(t_val);
div_names = ["D0", "D3", "D6", "D7", "D12", "Phi14", "m239"];
div_list = [
  [u, V0],
  orbit_div(3, t_val),
  orbit_div(6, t_val),
  orbit_div(7, t_val),
  orbit_div(12, t_val),
  from_yw([1, -1, 1, -1, 1, -1, 1], [-1, 0, -2, 0, -2]),
  from_yw([1, 2, 2, 1, 1], [-5, -4, 6, 14])
];
run_coleman_curve("t12_coleman_rank7", t_val, 7, div_names, div_list, [5, 7, 11], 1600, "GRH=1 (t12_selmer certify=0)");
}
quit;
