quit -sim
vlib work
vlog ../*.v
vlog *.v
vsim work.tb_measure -Lf 220model -Lf altera_mf_ver -Lf verilog
configure wave -signalnamewidth 1
add wave /tb_measure/clk /tb_measure/reset /tb_measure/en
add wave -radix unsigned /tb_measure/x
add wave -radix unsigned -format analog-step -height 60 -min 0 -max 4095 /tb_measure/q
add wave -radix unsigned /tb_measure/q /tb_measure/DUT/mx /tb_measure/DUT/mn /tb_measure/DUT/sum /tb_measure/DUT/f
add wave -radix unsigned /tb_measure/vmax /tb_measure/vmin /tb_measure/vavg /tb_measure/vnow
run -all
wave zoom range 0ns [lindex $now 0]ns
