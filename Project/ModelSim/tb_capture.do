quit -sim
vlib work
vlog ../*.v
vlog *.v
vsim work.tb_capture -Lf 220model -Lf altera_mf_ver -Lf verilog
configure wave -signalnamewidth 1
add wave -divider "Controls"
add wave /tb_capture/clk /tb_capture/reset /tb_capture/slope /tb_capture/auto /tb_capture/hold /tb_capture/force_trig /tb_capture/frame_start
add wave -radix unsigned /tb_capture/level
add wave -divider "Signal"
add wave -radix unsigned -format analog-step -height 70 -min 0 -max 4095 /tb_capture/DUT/s
add wave /tb_capture/DUT/v /tb_capture/DUT/fire
add wave -divider "Capture FSM"
add wave -radix unsigned /tb_capture/DUT/B/state
add wave -radix unsigned -format analog-step -height 40 -min 0 -max 319 /tb_capture/DUT/B/n
add wave -radix unsigned /tb_capture/DUT/B/wptr /tb_capture/DUT/B/tpos /tb_capture/DUT/B/start
add wave -radix unsigned -format analog-step -height 40 -min 0 -max 50000 /tb_capture/DUT/B/wait_cnt
add wave /tb_capture/armed /tb_capture/triggered /tb_capture/DUT/B/forced /tb_capture/DUT/B/wr_half /tb_capture/DUT/B/disp_half
add wave -divider "Read-out"
add wave -radix unsigned -format analog-step -height 50 -min 0 -max 639 /tb_capture/rd_x
add wave -radix unsigned -format analog-step -height 70 -min 0 -max 4095 /tb_capture/rd_sample
run -all
wave zoom range 0ns [lindex $now 0]ns
