quit -sim
vlib work
vlog ../*.v
vlog *.v
vsim work.tb_core -Lf 220model -Lf altera_mf_ver -Lf verilog
configure wave -signalnamewidth 1
add wave -divider "Clock & Control"
add wave /tb_core/clk /tb_core/reset /tb_core/hold /tb_core/frame_start
add wave -divider "Signal Source"
add wave -radix unsigned -format analog-step -height 70 -min 0 -max 4095 /tb_core/DUT/s
add wave /tb_core/DUT/v
add wave -divider "Ping-pong Buffer"
add wave -radix unsigned -format analog-step -height 50 -min 0 -max 640 /tb_core/DUT/B/wptr
add wave /tb_core/DUT/B/full /tb_core/DUT/B/wr_half /tb_core/DUT/B/disp_half
add wave -divider "Read-out"
add wave -radix unsigned -format analog-step -height 50 -min 0 -max 639 /tb_core/rd_x
add wave -radix unsigned -format analog-step -height 70 -min 0 -max 4095 /tb_core/rd_sample
add wave -radix unsigned /tb_core/live
run -all
wave zoom full
