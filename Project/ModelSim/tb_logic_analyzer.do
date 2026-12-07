quit -sim
vlib work
vlog ../*.v
vlog ../partner/*.v
vlog *.v
vlog ../partner/sim/tb_logic_analyzer.v
vsim work.tb_logic_analyzer -Lf 220model -Lf altera_mf_ver -Lf verilog
configure wave -signalnamewidth 1
add wave -r /tb_logic_analyzer/*
run -all
wave zoom full
