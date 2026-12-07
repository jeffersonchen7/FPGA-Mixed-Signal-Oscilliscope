quit -sim
vlib work
vlog ../*.v
vlog *.v
vsim work.tb_pwm -Lf 220model -Lf altera_mf_ver -Lf verilog
configure wave -signalnamewidth 1
add wave -divider "Settings"
add wave /tb_pwm/clk /tb_pwm/reset
add wave -radix unsigned /tb_pwm/mode /tb_pwm/level
add wave -divider "PWM"
add wave -radix unsigned -format analog-step -height 40 -min 0 -max 255 /tb_pwm/DUT/cnt
add wave -radix unsigned /tb_pwm/DUT/duty
add wave /tb_pwm/pwm
add wave -divider "Waveforms"
add wave /tb_pwm/DUT/sq /tb_pwm/DUT/down
add wave -radix unsigned -format analog-step -height 50 -min 0 -max 255 /tb_pwm/DUT/tri_v
run -all
wave zoom range 0ns [lindex $now 0]ns
