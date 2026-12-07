quit -sim
vlib work
vlog ../*.v
vlog *.v
vsim work.tb_scope -Lf 220model -Lf altera_mf_ver -Lf verilog
add wave CLOCK_50 KEY SW VGA_HS VGA_VS VGA_BLANK_N VGA_R DUT/U/s DUT/U/v DUT/U/B/full DUT/U/B/wr_half DUT/U/B/disp_half DUT/live
run -all
