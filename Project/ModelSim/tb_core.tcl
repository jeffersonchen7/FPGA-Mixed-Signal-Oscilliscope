quit -sim
vlib work
vlog ../*.v
vlog *.v
vsim work.tb_core -Lf 220model -Lf altera_mf_ver -Lf verilog
add wave clk reset hold frame_start rd_x rd_sample live DUT/s DUT/v DUT/B/wptr DUT/B/full DUT/B/wr_half DUT/B/disp_half
run -all
