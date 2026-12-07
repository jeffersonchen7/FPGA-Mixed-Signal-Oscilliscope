quit -sim
vlib work
vlog ../*.v
vlog *.v
vsim work.tb_trigger -Lf 220model -Lf altera_mf_ver -Lf verilog
configure wave -signalnamewidth 1
add wave -divider "Inputs"
add wave /tb_trigger/clk /tb_trigger/reset /tb_trigger/v /tb_trigger/arm /tb_trigger/slope
add wave -radix unsigned /tb_trigger/level
add wave -radix unsigned -format analog-step -height 70 -min 1850 -max 2150 /tb_trigger/s
add wave -divider "Hysteresis"
add wave /tb_trigger/DUT/below /tb_trigger/DUT/above /tb_trigger/DUT/ready_r /tb_trigger/DUT/ready_f
add wave -divider "Output"
add wave /tb_trigger/DUT/rise /tb_trigger/DUT/fall /tb_trigger/fire
run -all
wave zoom range 0ns [lindex $now 0]ns
