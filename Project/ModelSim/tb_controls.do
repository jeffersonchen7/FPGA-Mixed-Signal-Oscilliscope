quit -sim
vlib work
vlog ../*.v
vlog *.v
vsim work.tb_controls -Lf 220model -Lf altera_mf_ver -Lf verilog
configure wave -signalnamewidth 1
add wave -divider "Keys"
add wave /tb_controls/clk /tb_controls/reset /tb_controls/en /tb_controls/up_n /tb_controls/down_n
add wave -divider "level_adjust"
add wave /tb_controls/L/u2 /tb_controls/L/d2
add wave -radix unsigned /tb_controls/L/cnt
add wave -radix unsigned -format analog-step -height 70 -min 0 -max 4095 /tb_controls/value
add wave -divider "bin2bcd"
add wave -radix unsigned /tb_controls/bin /tb_controls/B/n
add wave -radix hex /tb_controls/B/sh /tb_controls/bcd
run -all
wave zoom range 0ns [lindex $now 0]ns
